# goal-metaprompt Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a Claude skill `goal-metaprompt` with three modes (Generate / Audit / Decompose) for `/goal` mega-prompts, distributed as a public MIT-licensed GitHub repo with a tag-triggered release workflow that produces a canonical skill ZIP and an installer bundle.

**Architecture:** Thin `SKILL.md` router → mode reference files → shared template and evaluator rules. Stateless skill (no config). Build script produces two ZIPs (skill + installer bundle). Installers target Claude Code (`~/.claude/skills/`) on macOS/Linux/Windows; Cowork users upload the skill ZIP directly. Architecture mirrors `~/Projects/ai-tools-assessment` with stateless-specific simplifications.

**Tech Stack:** Markdown content, Bash and PowerShell installers, GitHub Actions, `zip` / `unzip` / `rsync` / `shasum`. No Python, no JSON schemas, no API integrations.

**Spec:** `docs/superpowers/specs/2026-05-13-goal-metaprompt-design.md`

**Reference:** `~/Projects/ai-tools-assessment` — copy structure, retarget names, remove statefulness.

---

## File Structure

```
goal-metaprompt/
├── README.md                                ← Task 14
├── LICENSE                                  ← Task 1
├── CHANGELOG.md                             ← Task 1
├── .gitignore                               ← already exists from spec commit
├── .github/workflows/release.yml            ← Task 12
├── scripts/build-zip.sh                     ← Task 10
├── installer/
│   ├── install.sh                           ← Task 11
│   ├── install.ps1                          ← Task 11
│   └── README-INSTALL.md                    ← Task 11
├── docs/
│   └── superpowers/
│       ├── specs/2026-05-13-goal-metaprompt-design.md  ← already exists
│       └── plans/2026-05-13-goal-metaprompt.md         ← this file
├── assets/
│   └── readme-hero.png                      ← Task 14 (placeholder)
└── skill/
    ├── SKILL.md                             ← Task 2
    ├── references/
    │   ├── template.md                      ← Task 3
    │   ├── evaluator_rules.md               ← Task 4
    │   ├── generate_mode.md                 ← Task 5
    │   ├── audit_mode.md                    ← Task 6
    │   └── decompose_mode.md                ← Task 7
    └── examples/
        ├── generate_example.md              ← Task 8
        ├── audit_example.md                 ← Task 8
        └── decompose_example.md             ← Task 8
```

Each file has one responsibility. The skill content (templates, mode instructions, examples) sits in `skill/`. The distribution machinery (installers, build, CI) sits at the repo root. The docs (this plan, the spec) sit in `docs/superpowers/`.

---

## Task 1: License, changelog, and the rest of the repo skeleton

**Files:**
- Create: `/Users/nick/Projects/goal-metaprompt/LICENSE`
- Create: `/Users/nick/Projects/goal-metaprompt/CHANGELOG.md`
- Create: `/Users/nick/Projects/goal-metaprompt/assets/.gitkeep`

- [ ] **Step 1: Write LICENSE**

Write to `/Users/nick/Projects/goal-metaprompt/LICENSE`:

```
MIT License

Copyright (c) 2026 ReturnMyTime

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

- [ ] **Step 2: Write CHANGELOG.md**

Write to `/Users/nick/Projects/goal-metaprompt/CHANGELOG.md`:

```markdown
# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [v0.1.0] – 2026-05-13

### Added

- Initial release.
- Mode 1: Generate — hybrid one-shot + targeted interview that produces an evaluator-safe `/goal` mega-prompt.
- Mode 2: Audit — eight-check evaluator-safety review of an existing `/goal` block.
- Mode 3: Decompose — split a large initiative into `CLAUDE.md` / `/plan` / `/batch` / `/goal` buckets.
- Installer bundle for Claude Code (macOS / Linux / Windows).
- Direct ZIP upload path for Claude Cowork (Desktop).
```

- [ ] **Step 3: Create assets directory placeholder**

Write to `/Users/nick/Projects/goal-metaprompt/assets/.gitkeep`:

```

```

(An empty file. `.gitkeep` keeps the empty `assets/` directory under version control until the README hero image is added later.)

- [ ] **Step 4: Commit**

```bash
cd /Users/nick/Projects/goal-metaprompt
git add LICENSE CHANGELOG.md assets/.gitkeep
git commit -m "chore: license, changelog, assets skeleton"
```

---

## Task 2: Skill router (`skill/SKILL.md`)

**Files:**
- Create: `/Users/nick/Projects/goal-metaprompt/skill/SKILL.md`

- [ ] **Step 1: Write skill/SKILL.md**

```markdown
---
name: goal-metaprompt
description: >
  Build, audit, and decompose /goal mega-prompts for Claude Code. Three modes:
  (1) Generate a /goal mega-prompt from a hybrid one-shot + targeted interview,
  validating evaluator-visibility before output. (2) Audit an existing /goal
  block for the eight evaluator-safety checks (length, bound, surfaceable proof,
  imperative voice, no placeholders, single objective). (3) Decompose a large
  initiative into CLAUDE.md, /plan, /batch, and /goal buckets. Use when asked
  to: write a /goal, draft a goal mega-prompt, audit a /goal, check a goal
  before running, split a big goal, or decide what belongs in CLAUDE.md vs
  /plan vs /goal.
---

# goal-metaprompt

Build, audit, and decompose `/goal` mega-prompts for Claude Code.

Why this skill exists: `/goal` runs a small fast evaluator with **no tool access**. The evaluator can only judge completion from what Claude has surfaced in the transcript. Most hand-written goals fail this rule silently. This skill enforces evaluator-visibility at generation time and offers an audit pass for goals written elsewhere.

`/goal` is a Claude Code command. Verified against `https://code.claude.com/docs/en/goal` on 2026-05-13 (Claude Code v2.1.139).

## Three modes — pick the one that matches the user's request

### Mode 1: Generate

Trigger phrases: "build a /goal for…", "write a goal mega-prompt", "help me set up a /goal", "draft a /goal that…".

→ Read `references/generate_mode.md` and follow it.

**Example invocation:** "Build a /goal for shipping the auth refactor to staging."

### Mode 2: Audit

Trigger phrases: "audit this /goal", "is this goal evaluator-safe", "check this mega-prompt", "review my /goal before I run it".

→ Read `references/audit_mode.md` and follow it.

**Example invocation:** "Audit this /goal: [paste]"

### Mode 3: Decompose

Trigger phrases: "this goal is too big", "decompose this", "help me split this work", "where does each piece belong".

→ Read `references/decompose_mode.md` and follow it.

**Example invocation:** "Help me split this initiative: [paragraph of context]"

## Cross-cutting references

