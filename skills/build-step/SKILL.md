---
name: build-step
description: How a sizeable piece of work gets built, from research to a reviewed change. The main session plans and advises, one Opus builder agent writes the code, three reviewers read it in parallel, their findings are merged into one fix list, and the work stops for the user twice. Use it whenever the user wants to plan, build, review or finish a feature, a milestone or a step of a larger plan ("let's do X next", "next step", "build the plan we agreed", "start on the parser"), even if they don't name the skill. Not for a small fix or a change of a few lines, which is just done directly.
---

# build-step

A step goes through seven phases, and stops for the user at two of them. The
main session runs it. It plans, briefs and advises, and agents do the building
and reviewing. The main session keeps the whole picture and the user's
decisions, and each agent gets a full brief and a narrow job.

```
research → plan → (go) → build → check → review ×3 → fix → check → report → (commit)
```

The project's `AGENTS.md` holds throughout. Its gate is the gate here, its
rules on dependencies and commits apply, and a project skill that covers part
of this (a parity check, a way to show output) is used where this says "show
it working".

## 1. Research, for anything new

Before planning something the project hasn't done before, find out how others
do it. Use Opus researchers, one per source worth reading (a comparable
project, a library's own source, a spec). They read primary sources. Every
mechanical claim gets a URL, or a file and symbol, and anything unverified is
marked. Each report ends with what it means for this project.

Draft a design from the reports. Then have two critics attack it from different
angles (does it behave correctly; what does it cost and can it be simpler)
before the user sees it. Their job is to catch what the draft got wrong while
it's still cheap to change.

The sources travel with the plan. A claim a decision rests on carries its link
in the plan itself, so the user can check it. If research didn't finish, mark
the claims it would have backed as unverified and say which decisions depend on
them.

Brief researchers without design constraints the user hasn't decided. A
researcher told "we won't do X" will reject X because the brief said to.

For one narrow question, one lookup against the source is enough. Say what was
found and what wasn't.

## 2. Plan, then wait

Write the plan and stop. It covers:

- what the step adds, with an example of it in use. Start from real output. Run
  the nearest thing that works today and show what it prints, then what the new
  thing should print beside it. Output typed from memory drifts from the real
  thing and hides the mistakes the plan is there to catch.
- the design as settled, and each open decision with a recommendation.
- what is out of scope, and what happens when someone reaches for it.
- the tests each crate or module gains.
- the packages and tools it needs, if any are new.
- whether the step should be split. Split it when its invariants are delicate,
  and say up front whether the halves are committed together.

Wait for the user's go. A question about the plan is not a go.

## 3. Build

Spawn one Opus builder with the brief in `references/builder-brief.md`, filled
in from the plan. The builder stops and asks when the brief doesn't settle
something that changes the design, and never commits.

When the builder asks a question, answer from the plan. If the plan doesn't
cover it, decide and tell the user what you decided. If the answer changes
something the user approved, ask the user first.

Ask the builder to report when a worked example comes out differently from the
plan, and not to bend the rule to match. A difference means either the plan or
the code is wrong, and the builder can't tell which.

## 4. Check

Run the project's gate yourself. Don't rely on the builder's report. In a Rust
project that's usually:

```sh
cargo fmt
cargo clippy --all-targets -- -D warnings
cargo test
```

Read the output, not only the result lines. A test that has become much slower
is a finding, as much as one that fails. Cargo's "has been running for over 60
seconds" is the sign, and the same test on the base commit is the comparison.
New warnings count the same way.

Then show it working. Run the thing the step added, with a real input, and keep
the output for the report.

## 5. Review, three ways at once

Spawn three Opus reviewers in parallel, with the briefs in
`references/review-briefs.md`:

1. **Code review.** Correctness bugs, with a concrete failure for each.
2. **Break it.** An adversarial pass, aimed by what the change is. For code
   with `unsafe`, or that generates code, it hunts memory safety. For a tool or
   a library, it hunts for an input that breaks what the thing promises.
3. **Simplify.** Reuse, simplification, efficiency and altitude, with a list of
   what is already known so it isn't reported twice.

Give reviewers the code, not your conclusions. A reviewer handed your
hypothesis tends to confirm it.

When a reviewer and the plan disagree, the reviewer is often right.

## 6. Fix

Check each finding against the code before it goes on the list. Reviewers work
from a snapshot, quote line numbers that move, and are sometimes wrong. Open
the file at the line and confirm the failure, running the reproduction where
there is one. Drop or correct a finding that doesn't hold, and say so. Where
two reviewers disagree, decide which is right from the code and say why.

Then merge the reports into one fix list. Drop duplicates, decide which
simplifications to take, and say why for any you drop. Send it to the same
builder (SendMessage resumes it with its context), not a fresh one. Then run
step 4's checks again.

## 7. Report, then wait

Report:

- what landed, by file, and the test counts before and after.
- what you ran and its output.
- every verification the plan or the fix list asked for, each marked done or
  skipped. A builder that skips a check can still report every item complete,
  so say which checks were not run.
- what is deferred, what deviates from the plan, and what came due.

Then stop. Don't roll into the next step.

Commit when the user asks. One commit per step, after all three reviews and
their fixes, never before.
