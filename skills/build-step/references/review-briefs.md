# Review briefs

Three reviewers run in parallel after the build passes its checks. Each gets
the code to read, not the main session's opinion of it. Every brief says: don't
edit repository files, put scratch work under the scratchpad, and report each
finding with a concrete reproduction, separating confirmed findings from
suspected ones.

Fill in `<…>`. Keep each report to about 1,000 words, so three of them can be
merged into one fix list.

## Code review

```
Code review; do not edit any repository file. Repo <path> (<one line on what
the project is>; read the root AGENTS.md and STYLE.md for conventions). Under
review: <the step>, uncommitted on <branch> (`git diff`, `git status`). Read
the plan at <where> for what it is meant to do, and the AGENTS.md of each
crate it touches.

Look for correctness bugs: <the places most likely to be wrong in this step>.
Also: tests that can't fail, tests that check the wrong thing, the repo's
conventions (lints, no unwrap outside tests, error naming, STYLE.md), and docs
that don't match the code.

You may run the tests and lints, and run small programs against the change.
Scratch files only under <scratchpad>/review-code/.

Report each finding with severity, file:line, a concrete failure (input →
wrong result), and a suggested fix. Separate confirmed from suspected. Don't
report style the linter accepts.
```

## Break it: memory safety (changes with unsafe, or that generate code)

```
Memory-safety review; do not edit any repository file. Repo <path>. Under
review: <the step>, uncommitted on <branch>.

The threat is memory corruption: <what it would look like here, e.g. a value
freed twice or used after it is freed, an index past the end of a buffer, an
unsafe block whose SAFETY comment doesn't hold>. Hunt in this change for:
<concrete places: new unsafe blocks, new raw pointers, new FFI calls>.

Out of scope: denial of service through huge inputs.

Try to build an input that breaks it, and run it. Scratch files only under
<scratchpad>/review-safety/.

Report each finding with a reproduction, what goes wrong, and the root cause
with file:line. Wrong results that are not memory-unsafe go in a separate
section. List what you tried and couldn't break.
```

## Break it: the guarantees (tools and libraries)

```
Adversarial review; do not edit any repository file. Repo <path>. Under
review: <the step>, uncommitted. Read the README.md and AGENTS.md for what
the thing promises, then its source and tests.

Try to break each guarantee: <list them>. Use inputs and configurations the
tests don't: extremes, everything on or off, empty, enormous, malformed. Check
that the tests would catch a violation, not only that the code avoids one. A
test that can't fail proves nothing.

Scratch work only under <scratchpad>/review-guarantees/. Report each finding
with severity, the guarantee broken, a reproduction, and the root cause.
Separate confirmed from suspected, and list what you tried and couldn't break.
```

## Simplify

```
Simplification review; do not edit any repository file. Repo <path>. Under
review: <the step>, uncommitted on <branch>. Read the AGENTS.md of each crate
it touches, then the diff.

Look for, with file:line:
- reuse: logic duplicated within the change or with existing helpers; helpers
  that exist and are bypassed.
- simplification: state, types or special cases a uniform rule would cover.
- efficiency: anything quadratic or allocating in a hot path.
- altitude: is the code at the right level? Does the next step of this feature
  have to touch many places, or one?

Already known, don't report: <what the plan or earlier reviews settled>.

Report proposals ranked by value: what to change, where, and what it buys.
Note anything that looks deliberate and should stay.
```