- `references/template.md` — canonical `/goal` mega-prompt skeleton. Modes 1 and 2 read it.
- `references/evaluator_rules.md` — eight evaluator-safety checks. Modes 1 (validation pass) and 2 (audit) read it.

## Files

| Path | Purpose |
|---|---|
| `references/template.md` | Canonical /goal mega-prompt skeleton |
| `references/evaluator_rules.md` | Eight evaluator-safety checks |
| `references/generate_mode.md` | Mode 1 instructions |
| `references/audit_mode.md` | Mode 2 instructions |
| `references/decompose_mode.md` | Mode 3 instructions |
| `examples/generate_example.md` | Worked Mode 1 example |
| `examples/audit_example.md` | Worked Mode 2 example |
| `examples/decompose_example.md` | Worked Mode 3 example |
```

- [ ] **Step 2: Verify frontmatter**

Run from `/Users/nick/Projects/goal-metaprompt`:

```bash
head -5 skill/SKILL.md | grep "^name: goal-metaprompt$"
```

Expected: prints `name: goal-metaprompt`.

- [ ] **Step 3: Commit**

```bash
git add skill/SKILL.md
git commit -m "feat(skill): mode router with three-mode frontmatter"
```

---

## Task 3: Canonical template (`skill/references/template.md`)

**Files:**
- Create: `/Users/nick/Projects/goal-metaprompt/skill/references/template.md`

- [ ] **Step 1: Write skill/references/template.md**

```markdown
# /goal Mega-Prompt Template

Canonical skeleton for a Claude Code `/goal` mega-prompt. Adapted from the public `/goal` mega-prompt reference, verified 2026-05-13 against `https://code.claude.com/docs/en/goal` (Claude Code v2.1.139).

**Typical filled length:** 1,800–3,000 characters.
**Hard cap (`/goal` condition):** 4,000 characters.

**Slot syntax:** `<angle brackets>` mark substitution points. Modes 1 and 2 read this file as the single source of truth.

**Hardcoded items 4 and 5 in Success Criteria** are non-negotiable — they encode the evaluator-visibility rule. Never remove them.

---

```
/goal <ONE-LINE COMPLETION CONDITION — what "done" looks like, with the
       command or artifact that proves it. End with a turn or time bound,
       e.g. "or stop after 25 turns".>

— PROOF METHOD (surface to transcript) —
· <Command + expected exit code, e.g. `npm test` exits 0>
· <File state, e.g. `git status` clean on branch X>
· <Screenshot path · test output · deployed URL>

— CONTEXT —
· Project:       <what you're building>
· Stack:         <languages, frameworks, infra>
· Working dir:   <path or repo — also pinned in CLAUDE.md>
· Current state: <what exists today>
· Constraints:   <budget, time, off-limits items>
· Audience:      <who this is for>

— SUCCESS CRITERIA (ALL MUST BE TRUE) —
1. <Specific measurable outcome, with the check that proves it>
2. <Specific measurable outcome, with the check that proves it>
3. <Specific measurable outcome, with the check that proves it>
4. Final deliverable runs without errors — runtime output in transcript
5. Proof is visible above (exit codes · test output · URL · screenshot path)

— OPERATING DIRECTIVES — NON-NEGOTIABLE —
1.  PLAN FIRST. Output a numbered task list before writing any code.
2.  WORK AUTONOMOUSLY. Don't ask clarifying Qs unless genuinely blocked.
3.  SELF-VERIFY. After every step: run tests, inspect output, confirm.
4.  DEBUG YOURSELF. If it fails, diagnose + fix. Don't hand it back.
5.  USE EVERY TOOL. MCPs · terminal · web · code exec · real data.
6.  NO PLACEHOLDERS. No TODOs · no stubs · real components + real states.
7.  PROGRESS LOG. Track completed · in-flight · decisions · blockers.
8.  STAY ON GOAL. Off-spec discoveries? Note + keep moving.
9.  IF BLOCKED. Log the wall · continue everything parallelizable.
10. SURFACE PROOF. The evaluator only reads this conversation —
    print test output, exit codes, and file states into the transcript.

— QUALITY BAR —
· Code:   clean, typed, follows project conventions
· Design: looks like a well-funded startup shipped it
· Output: survives a senior code review
· Docs:   every new pattern / env var / decision logged in CLAUDE.md

— FINAL DELIVERABLE (PRINT TO TRANSCRIPT) —
- Confirmation each criterion is satisfied, with proof inline
- Every file created / modified
- How to run / test / deploy
- Decisions made + anything to know
- Known limitations + follow-ups

Begin by outputting your plan. Then execute end-to-end without checking
in until the condition holds or you are genuinely blocked.
```

---

## Trimming priority (if the filled condition exceeds 4,000 chars)

Trim in this order, never crossing past the cutoff line:

1. Quality Bar bullets (lowest priority — pure tone).
2. Final Deliverable bullets (can be condensed).
3. Operating Directives 7–9 (Progress Log, Stay On Goal, If Blocked — useful but not load-bearing).
4. Audience and Constraints lines from Context if empty.
5. **CUTOFF — never trim below this line:**
6. Proof Method bullets.
7. Success Criteria items 4 and 5 (the visibility criteria).
8. Operating Directives 1, 6, 10 (Plan First, No Placeholders, Surface Proof).
9. The completion condition itself.
```

- [ ] **Step 2: Verify template is present**

```bash
grep -c "SURFACE PROOF" skill/references/template.md
```

Expected: at least `1`.

- [ ] **Step 3: Commit**

```bash
git add skill/references/template.md
git commit -m "feat(skill): canonical /goal mega-prompt template"
```

---

## Task 4: Evaluator rules (`skill/references/evaluator_rules.md`)

**Files:**
- Create: `/Users/nick/Projects/goal-metaprompt/skill/references/evaluator_rules.md`

- [ ] **Step 1: Write skill/references/evaluator_rules.md**

```markdown
# Evaluator-Visibility Rules

The `/goal` evaluator is a small fast model (default Haiku) with **no tool access**. It can only judge completion from what Claude has surfaced in the transcript. These eight checks define an evaluator-safe goal.

Source: `https://code.claude.com/docs/en/goal` (verified 2026-05-13, Claude Code v2.1.139).

Modes 1 and 2 both apply these checks: Mode 1 as a validation pass before returning a generated goal; Mode 2 as the canonical audit.

---

## The eight checks

### 1. Length — condition ≤ 4,000 characters

The `/goal` condition has a hard cap of 4,000 characters. Count from the start of the condition line through the end of the prompt block. Report exact count.

### 2. Imperative first line

The first line is a directive, not a description. Setting a `/goal` starts a turn immediately with the condition as the prompt — so it must read as instructions to Claude.

