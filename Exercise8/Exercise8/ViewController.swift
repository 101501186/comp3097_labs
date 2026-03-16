//
//  ViewController.swift
//  Exercise8
//
//  Created by Tyson Ward-Dicks on 2026-03-16.
//

import UIKit

class ViewController: UIViewController {

    @IBOutlet private weak var cardView: UIStackView!
    @IBOutlet private weak var countLabel: UILabel!
    @IBOutlet private weak var logoImageView: UIImageView!
    @IBOutlet private weak var minusButton: UIButton!
    @IBOutlet private weak var plusButton: UIButton!
    @IBOutlet private weak var resetButton: UIButton!
    @IBOutlet private weak var stepMinusTwoButton: UIButton!

    private var count: Int = 0 {
        didSet {
            updateCountLabel()
        }
    }

    private var stepValue: Int = 1 {
        didSet {
            updateStepButtonTitle()
        }
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        configureUI()
        updateCountLabel()
        updateStepButtonTitle()
    }

    @IBAction private func minusTapped(_ sender: UIButton) {
        count -= stepValue
    }

    @IBAction private func plusTapped(_ sender: UIButton) {
        count += stepValue
    }

    @IBAction private func resetTapped(_ sender: UIButton) {
        count = 0
    }

    @IBAction private func stepButtonTapped(_ sender: UIButton) {
        stepValue = (stepValue == 1) ? 2 : 1
    }

    private func configureUI() {
        cardView.layer.cornerRadius = 20
        cardView.layer.masksToBounds = true

        if let logo = UIImage(named: "George_Brown_College_logo")?.withRenderingMode(.alwaysOriginal),
           let cgImage = logo.cgImage {
            // Crop off the bottom white band while keeping the full logo.
            let cropRatio: CGFloat = 0.65
            let newHeight = Int(CGFloat(cgImage.height) * cropRatio)
            let cropRect = CGRect(x: 0, y: 0, width: cgImage.width, height: newHeight)
            if let cropped = cgImage.cropping(to: cropRect) {
                logoImageView.image = UIImage(cgImage: cropped, scale: logo.scale, orientation: logo.imageOrientation)
            } else {
                logoImageView.image = logo
            }
        } else {
            logoImageView.image = UIImage(named: "George_Brown_College_logo")
        }
        logoImageView.contentMode = .scaleAspectFit
        logoImageView.clipsToBounds = true

        countLabel.layer.cornerRadius = 8
        countLabel.layer.masksToBounds = true

        styleOutlinedButton(minusButton)
        styleOutlinedButton(plusButton)
        styleButton(resetButton, backgroundColor: .systemGreen, titleColor: .white)
        styleButton(stepMinusTwoButton, backgroundColor: .systemOrange, titleColor: .white)
    }

    private func updateCountLabel() {
        countLabel.text = "\(count)"
    }

    private func styleButton(_ button: UIButton, backgroundColor: UIColor, titleColor: UIColor) {
        button.backgroundColor = backgroundColor
        button.setTitleColor(titleColor, for: .normal)
        button.layer.cornerRadius = 8
        button.layer.masksToBounds = true
    }

    private func styleOutlinedButton(_ button: UIButton) {
        button.backgroundColor = UIColor.systemGray6
        button.setTitleColor(.systemBlue, for: .normal)
        button.layer.borderWidth = 1
        button.layer.borderColor = UIColor.systemGray4.cgColor
        button.layer.cornerRadius = 8
        button.layer.masksToBounds = true
    }

    private func updateStepButtonTitle() {
        stepMinusTwoButton.setTitle("Step=\(stepValue)", for: .normal)
    }

}
