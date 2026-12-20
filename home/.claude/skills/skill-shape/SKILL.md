---
name: skill-shape
description: Show the shape of a skill or rule file (SKILL.md, AGENTS.md, CLAUDE.md) as a short outline of typed blocks, so its structure can be judged without reading it. Use for "show the shape of <skill>".
disable-model-invocation: true
---

Show the owner the shape of the file they name, so they can judge its structure without reading it. Change nothing.

A name without a path is a skill: look for `<name>/SKILL.md` in the project's `.claude/skills/`, then in `~/.claude/skills/`. With several files named, print one outline per file.

## Kinds

Read the whole file. Give each piece of it one kind: one word that says what job the piece does for the agent. These are the usual ones:

- **ROLE:** who the agent is and what it owns.
- **STEP:** an ordered action.
- **VARIANT:** another way to do one step.
- **RULE:** something that holds during all steps.
- **GATE:** a point where a person decides.
- **HANDOFF:** what is left for the next agent, and its format.
- **STOP:** when to stop, and what to leave behind.

The list is a start, not a limit. Use one of these words when it fits, so that two files can be compared. When a piece does a job none of them names, make a new word for it (for example STATE, ROUTE, LOOP, MODE, FACT) and use the same word for every piece that does that job. Do not press a piece into a kind that does not describe it.

## Output

Print one code block. Each block is its kind, a short title, and one or two plain lines on what it does. Keep the order of the file. Nest a VARIANT or a RULE under its STEP when it belongs to that step only.

```
ROLE     Build one story on its branch.

STEP 1   Start
         Be in the given folder, on the story branch, with a clean tree.
STEP 3   Build
         Run the build workflow on the ticket.
  VARIANT  Plan only: stop after the plan, write no code.
  RULE     The review is always required.

RULE     Decisions: write your own choices into the plan.
STOP     Blockers: end as "blocked" with the question; push nothing.
```

Say what the block does in your own short words. Leave out commands, paths and reasons: the owner opens the file for those.

Under the code block, explain each new kind you made in one line.

## What did not fit

After the outline, list what the shape shows as unclear, each with its line number:

- a piece that does two jobs at once, or whose job you cannot name;
- a piece far from the others of its kind, such as a RULE or a HANDOFF inside a STEP of another topic;
- the same fact stated twice;
- a missing ROLE, or a procedure with no STOP.

Say "nothing" when the shape is clean. Do not propose a rewrite unless the owner asks.
