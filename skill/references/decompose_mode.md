# Mode 3: Decompose

Split a large initiative into four buckets: `CLAUDE.md`, `/plan`, `/batch`, `/goal`. Output ready-to-paste content for each bucket.

## Inputs

Freeform description of a large initiative. Could be one paragraph or several.

## Allocation rubric

Read the user's description and place each piece of content into exactly one of these four buckets:

| Bucket | What goes there |
|---|---|
| **`CLAUDE.md`** | Always-true project facts: stack, conventions, working dir, file structure, env vars, tool preferences. Things that don't change session-to-session. |
| **`/plan`** | High-stakes work: migrations, architecture changes, anything spanning many files. Anything that benefits from a reviewable plan *before* code runs. |
| **`/batch`** | Parallelizable units of 5–30 independent items (e.g., "migrate every component in `src/components/`"). Cleaner than asking one `/goal` to grind through serially. |
| **`/goal`** | What's left: focused, in-session, single-objective work that completes in one Claude Code session. |

## Flow

### Step 1: Read and categorize

Walk the user's description and tag each sentence with one bucket. If a sentence could plausibly fit two buckets, prefer the more durable container (`CLAUDE.md` > `/plan` > `/batch` > `/goal`).

### Step 2: Render the allocation table

```markdown
# Decomposition Plan

| Bucket | What lives here | Proposed invocation |
|---|---|---|
| `CLAUDE.md` | <one-line summary> | (paste contents below) |
| `/plan` | <one-line summary> | `/plan <one-line prompt>` |
| `/batch` | <one-line summary> | `/batch <unit pattern>` |
| `/goal` | <one-line summary> | `/goal <one-line condition>` |
```

If a bucket is empty for this initiative, omit its row. Always show at least one bucket.

### Step 3: Render the four ready-to-paste blocks

For each non-empty bucket, render a fenced block.

**CLAUDE.md block:** markdown snippets in the user's existing CLAUDE.md style (headings, bullets). Group by topic (Stack, Conventions, Tooling, etc.).

**`/plan` block:** one paragraph describing the planning scope, ending with "Output a numbered plan with file-level granularity."

**`/batch` block:** a bullet list of unit names + a `/batch` invocation sketch:

```
/batch <unit-pattern>
For each <unit>:
  - <step 1>
  - <step 2>
  - Verify: <command>
```

**`/goal` block:** if the goal bucket is non-empty, provide a one-line summary and offer:

> "Generate the full `/goal` mega-prompt for the goal bucket? (y/n)"

If yes, hand off to Mode 1 (`references/generate_mode.md`) with the goal-bucket content as the starting input.

### Step 4: Constraint reminders

After the blocks, print:

- "**Never auto-write `CLAUDE.md`.** Review the snippets above and paste them yourself."
- "**Run `/plan` before `/goal`** for high-stakes work — `/goal` then drives execution against the reviewed plan."
- "**Use `/batch` only when units are truly independent.** Sequential dependencies still belong in a single `/goal`."

## What this mode does NOT do

- Does not write `CLAUDE.md` for the user.
- Does not invoke `/plan` or `/batch` itself.
- Does not generate the `/goal` block automatically — it only offers Mode 1 as the next step.
