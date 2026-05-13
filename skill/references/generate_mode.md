# Mode 1: Generate

Build an evaluator-safe `/goal` mega-prompt via a hybrid one-shot + targeted interview.

## Inputs

- Whatever the user said in their initial request.
- Optionally, a follow-up paste of additional context.

## Required reads

Before running this mode, read:
- `references/template.md` — the skeleton you will fill.
- `references/evaluator_rules.md` — the validation pass at step 5.

## Flow

### Step 1: Parse-first pass

Extract template slots from the user's initial message. Slots:

- **Completion condition** (the one-line first directive)
- **Proof method** (one to three bullets)
- **Context** — Project, Stack, Working dir, Current state, Constraints, Audience
- **Success criteria 1–3** (items 4 and 5 are hardcoded in the template)
- **Turn-cap** (must appear inside the condition line)
- **Quality bar** (defaults to the template)

### Step 2: Coverage report

Render a markdown table with one row per slot:

| Slot | Status | Note |
|---|---|---|
| Condition | ✅ / ⚠️ / ❌ | <quoted excerpt or "missing"> |
| Proof method | ✅ / ⚠️ / ❌ | … |
| Project | ✅ / ⚠️ / ❌ | … |
| Stack | ✅ / ⚠️ / ❌ | … |
| Working dir | ✅ / ⚠️ / ❌ | … |
| Current state | ✅ / ⚠️ / ❌ | … |
| Constraints | ✅ / ⚠️ / ❌ | … |
| Audience | ✅ / ⚠️ / ❌ | … |
| Success criterion 1 | ✅ / ⚠️ / ❌ | … |
| Success criterion 2 | ✅ / ⚠️ / ❌ | … |
| Success criterion 3 | ✅ / ⚠️ / ❌ | … |
| Turn-cap | ✅ / ⚠️ / ❌ | … |
| Quality bar | ✅ / ⚠️ / ❌ | … |

Rubric:
- ✅ Filled and **evaluator-visible** (per `references/evaluator_rules.md`).
- ⚠️ Filled but evaluator-invisible. Will be challenged in the interview.
- ❌ Missing.

### Step 3: Targeted interview

Use `AskUserQuestion`, **one slot at a time**, only for rows graded ⚠️ or ❌. Each question is multi-choice with strong defaults plus an "Other" option. Question templates:

**Completion condition:**
- "Ship feature X to staging — `curl https://staging/<path>` returns 200"
- "All tests in `<dir>` pass and lint is clean"
- "Migration script completes with `<verification command>` exiting 0"
- Other

**Proof method:**
- `npm test` exits 0 with all suites green
- `pytest -q` exits 0
- `git status` shows clean working tree on branch `<X>`
- Screenshot saved at `<path>`
- Deployed URL returns expected response
- Other

**Stack / Project / Working dir / Current state / Constraints / Audience:** one open-ended question per missing slot. For Working dir, default-suggest the current cwd.

**Success criteria:** auto-derive 1–2 from the condition + proof. Then offer to add up to 2 more.

**Turn-cap:**
- Stop after 15 turns (recommended for tight scope)
- Stop after 25 turns (recommended for default)
- Stop after 50 turns (large scope)
- Stop after `<N>` minutes (time-bound)
- Other

**Quality bar:** default-accept the template's quality bar (well-funded startup / senior code review). Offer to override.

### Step 4: Assembly

Take `references/template.md`, substitute each `<…>` slot with the user's filled value. Items 4 and 5 of Success Criteria stay verbatim. The condition line ends with the chosen turn/time bound.

### Step 5: Validation pass

Run the eight checks from `references/evaluator_rules.md` against the assembled output. For each check:

- If it passes → continue.
- If it fails on a single line → regenerate that line using the surgical rewrite patterns in `evaluator_rules.md` and re-check.
- If it fails on a structural issue (e.g., the user asked for two parallel objectives) → stop, surface the issue, and ask whether to run Mode 3 (Decompose) instead.

**Never return a goal that fails the validation pass.**

### Step 6: Length check

Count characters from the start of the condition through the end of the prompt block.

- If ≤ 4,000: proceed.
- If > 4,000: apply the trimming priority in `references/template.md`. After trimming, re-run the length check until ≤ 4,000.

### Step 7: Output

Print three things, in this order:

1. **The final `/goal` block**, wrapped in a fenced code block tagged ` ```text `.
2. **A character count line**, e.g. `Length: 2,143 / 4,000 chars.`
3. **An invocation hint:**

   > Run with: `/goal <paste the block above>` in Claude Code.
   > Headless: `claude -p "/goal $(cat ./goals/<slug>.md)"` (after saving below).

### Step 8: Offer to save

Ask: "Save this goal to `./goals/2026-05-13-<slug>.md` and a companion `.cmd` file? (y/n)"

The slug is a short kebab-case summary of the condition.

- **If user says yes** and a writeable cwd is available:
  - Create `./goals/` if missing.
  - Write the `/goal` block to `./goals/<date>-<slug>.md`.
  - Write a one-line companion to `./goals/<date>-<slug>.cmd`:
    ```
    claude -p "/goal $(cat ./goals/<date>-<slug>.md)"
    ```
  - Confirm both paths back to the user.
- **If no writeable cwd is detected** (e.g., Cowork session without a project): skip the save offer entirely; tell the user the goal is inline-only and they can copy it.
- **If user says no:** acknowledge and end.

## What this mode does NOT do

- Does not execute the goal.
- Does not call `claude -p` itself.
- Does not modify `CLAUDE.md`. (Mode 3 *suggests* CLAUDE.md content; the user pastes it.)
- Does not write outside `./goals/`.
