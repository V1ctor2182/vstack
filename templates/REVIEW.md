# Review instructions

Failure in this repo means [the worst thing a bug can cause here, such as "a user sees another user's data" or "an order goes out at the wrong price"]. A finding that can cause it is always Important.

- A claim about behavior needs a file and a line as evidence. A finding without one is dropped.
- If a bug is part of a pattern, say so and list every place, so each one gets fixed.
- When [this part] changes, check [what broke there last time].
- A modified or deleted file under `tests/acceptance/` is Important unless the PR says Victor approved it. New files there are expected.
- Skip lockfiles, generated code, and anything CI already checks (lint, types, formatting, tests that run in CI).
- Style and naming are a Nit. Report five Nits at most.

Each finding: severity (Important or Nit), file and line, what goes wrong, and the input or state that makes it go wrong.
