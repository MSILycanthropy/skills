# AGENTS.md

{{summary}}

{{layout}}

## Read first

Code style is @STYLE.md. It is not advisory.

## Commands

Tools come from mise. Once, after cloning: `mise install && lefthook install`.

{{commands}}

The `Justfile` holds everything else, and `just` lists it.

## Before reporting work as done

All three must pass: `cargo fmt`, `cargo clippy --all-targets -- -D warnings`,
`cargo test`. `just gate` runs them. If one fails, paste the output. Don't
describe it, and don't report the work as complete.

`lefthook.yml` formats and re-stages on `pre-commit`, then runs clippy and
tests. It's a backstop, not the gate.

## Dependencies

Ask before adding a crate to any `Cargo.toml`.{{shared_dependencies}}

## Commits

Do not commit unless asked.

When asked, it's one Conventional Commits line{{commit_scope}}. Add a body only
when the choice was non-obvious, and say what you rejected and why. There are no
ADRs and no rationale in the code, so that body is the only record.

## Scope

Do what was asked. Do not refactor around the change, rename, or reorganise
unless that was the task.
