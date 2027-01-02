# Practice around ed

Written by Claude.

Each sheet is a small program of its own, on a problem that `ed` also has. None of them
touches `Ed/`. They can be done in any order, except where the table says otherwise.

| Sheet | What you build | Where `ed` meets the problem | After |
|---|---|---|---|
| [Listing](Listing.md) | an escape function that loses nothing | `l` | |
| [Undo](Undo.md) | changes that can be reversed | `u` | |
| [Marks](Marks.md) | lines you can find again after they move | `k`, `g` | Undo, part 1 |
| [Fields](Fields.md) | a parser for sed's `y` command | addresses, `s` | |
| [Matching](Matching.md) | a regex matcher that tries everything | `/re/`, `s`, `\1` | |
| [Derivatives](Derivatives.md) | a regex matcher that never goes back, with its proof | `/re/` | |
| [Pager](Pager.md) | an interactive program you can test | the REPL, `a`, `z` | |

Listing and Undo are the easiest to start with. Matching is where `Many` becomes useful,
and Fields is where `State` does.

- Answers can go next to the sheet, in `Practice/Ed/Undo.lean` and so on: `lake build practice`
  picks them up.
- Use Lean's own types, classes and `deriving`. There is nothing to rebuild.
- "Prove" means in Lean, unless the question says otherwise.
- "Predict" means write down your answer before running the code.
- Questions marked \* are harder, and can be skipped.
