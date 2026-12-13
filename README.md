# BiteByte – Formal Specification and Verification (Deliverable 3)

## Project Overview

BiteByte is a mobile app concept for university students and other busy home cooks. The user tells the app which ingredients they have, how much time they have and which appliances they can use, and BiteByte proposes one or two recipes they can actually cook, with plain-language step-by-step instructions and alternatives for missing ingredients.

The project was developed for *Requirements & Specification* (MEI) / *Methods: deciding what to Build* (MSE), 2026, at the Department of Informatics Engineering (DEI), University of Coimbra.

This repository contains **Deliverable 3 – Formal Proof**. Correctness-critical features from Deliverable 2 are specified in Dafny using design-by-contract (preconditions, postconditions and loop invariants) and implemented so that the Dafny verifier proves that each implementation satisfies its contract:

- **Recipe filtering**: keep only the recipes whose preparation time fits the user's limit and whose required appliances are all available.
- **Ingredient substitution**: replace an ingredient the user does not have in sufficient quantity with an approved replacement that the user does have in sufficient quantity, without changing anything else in the recipe.
- **Recipe options**: combine the filter with the user's pantry and return at most two recipes the user can actually cook, without discarding a viable recipe when fewer than two are shown.

We chose formal verification for these features because a wrong result in either of them only becomes visible once the user has already started cooking. A contract checked by the verifier covers every possible input, not only the cases a test suite happens to include.

## Project Structure

```
.
├── src/
│   ├── types.dfy
│   ├── recipe_filter.dfy
│   ├── recipe_options.dfy
│   └── ingredient_sub.dfy
├── .github/
│   └── copilot-instructions.md
├── .mailmap
├── .gitignore
├── LICENSE
├── report/
│   └── Milestone 3.pdf
└── README.md
```

| Path | Purpose |
|---|---|
| `src/types.dfy` | Module `BiteByteTypes`. Shared domain types: `Ingredient`, `Appliance`, `Recipe` (name, preparation time, ingredient quantities, required appliances), `Pantry` (ingredient → available quantity) and `SubstitutionRules` (ingredient → set of approved replacements). Also defines the predicate `HasEnough`, which states that the pantry contains an ingredient in at least a given quantity. It is compiled, so callers can also check it at runtime. |
| `src/recipe_filter.dfy` | Module `RecipeFilter`. The predicate `MeetsFilterCriteria` defines when a recipe fits the user's maximum preparation time and available appliances. The ghost function `FilteredSequence` is the specification of the expected result, and the method `FilterRecipes` is the verified iterative implementation, proved equal to that specification by its loop invariants. |
| `src/recipe_options.dfy` | Module `RecipeOptions`. The predicate `CanCookWithPantry` states that the pantry holds every ingredient of a recipe in sufficient quantity, and `IsViable` combines it with `MeetsFilterCriteria`. The method `SelectOptions` returns at most `MaxOptions` (2) viable recipes taken from the candidates, and guarantees that no viable recipe is left out when fewer than two are returned. |
| `src/ingredient_sub.dfy` | Module `IngredientSubstitution`. The method `SubstituteIngredient` replaces one ingredient of a recipe with an approved replacement. Its preconditions state when a substitution is allowed, and its postconditions state exactly what changes in the recipe and what stays the same. |
| `report/Milestone 3.pdf` | Deliverable 3 report. |
| `.github/copilot-instructions.md` | Rules given to the AI coding assistant: Dafny 4 syntax, design-by-contract, no `assume false` or `{:verify false}`, and verification after every change. |
| `.mailmap` | Maps alternate contributor names and email addresses to their canonical identities for Git history and contributor statistics. Keep this file in the repository root, where Git expects it by default. |
| `.gitignore` | Excludes Dafny build outputs, verifier temporary files and local editor/OS files. |
| `LICENSE` | MIT License. |

## Technologies

- **Dafny 4**: specification language and program verifier. The code was checked with Dafny 4.9.1.
- **Git**: version control. The development history is kept as a sequence of commits.
- **GitHub**: remote repository and collaboration between the team members.

## Verification

From the root of the repository, run:

```
dafny verify src/*.dfy
```

The command asks the Dafny verifier (which uses the Z3 SMT solver) to prove, for every method and function in the four files, that:

- every postcondition (`ensures`) holds whenever the preconditions (`requires`) hold;
- every loop invariant holds before the loop and is preserved by each iteration;
- every loop and recursive function terminates (`decreases` clauses);
- every sequence index and map lookup is well-defined.

A successful run ends with:

```
Dafny program verifier finished with 9 verified, 0 errors
```

This means that the implementations satisfy their contracts for **all** possible inputs, not just for selected test cases. It does not mean that the contracts themselves capture every requirement; the mapping between each formal clause and the natural-language requirement it encodes is given in Section 5 of the report (Reverse-Traceability Check).

If the verifier reports an error, it names the file, the line and the clause that could not be proved. Fix the implementation, the invariant or the specification, and run the command again. Assumptions such as `assume false` or attributes such as `{:verify false}` must not be used to make the verifier pass.

## Documentation

The full Deliverable 3 report is [`report/Milestone 3.pdf`](report/Milestone%203.pdf). It explains why these features were chosen, presents the Dafny specification and implementation, translates each formal clause back into the requirement it encodes, and reflects on the use of AI and on the formal approach.

## Authors

Andrés Lafuente, Carlos Paredes and João Dias – University of Coimbra, 2026.

## License

This project is distributed under the MIT License. See `LICENSE` for details.