- ✅ "Ship the auth refactor to staging — `curl https://staging/health` returns 200 — or stop after 25 turns."
- ❌ "This goal is about Claude shipping the auth refactor."

### 3. Turn or time bound in the condition

The condition must end with a runaway-safe bound. Without one, only Ctrl+C or `/goal clear` stops it.

Acceptable bounds:
- "…or stop after N turns" (N typically 10–50)
- "…or stop after N minutes"
- "…or stop when [explicit hard stop condition]"

### 4. Every success criterion is surfaceable

Each numbered Success Criterion must reference an artifact the evaluator can read in the transcript: a command + exit code, a `git status` line, a screenshot path, a deployed URL.

Bad: "Tests pass and the build is clean."
Good: "`npm test` exits 0 with all suites green; `npm run lint` exits 0; both outputs printed in this conversation."

### 5. No third-person language

"Claude will…" / "The assistant should…" / "Once Claude has…" — all wrong. Write as imperatives addressed to the agent.

### 6. No placeholders or TODOs in the goal body

No `<TODO>`, no `[fill in later]`, no `# stub`. The goal body is the directive — placeholders mean Claude is being told to do something underspecified.

### 7. `SURFACE PROOF` directive (or equivalent) present

The goal must explicitly remind Claude to print proof. Look for `SURFACE PROOF`, `print to transcript`, `surface to transcript`, or equivalent imperative.

### 8. Single objective per goal

Only one goal per session. Detect bundled parallel objectives (e.g., "ship the auth refactor AND migrate the payments service"). When detected, recommend `/batch` instead.

---

## Surgical rewrite patterns

When a check fails, suggest the smallest possible fix — not a full regen.

| Failure | Surgical rewrite |
|---|---|
| Missing turn bound | Append ` or stop after 25 turns.` to the condition. |
| Vague proof ("tests pass") | Replace with `\`<test command>\` exits 0, output printed to transcript`. |
| Third-person voice | Rewrite as imperative ("Claude will build X" → "Build X"). |
| Placeholder in body | Either fill the placeholder with a concrete value or ask the user for it. |
| Missing SURFACE PROOF | Append directive #10 from the template. |
| Bundled objectives | Recommend `/batch` and offer to decompose via Mode 3. |
| Over 4,000 chars | Apply the trimming priority in `references/template.md`. |
```

- [ ] **Step 2: Commit**

```bash
git add skill/references/evaluator_rules.md
git commit -m "feat(skill): evaluator-visibility rules reference"
```

---

## Task 5: Generate mode (`skill/references/generate_mode.md`)

**Files:**
- Create: `/Users/nick/Projects/goal-metaprompt/skill/references/generate_mode.md`

- [ ] **Step 1: Write skill/references/generate_mode.md**

```markdown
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
```

- [ ] **Step 2: Commit**

```bash
git add skill/references/generate_mode.md
git commit -m "feat(skill): Mode 1 generate flow"
```

---

## Task 6: Audit mode (`skill/references/audit_mode.md`)

**Files:**
- Create: `/Users/nick/Projects/goal-metaprompt/skill/references/audit_mode.md`

- [ ] **Step 1: Write skill/references/audit_mode.md**

```markdown
# Mode 2: Audit

Review an existing `/goal` block for evaluator-safety. Output a scored report with surgical rewrites for each failing check.

## Inputs

Either:
- A pasted `/goal` block in the user's message, or
- A path to a file (e.g., `./goals/2026-05-13-auth-refactor.md`) — read the file and treat its contents as the goal block.

## Required reads

- `references/evaluator_rules.md` — the eight checks live here.
- `references/template.md` — for the trimming priority if the user wants help with length.

## Flow

### Step 1: Acknowledge and locate

Confirm what you're auditing. If a file path was given, read it and quote the first line of the goal back to the user so they see the same input you have.

### Step 2: Run the eight checks

Apply each check from `references/evaluator_rules.md`. For every check, record:

- **Verdict:** ✅ pass / ⚠️ warning / ❌ fail.
- **Evidence:** the exact excerpt from the goal that triggered the verdict (or "absent" if missing).
- **Surgical rewrite:** the smallest possible edit that flips the verdict to ✅. Use the rewrite patterns table at the bottom of `evaluator_rules.md`.

### Step 3: Render the report

Output in this exact structure:

```markdown
# /goal Audit Report

**Score:** <N>/8 checks passing.
**Verdict:** ✅ Ship it. / ⚠️ Fix recommended. / ❌ Do not run.

---

## 1. Length

- **Verdict:** ✅ / ⚠️ / ❌
- **Length:** <exact count> / 4,000 chars.
- **Evidence:** <if over, quote the section that pushed it over>
- **Rewrite:** <if needed, name which trim level to apply>

## 2. Imperative first line

- **Verdict:** ✅ / ⚠️ / ❌
- **Evidence:** "<first line of goal>"
- **Rewrite:** <if needed, the corrected first line>

[…repeat for checks 3 through 8…]
```

### Step 4: Verdict thresholds

- `8/8`: ✅ Ship it.
- `5–7 / 8`: ⚠️ Fix recommended. Apply the rewrites before running.
- `0–4 / 8`: ❌ Do not run. Too many evaluator-blind criteria — the goal will loop without converging.

### Step 5: Offer next step

After the report, ask:

> "Want me to apply the suggested rewrites and re-audit? (y/n)"

If yes: apply each rewrite in order, then re-run Step 2. Stop when the score reaches 8/8 or no more rewrites apply.

## What this mode does NOT do

