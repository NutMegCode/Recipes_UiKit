//
//  IngredientCell.swift
//  Recipes
//
//  Created by Meg on 28/2/2025.
//

import UIKit

class RecipeCell: UITableViewCell {
    // the Recipe cell presents only the recipes name and its favourite status

    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var favouriteImage: UIImageView!

    var onFavouriteTapped: (() -> Void)?

    override func awakeFromNib() {
        super.awakeFromNib()
        favouriteImage.isUserInteractionEnabled = true
        let tap = UITapGestureRecognizer(target: self, action: #selector(favouriteTapped))
        favouriteImage.addGestureRecognizer(tap)
    }

    @objc private func favouriteTapped() {
        onFavouriteTapped?()
    }

    func setRecipe(recipe: Recipe){
        titleLabel.text = recipe.name
        favouriteImage.image = starImage(filled: recipe.isFavourite)
        favouriteImage.tintColor = recipe.isFavourite ? .systemYellow : .systemGray3
    }

}

