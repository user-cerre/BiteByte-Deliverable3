include "types.dfy"

module IngredientSubstitution {
  import opened BiteByteTypes

  method SubstituteIngredient(
    recipe: Recipe,
    ingredient: Ingredient,
    replacement: Ingredient,
    pantry: Pantry,
    substitutionRules: SubstitutionRules
  ) returns (updatedRecipe: Recipe)
    requires ingredient in recipe.ingredients.Keys
    requires !HasEnough(
      pantry,
      ingredient,
      recipe.ingredients[ingredient]
    )
    requires ingredient in substitutionRules.Keys
    requires replacement in substitutionRules[ingredient]
    requires HasEnough(
      pantry,
      replacement,
      recipe.ingredients[ingredient]
    )
    requires replacement !in recipe.ingredients.Keys
    ensures updatedRecipe.name == recipe.name
    ensures updatedRecipe.preparationTime == recipe.preparationTime
    ensures updatedRecipe.requiredAppliances == recipe.requiredAppliances
    ensures updatedRecipe.ingredients.Keys ==
      recipe.ingredients.Keys - {ingredient} + {replacement}
    ensures updatedRecipe.ingredients[replacement] ==
      recipe.ingredients[ingredient]
    ensures forall other: Ingredient ::
      other in recipe.ingredients.Keys && other != ingredient
      ==> updatedRecipe.ingredients[other] == recipe.ingredients[other]
    ensures HasEnough(
      pantry,
      replacement,
      updatedRecipe.ingredients[replacement]
    )
  {
    var updatedIngredients := recipe.ingredients - {ingredient};
    updatedIngredients := updatedIngredients[
      replacement := recipe.ingredients[ingredient]
    ];
    updatedRecipe := Recipe(
      recipe.name,
      recipe.preparationTime,
      updatedIngredients,
      recipe.requiredAppliances
    );
  }
}