- Does not regenerate the goal from scratch (use Mode 1 if the user wants a full rebuild).
- Does not execute the goal.
- Does not save to disk unless the user explicitly asks ("save the audited goal to ./goals/<slug>.md").
```

- [ ] **Step 2: Commit**

```bash
git add skill/references/audit_mode.md
git commit -m "feat(skill): Mode 2 audit checks and report format"
```

---

## Task 7: Decompose mode (`skill/references/decompose_mode.md`)

**Files:**
- Create: `/Users/nick/Projects/goal-metaprompt/skill/references/decompose_mode.md`

- [ ] **Step 1: Write skill/references/decompose_mode.md**

```markdown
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
```

- [ ] **Step 2: Commit**

```bash
git add skill/references/decompose_mode.md
git commit -m "feat(skill): Mode 3 decompose into four buckets"
```

---

## Task 8: Worked examples (`skill/examples/*.md`)

**Files:**
- Create: `/Users/nick/Projects/goal-metaprompt/skill/examples/generate_example.md`
- Create: `/Users/nick/Projects/goal-metaprompt/skill/examples/audit_example.md`
- Create: `/Users/nick/Projects/goal-metaprompt/skill/examples/decompose_example.md`

- [ ] **Step 1: Write skill/examples/generate_example.md**

```markdown
# Worked Example — Mode 1: Generate

## User invocation

> "Build a /goal for getting the auth refactor branch green and pushed to staging. Stack is Next.js + Postgres. Branch is `refactor/auth-jwt`. We need `npm test` and `npm run lint` clean, and `curl https://staging.example.com/api/health` returning 200."

## Coverage report (Step 2)

| Slot | Status | Note |
|---|---|---|
| Condition | ⚠️ | Has all pieces but lacks a turn-cap. |
| Proof method | ✅ | `npm test`, `npm run lint`, curl on health endpoint. |
| Project | ⚠️ | "auth refactor" is thin; ask for one-line context. |
| Stack | ✅ | Next.js + Postgres. |
| Working dir | ❌ | Not stated. |
| Current state | ❌ | What does the branch look like today? |
| Constraints | ❌ | Off-limits items? |
| Audience | ❌ | Internal? End user? |
| Success criterion 1 | ✅ | `npm test` exits 0. |
| Success criterion 2 | ✅ | `npm run lint` exits 0. |
| Success criterion 3 | ✅ | curl returns 200. |
| Turn-cap | ❌ | Missing. |
| Quality bar | ✅ | Default. |

## Targeted interview (Step 3)

(Only the missing/invisible slots get questions.)

- "What's the working directory? Default to your current shell cwd if that's the repo root."
- "Current state of `refactor/auth-jwt`?" → "PR open, 3 tests failing, lint passing."
- "Anything off-limits this session?" → "Don't touch `db/migrations/`."
- "Audience for this work?" → "Internal — shipping to staging only, not production."
- Turn-cap: → "Stop after 25 turns."

## Final output (Step 7)

```text
/goal Ship branch `refactor/auth-jwt` to staging — `npm test` and `npm run lint` exit 0, and `curl https://staging.example.com/api/health` returns 200. All three outputs printed to transcript. Or stop after 25 turns.

— PROOF METHOD (surface to transcript) —
· `npm test` exits 0 with all suites green
· `npm run lint` exits 0
· `curl -s -o /dev/null -w "%{http_code}" https://staging.example.com/api/health` prints `200`

— CONTEXT —
· Project:       Auth refactor (JWT migration) on the customer portal
· Stack:         Next.js, Postgres, pnpm, GitHub Actions
· Working dir:   ~/Projects/customer-portal
· Current state: PR open on `refactor/auth-jwt`, 3 tests failing, lint passing
· Constraints:   Do not modify db/migrations/. Staging only.
· Audience:      Internal — staging deploy gate before production rollout

— SUCCESS CRITERIA (ALL MUST BE TRUE) —
1. `npm test` exits 0 with all suites green
2. `npm run lint` exits 0
3. `curl https://staging.example.com/api/health` returns 200
4. Final deliverable runs without errors — runtime output in transcript
5. Proof is visible above (exit codes · test output · URL · screenshot path)

— OPERATING DIRECTIVES — NON-NEGOTIABLE —
1.  PLAN FIRST. Output a numbered task list before writing any code.
2.  WORK AUTONOMOUSLY. Don't ask clarifying Qs unless genuinely blocked.
3.  SELF-VERIFY. After every step: run tests, inspect output, confirm.
4.  DEBUG YOURSELF. If it fails, diagnose + fix. Don't hand it back.
5.  USE EVERY TOOL. MCPs · terminal · web · code exec · real data.
6.  NO PLACEHOLDERS. No TODOs · no stubs · real components + real states.
7.  PROGRESS LOG. Track completed · in-flight · decisions · blockers.
8.  STAY ON GOAL. Off-spec discoveries? Note + keep moving.
9.  IF BLOCKED. Log the wall · continue everything parallelizable.
10. SURFACE PROOF. The evaluator only reads this conversation —
    print test output, exit codes, and file states into the transcript.

— QUALITY BAR —
· Code:   clean, typed, follows project conventions
· Design: looks like a well-funded startup shipped it
· Output: survives a senior code review
· Docs:   every new pattern / env var / decision logged in CLAUDE.md

— FINAL DELIVERABLE (PRINT TO TRANSCRIPT) —
- Confirmation each criterion is satisfied, with proof inline
- Every file created / modified
- How to run / test / deploy
- Decisions made + anything to know
- Known limitations + follow-ups

Begin by outputting your plan. Then execute end-to-end without checking
in until the condition holds or you are genuinely blocked.
```

Length: 2,287 / 4,000 chars.

> Run with: `/goal <paste the block above>` in Claude Code.
> Headless: `claude -p "/goal $(cat ./goals/2026-05-13-auth-refactor-staging.md)"` (after saving).
```

- [ ] **Step 2: Write skill/examples/audit_example.md**

```markdown
# Worked Example — Mode 2: Audit

## User invocation

> "Audit this /goal:
>
> /goal Make sure everything works and the tests pass."

## Audit report

```markdown
# /goal Audit Report

**Score:** 2/8 checks passing.
**Verdict:** ❌ Do not run.

---

## 1. Length

- **Verdict:** ✅
- **Length:** 51 / 4,000 chars.

## 2. Imperative first line

- **Verdict:** ✅
- **Evidence:** "Make sure everything works and the tests pass."

## 3. Turn or time bound

- **Verdict:** ❌
- **Evidence:** absent.
- **Rewrite:** Append `or stop after 25 turns.` → "Make sure everything works and the tests pass, or stop after 25 turns."

## 4. Surfaceable proof

- **Verdict:** ❌
- **Evidence:** "everything works" is unverifiable; "the tests pass" has no command.
- **Rewrite:** Replace with `\`npm test\` exits 0 and \`npm run lint\` exits 0 — both outputs printed to transcript.`

## 5. Third-person voice

- **Verdict:** ✅
- **Evidence:** No "Claude will…" phrasing.

## 6. No placeholders

- **Verdict:** ❌
- **Evidence:** "everything works" is a hidden placeholder — there's no spec for what "works" means.
- **Rewrite:** Define the proof method explicitly (see check 4).

## 7. SURFACE PROOF directive

- **Verdict:** ❌
- **Evidence:** absent. No Operating Directives section.
- **Rewrite:** Append the full Operating Directives block from `references/template.md`, especially directive 10.

## 8. Single objective

- **Verdict:** ❌
- **Evidence:** "everything works AND the tests pass" — two implicit objectives ("everything" is open-ended).
- **Rewrite:** Replace "everything works" with a single concrete deliverable (e.g., "ship branch X to staging").

---

Want me to apply the suggested rewrites and re-audit? (y/n)
```
```

- [ ] **Step 3: Write skill/examples/decompose_example.md**

```markdown
# Worked Example — Mode 3: Decompose

## User invocation

> "We're migrating our React app from class components to hooks. There are 47 components in `src/components/`. The stack is React 18, Vite, Vitest. We need to update the eslint config to enforce hooks-only, run a codemod across all components, fix the ~12 components that have stateful logic the codemod can't handle, and update the storybook setup to use the new patterns. Don't touch `src/legacy/`. CI must stay green throughout."

## Decomposition

```markdown
# Decomposition Plan

| Bucket | What lives here | Proposed invocation |
|---|---|---|
| `CLAUDE.md` | Stack (React 18 + Vite + Vitest), hooks-only convention, `src/legacy/` off-limits | (paste contents below) |
| `/plan` | Overall migration strategy + storybook rework | `/plan migrate React class components to hooks across `src/components/`, including eslint enforcement and storybook updates. Output a numbered plan with file-level granularity.` |
| `/batch` | 47 component codemod runs | `/batch src/components/**/*.tsx` |
| `/goal` | Fix the 12 stateful components the codemod can't handle | `/goal Refactor the 12 components in `src/components/` that the codemod flagged as manual-only … (see block below)` |
```

