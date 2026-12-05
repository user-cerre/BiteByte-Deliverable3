module BiteByteTypes {
  datatype Ingredient = IngredientValue(name: string)
  datatype Appliance = ApplianceValue(name: string)

  datatype Recipe = Recipe(
    name: string,
    preparationTime: nat,
    ingredients: map<Ingredient, nat>,
    requiredAppliances: set<Appliance>
  )

  type Pantry = map<Ingredient, nat>
  type SubstitutionRules = map<Ingredient, set<Ingredient>>

  ghost predicate HasEnough(
    pantry: Pantry,
    ingredient: Ingredient,
    quantity: nat
  )
  {
    ingredient in pantry.Keys && pantry[ingredient] >= quantity
  }
}
