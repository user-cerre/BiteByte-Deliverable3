# Formal Development Rules - BiteByte (DEI - Universidade de Coimbra)

- Use Dafny 4 syntax and the Design-by-Contract methodology exclusively.
- DO NOT use `assume false`, `{:verify false}`, or empty axioms to force the verifier to pass.
- Always separate the specification (types, `ghost predicate`s, method signatures, `requires`, and `ensures`) from the implementation, and specify loop invariants (`invariant`).
- The environment uses Linux with the `fish` shell: run commands compatible with `fish` (no heredocs or `export`).
- Whenever you modify a file in `src/`, run `dafny verify src/*.dfy` in the terminal and confirm there are 0 errors before considering the task complete.