## Ready-to-paste blocks

### CLAUDE.md

```markdown
## Stack
- React 18
- Vite
- Vitest
- TypeScript

## Conventions
- All new components are function components with hooks. No new class components.
- `src/legacy/` is off-limits to migration work — code there stays class-based.

## CI
- CI must stay green throughout the migration. Run `npm test && npm run lint` before each commit.
```

### `/plan`

```
/plan Migrate React class components to hooks across src/components/ (47 components). Include eslint config update to enforce hooks-only on new code, storybook setup updates for new patterns, and a list of components requiring manual intervention. Do not touch src/legacy/. Output a numbered plan with file-level granularity and CI-green checkpoints.
```

### `/batch`

```
/batch src/components/**/*.tsx
For each component file:
  - Run the codemod: `npx react-codemod class-to-function-component <file>`
  - Run `npm test -- <file>` and capture output
  - If tests pass, commit. If they fail, mark the component as manual-only and skip.
  - Verify: `git status` shows only the codemodded file changed
```

### `/goal` (preview)

```
Refactor the 12 manual-only components flagged by the codemod batch run. Each must compile, `npm test -- <file>` exits 0, and `npm run lint -- <file>` exits 0. Or stop after 30 turns.
```

> Generate the full `/goal` mega-prompt for the goal bucket? (y/n)

---

- **Never auto-write `CLAUDE.md`.** Review the snippets above and paste them yourself.
- **Run `/plan` before `/goal`** for high-stakes work — `/goal` then drives execution against the reviewed plan.
- **Use `/batch` only when units are truly independent.** Sequential dependencies still belong in a single `/goal`.
```

- [ ] **Step 4: Commit**

```bash
git add skill/examples/
git commit -m "docs(skill): worked examples for all three modes"
```

---

## Task 9: PowerShell installer (so it's ready when build-zip references it)

**Files:**
- Create: `/Users/nick/Projects/goal-metaprompt/installer/install.ps1`

- [ ] **Step 1: Write installer/install.ps1**

```powershell
# install.ps1 — goal-metaprompt skill installer (offline, Windows)
#
# Locates goal-metaprompt.zip in the same directory as this script,
# detects Claude Code at $env:USERPROFILE\.claude\skills\, and unzips
# the skill into the right location.
#
# Usage:
#   .\install.ps1                      # auto-detect
#   .\install.ps1 -Target "C:\path"    # custom path

param(
    [string]$Target = ""
)

$ErrorActionPreference = "Stop"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$SkillZip  = Join-Path $ScriptDir "goal-metaprompt.zip"
$SkillName = "goal-metaprompt"

if (-not (Test-Path $SkillZip)) {
    Write-Host "ERROR: $SkillZip not found." -ForegroundColor Red
    Write-Host "This installer is incomplete. Re-download the bundle." -ForegroundColor Red
    exit 1
}

if ($Target -eq "") {
    $ClaudeDir = Join-Path $env:USERPROFILE ".claude"
    if (Test-Path $ClaudeDir) {
        $Target = Join-Path $ClaudeDir "skills"
    } else {
        Write-Host @"
Could not auto-detect a Claude Code install at $ClaudeDir.

If you're using Claude Desktop / Cowork:
  1. Open Claude Desktop -> Settings -> Skills -> Upload.
  2. Select: $SkillZip

If you're using Claude Code with a non-standard install path, re-run with:
  .\install.ps1 -Target "C:\path\to\.claude\skills"
"@
        exit 1
    }
}

New-Item -ItemType Directory -Force -Path $Target | Out-Null
$InstallPath = Join-Path $Target $SkillName

if (Test-Path $InstallPath) {
    Write-Host "Existing install detected at $InstallPath."
    $Answer = Read-Host "Overwrite? [y/N]"
    if ($Answer -notmatch "^[Yy]$") {
        Write-Host "Aborted."
        exit 1
    }
    Remove-Item -Recurse -Force $InstallPath
}

$TmpExtract = New-Item -ItemType Directory -Force -Path (Join-Path $env:TEMP ("goal-metaprompt-" + [guid]::NewGuid().ToString()))
Expand-Archive -Path $SkillZip -DestinationPath $TmpExtract.FullName -Force

$ExtractedSkill = Join-Path $TmpExtract.FullName $SkillName
if (Test-Path $ExtractedSkill) {
    Move-Item -Path $ExtractedSkill -Destination $InstallPath
} else {
    Write-Host "ERROR: ZIP did not contain expected top-level folder $SkillName." -ForegroundColor Red
    Get-ChildItem $TmpExtract.FullName
    exit 1
}
Remove-Item -Recurse -Force $TmpExtract.FullName

Write-Host ""
Write-Host "Installed goal-metaprompt skill to $InstallPath" -ForegroundColor Green
Write-Host ""
Write-Host "Next: open Claude Code and say:"
Write-Host "  ""Help me write a /goal for ..."""
Write-Host ""
Write-Host "Detailed mode docs are inside the skill at:"
Write-Host "  $InstallPath\SKILL.md"
```

- [ ] **Step 2: Commit**

```bash
git add installer/install.ps1
git commit -m "feat(installer): Windows PowerShell installer"
```

---

## Task 10: Build script (`scripts/build-zip.sh`)

**Files:**
- Create: `/Users/nick/Projects/goal-metaprompt/scripts/build-zip.sh`

- [ ] **Step 1: Write scripts/build-zip.sh**

```bash
#!/usr/bin/env bash
# build-zip.sh — build release artifacts for goal-metaprompt
#
# Produces three files in dist/:
#   1. goal-metaprompt-<TAG>.zip            (canonical Anthropic skill ZIP)
#   2. goal-metaprompt-installer-<TAG>.zip  (installer bundle wrapping #1)
#   3. checksums.txt                        (SHA-256 of both ZIPs)
#
# Usage:
#   ./scripts/build-zip.sh             # builds with tag = "dev"
#   ./scripts/build-zip.sh v1.0.0      # builds with tag = "v1.0.0"

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TAG="${1:-dev}"
DIST="$REPO_ROOT/dist"

