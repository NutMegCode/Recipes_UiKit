//
//  NewMethodCell.swift
//  Recipes
//
//  Created by Meg on 28/2/2025.
//

import UIKit

class NewMethodCell: UITableViewCell {

    @IBOutlet weak var stepNumberLabel: UILabel!
    @IBOutlet weak var stepTextField: UITextField!

    var stepNumber: Int = 1 {
        didSet { stepNumberLabel.text = "\(stepNumber)." }
    }

    var textDidChange: ((String) -> Void)?

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        applyTextFieldStyle(to: stepTextField)
        stepTextField.addTarget(self, action: #selector(textChanged), for: .editingChanged)
    }

    @objc private func textChanged() {
        textDidChange?(stepTextField.text ?? "")
    }

    func configure(number: Int, text: String) {
        stepNumber = number
        stepTextField.text = text
    }
}
