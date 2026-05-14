# goal-metaprompt v0.2 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Ship v0.2.0 of the goal-metaprompt skill: collapse three modes to two, add a Research → Design → Wrap pipeline with soft-detect Superpowers integration, introduce a plan-pointer `/goal` template variant, add audit check #9, and ship via the existing GitHub Actions release workflow.

**Architecture:** Same skill, same install pipeline. Internal restructuring: 9 files → 7 files. Soft-detect Superpowers; two paths inside Build mode (powered / standalone). Single `template.md` carries both variants. No build-pipeline changes — `scripts/build-zip.sh`, installers, and `.github/workflows/release.yml` stay byte-identical.

**Tech Stack:** Markdown content (skill body), Bash (Superpowers detection logic embedded as cited commands inside mode files), GitHub Actions (existing). No new code dependencies.

**Spec:** `docs/superpowers/specs/2026-05-14-goal-metaprompt-v0.2-design.md` (commit `7ff8391`).

**Verification approach:** No automated test framework. Each content task ends with structural checks (grep for sentinel strings, wc for line counts, frontmatter validation). Smoke tests at Tasks 13–15 verify end-to-end behavior in both paths.

---

## File Structure

```
goal-metaprompt/
├── docs/superpowers/
│   ├── specs/2026-05-14-goal-metaprompt-v0.2-design.md   ← exists (commit 7ff8391)
│   └── plans/2026-05-14-goal-metaprompt-v0.2.md          ← this file
├── skill/
│   ├── SKILL.md                                          ← Task 3 (rewrite)
│   ├── references/
│   │   ├── build_mode.md                                 ← Task 6 (new)
│   │   ├── audit_mode.md                                 ← Task 7 (rewrite)
│   │   ├── template.md                                   ← Task 5 (rewrite, both variants)
│   │   ├── evaluator_rules.md                            ← Task 4 (edit, add check #9)
│   │   └── superpowers_bridge.md                         ← Task 2 (new)
│   └── examples/
│       ├── powered_example.md                            ← Task 8 (new)
│       └── standalone_example.md                         ← Task 9 (new)
├── README.md                                             ← Task 10 (edit)
├── CHANGELOG.md                                          ← Task 11 (edit)
└── (build/installer/workflow files unchanged)
```

**Deleted in Task 1:**
- `skill/references/generate_mode.md`
- `skill/references/decompose_mode.md`
- `skill/examples/generate_example.md`
- `skill/examples/audit_example.md`
- `skill/examples/decompose_example.md`

---

## Task 0: Prep — verify Superpowers install command and branch

**Files:** none modified; informational + git branch.

- [ ] **Step 1: Confirm we're on a clean main branch**

```bash
cd /Users/nick/Projects/goal-metaprompt
git status
git branch --show-current
```

Expected: working tree clean, branch `main`.

If not clean, stop and resolve before proceeding.

- [ ] **Step 2: Create the v0.2 branch**

```bash
git checkout -b v0.2.0-superpowers-integration
```

Expected: `Switched to a new branch 'v0.2.0-superpowers-integration'`.

- [ ] **Step 3: Verify the live Superpowers install command**

Run, capture, and copy the verified install command for use in Task 2:

```bash
ls -d ~/.claude/plugins/cache/claude-plugins-official/superpowers/*/ 2>&1 | head -3
```

Expected: at least one directory like `~/.claude/plugins/cache/claude-plugins-official/superpowers/5.1.0/`.

The plugin is installed under `claude-plugins-official`. The documented install command is:

```
claude /plugin install superpowers@claude-plugins-official
```

If the directory above is missing, ask the user to confirm the install command before proceeding. Record the verified command and date for inclusion in `superpowers_bridge.md` (Task 2).

- [ ] **Step 4: Verify the three Superpowers skill files referenced by the spec exist**

```bash
SP=$(ls -d ~/.claude/plugins/cache/claude-plugins-official/superpowers/*/ | sort -V | tail -1)
ls "$SP/skills/brainstorming/SKILL.md" "$SP/skills/writing-plans/SKILL.md" "$SP/skills/subagent-driven-development/SKILL.md"
```

Expected: all three `SKILL.md` files exist.

If any are missing, the skill name has likely changed. Stop and update `superpowers_bridge.md` references in Task 2 accordingly.

- [ ] **Step 5: No commit** — this task is verification only.

---

## Task 1: Delete v0.1.0 files no longer used

**Files:**
- Delete: `skill/references/generate_mode.md`
- Delete: `skill/references/decompose_mode.md`
- Delete: `skill/examples/generate_example.md`
- Delete: `skill/examples/audit_example.md`
- Delete: `skill/examples/decompose_example.md`

- [ ] **Step 1: Remove the five files**

```bash
cd /Users/nick/Projects/goal-metaprompt
git rm skill/references/generate_mode.md \
       skill/references/decompose_mode.md \
       skill/examples/generate_example.md \
       skill/examples/audit_example.md \
       skill/examples/decompose_example.md
```

Expected: `rm 'skill/references/generate_mode.md'` etc. for each.

- [ ] **Step 2: Verify the deletions**

```bash
ls skill/references/ skill/examples/
```

Expected: only `audit_mode.md`, `evaluator_rules.md`, `template.md` in `references/`. (Examples directory should be empty.)

- [ ] **Step 3: Commit**

```bash
git -c user.email=jsnsdirect@gmail.com -c user.name="Nick Spisak" commit -q -m "$(cat <<'EOF'
chore(skill): remove v0.1.0 generate/decompose files

Modes collapse from 3 to 2 in v0.2. Generate folds into Build mode;
Decompose becomes Stage 0 triage inside Build. Replacement files land
in subsequent commits.

Co-Authored-By: Claude Opus 4.7 (1M context) <noreply@anthropic.com>
EOF
)"
```

Expected: commit created, working tree clean.

---

## Task 2: Write `skill/references/superpowers_bridge.md` (new)

**Files:**
- Create: `skill/references/superpowers_bridge.md`

- [ ] **Step 1: Write the file**

Write to `/Users/nick/Projects/goal-metaprompt/skill/references/superpowers_bridge.md`:

```markdown
# Superpowers Bridge

Detection, install offer, and handoff phrases for the Superpowers integration. Both Build and Audit modes read this file.

**Authoritative Superpowers references** (verified 2026-05-14):
- Plugin marketplace: `claude-plugins-official`
- Plugin id: `superpowers`
- Skill ids used: `brainstorming`, `writing-plans`, `subagent-driven-development`
- Install command: `claude /plugin install superpowers@claude-plugins-official`
- Source: https://github.com/anthropics/superpowers

---

## Detection

Probe in this order. First match wins.

1. **State file.** Read `./.goal-metaprompt.state` in the current working directory. If it contains `superpowers=yes` → powered. If `superpowers=skip` → standalone. Done; do not probe further.
2. **Plugin cache.** Check `~/.claude/plugins/cache/claude-plugins-official/superpowers/` exists.
3. **Plugin direct.** Check `~/.claude/plugins/superpowers/` exists.
4. **Skill direct.** Check `~/.claude/skills/superpowers/` exists.
5. **Session skill listing.** If the host environment exposes the current session's skill list (e.g., a system-reminder block enumerating available skills), check whether `superpowers:brainstorming` appears there.

If any of 2–5 matched → write `superpowers=yes` to `./.goal-metaprompt.state` silently and proceed on the **powered path**.

If none matched → proceed to "Install offer" below.

## Install offer (only when detection returns no match)

Ask the user, once:

> I don't see Superpowers installed locally. With it, I can give you a research-design-implement pipeline that produces a much tighter `/goal`. Three options:
>
> 1. Install it for me (I'll run the install command)
> 2. I'll install it myself (here's the link)
> 3. Skip — just use the standalone path
>
> Pick 1, 2, or 3.

Use `AskUserQuestion` with three options if available; otherwise plain text.

### Handling answers

- **1 → install for me.** Run: `claude /plugin install superpowers@claude-plugins-official`. After the command completes, re-run detection step 2. If it now hits → write `superpowers=yes` to `./.goal-metaprompt.state`, proceed powered. If still missing → print the install command's output verbatim, set `superpowers=skip` for this session only (do NOT write the state file), and proceed standalone.
- **2 → I'll install myself.** Print:
  > Install instructions: https://github.com/anthropics/superpowers
  >
  > After installing, re-invoke this skill and I'll detect it automatically.
  Do NOT write the state file. Proceed standalone for this session only.
- **3 → skip.** Write `superpowers=skip` to `./.goal-metaprompt.state`. Proceed standalone.

## State file (`./.goal-metaprompt.state`)

Single-line key-value format:

```
# Created by goal-metaprompt v0.2.0 on YYYY-MM-DD
superpowers=yes
```

(or `superpowers=skip`)

After writing for the first time, print the one-line gitignore hint:

> Tip: `echo .goal-metaprompt.state >> .gitignore`

The user can delete the file or say "re-detect Superpowers" to override.

## Handoff phrases

When the Build mode invokes a Superpowers skill mid-flow, announce the handoff with these exact phrases:

- Research stage (Stage 1): announce `I'm using superpowers:brainstorming to explore intent.`, then invoke the skill.
- Design stage (Stage 2): announce `I'm using superpowers:writing-plans to produce the plan.`, then invoke the skill.
- Wrap stage (Stage 3): no Superpowers handoff. This skill produces the `/goal` block directly.

If any of those three skill ids is unavailable at runtime, fall back to standalone for the affected stage and tell the user explicitly:
> Superpowers `<skill_id>` is not available. Falling back to the standalone path for this stage.
```

- [ ] **Step 2: Verify**

```bash
grep -c "^## " /Users/nick/Projects/goal-metaprompt/skill/references/superpowers_bridge.md
grep -c "superpowers=yes\|superpowers=skip" /Users/nick/Projects/goal-metaprompt/skill/references/superpowers_bridge.md
grep "claude /plugin install superpowers@claude-plugins-official" /Users/nick/Projects/goal-metaprompt/skill/references/superpowers_bridge.md
```

Expected: ≥ 4 H2 headers; both state values appear; install command present.

- [ ] **Step 3: Commit**

```bash
git add skill/references/superpowers_bridge.md
git -c user.email=jsnsdirect@gmail.com -c user.name="Nick Spisak" commit -q -m "$(cat <<'EOF'
feat(skill): Superpowers detection, install offer, and handoff bridge

Co-Authored-By: Claude Opus 4.7 (1M context) <noreply@anthropic.com>
EOF
)"
```

---

## Task 3: Rewrite `skill/SKILL.md` (router, two modes)

**Files:**
- Modify: `skill/SKILL.md`

- [ ] **Step 1: Replace SKILL.md with the v0.2 router**

Write to `/Users/nick/Projects/goal-metaprompt/skill/SKILL.md`:

````markdown
---
name: goal-metaprompt
description: >
  Build and audit /goal mega-prompts for Claude Code. Two modes:
  (1) Build a /goal mega-prompt via a Research → Design → Implementation
  pipeline. Detects Superpowers; if present, leans on
  superpowers:brainstorming and superpowers:writing-plans and emits a
  short plan-pointer /goal. If absent, falls back to a leaner
  standalone interview and emits the full self-contained /goal.
  (2) Audit an existing /goal block for nine evaluator-safety checks
  (length, bound, surfaceable proof, imperative voice, no placeholders,
  single objective, plan-pointer integrity when applicable). Use when
  asked to: write a /goal, draft a goal mega-prompt, audit a /goal,
  check a goal before running, split a big goal, or wrap a plan as /goal.
---

# goal-metaprompt

Build and audit `/goal` mega-prompts for Claude Code.

Why this skill exists: `/goal` runs a small fast evaluator with **no tool access**. The evaluator can only judge completion from what Claude has surfaced in the transcript. Most hand-written goals fail this rule silently. This skill enforces evaluator-visibility at generation time and offers an audit pass for goals written elsewhere.

`/goal` is a Claude Code command. Verified against `https://code.claude.com/docs/en/goal` on 2026-05-14 (Claude Code v2.1.139).

v0.2 adds optional integration with the Superpowers framework. When `superpowers:brainstorming`, `superpowers:writing-plans`, and `superpowers:subagent-driven-development` are available, the Build mode lifts research and planning into those skills and emits a short "plan-pointer" `/goal` that drives autonomous execution against a checked-in plan file. When Superpowers is absent, the standalone path produces the full self-contained `/goal` (same behavior as v0.1.0, fewer questions).

## Two modes — pick the one that matches the user's request

### Mode 1: Build

Trigger phrases: "build a /goal", "write a goal mega-prompt", "draft a /goal", "generate a /goal" (legacy), "decompose this" / "split this" (legacy — routes to Build Stage 0 triage), "wrap my plan as /goal".

→ Read `references/build_mode.md` and follow it.

**Example invocation:** "Build a /goal for shipping the auth refactor to staging."

### Mode 2: Audit

Trigger phrases: "audit this /goal", "is this goal evaluator-safe", "check this mega-prompt", "review my /goal before I run it".

→ Read `references/audit_mode.md` and follow it.

**Example invocation:** "Audit this /goal: [paste]"

## Cross-cutting references

- `references/template.md` — canonical `/goal` mega-prompt skeleton, two variants (POWERED + STANDALONE). Build mode reads it.
- `references/evaluator_rules.md` — nine evaluator-safety checks. Both modes read it. Check #9 is powered-variant only.
- `references/superpowers_bridge.md` — Superpowers detection, install offer, handoff phrases.

## Files