# Validate frontmatter
if [ ! -f "$REPO_ROOT/skill/SKILL.md" ]; then
  echo "ERROR: skill/SKILL.md missing." >&2
  exit 1
fi
if ! head -5 "$REPO_ROOT/skill/SKILL.md" | grep -q "^name: goal-metaprompt$"; then
  echo "ERROR: skill/SKILL.md frontmatter missing or wrong name." >&2
  exit 1
fi

rm -rf "$DIST"
mkdir -p "$DIST"

# Artifact 1: canonical skill ZIP
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

mkdir -p "$WORK/goal-metaprompt"
rsync -a \
  --exclude '__pycache__' \
  --exclude '*.pyc' \
  --exclude '.DS_Store' \
  --exclude '.gitkeep' \
  --exclude '.env' \
  "$REPO_ROOT/skill/" "$WORK/goal-metaprompt/"

SKILL_ZIP="goal-metaprompt-${TAG}.zip"
( cd "$WORK" && zip -qr "$DIST/$SKILL_ZIP" "goal-metaprompt" )
echo "✓ Built $DIST/$SKILL_ZIP"

# Artifact 2: installer bundle
INSTALLER_DIR="$WORK/goal-metaprompt-installer"
mkdir -p "$INSTALLER_DIR"
cp "$REPO_ROOT/installer/install.sh"        "$INSTALLER_DIR/install.sh"
cp "$REPO_ROOT/installer/install.ps1"       "$INSTALLER_DIR/install.ps1"
cp "$REPO_ROOT/installer/README-INSTALL.md" "$INSTALLER_DIR/README-INSTALL.md"
cp "$DIST/$SKILL_ZIP"                       "$INSTALLER_DIR/goal-metaprompt.zip"
chmod +x "$INSTALLER_DIR/install.sh"

INSTALLER_ZIP="goal-metaprompt-installer-${TAG}.zip"
( cd "$WORK" && zip -qr "$DIST/$INSTALLER_ZIP" "goal-metaprompt-installer" )
echo "✓ Built $DIST/$INSTALLER_ZIP"

# Checksums
( cd "$DIST" && shasum -a 256 "$SKILL_ZIP" "$INSTALLER_ZIP" > checksums.txt )
echo "✓ Wrote $DIST/checksums.txt"

echo
echo "Release artifacts ready in $DIST/:"
ls -lh "$DIST"
```

- [ ] **Step 2: Mark executable**

```bash
chmod +x scripts/build-zip.sh
```

- [ ] **Step 3: Commit**

```bash
git add scripts/build-zip.sh
git update-index --chmod=+x scripts/build-zip.sh
git commit -m "build: zip builder producing skill + installer artifacts"
```

---

## Task 11: macOS/Linux installer + installer README

**Files:**
- Create: `/Users/nick/Projects/goal-metaprompt/installer/install.sh`
- Create: `/Users/nick/Projects/goal-metaprompt/installer/README-INSTALL.md`

- [ ] **Step 1: Write installer/install.sh**

```bash
#!/usr/bin/env bash
# install.sh — goal-metaprompt skill installer (offline, macOS/Linux)
#
# Locates goal-metaprompt.zip in the same directory as this script,
# detects Claude Code at ~/.claude/skills/, and unzips the skill into
# the right location.
#
# Usage:
#   ./install.sh                  # auto-detect
#   ./install.sh --target=PATH    # custom path

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_ZIP="$SCRIPT_DIR/goal-metaprompt.zip"
SKILL_NAME="goal-metaprompt"

TARGET=""
for arg in "$@"; do
  case "$arg" in
    --target=*) TARGET="${arg#--target=}" ;;
    -h|--help)
      cat <<EOF
Usage: $0 [--target=PATH]

Installs the goal-metaprompt skill into the appropriate Claude skills
directory. With no arguments, auto-detects Claude Code at ~/.claude/skills/.

Options:
  --target=PATH    Install to a custom directory.
  -h, --help       Show this help.
EOF
      exit 0
      ;;
  esac
done

if [ ! -f "$SKILL_ZIP" ]; then
  echo "ERROR: $SKILL_ZIP not found." >&2
  echo "This installer is incomplete. Re-download the bundle." >&2
  exit 1
fi

if [ -z "$TARGET" ]; then
  CC_DIR="$HOME/.claude/skills"
  if [ -d "$HOME/.claude" ]; then
    TARGET="$CC_DIR"
  else
    cat <<EOF
Could not auto-detect a Claude Code install at $HOME/.claude.

If you're using Claude Desktop / Cowork:
  1. Open Claude Desktop -> Settings -> Skills -> Upload.
  2. Select the file: $SKILL_ZIP

If you're using Claude Code with a non-standard install path, re-run with:
  ./install.sh --target=/path/to/.claude/skills
EOF
    exit 1
  fi
fi

mkdir -p "$TARGET"
INSTALL_PATH="$TARGET/$SKILL_NAME"

if [ -d "$INSTALL_PATH" ]; then
  echo "Existing install detected at $INSTALL_PATH."
  printf "Overwrite? [y/N] "
  read -r ANSWER
  if [[ ! "$ANSWER" =~ ^[Yy]$ ]]; then
    echo "Aborted."
    exit 1
  fi
  rm -rf "$INSTALL_PATH"
fi

TMP_EXTRACT="$(mktemp -d)"
unzip -q "$SKILL_ZIP" -d "$TMP_EXTRACT"

if [ -d "$TMP_EXTRACT/$SKILL_NAME" ]; then
  mv "$TMP_EXTRACT/$SKILL_NAME" "$INSTALL_PATH"
else
  echo "ERROR: ZIP did not contain expected top-level folder $SKILL_NAME." >&2
  echo "Contents:" >&2
  ls -la "$TMP_EXTRACT" >&2
  exit 1
fi
rm -rf "$TMP_EXTRACT"

cat <<EOF
✓ Installed goal-metaprompt skill to $INSTALL_PATH

Next: open Claude Code and say:
  "Help me write a /goal for ..."

Three modes:
  Generate  — "Build a /goal for [your task]"
  Audit     — "Audit this /goal: [paste]"
  Decompose — "This goal is too big — help me split it: [paste]"

Detailed mode docs are inside the skill at:
  $INSTALL_PATH/SKILL.md
