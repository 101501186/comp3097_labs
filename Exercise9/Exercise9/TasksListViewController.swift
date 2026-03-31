//
//  TasksListViewController.swift
//  Exercise9
//
//  Created by Tyson Ward-Dicks on 2026-03-31.
//

import CoreData
import UIKit

final class TasksListViewController: UITableViewController {
    private var tasks: [Task] = []
    private let context = AppDelegate.shared.persistentContainer.viewContext

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Tasks"
        navigationItem.largeTitleDisplayMode = .never
        tableView.tableFooterView = UIView()
        fetchTasks()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        fetchTasks()
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        tasks.count
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "TaskCell", for: indexPath)
        var content = cell.defaultContentConfiguration()
        content.text = tasks[indexPath.row].title
        cell.contentConfiguration = content
        return cell
    }

    override func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let deleteAction = UIContextualAction(style: .destructive, title: "Delete") { [weak self] _, _, completion in
            self?.deleteTask(at: indexPath)
            completion(true)
        }

        let editAction = UIContextualAction(style: .normal, title: "Edit") { [weak self] _, _, completion in
            self?.presentEditAlert(for: indexPath)
            completion(true)
        }
        editAction.backgroundColor = .systemBlue

        return UISwipeActionsConfiguration(actions: [deleteAction, editAction])
    }

    private func fetchTasks() {
        let request: NSFetchRequest<Task> = Task.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: #keyPath(Task.createdAt), ascending: true)]

        do {
            tasks = try context.fetch(request)
            tableView.reloadData()
        } catch {
            presentAlert(title: "Load Failed", message: "The tasks could not be loaded.")
        }
    }

    private func deleteTask(at indexPath: IndexPath) {
        let task = tasks[indexPath.row]
        context.delete(task)

        do {
            try context.save()
            tasks.remove(at: indexPath.row)
            tableView.deleteRows(at: [indexPath], with: .automatic)
        } catch {
            context.rollback()
            presentAlert(title: "Delete Failed", message: "The task could not be deleted.")
        }
    }

    private func presentEditAlert(for indexPath: IndexPath) {
        let task = tasks[indexPath.row]
        let alert = UIAlertController(title: "Edit Task", message: "Enter a new task name.", preferredStyle: .alert)
        alert.addTextField { textField in
            textField.text = task.title
            textField.clearButtonMode = .whileEditing
        }

        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Save", style: .default) { [weak self, weak alert] _ in
            guard let self, let updatedTitle = alert?.textFields?.first?.text?.trimmingCharacters(in: .whitespacesAndNewlines), !updatedTitle.isEmpty else {
                self?.presentAlert(title: "Invalid Task", message: "Task name cannot be empty.")
                return
            }

            task.title = updatedTitle

            do {
                try self.context.save()
                self.tableView.reloadRows(at: [indexPath], with: .automatic)
            } catch {
                self.context.rollback()
                self.presentAlert(title: "Update Failed", message: "The task could not be updated.")
            }
        })

        present(alert, animated: true)
    }

    private func presentAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
