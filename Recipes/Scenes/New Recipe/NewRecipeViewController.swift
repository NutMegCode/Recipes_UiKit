//
//  ViewController.swift
//  New Recipe
//
//  Created by Meg on 28/2/2025.
//

import UIKit
import Foundation

class NewRecipeViewController: UIViewController {

    // The new recipe screen allows a user to add a new recipe to the app
    // Current functionality should include the following features:
    // ability to add a recipe name, serves, description, and method
    // ability to add a number of ingredients with their title, uom, and quantity
    // a button to save the entered information as a Recipe to the recipe and favourites list as required

    @IBOutlet weak var titleTextField: UITextField!

    @IBOutlet weak var descriptionTextView: UITextView!

    @IBOutlet weak var servesField: UITextField!

    @IBOutlet weak var favouriteImage: UIImageView!

    @IBOutlet weak var ingredientTableHeight: NSLayoutConstraint!
    @IBOutlet weak var ingredientsTable: UITableView!

    @IBOutlet weak var toolTableHeight: NSLayoutConstraint!
    @IBOutlet weak var toolsTable: UITableView!

    @IBOutlet weak var methodTableHeight: NSLayoutConstraint!
    @IBOutlet weak var methodTable: UITableView!
    @IBOutlet weak var addStepButton: UIButton!
    @IBOutlet weak var addIngredientButton: UIButton!
    @IBOutlet weak var addToolButton: UIButton!

    var index: Int? = nil

    var recipeList: [Recipe] = []

    var recipe: Recipe = Recipe()

    var favourites: Favourites? = nil

    var isFavourite = false

    var editingIndex: Int? = nil
    var existingRecipe: Recipe? = nil
    private var prePopulatedRows = Set<Int>()
    private var prePopulatedToolRows = Set<Int>()

    let rowHight = 60
    let toolRowHeight = 50
    let methodRowHeight = 60

    var rows = 1
    var toolRows = 1
    var methodRows = 1
    var methodSteps: [String] = [""]

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        title = editingIndex != nil ? "Edit Recipe" : "New Recipe"
        let saveItem = UIBarButtonItem(title: "Save", style: .plain, target: self, action: #selector(saveButtonPressed))
        saveItem.tintColor = .systemTeal
        navigationItem.rightBarButtonItem = saveItem

        if let existing = existingRecipe {
            if !existing.ingredients.isEmpty { rows = existing.ingredients.count }
            if !existing.tools.isEmpty { toolRows = existing.tools.count }
            if !existing.method.isEmpty {
                methodSteps = existing.method
                methodRows = existing.method.count
            }
        }

        favouriteImage.image = starImage(filled: recipe.isFavourite)
        favouriteImage.tintColor = recipe.isFavourite ? .systemYellow : .systemGray3

        setupTable()

        titleTextField.placeholder = "Recipe name"
        servesField.placeholder = "e.g. 4"

        applyTextFieldStyle(to: titleTextField)
        applyTextFieldStyle(to: servesField)

        applyInputFieldStyle(to: descriptionTextView)
        descriptionTextView.textContainerInset = UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8)

        if let existing = existingRecipe {
            titleTextField.text = existing.name
            servesField.text = getDoubleToString(existing.serves)
            descriptionTextView.text = existing.description
            isFavourite = existing.isFavourite
            favouriteImage.image = starImage(filled: isFavourite)
            favouriteImage.tintColor = isFavourite ? .systemYellow : .systemGray3
        }

        //handle the keyboard
        setDismissKeyboard()
        subscribeToKeyboard()