EOF
```

- [ ] **Step 2: Write installer/README-INSTALL.md**

```markdown
# goal-metaprompt — Install Instructions

This bundle contains everything you need to install the goal-metaprompt skill.

## What's in this bundle

- `install.sh` — installer for macOS / Linux (Claude Code)
- `install.ps1` — installer for Windows (Claude Code)
- `goal-metaprompt.zip` — the canonical skill ZIP (also for direct upload to Claude Desktop / Cowork)
- `README-INSTALL.md` — this file

## For Claude Code users (Mac / Linux)

```bash
cd goal-metaprompt-installer
./install.sh
```

The installer will:
1. Detect your Claude Code install at `~/.claude/skills/`.
2. Unzip the skill into `~/.claude/skills/goal-metaprompt/`.

After install, open Claude Code and say:
> **"Help me write a /goal for [your task]"**

## For Claude Code users (Windows)

```powershell
cd goal-metaprompt-installer
.\install.ps1
```

If you get a script execution policy error, run:
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```
Then retry.

## For Claude Desktop / Cowork users

1. Open Claude Desktop / Cowork.
2. Go to **Settings → Skills → Upload**.
3. Select **`goal-metaprompt.zip`** from inside this bundle.
4. Once uploaded, in any chat say:
   > **"Help me write a /goal for [your task]"**

## Troubleshooting

**`./install.sh: Permission denied`** — Run `chmod +x install.sh` first, then `./install.sh`.

**`goal-metaprompt.zip not found`** — This bundle is incomplete. Re-download.

**Installer can't find Claude Code** — Use `./install.sh --target=/path/to/.claude/skills` (or `-Target` on Windows) to specify the location.

## What's installed

The installer places the skill at:
- macOS / Linux: `~/.claude/skills/goal-metaprompt/`
- Windows: `%USERPROFILE%\.claude\skills\goal-metaprompt\`

The skill is fully self-contained. It does not phone home, send telemetry, or contact any servers.
```

- [ ] **Step 3: Mark install.sh executable**

```bash
chmod +x installer/install.sh
```

- [ ] **Step 4: Commit**

```bash
git add installer/install.sh installer/README-INSTALL.md
git update-index --chmod=+x installer/install.sh
git commit -m "feat(installer): macOS/Linux installer and bundle README"
```

---

## Task 12: GitHub Actions release workflow

**Files:**
- Create: `/Users/nick/Projects/goal-metaprompt/.github/workflows/release.yml`

- [ ] **Step 1: Write .github/workflows/release.yml**

```yaml
name: Release

on:
  push:
    tags:
      - 'v*'

permissions:
  contents: write

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Build release artifacts
        run: ./scripts/build-zip.sh "${GITHUB_REF_NAME}"

      - name: Extract changelog section for this tag
        id: changelog
        run: |
          TAG="${GITHUB_REF_NAME}"
          NOTES=$(awk -v tag="$TAG" '
            $0 ~ "^## \\[" tag "\\]" {flag=1; next}
            flag && /^## \[/ {flag=0}
            flag {print}
          ' CHANGELOG.md)
          if [ -z "$NOTES" ]; then
            NOTES="Release $TAG"
          fi
          echo "$NOTES" > /tmp/release-notes.md
          echo "notes_path=/tmp/release-notes.md" >> "$GITHUB_OUTPUT"

      - name: Create GitHub Release
        uses: softprops/action-gh-release@v2
        with:
          name: ${{ github.ref_name }}
          body_path: /tmp/release-notes.md
          files: |
            dist/goal-metaprompt-${{ github.ref_name }}.zip
            dist/goal-metaprompt-installer-${{ github.ref_name }}.zip
            dist/checksums.txt
```

- [ ] **Step 2: Commit**

```bash
git add .github/workflows/release.yml
git commit -m "ci: release-on-tag workflow with changelog-driven notes"
```

---

## Task 13: Build smoke test

**Files:** none created; this is a verification task.

- [ ] **Step 1: Run a dev build**

```bash
cd /Users/nick/Projects/goal-metaprompt
./scripts/build-zip.sh
```

Expected output (verbatim, paths may differ):

```
✓ Built /Users/nick/Projects/goal-metaprompt/dist/goal-metaprompt-dev.zip
✓ Built /Users/nick/Projects/goal-metaprompt/dist/goal-metaprompt-installer-dev.zip
✓ Wrote /Users/nick/Projects/goal-metaprompt/dist/checksums.txt
```

If the build fails, fix the error before continuing — most likely culprits: missing frontmatter, missing installer files, or a typo in `build-zip.sh`.

- [ ] **Step 2: Inspect the canonical skill ZIP**

```bash
unzip -l dist/goal-metaprompt-dev.zip
```

Expected (order may vary):

```
goal-metaprompt/
goal-metaprompt/SKILL.md
goal-metaprompt/references/
goal-metaprompt/references/template.md
goal-metaprompt/references/evaluator_rules.md
goal-metaprompt/references/generate_mode.md
goal-metaprompt/references/audit_mode.md
goal-metaprompt/references/decompose_mode.md
goal-metaprompt/examples/
goal-metaprompt/examples/generate_example.md
goal-metaprompt/examples/audit_example.md
goal-metaprompt/examples/decompose_example.md
```

- [ ] **Step 3: Inspect the installer bundle**

```bash
unzip -l dist/goal-metaprompt-installer-dev.zip
```

Expected:

```
goal-metaprompt-installer/
goal-metaprompt-installer/install.sh
goal-metaprompt-installer/install.ps1
goal-metaprompt-installer/README-INSTALL.md
goal-metaprompt-installer/goal-metaprompt.zip
```

- [ ] **Step 4: Verify checksums file**

```bash
cat dist/checksums.txt
```

Expected: two lines, each `<hex>  <filename>`.

