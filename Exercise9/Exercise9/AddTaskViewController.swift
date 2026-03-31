//
//  AddTaskViewController.swift
//  Exercise9
//
//  Created by Tyson Ward-Dicks on 2026-03-31.
//

import CoreData
import UIKit

final class AddTaskViewController: UIViewController {
    @IBOutlet private weak var taskTextField: UITextField!

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Add Task"
        taskTextField.delegate = self
    }

    @IBAction private func saveTaskTapped(_ sender: UIButton) {
        saveTask()
    }

    private func saveTask() {
        let trimmedTask = taskTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !trimmedTask.isEmpty else {
            presentAlert(title: "Missing Task", message: "Enter a task name before saving.")
            return
        }

        let context = AppDelegate.shared.persistentContainer.viewContext
        let task = Task(context: context)
        task.title = trimmedTask
        task.createdAt = Date()

        do {
            try context.save()
            taskTextField.text = nil
            taskTextField.resignFirstResponder()
            performSegue(withIdentifier: "ShowTasksSegue", sender: self)
        } catch {
            context.rollback()
            presentAlert(title: "Save Failed", message: "The task could not be saved. Please try again.")
        }
    }

    private func presentAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

extension AddTaskViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        saveTask()
        return true
    }
}
