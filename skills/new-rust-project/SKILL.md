---
name: new-rust-project
description: Start a new Rust project the way Ethan sets them up. Scaffolds the Cargo manifest with his lints and profiles, STYLE.md, AGENTS.md, CLAUDE.md, rustfmt and clippy config, mise.toml, lefthook, a Justfile with the gate, CI, and the hook that asks before a Cargo.toml edit. Use it whenever he wants to start, set up, scaffold or bootstrap a Rust project, crate, workspace, CLI or library, or says "new rust project", "set up the repo", "the usual setup", even if he doesn't name the skill. For a new crate in a workspace that already exists, use add-crate.
---

# new-rust-project

`scaffold.sh` copies `template/` into a new folder and fills in the names. You
plan with the user first, run it, then write the parts only someone who knows
the project can write.

## 1. Plan, then wait

Nothing is written until the user says go. Give them a short plan with:

- **The shape.** `workspace` (a `crates/*` workspace, like sift, vinyl and
  wy-proc) or `single` (one crate at the root, like shenron and stein). Ask if
  it isn't obvious. A project that will grow a second crate starts as a
  workspace.
- **The names.** The folder, the first crate, and the title prose uses. Crates
  in a workspace get short names with no project prefix (`host`, not
  `sift-host`).
- **Public or private.** Public gets the MIT licence. Private (client work,
  anything not his to license) gets `--private`.
- **The tools.** `mise.toml` pins the newest Rust, lefthook and just, and
  `mise install` will install them. Say which versions.
- **The dependencies.** The template ships with `thiserror` only. Name any
  others the project needs from the start (`clap`, `serde`, `insta`) and ask.
  Don't add one he didn't agree to.

## 2. Scaffold

```sh
<this skill's folder>/scaffold.sh --shape workspace --crate host \
  --description "The terminal a TUI runs in." --title Sift ~/PARA/1/sift
```

`--private` leaves the licence out. `--rust 1.100.0` pins a Rust other than the
newest. The destination has to be empty or not exist. The script's header lists
every option.

Then, in the new folder:

```sh
git init -b main
mise install
lefthook install
```

## 3. Write what the script can't

`AGENTS.md` still has two placeholders.

- `{{summary}}` is one or two sentences saying what the project is.
- `{{layout}}` is the map. For a workspace it's a list of crates with what each
  one is. For a single crate it's the folders under `src/` once there are some.
  With one crate and nothing in it yet, delete the placeholder and its blank
  line.

```markdown
A Cargo workspace: Sift, and the generic TUI crates it is built from.

- `crates/sift` is Sift, a terminal diff viewer over git.
- `crates/host` is the terminal a TUI runs in: raw mode, the alternate screen,
  input on a thread.
```

If the project has commands beyond the gate (a model download, a dev server),
they go in the `Justfile` with a comment line above each, and `AGENTS.md` names
the ones run once after cloning.

Add the dependencies the plan agreed. In a workspace a crate used by more than
one member goes in `[workspace.dependencies]` and members take it with
`name.workspace = true`. Give each a full version, the newest release.

## 4. Check, then stop

```sh
just gate
```

All three steps must pass. Paste the output if one fails.

Don't commit, create a remote or push unless asked. Say what was created and
stop.

## What the template decides

So the user doesn't have to say it again:

- Edition 2024, resolver 3, `rust-version` at the pinned Rust's minor.
- Clippy `pedantic` at warn with `must_use_candidate`, `missing_errors_doc` and
  `missing_panics_doc` allowed. `unwrap_used` warns outside tests. The gate
  denies warnings.
- `unsafe_code = "deny"`. A crate that needs it opts in at its root with
  `#![expect(unsafe_code, reason = "...")]`.
- Errors are `<Crate>Error` and `<Crate>Result<T = ()>`, with `thiserror`.
- `use_small_heuristics = "Max"` in `rustfmt.toml`.
- Tests go in `tests/` through the public API. `#[cfg(test)]` in `src/` is for
  a complex private piece the public API can't test well.
- One Conventional Commits line, with a body only for a non-obvious choice.
- Dev builds keep line tables only and optimise dependencies at level 2. A
  project with a heavy dependency (Bevy, an ML runtime) raises that to 3.
- The hook in `.claude/` turns every `Cargo.toml` edit into a permission
  prompt, so a new dependency is always seen.

`STYLE.md` is copied into the project and belongs to it from then on. A rule
that changes for one project is changed there. A rule that changes for all of
them is changed in `template/common/STYLE.md` here.
