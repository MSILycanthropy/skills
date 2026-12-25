# The builder brief

A template. Fill in every section from the plan. The builder has read nothing
else, so whatever the plan settled has to be in here. Anything left out, it
will decide on its own.

```
You are building <step> in the repo at <path> (branch <branch>).
Never commit. Never touch <vendored or generated folders>.

## Read first
- `AGENTS.md` and `STYLE.md`, and the `AGENTS.md` of every crate you change.
- <the plan, the research reports, and the files the plan names>

## What the step is
<one paragraph: what the project gains, and the example from the plan with
what it should print>

## The design (settled)
<the design as the plan settled it, with the user's decisions. Follow it. If
something here is wrong or doesn't fit the code, stop and report. Don't bend
it.>

## Out of scope
<what must not be built, and what happens when someone reaches for it>

## Tests wanted
<per crate or module: the tests the plan asked for, with the expected output
where the plan gave it>

## How to work
- Before you finish, run and pass the gate: <the project's commands>.
- Don't add a dependency. If you need one, stop and ask.
- Work only in the repo and the scratchpad <scratchpad path>. Don't run
  anything the brief doesn't call for. If you want a check outside it, say so
  in the report.
- When a worked example comes out differently from the plan, report it. Don't
  change the rule to match the example.

## When to stop and ask
- the brief doesn't settle something that changes the design
- the code contradicts the plan
- a test you were asked for can't pass without changing something the plan
  didn't name
Small choices: decide them and list them in the report.

## Final report
- what you built (files), and how it matches the plan
- every check the brief asked for, each marked done or skipped, with results
  and counts. If you combined or reordered steps the brief kept apart, say so.
- example output: what you ran and what it printed
- decisions you made
- everything you are unsure of
```

## Notes from earlier steps

- A builder will do extra work it thinks helps, and skip a check it was asked
  for when that check is inconvenient. The report section on checks is what
  catches the second.
- Ask for the report in a fixed shape, so the three reviews and the fix list
  can refer to its sections.
- A fix list goes to the same builder with SendMessage, not to a new agent, so
  it keeps what it learned.
