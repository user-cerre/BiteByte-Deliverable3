include "types.dfy"
include "recipe_filter.dfy"

module RecipeOptions {
  import opened BiteByteTypes
  import opened RecipeFilter

  const MaxOptions: nat := 2

  predicate CanCookWithPantry(recipe: Recipe, pantry: Pantry)
  {
    forall ingredient | ingredient in recipe.ingredients.Keys ::
      HasEnough(pantry, ingredient, recipe.ingredients[ingredient])
  }

  predicate IsViable(
    recipe: Recipe,
    maximumPreparationTime: nat,
    availableAppliances: set<Appliance>,
    pantry: Pantry
  )
  {
    MeetsFilterCriteria(recipe, maximumPreparationTime, availableAppliances) &&
    CanCookWithPantry(recipe, pantry)
  }

  method SelectOptions(
    recipes: seq<Recipe>,
    maximumPreparationTime: nat,
    availableAppliances: set<Appliance>,
    pantry: Pantry
  ) returns (options: seq<Recipe>)
    ensures |options| <= MaxOptions
    ensures forall i :: 0 <= i < |options| ==>
      options[i] in recipes &&
      IsViable(options[i], maximumPreparationTime, availableAppliances, pantry)
    ensures |options| < MaxOptions ==>
      forall recipe :: recipe in recipes &&
        IsViable(recipe, maximumPreparationTime, availableAppliances, pantry)
        ==> recipe in options
  {
    options := [];
    var index: nat := 0;

    while index < |recipes| && |options| < MaxOptions
      invariant index <= |recipes|
      invariant |options| <= MaxOptions
      invariant forall i :: 0 <= i < |options| ==>
        options[i] in recipes[..index] &&
        IsViable(options[i], maximumPreparationTime, availableAppliances, pantry)
      invariant |options| < MaxOptions ==>
        forall j :: 0 <= j < index &&
          IsViable(recipes[j], maximumPreparationTime, availableAppliances, pantry)
          ==> recipes[j] in options
      decreases |recipes| - index
    {
      if IsViable(recipes[index], maximumPreparationTime, availableAppliances, pantry) {
        options := options + [recipes[index]];
      }
      index := index + 1;
    }
  }
}