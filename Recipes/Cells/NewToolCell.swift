//
//  NewToolCell.swift
//  Recipes
//
//  Created by Meg on 28/2/2025.
//

import UIKit

class NewToolCell: UITableViewCell {

    @IBOutlet weak var toolTextField: UITextField!

    override func awakeFromNib() {
        super.awakeFromNib()
        applyTextFieldStyle(to: toolTextField)
        toolTextField.placeholder = "Tool"
    }

    func getTool() -> String? {
        let cleaned = toolTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return cleaned.isEmpty ? nil : cleaned
    }

    func setTool(_ tool: String) {
        toolTextField.text = tool
    }
}