        ErrorHandler.shared.presentingViewController = self
    }


    let ingredientCellIdentifier = "NewIngredientCell"
    let toolCellIdentifier = "NewToolCell"
    let methodCellIdentifier = "NewMethodCell"

    private func setupTable() {
        let ingredientCellNib = UINib(nibName: ingredientCellIdentifier, bundle: nil)
        ingredientsTable.register(ingredientCellNib, forCellReuseIdentifier: ingredientCellIdentifier)
        ingredientTableHeight.constant = CGFloat(rowHight * rows)

        let toolCellNib = UINib(nibName: toolCellIdentifier, bundle: nil)
        toolsTable.register(toolCellNib, forCellReuseIdentifier: toolCellIdentifier)
        toolTableHeight.constant = CGFloat(toolRowHeight * toolRows)

        let methodCellNib = UINib(nibName: methodCellIdentifier, bundle: nil)
        methodTable.register(methodCellNib, forCellReuseIdentifier: methodCellIdentifier)
        methodTable.tableFooterView = UIView()
        methodTable.isEditing = true
        methodTableHeight.constant = CGFloat(methodRowHeight * methodRows)
    }

    @IBAction func addIngredientPressed(_ sender: Any) {
        rows += 1
        ingredientTableHeight.constant = CGFloat(rowHight * rows)
        let newIndexPath = IndexPath(row: rows - 1, section: 0)
        ingredientsTable.insertRows(at: [newIndexPath], with: .automatic)
        DispatchQueue.main.async {
            self.view.layoutIfNeeded()
            if let cell = self.ingredientsTable.cellForRow(at: newIndexPath) as? NewIngredientCell {
                cell.qtyTextField.becomeFirstResponder()
            }
            if let outerScroll = self.ingredientsTable.superview as? UIScrollView {
                let buttonRect = self.addIngredientButton.convert(self.addIngredientButton.bounds, to: outerScroll)
                outerScroll.scrollRectToVisible(buttonRect, animated: true)
            }
        }
    }

    @IBAction func addToolPressed(_ sender: Any) {
        toolRows += 1
        toolTableHeight.constant = CGFloat(toolRowHeight * toolRows)
        let newIndexPath = IndexPath(row: toolRows - 1, section: 0)
        toolsTable.insertRows(at: [newIndexPath], with: .automatic)
        DispatchQueue.main.async {
            self.view.layoutIfNeeded()
            if let cell = self.toolsTable.cellForRow(at: newIndexPath) as? NewToolCell {
                cell.toolTextField.becomeFirstResponder()
            }
            if let outerScroll = self.toolsTable.superview as? UIScrollView {
                let buttonRect = self.addToolButton.convert(self.addToolButton.bounds, to: outerScroll)
                outerScroll.scrollRectToVisible(buttonRect, animated: true)
            }
        }
    }

    @IBAction func addStepPressed(_ sender: Any) {
        methodSteps.append("")
        methodRows += 1
        methodTableHeight.constant = CGFloat(methodRowHeight * methodRows)
        let newIndexPath = IndexPath(row: methodRows - 1, section: 0)
        methodTable.insertRows(at: [newIndexPath], with: .automatic)
        DispatchQueue.main.async {
            self.view.layoutIfNeeded()
            if let cell = self.methodTable.cellForRow(at: newIndexPath) as? NewMethodCell {
                cell.stepTextField.becomeFirstResponder()
            }
            if let outerScroll = self.methodTable.superview as? UIScrollView {
                let buttonRect = self.addStepButton.convert(self.addStepButton.bounds, to: outerScroll)
                outerScroll.scrollRectToVisible(buttonRect, animated: true)
            }
        }
    }

    // a button to flag this recipe as a favourite or not
    @IBAction func favouriteButtonPressed(_ sender: Any) {
        isFavourite.toggle()
        favouriteImage.image = starImage(filled: isFavourite)
        favouriteImage.tintColor = isFavourite ? .systemYellow : .systemGray3

        if editingIndex != nil, let existing = existingRecipe {
            if existing.isFavourite {
                favourites?.removeFromFavourites(existing)
            }
            existing.isFavourite = isFavourite
            if isFavourite {
                favourites?.addToFavourites(existing)
            }
            FavouritesStorage().saveFavorites(favourites)
            RecipeStorage().saveRecipes(recipeList)
        }
    }


    // a button to save this recipe to the recipe list, and the favourites list if it is one, and then pop back to the dashboard where the new recipe will be displayed
    @IBAction func saveButtonPressed(_ sender: Any) {

        recipe.name = titleTextField.text ?? ""
        recipe.description = descriptionTextView.text ?? ""
        recipe.serves = getStringToDouble(servesField.text) // if you put something that can't become a Double here, it'll be caught and set to nil
        recipe.ingredients = []

        // collect the data from the ingredients table, create Ingredients objects from them, and add to the recipies ingredients list
        for index in 0...rows-1 {

            if let cell = ingredientsTable.cellForRow(at: IndexPath(row: index, section: 0)) as? NewIngredientCell{

                if let ingredient = cell.getIngredient() {

                    ingredient.quantityPerOneServe = ingredient.getQuantityOfOneForServes(Decimal(recipe.serves ?? 0))

                    recipe.ingredients.append(ingredient)
                }
            }
        }

        recipe.tools = []
        for index in 0...toolRows-1 {
            if let cell = toolsTable.cellForRow(at: IndexPath(row: index, section: 0)) as? NewToolCell {
                if let tool = cell.getTool() {
                    recipe.tools.append(tool)
                }
            }
        }

        // Sync any in-flight text from visible method cells to the backing array
        for index in 0..<methodRows {
            if let cell = methodTable.cellForRow(at: IndexPath(row: index, section: 0)) as? NewMethodCell {
                methodSteps[index] = cell.stepTextField.text ?? ""
            }
        }
        recipe.method = methodSteps.filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

        recipe.isFavourite = isFavourite

        if !recipe.isEmpty() {
            if let editIndex = editingIndex {
                let oldRecipe = recipeList[editIndex]
                if oldRecipe.isFavourite {
                    favourites?.removeFromFavourites(oldRecipe)
                }
                recipeList[editIndex] = recipe
            } else {
                recipeList.append(recipe)
            }

            if recipe.isFavourite {
                favourites?.addToFavourites(recipe)
            }

            FavouritesStorage().saveFavorites(favourites)
            RecipeStorage().saveRecipes(recipeList)
        }

        if editingIndex != nil {
            navigationController?.popToRootViewController(animated: true)
        } else {
            NavigationHelper.popViewController(from: self)
        }
    }

}

