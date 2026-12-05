include "types.dfy"

abstract module RecipeFilter {
  import opened BiteByteTypes

  ghost predicate MeetsFilterCriteria(
    recipe: Recipe,
    maximumPreparationTime: nat,
    availableAppliances: set<Appliance>
  )
  {
    recipe.preparationTime <= maximumPreparationTime &&
    recipe.requiredAppliances <= availableAppliances
  }

  ghost predicate IsFilteredSequence(
    recipes: seq<Recipe>,
    filtered: seq<Recipe>,
    maximumPreparationTime: nat,
    availableAppliances: set<Appliance>
  )
    decreases |recipes|
  {
    if |recipes| == 0 then
      |filtered| == 0
    else if MeetsFilterCriteria(
      recipes[0],
      maximumPreparationTime,
      availableAppliances
    ) then
      |filtered| > 0 &&
      filtered[0] == recipes[0] &&
      IsFilteredSequence(
        recipes[1..],
        filtered[1..],
        maximumPreparationTime,
        availableAppliances
      )
    else
      IsFilteredSequence(
        recipes[1..],
        filtered,
        maximumPreparationTime,
        availableAppliances
      )
  }

  method FilterRecipes(
    recipes: seq<Recipe>,
    maximumPreparationTime: nat,
    availableAppliances: set<Appliance>
  ) returns (filtered: seq<Recipe>)
    ensures IsFilteredSequence(
      recipes,
      filtered,
      maximumPreparationTime,
      availableAppliances
    )
}