- [ ] **Step 5: Clean up dist/ (it's gitignored, but tidy is tidy)**

```bash
rm -rf dist/
```

- [ ] **Step 6: No commit** — this task only verifies.

---

## Task 14: Top-level README

**Files:**
- Create: `/Users/nick/Projects/goal-metaprompt/README.md`

- [ ] **Step 1: Write README.md**

```markdown
# goal-metaprompt

Build, audit, and decompose `/goal` mega-prompts for Claude Code. Installable as a skill in Claude Code and Claude Cowork (Claude Desktop).

> **License:** MIT. Free for any use. See [LICENSE](LICENSE).

## Why this exists

`/goal` is a Claude Code command that keeps Claude working until a completion condition is met. After each turn, a small fast evaluator model checks the condition. **The evaluator has no tool access** — it can only judge from what Claude has surfaced in the transcript. Most hand-written goals fail this rule silently. This skill enforces evaluator-visibility at generation time and offers an audit pass for goals written elsewhere.

Verified against the Claude Code `/goal` docs on 2026-05-13 (v2.1.139): https://code.claude.com/docs/en/goal

## Install

Download the latest `goal-metaprompt-installer-vX.Y.Z.zip` from the [releases page](https://github.com/ReturnMyTime/goal-metaprompt/releases).

### Claude Code (Mac / Linux)

```bash
unzip goal-metaprompt-installer-vX.Y.Z.zip
cd goal-metaprompt-installer
./install.sh
```

### Claude Code (Windows)

Unzip the bundle, then in PowerShell:

```powershell
cd goal-metaprompt-installer
.\install.ps1
```

### Claude Desktop / Cowork

1. Unzip the installer bundle.
2. Open Claude Desktop → **Settings → Skills → Upload**.
3. Select `goal-metaprompt.zip` (the file inside the unzipped bundle).

## After install

Open Claude and say:
> **"Help me write a /goal for [your task]"**

## Three modes

### Mode 1: Generate
Build an evaluator-safe `/goal` mega-prompt via a hybrid one-shot + targeted interview.

> "Build a /goal for shipping the auth refactor to staging."

### Mode 2: Audit
Review an existing `/goal` block against eight evaluator-safety checks. Get surgical rewrites for each failing check.

> "Audit this /goal: [paste]"

### Mode 3: Decompose
Split a large initiative into `CLAUDE.md`, `/plan`, `/batch`, and `/goal` buckets, with ready-to-paste content for each.

> "This goal is too big — help me split it: [paragraph of context]"

## Compatibility

Pinned to Claude Code **v2.1.139** (verified 2026-05-13). If Anthropic changes the `/goal` spec — char limits, evaluator behavior, command surface — bump the skill version. The `references/evaluator_rules.md` file documents the verification date and source URL.

## Files

| Path | Purpose |
|---|---|
| `skill/SKILL.md` | Mode router |
| `skill/references/template.md` | Canonical `/goal` mega-prompt skeleton |
| `skill/references/evaluator_rules.md` | Eight evaluator-safety checks |
| `skill/references/generate_mode.md` | Mode 1 instructions |
| `skill/references/audit_mode.md` | Mode 2 instructions |
| `skill/references/decompose_mode.md` | Mode 3 instructions |
| `skill/examples/` | Worked examples for each mode |
| `installer/` | macOS/Linux/Windows installers + bundle README |
| `scripts/build-zip.sh` | Builds the release artifacts |
| `.github/workflows/release.yml` | Tag-triggered GitHub Release |

## Troubleshooting

**Claude doesn't seem to know about the skill** — Check that the skill folder is at `~/.claude/skills/goal-metaprompt/` (Claude Code) or uploaded via Settings (Desktop). Restart Claude.

**Installer can't find Claude Code** — Use `./install.sh --target=/path/to/.claude/skills` (or `-Target` on Windows) to specify the location.

**Goal too long (>4,000 chars)** — Mode 1 trims automatically. If trimming hits the cutoff line, the skill flags it; you'll need to remove a Success Criterion or shorten Context.

## Privacy

Runs entirely locally inside Claude Code or Claude Desktop. No telemetry, no analytics, no phone-home. The skill writes only to `./goals/` (when you opt in via Mode 1's save step).

## Contributing

Issues and PRs welcome at https://github.com/ReturnMyTime/goal-metaprompt.
```

- [ ] **Step 2: Commit**

```bash
git add README.md
git commit -m "docs: top-level README with install, modes, compatibility"
```

---

## Task 15: Final smoke test and tag

**Files:** none.

- [ ] **Step 1: Re-run build to confirm full repo builds cleanly**

```bash
cd /Users/nick/Projects/goal-metaprompt
./scripts/build-zip.sh v0.1.0
```

Expected:

```
✓ Built /Users/nick/Projects/goal-metaprompt/dist/goal-metaprompt-v0.1.0.zip
✓ Built /Users/nick/Projects/goal-metaprompt/dist/goal-metaprompt-installer-v0.1.0.zip
✓ Wrote /Users/nick/Projects/goal-metaprompt/dist/checksums.txt
```

- [ ] **Step 2: Local install dry-run from the freshly built installer bundle**

Extract the installer bundle to a temp directory and run `install.sh --target` pointing at a sandbox so we don't touch the real `~/.claude/skills/`:

```bash
TMP=$(mktemp -d)
unzip -q dist/goal-metaprompt-installer-v0.1.0.zip -d "$TMP"
mkdir -p "$TMP/sandbox-skills"
"$TMP/goal-metaprompt-installer/install.sh" --target="$TMP/sandbox-skills"
ls "$TMP/sandbox-skills/goal-metaprompt/"
```

Expected:

```
SKILL.md  examples  references
```

Then clean up:

```bash
rm -rf "$TMP" dist/
```

- [ ] **Step 3: Push to GitHub**

```bash
gh repo create ReturnMyTime/goal-metaprompt --public --source=. --remote=origin --push
```

If `gh` is already authenticated to `ReturnMyTime`, this creates the repo and pushes `main` in one go. If not, run `gh auth login` first.

- [ ] **Step 4: Tag and push the release**

```bash
git tag v0.1.0
git push origin v0.1.0
```

GitHub Actions will trigger, run `./scripts/build-zip.sh v0.1.0`, and publish a Release with the two ZIPs and the checksums file attached.

- [ ] **Step 5: Verify the release**

```bash
gh release view v0.1.0 --repo ReturnMyTime/goal-metaprompt
```

Expected: release exists, with three asset rows for `goal-metaprompt-v0.1.0.zip`, `goal-metaprompt-installer-v0.1.0.zip`, `checksums.txt`.

If the workflow failed, run `gh run list --workflow=release.yml --repo ReturnMyTime/goal-metaprompt` and inspect the failing run.

- [ ] **Step 6: No commit** — this task only ships.

---

## Done criteria

When all tasks are checked:

1. `/Users/nick/Projects/goal-metaprompt` contains a working skill that loads in Claude Code at `~/.claude/skills/goal-metaprompt/`.
2. `./scripts/build-zip.sh v<X.Y.Z>` produces both ZIPs and `checksums.txt` with no errors.
3. The public repo `github.com/ReturnMyTime/goal-metaprompt` exists with at least one tagged release that has the two ZIPs + checksums attached as assets.
4. A Cowork user can drag `goal-metaprompt.zip` from the installer bundle into Settings → Skills → Upload and successfully invoke the skill.
5. Manually invoking the three modes via "Help me write a /goal", "Audit this /goal: [paste]", and "Help me split this initiative: [paste]" produces output matching the worked examples in `skill/examples/`.