// make sure you can tap outside of the view to dismiss the keyboard so the user does not get stuck with the keyboard blocking the save button or other fields
extension NewRecipeViewController{
    func setDismissKeyboard(){
        let tap: UITapGestureRecognizer = UITapGestureRecognizer(
            target: self,
            action: #selector(NewRecipeViewController.dismissKeyboard))

        tap.cancelsTouchesInView = false
        tap.delegate = self
        view.addGestureRecognizer(tap)
    }

    @objc func dismissKeyboard()
    {
        view.endEditing(true)
    }
}

// prevent the tap-to-dismiss gesture from intercepting taps on buttons and text fields
extension NewRecipeViewController: UIGestureRecognizerDelegate {
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        var view = touch.view
        while let current = view {
            if current is UIControl { return false }
            view = current.superview
        }
        return true
    }
}

// code for the Ingredients, Tools, and Method tables
extension NewRecipeViewController: UITableViewDataSource, UITableViewDelegate {

    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if tableView == ingredientsTable { return rows }
        if tableView == toolsTable { return toolRows }
        return methodRows
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if tableView == ingredientsTable {
            let cell = tableView.dequeueReusableCell(withIdentifier: ingredientCellIdentifier, for: indexPath) as? NewIngredientCell
            if let cell {
                if !prePopulatedRows.contains(indexPath.row),
                   let existing = existingRecipe,
                   indexPath.row < existing.ingredients.count,
                   let ingredient = existing.ingredients[indexPath.row] {
                    cell.setIngredient(ingredient)
                    prePopulatedRows.insert(indexPath.row)
                }
                return cell
            }
        } else if tableView == toolsTable {
            let cell = tableView.dequeueReusableCell(withIdentifier: toolCellIdentifier, for: indexPath) as? NewToolCell
            if let cell {
                if !prePopulatedToolRows.contains(indexPath.row),
                   let existing = existingRecipe,
                   indexPath.row < existing.tools.count {
                    cell.setTool(existing.tools[indexPath.row])
                    prePopulatedToolRows.insert(indexPath.row)
                }
                return cell
            }
        } else {
            let cell = tableView.dequeueReusableCell(withIdentifier: methodCellIdentifier, for: indexPath) as? NewMethodCell
            if let cell {
                cell.configure(number: indexPath.row + 1, text: methodSteps[indexPath.row])
                cell.textDidChange = { [weak self] text in
                    self?.methodSteps[indexPath.row] = text
                }
                return cell
            }
        }
        return UITableViewCell()
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if tableView == ingredientsTable { return CGFloat(rowHight) }
        if tableView == toolsTable { return CGFloat(toolRowHeight) }
        return CGFloat(methodRowHeight)
    }

    // Drag-to-reorder support for the method table
    func tableView(_ tableView: UITableView, canMoveRowAt indexPath: IndexPath) -> Bool {
        return tableView == methodTable
    }

    func tableView(_ tableView: UITableView, moveRowAt from: IndexPath, to: IndexPath) {
        let step = methodSteps.remove(at: from.row)
        methodSteps.insert(step, at: to.row)
        // Defer label update so UITableView has finished committing new indexPaths first
        DispatchQueue.main.async {
            for case let cell as NewMethodCell in tableView.visibleCells {
                if let ip = tableView.indexPath(for: cell) {
                    cell.stepNumber = ip.row + 1
                }
            }
        }
    }

    func tableView(_ tableView: UITableView, editingStyleForRowAt indexPath: IndexPath) -> UITableViewCell.EditingStyle {
        return .none
    }

    func tableView(_ tableView: UITableView, shouldIndentWhileEditingRowAt indexPath: IndexPath) -> Bool {
        return false
    }
}

// follow the keyboards showing status so we can handle the closing of the keyboard
extension NewRecipeViewController {

    private func subscribeToKeyboard() {

        NotificationCenter.default.addObserver(self,
                                               selector: #selector(keyboardDidShow(notification:)),
                                               name: UIResponder.keyboardDidShowNotification,
                                               object: nil)

        NotificationCenter.default.addObserver(self,
                                               selector: #selector(keyboardWillHide(notification:)),
                                               name: UIResponder.keyboardWillHideNotification,
                                               object: nil)

    }

    @objc func keyboardDidShow(notification: NSNotification) {
        let keyboardFrame = (notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as! NSValue).cgRectValue
        let inset = max(0, keyboardFrame.height - view.safeAreaInsets.bottom)
        UIView.animate(withDuration: 0.5) {
            self.additionalSafeAreaInsets.bottom = inset
            self.view.layoutIfNeeded()
        }
    }

    @objc func keyboardWillHide(notification: NSNotification) {
        UIView.animate(withDuration: 0.5) {
            self.additionalSafeAreaInsets.bottom = 0
            self.view.layoutIfNeeded()
        }
    }

}
