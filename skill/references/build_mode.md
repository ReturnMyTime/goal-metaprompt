# Mode 1: Build

Produce an evaluator-safe `/goal` mega-prompt via a Research → Design → Wrap pipeline. Three stages; the first two are optional. The third always runs.

## Required reads

Before running this mode, read in this order:

1. `references/superpowers_bridge.md` — to determine powered vs standalone path.
2. `references/template.md` — to know which variant slots you'll fill.
3. `references/evaluator_rules.md` — the validation pass after Stage 3.

## Stage 0 — Triage (always)

Classify the user's initial ask:

| Signal in the user's request | Action |
|---|---|
| Single, focused, completable in one Claude session | Continue to Stage 1 as a normal Build. |
| Bundles 2+ parallel objectives ("ship X AND migrate Y") | Output the bucket list (see below), recommend running Build once per bucket, **stop unless the user says continue**. |
| User labels it "too big" or describes a multi-week initiative | Same as bundle case. |
| Vague "make X better" with no measurable end state | Surface the gap; ask for a concrete completion condition before proceeding. |

**Bundle bucket list to emit when triggered:**

Powered:
- `CLAUDE.md` — always-true project facts (paste yourself).
- `superpowers:writing-plans` — produce a plan per independent unit.
- `/goal` — drive each plan.

Standalone:
- `CLAUDE.md` — always-true project facts.
- Inline spec per independent unit (collected via Stage 2 standalone).
- `/goal` — one per unit.

## Stage 1 — Research (optional)

Ask: *"Want to research first, or skip straight to design?"*

Default suggestion:
- Research, when the user's initial message is short or the codebase has not been touched this session.
- Skip, when the user's initial message already names a concrete completion condition and the path to verification.

**Powered path:** announce `I'm using superpowers:brainstorming to explore intent.` Then invoke `superpowers:brainstorming`. The brainstorming output (typically a committed spec file under `docs/superpowers/specs/`) becomes the input for Stage 2.

**Standalone path:** ask three quick questions, one at a time, via `AskUserQuestion`:

1. "What's the project / codebase?"
2. "What exists today — current state?"
3. "What's off-limits or constrained?"

Save answers as an in-memory `context` blob. No file is written in the standalone path.

## Stage 2 — Design (optional)

Ask: *"Generate a fresh plan, point at an existing plan file, or write a quick spec inline?"*

### Powered path

**Sub-option A: Generate fresh plan.** Announce `I'm using superpowers:writing-plans to produce the plan.` Then invoke `superpowers:writing-plans`. The plan file lands at `docs/superpowers/plans/YYYY-MM-DD-<slug>.md` (Superpowers' default). Record the absolute path for use in Stage 3.

**Sub-option B: Point at an existing plan.** Ask: *"What's the path to your plan file?"* Verify:
- File exists.
- First 5 lines contain `REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development` (or `executing-plans`).

If both pass, record the path. If either fails, print:
> Plan at `<path>` is missing or malformed (no agentic header). Falling back to fresh-plan generation.

Then invoke `superpowers:writing-plans` as in Sub-option A.

**Sub-option C: User asks to skip Stage 2 on powered path.** Powered Stage 3 requires `<PLAN_PATH>`. If the user skips without providing one:
> The powered template needs a plan path. Do you already have one to point at?

If yes → fall into Sub-option B. If no → fall into Sub-option A. This is a soft requirement, not a re-mandate of Stage 2.

### Standalone path

Offer a five-field inline spec, one field at a time via `AskUserQuestion` (each multi-choice with strong defaults + Other):

1. **Completion condition** (the one-line first directive).
2. **Proof method** (one to three bullets; common options: `npm test` exits 0, `pytest -q` exits 0, `git status` clean, deployed URL returns expected response, screenshot path, Other).
3. **Success criteria** (auto-derive 1–2 from condition + proof; offer to add up to one more for a max of 3).
4. **Constraints** (free text; optional; default `<none>`).
5. **Turn cap** (15 / 25 / 50 / time-bound / Other).

Quality bar defaults to the standalone template's quality bar (well-funded startup / senior code review). User can override with "use a different quality bar."

The standalone spec is optionally saved to `./docs/specs/<slug>.md` when a writeable cwd exists, but this is not required for Stage 3 — Stage 3 reads the answers from in-memory state.

**Skip path:** if the user skips Stage 2 on standalone, Stage 3 collects only the three minimum-required slots inline (condition, proof, turn cap) and uses the documented defaults from `template.md` for everything else.

## Stage 3 — Wrap (always)

Produces the `/goal` block.

### Powered path

Assemble the **POWERED variant** from `template.md`:

- `<PLAN_PATH>` → absolute path from Stage 2.
- `<SPEC_PATH>` → spec path from Stage 1 if produced; otherwise omit the entire Spec line from the PLAN POINTER section.
- `<BRANCH>` → current git branch (`git rev-parse --abbrev-ref HEAD`).
- `<N>` → user-specified turn cap; if not collected, default 50.

Typical filled length: 600–900 chars. Validation pass (next sub-section) is the gate.

### Standalone path

Assemble the **STANDALONE variant** from `template.md`. Substitute every `<…>` slot from the Stage 1+2 answers. Items 4 and 5 of Success Criteria stay verbatim. The condition line ends with the chosen turn/time bound.

### Validation pass (both paths)

Run the eight checks from `evaluator_rules.md` against the assembled output. For powered goals, also run check #9 sub-checks 9a–9d.

For each check:
- Passes → continue.
- Fails on a single line → regenerate that line using the surgical rewrite patterns in `evaluator_rules.md` and re-check.
- Fails structurally (e.g., bundled objectives detected, plan path doesn't resolve) → stop, surface the issue, and ask whether to re-enter Stage 0 triage or Stage 2 design.

**Never return a goal that fails the validation pass.**

### Length check (both paths)

Count characters from the start of the condition through the end of the prompt block.

- ≤ 4,000: proceed.
- > 4,000 (powered): unlikely; if it happens, omit the Spec and Branch lines from PLAN POINTER and re-check.
- > 4,000 (standalone): apply the trimming priority in `template.md`. Re-run length check until ≤ 4,000.

### Output

Print, in order:

1. The final `/goal` block, fenced ` ```text `.
2. A character count line: `Length: <n> / 4,000 chars.`
3. The run hint, branching on path:
   - Powered: `Run with: /goal <paste> — Claude will follow superpowers:subagent-driven-development to drive the plan.`
   - Standalone: `Run with: /goal <paste> — Claude executes end-to-end against the criteria inline.`
4. Offer save:
   > Save this goal to `./goals/<YYYY-MM-DD>-<slug>.md` and a companion `.cmd` file? (y/n)
5. Handle save:
   - User says yes, writeable cwd: create `./goals/`, write `<date>-<slug>.md` (the `/goal` block), write sibling `<date>-<slug>.cmd` containing `claude -p "/goal $(cat ./goals/<date>-<slug>.md)"`. Confirm both paths.
   - No writeable cwd (e.g., Cowork session): skip the save offer entirely; tell the user the goal is inline-only.
   - User says no: acknowledge and end.

## What this mode does NOT do

- Does not execute the goal.
- Does not call `claude -p` itself.
- Does not modify `CLAUDE.md`. (Stage 0 *suggests* CLAUDE.md content during triage; the user pastes it.)
- Does not write outside `./goals/`, `./docs/superpowers/specs/`, `./docs/superpowers/plans/`, `./docs/specs/`, and `./.goal-metaprompt.state`.
