//
//  ToolCell.swift
//  Recipes
//
//  Created by Meg on 28/2/2025.
//

import UIKit

class ToolCell: UITableViewCell {

    @IBOutlet weak var toolLabel: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
    }

    func setTool(_ tool: String) {
        toolLabel.text = tool
    }
}
