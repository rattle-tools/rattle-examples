# rattle-examples

Small, tested examples for [Rattle](https://github.com/anthropics/rattle), the language with proofs.
Unofficial community project, not affiliated with Anthropic. Rattle is an upstream research preview,
not security audited; do not use these examples for anything that matters.

Every example is built in CI against the community toolchain
([rattle-toolchain](https://github.com/rattle-tools/rattle-toolchain) 0.1.0, installed with
[setup-rattle](https://github.com/rattle-tools/setup-rattle)). A crate under `pass/` must build, which
means all of its proof obligations were discharged. A crate under `fail/` must be **rejected**, and for the
reason named in its `EXPECT_GOAL` file, so a build that breaks for another reason does not count.
Proofs are never skipped (`--unproved` is not used anywhere).

## Examples

| Crate | What it shows |
|---|---|
| `pass/hello` | Rust-dialect program: proved memory safe, no contract. Prints a line. |
| `pass/add` | A `requires` clause lets the compiler prove that `x + y` cannot overflow. |
| `pass/max` | A contract that names a definition from `specs/Lib.antt`. |
| `pass/abs-diff` | Subtraction is proved safe by the branch condition alone. |
| `pass/clamp` | A range postcondition (`lo ≤ result ≤ hi`) proved by the default tactic. |
| `pass/even` | A type with an invariant (`ghost` field) and a model. |
| `fail/overflow` | `add` without the precondition: rejected on `overflow_add-result`, with the counterexample `255 + 1`. |
| `fail/wrong-postcondition` | Fine code, false contract (`x + y + 1`): rejected on `returns`. |
| `fail/division-by-zero` | `x / y` with no proof that `y` is not zero: rejected on `nonzero_div-result`. |
| `fail/clamp-off-by-one` | A bug in a branch of `clamp`: rejected on `returns`. |

Each crate has `src/` (code and contracts, `.rt`), `specs/` and `proofs/` (AnTT). Most use the default
tactic, `pub from Rattle.core.specs.Lemmas.Auto use auto as default_tactic`, so no proofs are written by hand.
To learn the language, read [upstream's guide](https://github.com/anthropics/rattle/blob/3237c1496bb7566637d2bacf51c67d8c984d4e56/rattle/docs/GUIDE.md).

## Run them

With a toolchain installed (see the [install page](https://rattle-tools.github.io/rattle-docs/install.html)):

```sh
scripts/check.sh            # builds every pass/ crate, expects every fail/ crate to be rejected
bazel build //pass/add:all  # one crate
bazel build //fail/overflow:all   # fails on purpose; read the error
```

## Adding an example

Put a crate under `pass/` or `fail/`. For `fail/`, add an `EXPECT_GOAL` file with the goal name that the
compiler prints (`goal <name>, line N ...`). Run `scripts/check.sh`. Do not add an example that you have
not run.

License: Apache-2.0.
