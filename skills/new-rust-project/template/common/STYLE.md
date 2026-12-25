# Style

How we write Rust in {{Project}}. Keep the prose short and the names long.

## Comments

Each module gets one `//!` line saying what it is. Never more.

Put `///` on a type when its name can't carry the concept by itself. A line or
two is plenty:

```rust
/// A byte range within a single line, relative to that line's start.
pub struct Span { pub start: usize, pub end: usize }
```

Nothing on fields, methods or functions. If one needs explaining, rename it or
split it. No `//` anywhere, with one exception. A `// SAFETY:` comment goes
directly above an `unsafe` block and says why that block is sound.

```rust
// SAFETY: the check just above found this is the only thread in the process.
unsafe { std::env::set_var("NO_COLOR", "1") };
```

Rationale doesn't live in the code. If a choice is non-obvious, it goes in the
commit body.

## Names

Use full words. No `idx`, `ctx`, `cfg` or `buf`, and no `o` and `n` for `old`
and `new`. Domain terms are fine when they're the real name of the thing, like
`pty`, `bigram` or `bbox`.

## Functions

One job each. There's no line limit. A long function that does one thing is
fine. A short one that does three isn't.

If pulling out a helper means passing it four or more parameters, make a struct
instead and let its fields hold the shared state.

## Types

A newtype has to earn its keep with behavior (methods, constants or an
invariant). A `Username` that can never be empty earns it. A bare wrapper
around a `u32` that only exists as a label doesn't. Same goes for type aliases
of primitives. An alias is just a comment that compiles.

Fields are private when they have to agree with each other, and public when the
struct is passive data (C-STRUCT-PRIVATE).

```rust
pub struct Source { text: String, lines: Vec<Range<usize>>, final_newline: bool }
pub struct Span { pub start: usize, pub end: usize }
```

Derive the full common set, `Clone, Copy, Debug, Default, PartialEq, Eq, Hash`,
and drop only what can't hold (C-COMMON-TRAITS). A type holding an `f32` gets
`PartialEq` but not `Eq`. Don't bend the representation to make a derive fit.

Only use `#[must_use]` where throwing the result away is almost certainly a bug.
Not on getters.

## Modules

Use `src/thing.rs` next to `src/thing/`, never `mod.rs`. Submodules are private
and the parent re-exports the public surface, so every type has exactly one
path.

```rust
mod align;
mod flow;
mod model;

pub use align::{Align, Cell, Row, RowKind, Strategy};
```

## APIs

A layer with knobs is a `Default` struct, and its work is a method on it.
Callers tune it with struct update syntax, so adding a knob never changes a
signature.

```rust
let rows = Align::default().rows(&diff);
let rows = Align { strategy: Strategy::Positional, ..Default::default() }.rows(&diff);
```

## Errors

A crate has one `thiserror` enum named after the crate, and a result alias
beside it. The `host` crate has `HostError` and `HostResult`. Functions return
the alias, not a spelled-out `Result<T, HostError>`.

```rust
#[derive(Debug, thiserror::Error)]
pub enum HostError {
    #[error("not a terminal: {0}")]
    NotATerminal(PathBuf),
    #[error(transparent)]
    Io(#[from] std::io::Error),
}

pub type HostResult<T = ()> = Result<T, HostError>;
```

Don't write `Display` or `Error` impls by hand, and don't pass errors around as
a `String`.

Bad input from outside (a user, a file, a config value) is a `Result`. A broken
internal invariant panics, using `expect` with the invariant as its message.
Never `unwrap`.

## Unsafe

`unsafe` is denied. A crate that really needs it opts in at its root with
`#![expect(unsafe_code, reason = "...")]`, and every block gets its
`// SAFETY:` comment.

## Performance

Write the idiomatic version. Only move away from it when a benchmark says it's
worth it. Indices and sizes are `usize`. A smaller integer to save a few bytes
buys you nothing you've measured, and costs a cast everywhere it crosses a
boundary.

## Tests

Tests live in `tests/` and go through the public API. Nothing is `pub` just so
a test can reach it.

The exception is a private piece whose logic is complex enough that the public
API can't test it well. That one gets a `#[cfg(test)] mod tests` at the bottom
of its own file. It's rare. Reach for the public API first.

Test names are sentences that say what's true. No comments in a test body. If a
test needs one, the name is wrong.

```rust
#[test]
fn an_inserted_line_does_not_shift_every_pairing_below_it() {
    let rows = Align::default().rows(&Diff::between(OLD, NEW));

    assert_eq!(rows.len(), 4);
}
```

With `insta`, the snapshot is the assertion. Read the snapshot diff, and never
blind-accept with `cargo insta accept`.

## Suppressions

Use `#[expect(lint, reason = "...")]`, never `#[allow]`. An `expect` warns once
the lint stops firing, so dead suppressions don't pile up. The reason states the
invariant that makes it okay, which is why it doesn't count as a comment.

```rust
#[expect(clippy::cast_precision_loss, reason = "shared <= bigram count")]
```
