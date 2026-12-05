include "types.dfy"

module RecipeFilter {
  import opened BiteByteTypes

  predicate MeetsFilterCriteria(
    recipe: Recipe,
    maximumPreparationTime: nat,
    availableAppliances: set<Appliance>
  )
  {
    recipe.preparationTime <= maximumPreparationTime &&
    recipe.requiredAppliances <= availableAppliances
  }

  ghost function FilteredSequence(
    recipes: seq<Recipe>,
    maximumPreparationTime: nat,
    availableAppliances: set<Appliance>
  ): seq<Recipe>
    decreases |recipes|
  {
    if |recipes| == 0 then
      []
    else if MeetsFilterCriteria(
      recipes[|recipes| - 1],
      maximumPreparationTime,
      availableAppliances
    ) then
      FilteredSequence(
        recipes[..(|recipes| - 1)],
        maximumPreparationTime,
        availableAppliances
      ) + [recipes[|recipes| - 1]]
    else
      FilteredSequence(
        recipes[..(|recipes| - 1)],
        maximumPreparationTime,
        availableAppliances
      )
  }

  method FilterRecipes(
    recipes: seq<Recipe>,
    maximumPreparationTime: nat,
    availableAppliances: set<Appliance>
  ) returns (filtered: seq<Recipe>)
    ensures filtered == FilteredSequence(
      recipes,
      maximumPreparationTime,
      availableAppliances
    )
  {
    filtered := [];
    var index: nat := 0;

    while index < |recipes|
      invariant index <= |recipes|
      invariant filtered == FilteredSequence(
        recipes[..index],
        maximumPreparationTime,
        availableAppliances
      )
      decreases |recipes| - index
    {
      assert recipes[..(index + 1)] ==
        recipes[..index] + [recipes[index]];
      if MeetsFilterCriteria(
        recipes[index],
        maximumPreparationTime,
        availableAppliances
      ) {
        filtered := filtered + [recipes[index]];
      }
      assert filtered == FilteredSequence(
        recipes[..(index + 1)],
        maximumPreparationTime,
        availableAppliances
      );
      index := index + 1;
    }
    assert index == |recipes|;
    assert recipes[..index] == recipes;
  }
}
