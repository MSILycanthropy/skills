---
name: add-crate
description: Add a crate to one of Ethan's Rust workspaces the way the others are set up. Creates crates/<name> with a manifest that inherits from the workspace, the <Crate>Error and <Crate>Result types, and its line in AGENTS.md. Use it whenever a workspace gains a crate - "add a crate for X", "split this into its own crate", "new crate", "pull the parser out" - even if he doesn't name the skill. For a whole new project, use new-rust-project.
---

# add-crate

For a workspace with `members = ["crates/*"]`, which picks a new folder up by
itself. If the project is a single crate at the root, it has to become a
workspace first. That's a restructure, so plan it with the user and don't do it
as a side effect.

## 1. Agree the crate first

Before writing anything, settle with the user:

- **The name.** Short, a full word, no project prefix (`picker`, not
  `sift-picker`).
- **What it is,** in one line. That line becomes the manifest's `description`,
  the `//!` line of `lib.rs`, and the entry in `AGENTS.md`.
- **What it depends on,** and what will depend on it. Dependencies between the
  workspace's crates point one way. If the new crate needs something from a
  crate that will also need it, the split is in the wrong place.
- **Any new external dependency.** Ask. `AGENTS.md` says to, and the hook on
  `Cargo.toml` will prompt anyway.

## 2. Create it

Read a sibling crate's `Cargo.toml` first and match what it inherits. A
workspace with a licence uses `license.workspace = true`, a private one uses
`publish.workspace = true`.

`crates/<name>/Cargo.toml`:

```toml
[package]
name = "<name>"
version.workspace = true
edition.workspace = true
rust-version.workspace = true
license.workspace = true
description = "<what it is>"

[dependencies]
thiserror.workspace = true

[lints]
workspace = true
```

`[lints] workspace = true` is the line that gets forgotten. Without it the
crate is checked with none of the workspace's lints and the gate passes anyway.

`crates/<name>/src/lib.rs`:

```rust
//! <what it is>

mod error;

pub use error::{<Name>Error, <Name>Result};
```

`crates/<name>/src/error.rs`:

```rust
//! What can go wrong in this crate.

#[derive(Debug, thiserror::Error)]
pub enum <Name>Error {
    #[error(transparent)]
    Io(#[from] std::io::Error),
}

pub type <Name>Result<T = ()> = Result<T, <Name>Error>;
```

`<Name>` is the crate's name in CamelCase (`wy-proc` gives `WyProc`). Start the
enum with the variants the crate really has. `Io` is there as the shape, so
drop it if nothing in the crate does I/O. A crate with nothing that can fail
has no error module at all.

A binary crate gets `src/main.rs` too, kept thin. Anything worth a test lives
in a library function.

Tests go in `crates/<name>/tests/`, through the crate's public API.

## 3. Wire it in

- A crate that another one depends on gets a line in the root
  `[workspace.dependencies]`, `<name> = { path = "crates/<name>" }`, and the
  dependent takes it with `<name>.workspace = true`. If the workspace's other
  crates use `{ path = "../<name>" }` instead, match them.
- An external dependency used by more than one crate moves to
  `[workspace.dependencies]`.
- Add the crate to the list in the root `AGENTS.md`, in the same form as the
  others. If it has rules of its own, give it its own `AGENTS.md`, and a
  `CLAUDE.md` that reads `See @AGENTS.md.`

## 4. Check, then stop

```sh
cargo fmt
cargo clippy --all-targets -- -D warnings
cargo test
```

All three must pass. Paste the output if one fails. Don't commit unless asked.