| Path | Purpose |
|---|---|
| `references/build_mode.md` | Mode 1 instructions (both paths, three stages) |
| `references/audit_mode.md` | Mode 2 instructions (eight checks + optional check #9) |
| `references/template.md` | Two-variant `/goal` template (POWERED + STANDALONE) |
| `references/evaluator_rules.md` | Nine evaluator-safety checks |
| `references/superpowers_bridge.md` | Superpowers detection + install offer |
| `examples/powered_example.md` | Worked Build example, Superpowers present |
| `examples/standalone_example.md` | Worked Build example, Superpowers absent |
````

- [ ] **Step 2: Verify frontmatter and structure**

```bash
head -5 /Users/nick/Projects/goal-metaprompt/skill/SKILL.md | grep '^name: goal-metaprompt$'
grep -c "^### Mode " /Users/nick/Projects/goal-metaprompt/skill/SKILL.md
grep -c "superpowers" /Users/nick/Projects/goal-metaprompt/skill/SKILL.md
```

Expected: name line prints, 2 Mode headers, ≥ 4 mentions of superpowers.

- [ ] **Step 3: Commit**

```bash
git add skill/SKILL.md
git -c user.email=jsnsdirect@gmail.com -c user.name="Nick Spisak" commit -q -m "$(cat <<'EOF'
feat(skill): v0.2 router with two modes and Superpowers awareness

Three modes collapse to two. Frontmatter updated to describe the
powered/standalone duality and to keep all legacy trigger phrases
routing correctly.

Co-Authored-By: Claude Opus 4.7 (1M context) <noreply@anthropic.com>
EOF
)"
```

---

## Task 4: Update `skill/references/evaluator_rules.md` — add check #9

**Files:**
- Modify: `skill/references/evaluator_rules.md`

- [ ] **Step 1: Read current file**

```bash
wc -l /Users/nick/Projects/goal-metaprompt/skill/references/evaluator_rules.md
```

Expected: 70 lines (v0.1.0 baseline).

- [ ] **Step 2: Update the verification date in the header**

Change the source line from `verified 2026-05-13` to `verified 2026-05-14`.

Run:

```bash
sed -i.bak 's/verified 2026-05-13/verified 2026-05-14/' \
  /Users/nick/Projects/goal-metaprompt/skill/references/evaluator_rules.md
rm /Users/nick/Projects/goal-metaprompt/skill/references/evaluator_rules.md.bak
```

Verify:

```bash
grep "verified 2026-05-14" /Users/nick/Projects/goal-metaprompt/skill/references/evaluator_rules.md
```

Expected: one match.

- [ ] **Step 3: Append check #9 section + rewrite table rows**

Append to `/Users/nick/Projects/goal-metaprompt/skill/references/evaluator_rules.md` (after check 8, before `---` and the surgical rewrite patterns section):

```markdown

### 9. Plan-pointer integrity (powered variant only)

Applies only when the audited `/goal` references a plan file (heuristic: the condition mentions `docs/superpowers/plans/` or the phrase "execute plan ... all checkboxes"). Skip otherwise. Four sub-checks:

- **9a. Path resolvable.** The plan file at the cited path exists from cwd.
- **9b. Standard header.** First 5 lines of the plan contain `REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development` (or `executing-plans`).
- **9c. Has tasks.** `grep -c "^### Task " <path>` ≥ 1.
- **9d. Has checkboxes.** `grep -c "^- \[ \]" <path>` ≥ 1.

Verdict:
- All four pass → ✅.
- 9a or 9b fails → ❌ (goal will fail immediately; refuse to ship).
- 9c or 9d fails → ⚠️ (goal trivially "succeeds" without doing anything).
```

And append three new rows to the surgical rewrite table at the bottom of the file:

```markdown
| Plan path not found (9a) | Plan file not found at `<path>`. Either correct the path in the /goal condition or regenerate the plan with Build mode. |
| Plan missing agentic header (9b) | Plan is missing the standard agentic header. Run Build mode Stage 2 to regenerate. |
| Plan has no executable tasks (9c/9d) | Plan has no executable tasks. Run Build mode Stage 2 to regenerate. |
```

- [ ] **Step 4: Verify**

```bash
grep -c "^### [1-9]\." /Users/nick/Projects/goal-metaprompt/skill/references/evaluator_rules.md
grep -c "^| " /Users/nick/Projects/goal-metaprompt/skill/references/evaluator_rules.md
grep "9. Plan-pointer integrity" /Users/nick/Projects/goal-metaprompt/skill/references/evaluator_rules.md
```

Expected: 9 numbered headers; ≥ 12 table rows (2 header rows + 7 v0.1.0 + 3 new); the new H3 line is present.

- [ ] **Step 5: Commit**

```bash
git add skill/references/evaluator_rules.md
git -c user.email=jsnsdirect@gmail.com -c user.name="Nick Spisak" commit -q -m "$(cat <<'EOF'
feat(skill): add check #9 (plan-pointer integrity) to evaluator rules

Powered-variant only. Verifies plan path resolves, standard header is
present, and the plan has executable checkbox tasks.

Co-Authored-By: Claude Opus 4.7 (1M context) <noreply@anthropic.com>
EOF
)"
```

---

## Task 5: Rewrite `skill/references/template.md` — both variants

**Files:**
- Modify: `skill/references/template.md`

- [ ] **Step 1: Replace the file with the dual-variant template**

Write to `/Users/nick/Projects/goal-metaprompt/skill/references/template.md`:

````markdown
# /goal Mega-Prompt Template

Two variants of the `/goal` mega-prompt. Build mode picks one based on whether Superpowers is detected.

**Verified against** `https://code.claude.com/docs/en/goal` on 2026-05-14 (Claude Code v2.1.139).
**Hard cap (`/goal` condition):** 4,000 characters.
**Slot syntax:** `<angle brackets>` mark substitution points. Modes 1 and 2 read this file as the single source of truth.

---

## VARIANT A: POWERED

Use this variant when Superpowers is detected and a plan file exists. Typical filled length: 700–900 characters.

```
/goal Execute the implementation plan at <PLAN_PATH> to completion using superpowers:subagent-driven-development. Done when (1) every `- [ ]` checkbox in that file is `- [x]`, (2) all task-level verification commands listed in the plan exit 0 with output printed to transcript, and (3) `git status` reports a clean working tree on the current branch. Or stop after <N> turns.

— PROOF METHOD (surface to transcript) —
· `grep -c "^- \[ \]" <PLAN_PATH>` prints `0`
· Each task's "Run:" command, run in order, exits 0 with output captured
· `git status --porcelain` prints empty

— PLAN POINTER —
· Path:   <PLAN_PATH>
· Spec:   <SPEC_PATH>
· Branch: <BRANCH>

— OPERATING DIRECTIVES — NON-NEGOTIABLE —
1. PLAN IS LAW. Follow the plan file step-by-step. Do not deviate.
2. SUBAGENT-DRIVEN. Dispatch a fresh implementer subagent per task per superpowers:subagent-driven-development.
3. REVIEW EACH TASK. After every task: spec-compliance review, then code-quality review. Both must pass before marking the task complete.
4. SURFACE PROOF. Print every verification command output to transcript so the evaluator can see it.
5. NO PLACEHOLDERS. No TODOs left in code; no skipped tasks; no half-implementations.

— FINAL DELIVERABLE (PRINT TO TRANSCRIPT) —
- Confirmation each plan task is checked off, with the verification output inline
- Files created/modified
- Any deviations or blockers (should be none if the plan held)

Begin by reading <PLAN_PATH> end-to-end. Then execute task 1.
```

**Slots:** `<PLAN_PATH>` (required), `<SPEC_PATH>` (optional — render the Spec line only if a spec exists; omit the entire line if not), `<BRANCH>` (current git branch), `<N>` (turn cap; default 50).

**What's intentionally absent:** Context, Quality Bar, Audience. Those live in the plan file and the spec.

---

## VARIANT B: STANDALONE

Use this variant when Superpowers is not detected or the user picked the standalone path. Typical filled length: 1,800–3,000 characters.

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

**Slots:** all of the `<…>` placeholders above. Success criteria items 4 and 5 are hardcoded — never edit them.

**Standalone defaults** when a slot is unspecified by the user:
- Project: `<not specified>`
- Stack: `<not specified>`
- Constraints: `<none>`
- Audience: `<internal>`
- Success criteria 1–3: derived automatically from the condition + proof; if fewer than 3 are derivable, padding rows say `<derived from condition>` and audit will flag them.

---

## Trimming priority (STANDALONE variant only)

The POWERED variant rarely needs trimming (700–900 chars typical). For STANDALONE, when the filled goal exceeds 4,000 chars, trim in this order. Never cross past the CUTOFF.

1. Quality Bar bullets (lowest priority — pure tone).
2. Final Deliverable bullets (can be condensed).
3. Operating Directives 7–9 (Progress Log, Stay On Goal, If Blocked).
4. Audience and Constraints lines from Context if empty.
5. **CUTOFF — never trim below this line:**
6. Proof Method bullets.
7. Success Criteria items 4 and 5 (the visibility criteria).
8. Operating Directives 1, 6, 10 (Plan First, No Placeholders, Surface Proof).
9. The completion condition itself.
````

- [ ] **Step 2: Verify both variants are present and well-formed**

```bash
grep -c "^## VARIANT " /Users/nick/Projects/goal-metaprompt/skill/references/template.md
grep -c "SURFACE PROOF\|PLAN IS LAW" /Users/nick/Projects/goal-metaprompt/skill/references/template.md
grep -c "<PLAN_PATH>" /Users/nick/Projects/goal-metaprompt/skill/references/template.md
```

Expected: 2 VARIANT headers; ≥ 2 sentinel matches (SURFACE PROOF appears in both variants; PLAN IS LAW only in A); ≥ 4 `<PLAN_PATH>` references.

- [ ] **Step 3: Commit**

```bash
git add skill/references/template.md
git -c user.email=jsnsdirect@gmail.com -c user.name="Nick Spisak" commit -q -m "$(cat <<'EOF'
feat(skill): dual-variant template (POWERED + STANDALONE)

POWERED variant is plan-pointing, ~700 chars. STANDALONE variant is
byte-identical to v0.1.0 with explicit fallback defaults documented.
Trimming priority scoped to STANDALONE only.

Co-Authored-By: Claude Opus 4.7 (1M context) <noreply@anthropic.com>
EOF
)"
```

---

## Task 6: Write `skill/references/build_mode.md` (new)

**Files:**
- Create: `skill/references/build_mode.md`

- [ ] **Step 1: Write the file**

Write to `/Users/nick/Projects/goal-metaprompt/skill/references/build_mode.md`:

````markdown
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
````

- [ ] **Step 2: Verify**

```bash
grep -c "^## Stage " /Users/nick/Projects/goal-metaprompt/skill/references/build_mode.md
grep -c "Powered\|powered\|Standalone\|standalone" /Users/nick/Projects/goal-metaprompt/skill/references/build_mode.md
grep "superpowers:brainstorming\|superpowers:writing-plans" /Users/nick/Projects/goal-metaprompt/skill/references/build_mode.md | wc -l
```

Expected: 4 Stage headers (Stage 0–3); ≥ 15 path mentions; ≥ 2 Superpowers skill references.

- [ ] **Step 3: Commit**

```bash
git add skill/references/build_mode.md
git -c user.email=jsnsdirect@gmail.com -c user.name="Nick Spisak" commit -q -m "$(cat <<'EOF'
feat(skill): Build mode with three-stage pipeline (Research/Design/Wrap)

Stage 0 triage (replaces v0.1.0 Decompose mode). Stage 1 invokes
superpowers:brainstorming or asks 3 inline context questions. Stage 2
invokes superpowers:writing-plans or collects a 5-field inline spec.
Stage 3 wraps the result into a /goal block using the appropriate
template variant and runs the evaluator validation pass before output.

Co-Authored-By: Claude Opus 4.7 (1M context) <noreply@anthropic.com>
EOF
)"
```

---

## Task 7: Rewrite `skill/references/audit_mode.md`

**Files:**
- Modify: `skill/references/audit_mode.md`

- [ ] **Step 1: Replace the file**

Write to `/Users/nick/Projects/goal-metaprompt/skill/references/audit_mode.md`:

````markdown
# Mode 2: Audit

Review an existing `/goal` block for evaluator-safety. Output a scored report with surgical rewrites for each failing check.

## Inputs

Either:
- A pasted `/goal` block in the user's message, or
- A path to a file (e.g., `./goals/2026-05-14-auth-refactor.md`) — read the file and treat its contents as the goal block.

## Required reads

- `references/evaluator_rules.md` — checks 1–8, plus optional check #9 for powered goals.
- `references/template.md` — for the trimming priority if length is over the cap.

## Flow

### Step 1: Acknowledge and locate

Confirm what you're auditing. If a file path was given, read it and quote the first line of the goal back to the user.

### Step 2: Detect variant

Inspect the goal body:
- If the condition mentions `docs/superpowers/plans/` or the phrase "execute plan ... all checkboxes" → **powered variant**. Run all 9 checks.
- Otherwise → **standalone variant**. Run checks 1–8 only.

### Step 3: Run the checks

Apply each check from `references/evaluator_rules.md`. For every check, record:

- **Verdict:** ✅ pass / ⚠️ warning / ❌ fail.
- **Evidence:** the exact excerpt from the goal that triggered the verdict (or "absent" if missing).
- **Surgical rewrite:** the smallest possible edit that flips the verdict to ✅. Use the rewrite patterns table at the bottom of `evaluator_rules.md`.

### Step 4: Render the report

Output structure:

```markdown
# /goal Audit Report

**Variant:** powered | standalone
**Score:** <N>/<TOTAL> checks passing.   (TOTAL is 9 for powered, 8 for standalone)
**Verdict:** ✅ Ship it. / ⚠️ Fix recommended. / ❌ Do not run.

---

## 1. Length
- **Verdict:** ✅ / ⚠️ / ❌
- **Length:** <exact count> / 4,000 chars.
- **Evidence:** <if over, quote the section that pushed it over>
- **Rewrite:** <if needed>

[...checks 2 through 8...]

## 9. Plan-pointer integrity (powered only — omit section entirely for standalone)
- **9a Path resolvable:** ✅/❌ — `<path>` <found / not found>
- **9b Standard header:** ✅/❌
- **9c Has tasks:** ✅/❌ — `<count>` task headers
- **9d Has checkboxes:** ✅/❌ — `<count>` unchecked checkboxes
- **Overall verdict:** ✅ / ⚠️ / ❌
- **Rewrite:** <if needed>
```

### Step 5: Verdict thresholds

| Variant | Score | Verdict |
|---|---|---|
| Powered | 9/9 | ✅ Ship it |
| Powered | 6–8 / 9 | ⚠️ Fix recommended |
| Powered | 0–5 / 9 | ❌ Do not run |
| Standalone | 8/8 | ✅ Ship it |
| Standalone | 5–7 / 8 | ⚠️ Fix recommended |
| Standalone | 0–4 / 8 | ❌ Do not run |

### Step 6: Offer next step

After the report, ask:

> Want me to apply the suggested rewrites and re-audit? (y/n)

If yes:
- For checks 1–8: apply the rewrite inline and re-run Steps 3–5.
- For check 9 failures (9a/9b/9c/9d): the rewrites recommend re-running Build mode Stage 2, not an inline edit. Tell the user, then end.

Repeat until the score reaches the max for the variant or no more rewrites apply.

## What this mode does NOT do

- Does not regenerate the goal from scratch (use Build mode if the user wants a full rebuild).
- Does not execute the goal.
- Does not save to disk unless the user explicitly asks (`save the audited goal to ./goals/<slug>.md`).
````

- [ ] **Step 2: Verify**

```bash
grep -c "^### Step " /Users/nick/Projects/goal-metaprompt/skill/references/audit_mode.md
grep -c "powered\|standalone\|Powered\|Standalone" /Users/nick/Projects/goal-metaprompt/skill/references/audit_mode.md
grep "9/9\|8/8" /Users/nick/Projects/goal-metaprompt/skill/references/audit_mode.md
```

Expected: 6 Step headers; ≥ 6 variant mentions; both score lines present.

- [ ] **Step 3: Commit**

```bash
git add skill/references/audit_mode.md
git -c user.email=jsnsdirect@gmail.com -c user.name="Nick Spisak" commit -q -m "$(cat <<'EOF'
feat(skill): Audit mode with variant detection and check #9

Audit now detects whether the goal is a powered or standalone variant
and runs the appropriate check set (9 vs 8). Verdict thresholds and
report structure updated to surface check #9 sub-checks.

Co-Authored-By: Claude Opus 4.7 (1M context) <noreply@anthropic.com>
EOF
)"
```

---

## Task 8: Write `skill/examples/powered_example.md` (new)

**Files:**
- Create: `skill/examples/powered_example.md`

- [ ] **Step 1: Write the file**

Write to `/Users/nick/Projects/goal-metaprompt/skill/examples/powered_example.md`:

````markdown
# Worked Example — Build mode, powered path

## Detection

Skill probes:
- `~/.claude/plugins/cache/claude-plugins-official/superpowers/5.1.0/` → exists.

→ Powered path. Writes `superpowers=yes` to `./.goal-metaprompt.state`.

## User invocation

> "Build a /goal for shipping the auth refactor on branch `refactor/auth-jwt` to staging. We need `npm test` and `npm run lint` clean, and `curl https://staging.example.com/api/health` returning 200."

## Stage 0 — Triage

Single completion condition, no bundled objectives, no "too big" signal. → Continue.

## Stage 1 — Research

> "Want to research first, or skip straight to design?"

User: "Research."

Skill announces `I'm using superpowers:brainstorming to explore intent.` and invokes brainstorming. After the brainstorm session, a spec lands at:

```
docs/superpowers/specs/2026-05-14-auth-refactor-staging-design.md
```

## Stage 2 — Design

> "Generate a fresh plan, point at an existing plan file, or write a quick spec inline?"

User: "Generate a fresh plan."

Skill announces `I'm using superpowers:writing-plans to produce the plan.` and invokes writing-plans. The plan lands at:

```
docs/superpowers/plans/2026-05-14-auth-refactor-staging.md
```

with 7 tasks and 35 checkboxes, each task ending with a `- [ ] Run: <verification command>` step.

## Stage 3 — Wrap

Assembled POWERED variant:

```text
/goal Execute the implementation plan at docs/superpowers/plans/2026-05-14-auth-refactor-staging.md to completion using superpowers:subagent-driven-development. Done when (1) every `- [ ]` checkbox in that file is `- [x]`, (2) all task-level verification commands listed in the plan exit 0 with output printed to transcript, and (3) `git status` reports a clean working tree on the current branch. Or stop after 50 turns.

— PROOF METHOD (surface to transcript) —
· `grep -c "^- \[ \]" docs/superpowers/plans/2026-05-14-auth-refactor-staging.md` prints `0`
· Each task's "Run:" command, run in order, exits 0 with output captured
· `git status --porcelain` prints empty

— PLAN POINTER —
· Path:   docs/superpowers/plans/2026-05-14-auth-refactor-staging.md
· Spec:   docs/superpowers/specs/2026-05-14-auth-refactor-staging-design.md
· Branch: refactor/auth-jwt

— OPERATING DIRECTIVES — NON-NEGOTIABLE —
1. PLAN IS LAW. Follow the plan file step-by-step. Do not deviate.
2. SUBAGENT-DRIVEN. Dispatch a fresh implementer subagent per task per superpowers:subagent-driven-development.
3. REVIEW EACH TASK. After every task: spec-compliance review, then code-quality review. Both must pass before marking the task complete.
4. SURFACE PROOF. Print every verification command output to transcript so the evaluator can see it.
5. NO PLACEHOLDERS. No TODOs left in code; no skipped tasks; no half-implementations.

— FINAL DELIVERABLE (PRINT TO TRANSCRIPT) —
- Confirmation each plan task is checked off, with the verification output inline
- Files created/modified
- Any deviations or blockers (should be none if the plan held)

Begin by reading docs/superpowers/plans/2026-05-14-auth-refactor-staging.md end-to-end. Then execute task 1.
```

Length: 1,627 / 4,000 chars.

> Run with: `/goal <paste>` — Claude will follow superpowers:subagent-driven-development to drive the plan.

Skill offers save → user accepts → `./goals/2026-05-14-auth-refactor-staging.md` and `./goals/2026-05-14-auth-refactor-staging.cmd` are written.

## Audit pass

Running Mode 2 on the above:

- Variant: powered
- Score: 9/9
- Verdict: ✅ Ship it.

All eight standard checks pass. Check 9a/9b/9c/9d all pass — plan exists, has the agentic header, has 7 tasks and 35 checkboxes.
````

- [ ] **Step 2: Verify**

```bash
wc -l /Users/nick/Projects/goal-metaprompt/skill/examples/powered_example.md
grep "VARIANT A: POWERED\|Variant: powered\|9/9" /Users/nick/Projects/goal-metaprompt/skill/examples/powered_example.md
grep -c "Stage [0-3]" /Users/nick/Projects/goal-metaprompt/skill/examples/powered_example.md
```

Expected: < 130 lines; both sentinel strings (Variant: powered AND 9/9); 4 Stage references.

- [ ] **Step 3: Commit**

```bash
git add skill/examples/powered_example.md
git -c user.email=jsnsdirect@gmail.com -c user.name="Nick Spisak" commit -q -m "$(cat <<'EOF'
docs(skill): worked example for Build mode powered path

Co-Authored-By: Claude Opus 4.7 (1M context) <noreply@anthropic.com>
EOF
)"
```

---

## Task 9: Write `skill/examples/standalone_example.md` (new)

**Files:**
- Create: `skill/examples/standalone_example.md`

- [ ] **Step 1: Write the file**

Write to `/Users/nick/Projects/goal-metaprompt/skill/examples/standalone_example.md`:

````markdown
# Worked Example — Build mode, standalone path

## Detection

Skill probes:
- `~/.claude/plugins/cache/claude-plugins-official/superpowers/` → not present.
- `~/.claude/plugins/superpowers/` → not present.
- `~/.claude/skills/superpowers/` → not present.
- Session skill listing → not present.

→ Install offer fires. User picks option 3 (skip). Skill writes `superpowers=skip` to `./.goal-metaprompt.state`.

## User invocation

> "Build a /goal for shipping the auth refactor on branch `refactor/auth-jwt` to staging. We need `npm test` and `npm run lint` clean, and `curl https://staging.example.com/api/health` returning 200."

## Stage 0 — Triage

Single condition, no bundle. → Continue.

## Stage 1 — Research

> "Want to research first, or skip straight to design?"

User: "Skip."

## Stage 2 — Design

> "Generate a fresh plan, point at an existing plan file, or write a quick spec inline?"

User: "Quick spec inline."

Skill asks the 5 fields, one at a time:

1. Completion condition → `Ship branch refactor/auth-jwt to staging — npm test and npm run lint exit 0, and curl https://staging.example.com/api/health returns 200`
2. Proof method → `npm test` exits 0 / `npm run lint` exits 0 / curl returns 200
3. Success criteria → auto-derive 3: tests green, lint clean, curl 200
4. Constraints → `Don't touch db/migrations/. Staging only.`
5. Turn cap → `25 turns`

## Stage 3 — Wrap

Assembled STANDALONE variant:

```text
/goal Ship branch `refactor/auth-jwt` to staging — `npm test` and `npm run lint` exit 0, and `curl https://staging.example.com/api/health` returns 200. All three outputs printed to transcript. Or stop after 25 turns.

— PROOF METHOD (surface to transcript) —
· `npm test` exits 0 with all suites green
· `npm run lint` exits 0
· `curl -s -o /dev/null -w "%{http_code}" https://staging.example.com/api/health` prints `200`

— CONTEXT —
· Project:       <not specified>
· Stack:         <not specified>
· Working dir:   <cwd>
· Current state: <not specified>
· Constraints:   Don't touch db/migrations/. Staging only.
· Audience:      <internal>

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

Length: 2,196 / 4,000 chars.

> Run with: `/goal <paste>` — Claude executes end-to-end against the criteria inline.

## Audit pass

Running Mode 2 on the above:

- Variant: standalone
- Score: 8/8
- Verdict: ✅ Ship it.
````

- [ ] **Step 2: Verify**

```bash
wc -l /Users/nick/Projects/goal-metaprompt/skill/examples/standalone_example.md
grep "Variant: standalone\|8/8" /Users/nick/Projects/goal-metaprompt/skill/examples/standalone_example.md
grep -c "Stage [0-3]" /Users/nick/Projects/goal-metaprompt/skill/examples/standalone_example.md
```

Expected: < 130 lines; both sentinel strings (Variant: standalone AND 8/8); 4 Stage references.

- [ ] **Step 3: Commit**

```bash
git add skill/examples/standalone_example.md
git -c user.email=jsnsdirect@gmail.com -c user.name="Nick Spisak" commit -q -m "$(cat <<'EOF'
docs(skill): worked example for Build mode standalone path

Co-Authored-By: Claude Opus 4.7 (1M context) <noreply@anthropic.com>
EOF
)"
```

---

## Task 10: Update `README.md`

**Files:**
- Modify: `README.md`

- [ ] **Step 1: Replace the file with the v0.2 README**

Write to `/Users/nick/Projects/goal-metaprompt/README.md`:

````markdown
# goal-metaprompt

Build and audit `/goal` mega-prompts for Claude Code. Installable as a skill in Claude Code and Claude Cowork (Claude Desktop).

> **License:** MIT. Free for any use. See [LICENSE](LICENSE).

## Why this exists

`/goal` is a Claude Code command that keeps Claude working until a completion condition is met. After each turn, a small fast evaluator model checks the condition. **The evaluator has no tool access** — it can only judge from what Claude has surfaced in the transcript. Most hand-written goals fail this rule silently. This skill enforces evaluator-visibility at generation time and offers an audit pass for goals written elsewhere.

v0.2 adds optional integration with the **Superpowers** framework. When Superpowers is installed, the Build mode walks the user through a Research → Design → Wrap pipeline (using `superpowers:brainstorming` and `superpowers:writing-plans`) and emits a short "plan-pointer" `/goal` that drives autonomous execution against a checked-in plan file via `superpowers:subagent-driven-development`. When Superpowers is absent, a leaner standalone path produces the full self-contained `/goal`. The skill detects which path applies automatically.

Verified against the Claude Code `/goal` docs on 2026-05-14 (v2.1.139): https://code.claude.com/docs/en/goal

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

## Two modes

### Mode 1: Build
Produce an evaluator-safe `/goal` via Research → Design → Wrap. Detects Superpowers automatically.

> "Build a /goal for shipping the auth refactor to staging."

### Mode 2: Audit
Review an existing `/goal` block against 8 evaluator-safety checks (plus a 9th check for powered goals that verifies the referenced plan file is intact). Get surgical rewrites for each failing check.

> "Audit this /goal: [paste]"

## Optional: Superpowers integration

If you have the `superpowers` plugin installed (`claude /plugin install superpowers@claude-plugins-official`), Build mode will automatically:
- Invoke `superpowers:brainstorming` for the Research stage.
- Invoke `superpowers:writing-plans` for the Design stage.
- Emit a short plan-pointer `/goal` whose Operating Directives delegate task-level discipline to `superpowers:subagent-driven-development`.

If you don't have Superpowers, the skill offers to install it for you on first run. You can also skip the offer — the standalone path produces a fully self-contained `/goal` without any external dependency.

The choice is remembered per-cwd in `./.goal-metaprompt.state`. Add that file to `.gitignore`.

## Compatibility

Pinned to Claude Code **v2.1.139** (verified 2026-05-14). v0.2.0 adds optional Superpowers integration (uses `superpowers:brainstorming`, `superpowers:writing-plans`, `superpowers:subagent-driven-development`). If Anthropic changes any of those skill names or the `/goal` spec, bump the skill version.

## Files

| Path | Purpose |
|---|---|
| `skill/SKILL.md` | Mode router |
| `skill/references/template.md` | Canonical `/goal` mega-prompt skeleton (POWERED + STANDALONE variants) |
| `skill/references/evaluator_rules.md` | Nine evaluator-safety checks |
| `skill/references/build_mode.md` | Mode 1 instructions |
| `skill/references/audit_mode.md` | Mode 2 instructions |
| `skill/references/superpowers_bridge.md` | Superpowers detection + install offer |
| `skill/examples/powered_example.md` | Worked Build example (Superpowers present) |
| `skill/examples/standalone_example.md` | Worked Build example (Superpowers absent) |
| `installer/` | macOS/Linux/Windows installers + bundle README |
| `scripts/build-zip.sh` | Builds the release artifacts |
| `.github/workflows/release.yml` | Tag-triggered GitHub Release |

## Troubleshooting

**Claude doesn't seem to know about the skill** — Check that the skill folder is at `~/.claude/skills/goal-metaprompt/` (Claude Code) or uploaded via Settings (Desktop). Restart Claude.

**Installer can't find Claude Code** — Use `./install.sh --target=/path/to/.claude/skills` (or `-Target` on Windows) to specify the location.

**Skill keeps asking about Superpowers** — Delete `./.goal-metaprompt.state` to retrigger detection, or set `superpowers=skip` manually to disable the prompt.

**Goal too long (>4,000 chars)** — Mode 1 trims automatically (standalone variant only). The powered variant is rarely large enough to need trimming.

## Privacy

Runs entirely locally inside Claude Code or Claude Desktop. No telemetry, no analytics, no phone-home. The skill writes only to `./goals/`, `./docs/superpowers/{specs,plans}/`, `./docs/specs/`, and `./.goal-metaprompt.state`. The optional Superpowers install command is the only outbound network call, and only when you explicitly approve it.

## Contributing

Issues and PRs welcome at https://github.com/ReturnMyTime/goal-metaprompt.
````

- [ ] **Step 2: Verify**

```bash
head -1 /Users/nick/Projects/goal-metaprompt/README.md
grep -c "^## " /Users/nick/Projects/goal-metaprompt/README.md
grep "Superpowers\|superpowers" /Users/nick/Projects/goal-metaprompt/README.md | wc -l
grep "v0.2" /Users/nick/Projects/goal-metaprompt/README.md
```

Expected: first line is `# goal-metaprompt`; ≥ 8 H2 sections; ≥ 8 superpowers mentions; v0.2 referenced.

- [ ] **Step 3: Commit**

```bash
git add README.md
git -c user.email=jsnsdirect@gmail.com -c user.name="Nick Spisak" commit -q -m "$(cat <<'EOF'
docs: README v0.2 with Build/Audit modes and Superpowers section

Co-Authored-By: Claude Opus 4.7 (1M context) <noreply@anthropic.com>
EOF
)"
```

---

## Task 11: Update `CHANGELOG.md`

**Files:**
- Modify: `CHANGELOG.md`

- [ ] **Step 1: Prepend the v0.2.0 section**

Insert a new section after the intro paragraph and before the existing `## [v0.1.0] – 2026-05-13` section. The result should look like:

```markdown
# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [v0.2.0] – 2026-05-14

### Added

- **Superpowers integration.** Build mode detects `superpowers:*` skills at runtime. When present, lifts Research and Design into `superpowers:brainstorming` and `superpowers:writing-plans` and emits a short plan-pointer `/goal`.
- **Plan-pointer `/goal` template variant** (~700 chars filled). Points at a checked-in plan file; relies on `superpowers:subagent-driven-development` for task-level discipline.
- **Three-stage Build pipeline:** Research → Design → Wrap. First two stages are optional.
- **Stage 0 triage** inside Build mode. Detects bundled objectives, "too big" initiatives, or vague asks. Replaces v0.1.0's Decompose mode.
- **Audit check #9** (powered goals only). Verifies the referenced plan file exists, has the standard agentic header, has tasks, and has at least one unchecked checkbox.
- **Install-Superpowers offer.** When Superpowers isn't detected, the skill offers to install it (one command), point at install instructions, or proceed standalone.
- **State file** `./.goal-metaprompt.state` remembers the user's Superpowers preference per-cwd.
- New worked examples: `examples/powered_example.md`, `examples/standalone_example.md`.

### Changed

- **Modes:** 3 → 2. Generate folds into Build; Decompose folds into Build Stage 0 triage.
- **Template:** single file with two variants (POWERED + STANDALONE). STANDALONE is byte-identical to v0.1.0.
- **Audit scoring:** 8 checks for standalone goals (unchanged), 9 checks for powered goals.
- **File layout:** 9 files → 7 files. ~738 lines → ~500 lines.
- **README:** rewritten to describe the two-mode shape, the Superpowers section, and the new troubleshooting entries.
- **Compatibility verification date:** 2026-05-13 → 2026-05-14.

### Removed

- `skill/references/generate_mode.md` (merged into `build_mode.md`).
- `skill/references/decompose_mode.md` (replaced by Stage 0 triage inside `build_mode.md`).
- `skill/examples/{generate,audit,decompose}_example.md` (consolidated to two new examples).

### Backward compatibility

- All v0.1.0 trigger phrases still route correctly: "Generate a /goal" → Build, "Decompose this" → Build Stage 0, "Audit this /goal" → Audit.
- Standalone-path users get exactly v0.1.0's `/goal` output (template variant B is byte-identical).
- No build/install pipeline changes. Cowork upload path unchanged.

## [v0.1.0] – 2026-05-13
```

(The rest of the v0.1.0 section is unchanged.)

- [ ] **Step 2: Verify**

```bash
grep "^## \[v0.2.0\]" /Users/nick/Projects/goal-metaprompt/CHANGELOG.md
grep "^## \[v0.1.0\]" /Users/nick/Projects/goal-metaprompt/CHANGELOG.md
grep -c "^### " /Users/nick/Projects/goal-metaprompt/CHANGELOG.md
```

Expected: both version headers present; ≥ 5 H3 subsections (Added/Changed/Removed/Backward compatibility under v0.2 + Added under v0.1).

- [ ] **Step 3: Commit**

```bash
git add CHANGELOG.md
git -c user.email=jsnsdirect@gmail.com -c user.name="Nick Spisak" commit -q -m "$(cat <<'EOF'
docs: changelog entry for v0.2.0

Co-Authored-By: Claude Opus 4.7 (1M context) <noreply@anthropic.com>
EOF
)"
```

---

## Task 12: Build smoke test (no commit)

**Files:** none modified.

- [ ] **Step 1: Run the build with the v0.2.0 tag string**

```bash
cd /Users/nick/Projects/goal-metaprompt
./scripts/build-zip.sh v0.2.0
```

Expected output:

```
✓ Built /Users/nick/Projects/goal-metaprompt/dist/goal-metaprompt-v0.2.0.zip
✓ Built /Users/nick/Projects/goal-metaprompt/dist/goal-metaprompt-installer-v0.2.0.zip
✓ Wrote /Users/nick/Projects/goal-metaprompt/dist/checksums.txt
```

If the frontmatter check fails, fix `skill/SKILL.md` and re-run.

- [ ] **Step 2: Inspect skill ZIP contents**

```bash
unzip -l dist/goal-metaprompt-v0.2.0.zip
```

Expected (order may vary, exact set):

```
goal-metaprompt/
goal-metaprompt/SKILL.md
goal-metaprompt/references/
goal-metaprompt/references/build_mode.md
goal-metaprompt/references/audit_mode.md
goal-metaprompt/references/template.md
goal-metaprompt/references/evaluator_rules.md
goal-metaprompt/references/superpowers_bridge.md
goal-metaprompt/examples/
goal-metaprompt/examples/powered_example.md
goal-metaprompt/examples/standalone_example.md
```

Verify:
- 5 reference files (no `generate_mode.md` or `decompose_mode.md`).
- 2 example files (no v0.1.0 examples).
- `SKILL.md` at the top of the `goal-metaprompt/` folder.

- [ ] **Step 3: Inspect installer bundle**

```bash
unzip -l dist/goal-metaprompt-installer-v0.2.0.zip
```

Expected:

```
goal-metaprompt-installer/
goal-metaprompt-installer/install.sh
goal-metaprompt-installer/install.ps1
goal-metaprompt-installer/README-INSTALL.md
goal-metaprompt-installer/goal-metaprompt.zip
```

- [ ] **Step 4: Sandbox-install test**

```bash
TMP=$(mktemp -d)
unzip -q dist/goal-metaprompt-installer-v0.2.0.zip -d "$TMP"
mkdir -p "$TMP/sandbox-skills"
"$TMP/goal-metaprompt-installer/install.sh" --target="$TMP/sandbox-skills"
find "$TMP/sandbox-skills/goal-metaprompt" -type f | sort
```

Expected: 8 files installed (1 SKILL.md + 5 references + 2 examples).

- [ ] **Step 5: Clean up**

```bash
rm -rf "$TMP" dist/
```

- [ ] **Step 6: No commit** — smoke test only.

---

## Task 13: Standalone-path acceptance test (no commit)

**Files:** none modified; uses a sandbox cwd.

- [ ] **Step 1: Set up a sandbox with `superpowers=skip`**

```bash
SANDBOX=$(mktemp -d)
cd "$SANDBOX"
git init -q
echo "# Created by goal-metaprompt v0.2.0 on 2026-05-14" > .goal-metaprompt.state
echo "superpowers=skip" >> .goal-metaprompt.state
cat .goal-metaprompt.state
```

Expected: file contains the comment and `superpowers=skip`.

- [ ] **Step 2: Invoke the skill in this cwd**

In a fresh Claude Code session in `$SANDBOX`, say:

> Build a /goal for shipping the auth refactor on branch `refactor/auth-jwt` to staging. `npm test` and `npm run lint` exit 0, and `curl https://staging.example.com/api/health` returns 200.

Expected behavior:
- Skill reads `.goal-metaprompt.state`, detects `superpowers=skip`.
- Does NOT invoke any `superpowers:*` skill.
- Stage 0 triage: no bundle, continue.
- Stage 1: asks "Want to research first or skip?" — answer "skip".
- Stage 2: asks the 5 inline-spec questions.
- Stage 3: emits the STANDALONE variant with all answers substituted.
- Output includes `Length: <n> / 4,000 chars.` and the standalone run hint.

- [ ] **Step 3: Audit the emitted goal**

In the same session:

> Audit the /goal we just built.

Expected:
- Variant: standalone
- Score: 8/8
- Verdict: ✅ Ship it.

- [ ] **Step 4: Clean up**

```bash
cd /Users/nick/Projects/goal-metaprompt
rm -rf "$SANDBOX"
```

- [ ] **Step 5: No commit** — acceptance test only.

---

## Task 14: Powered-path acceptance test (no commit)

**Files:** none modified; uses this repo as the test bed because Superpowers is already installed here.

- [ ] **Step 1: Set up a fresh test cwd inside this repo**

```bash
cd /Users/nick/Projects/goal-metaprompt
rm -f .goal-metaprompt.state
ls ~/.claude/plugins/cache/claude-plugins-official/superpowers/ | head -3
```

Expected: at least one Superpowers version directory listed; no state file in cwd.

- [ ] **Step 2: Invoke the skill**

In a fresh Claude Code session in `/Users/nick/Projects/goal-metaprompt`, say:

> Build a /goal for refactoring `scripts/build-zip.sh` to deduplicate the two `zip -qr` calls into a small helper function. Working dir is this repo.

Expected behavior:
- Skill probes filesystem, finds the Superpowers cache directory.
- Writes `superpowers=yes` to `./.goal-metaprompt.state`.
- Stage 1: offers research. Either path is fine; for the test, accept "research" so brainstorming runs.
- Skill announces `I'm using superpowers:brainstorming to explore intent.` and invokes brainstorming.
- After brainstorming completes (spec lands under `docs/superpowers/specs/`), skill announces `I'm using superpowers:writing-plans to produce the plan.` and invokes writing-plans.
- Plan file lands under `docs/superpowers/plans/`.
- Stage 3 emits the POWERED variant referencing the new plan path.
- Length is well under 4,000.

- [ ] **Step 3: Audit the emitted goal**

In the same session:

> Audit the /goal we just built.

Expected:
- Variant: powered
- Score: 9/9
- Verdict: ✅ Ship it.

All four check-9 sub-checks pass.

- [ ] **Step 4: Clean up**

```bash
cd /Users/nick/Projects/goal-metaprompt
rm -f .goal-metaprompt.state
# Delete the test spec and plan files generated during acceptance (do not commit them)
rm -f docs/superpowers/specs/*-build-zip-*.md docs/superpowers/plans/*-build-zip-*.md 2>/dev/null || true
git status
```

Expected: working tree clean (no uncommitted state file, no leftover spec/plan files from the test).

- [ ] **Step 5: No commit** — acceptance test only.

---

## Task 15: Merge to main and ship v0.2.0

**Files:** none modified directly; this task pushes the branch and tags the release.

- [ ] **Step 1: Verify branch state**

```bash
cd /Users/nick/Projects/goal-metaprompt
git status
git log --oneline main..HEAD | wc -l
```

Expected: working tree clean; commit count between this branch's HEAD and main is around 10 (one per content task that committed).

- [ ] **Step 2: Push the branch and open a PR for review**

```bash
git push -u origin v0.2.0-superpowers-integration
gh pr create --base main --head v0.2.0-superpowers-integration \
  --title "v0.2.0: Superpowers integration, Build+Audit modes, plan-pointer template" \
  --body "$(cat <<'EOF'
## Summary

- Collapse three modes to two (Build + Audit)
- Soft-detect Superpowers with three-option install offer
- Three-stage Build pipeline (Research → Design → Wrap)
- New plan-pointer `/goal` template variant (~700 chars)
- Audit check #9 verifying plan-file integrity for powered goals
- 9 files → 7 files; ~738 lines → ~500 lines
- Backward compatible: all v0.1.0 trigger phrases still route correctly

## Test plan

- [x] Build smoke test (Task 12): both ZIPs build, structure matches spec
- [x] Standalone acceptance (Task 13): `superpowers=skip` state file → STANDALONE variant emitted → audit 8/8
- [x] Powered acceptance (Task 14): Superpowers detected → brainstorming + writing-plans run → POWERED variant emitted → audit 9/9

🤖 Generated with [Claude Code](https://claude.com/claude-code)
EOF
)"
```

Expected: PR URL printed.

- [ ] **Step 3: Merge after user review**

Wait for the user to review the PR. Once approved:

```bash
gh pr merge --merge --delete-branch
git checkout main
git pull
```

Expected: PR merged; local main updated; v0.2 branch deleted both locally and on origin.

- [ ] **Step 4: Tag v0.2.0**

```bash
git tag v0.2.0
git push origin v0.2.0
```

Expected: tag created and pushed. GitHub Actions release workflow starts.

- [ ] **Step 5: Wait for the release workflow and verify**

```bash
until gh run list --workflow=release.yml --repo ReturnMyTime/goal-metaprompt --limit 1 --json status,conclusion --jq '.[0] | select(.status=="completed")' | grep -q conclusion; do sleep 10; done
gh run list --workflow=release.yml --repo ReturnMyTime/goal-metaprompt --limit 1
gh release view v0.2.0 --repo ReturnMyTime/goal-metaprompt
```

Expected:
- Run status: `completed success`.
- Release `v0.2.0` exists with three assets attached:
  - `goal-metaprompt-v0.2.0.zip`
  - `goal-metaprompt-installer-v0.2.0.zip`
  - `checksums.txt`
- Release notes pulled from CHANGELOG.md `## [v0.2.0]` section.

- [ ] **Step 6: No commit** — ship task only.

---

## Done criteria

When every task above is checked:

1. `~/.claude/skills/goal-metaprompt/` reflects v0.2 layout (or `dist/goal-metaprompt-v0.2.0.zip` can be uploaded to Cowork).
2. The skill detects Superpowers correctly in this repo and falls back gracefully in a clean sandbox.
3. Mode 1 (Build) produces both variant outputs depending on detection, with audit scores 9/9 (powered) and 8/8 (standalone).
4. Mode 2 (Audit) flags broken plan paths in powered goals as ❌.
5. Public release `v0.2.0` exists at `https://github.com/ReturnMyTime/goal-metaprompt/releases/tag/v0.2.0` with three assets attached.
6. v0.1.0 users typing legacy trigger phrases ("generate a /goal", "decompose this") still get correct routing into the two new modes.
