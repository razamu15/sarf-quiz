# <slug> · <what it is>

*Branch `u/<slug>` · base `<base>` · kind: <Engine | Logic, new shape | Logic | Wording | Component | Screen | Prep |
Fix> (a mixed unit names both) · merged at `<commit>` (I fill this in at merge)*

## Needs the owner

*(Delete this heading if nothing needs the owner.)* A skeleton you had to change, a file outside your list you needed,
or a decision only the owner can make.

## What it is

Two or three sentences. A unit that holds several chunks gets one section per chunk below, each with these headings.

## Picture

```
one diagram: the entities, and who calls whom
```

## Builds on

The types it uses from units that already merged, by name.

## Files

| file | owns | used by |
|---|---|---|

## Read these first

Three to five places, by symbol name (`WordPool.draw(from:)`), and why each one matters.

## For this kind of unit

*(Keep the one block that fits; delete the others.)*

- **Engine:** where the audit's opening section, *where this type differs from sālim*, starts, and which recorded
  decisions from `KNOWN_CONJUGATION_ERRORS.md` the port reproduces.
- **Component:** a table of each component: its init, and every state it draws.
- **Screen:** a table, *the screen asks / answered by*: each question the screen asks, and the model property or
  intent that answers it. Then the controls tapped and the controls not tapped.
- **Wording:** for a tip, its trigger in one sentence.

## Choices to veto

| the choice | instead it could | built on? | where |
|---|---|---|---|

## Proof

- The commands run, and their numbers.
- Screens and components: the screenshots (paths in your scratch folder), in Paper and Night.

**Not checked:** what was not run, tapped or compared, said plainly.

## Checker found

*Written by the checker, not the writer.* What it flagged; the deliberate breaks, each with the test that caught it;
which checklist items it checked; and, after the fix round, a final state for each finding (fixed, answered, open).

## Wiring

Each change to a shared file, as an exact diff, from the unit's `wiring:` commit.

## Leaves for later

What the next unit must decide, and every `FUTURE FIX` added.
