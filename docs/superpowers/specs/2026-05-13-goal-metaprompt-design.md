# goal-metaprompt — Design Spec

- **Date:** 2026-05-13
- **Repo:** `github.com/ReturnMyTime/goal-metaprompt` (public, MIT)
- **Local path:** `/Users/nick/Projects/goal-metaprompt`
- **Reference architecture:** `~/Projects/ai-tools-assessment`
- **Authoritative source for `/goal` semantics:** `https://code.claude.com/docs/en/goal` (verified 2026-05-13, Claude Code v2.1.139)

## 1. Purpose

A Claude skill that helps users build, audit, and decompose `/goal` mega-prompts for Claude Code. The skill ships as a single ZIP and installs into both Claude Code (`~/.claude/skills/`) and Claude Cowork (Desktop) via Settings → Skills → Upload.

The skill exists because `/goal`'s evaluator runs on a small fast model with **no tool access** — it can only judge completion from what Claude has already surfaced in the transcript. Most hand-written goals fail this rule silently. The skill enforces evaluator-visibility at generation time and offers an audit pass for goals written elsewhere.

## 2. Scope

**In scope:**
- A single Claude skill (`goal-metaprompt`) with three modes.
- A build/install pipeline producing two ZIP artifacts and a checksums file.
- A public GitHub repo under the `ReturnMyTime/` namespace with a release-on-tag GitHub Actions workflow.
- MIT license, no telemetry, no network calls.

**Out of scope:**
- Executing the goal (no `claude -p` shelling out).
- Modifying the user's `CLAUDE.md` or any project file beyond the optional `./goals/<slug>.md` save.
- API keys, brand voice, or any config layer — this skill is stateless.
- Multi-user or team features.
- Python scripts or JSON schemas — text-in/text-out.

## 3. Modes

### Mode 1 — Generate (hybrid one-shot → interview)

**Trigger phrases:** "build a /goal for…", "write a goal mega-prompt", "help me set up a /goal", "draft a /goal that…".

**Flow:**
1. **Parse-first pass.** Extract template slots from whatever the user said.
2. **Coverage report.** Compact markdown table with one row per template slot (Condition / Proof / Project / Stack / Working dir / Current state / Constraints / Audience / Success criteria 1–3 / Turn-cap / Quality bar) and three columns: `Slot`, `Status` (✅ / ⚠️ / ❌), `Note`. Grading rubric:
   - ✅ Filled and evaluator-visible.
   - ⚠️ Filled but invisible (no command, exit code, file path, or surfaceable artifact). Will be challenged.
   - ❌ Missing.
3. **Targeted interview.** `AskUserQuestion`, one slot at a time, only for `⚠️` and `❌`. Each multi-choice with defaults plus "Other":
   - Completion condition
   - Proof method (`npm test` exit 0, `pytest -q` exit 0, `git status` clean, screenshot at path, deployed URL, Other)
   - Stack / cwd / current state / constraints / audience
   - Success criteria (auto-derived; offer to add 2 more)
   - Turn-cap (15 / 25 / 50 / time-bound / Other)
   - Quality bar (default: HTML's "well-funded startup" line)
4. **Assembly.** Stitch answers into `references/template.md`.
5. **Validation pass.** Run `audit_mode`'s eight checks against the generated output. If any criterion is invisible, regenerate that line; never return a broken goal.
6. **Length check.** If condition > 4,000 chars, trim Operating Directives in priority order (quality bar fluff first, never proof method).
7. **Output.**
   - Print final ` ```/goal …``` ` block inline.
   - Offer: *"Save this to `./goals/2026-05-13-<slug>.md`? (y/n)"*. If accepted, also write a sibling `.cmd` file with `claude -p "$(cat ./goals/<slug>.md)"`.
   - **CWD fallback:** if no writeable cwd is detected (e.g., Cowork session without a project), skip the save offer and tell the user the goal is inline-only.
   - Surface the exact `/goal <paste>` invocation phrase.

**Does NOT:** execute the goal, write `CLAUDE.md`, or call `claude -p`.

### Mode 2 — Audit

**Trigger phrases:** "audit this /goal", "is this goal evaluator-safe", "check this mega-prompt", "review my /goal before I run it".

**Input:** pasted `/goal` block or path to `./goals/<file>.md`.

**Checks:**

| # | Check | Source |
|---|---|---|
| 1 | Condition ≤ 4,000 chars (report exact count). | docs |
| 2 | One-line completion condition is first line, written as a directive (imperative), not a description. | HTML §06 |
| 3 | Turn/time bound present in the condition. | HTML §06 |
| 4 | Every success criterion references a surfaceable proof (command, exit code, file state, screenshot path, URL). | HTML §02 |
| 5 | No third-person language ("Claude will…" → flag). | HTML §06 |
| 6 | No placeholders / TODOs / stubs in the goal body. | HTML §03 directive 6 |
| 7 | `SURFACE PROOF` directive (or equivalent) is present. | HTML §03 directive 10 |
| 8 | No parallel objectives bundled — single goal per session. | HTML §06 |

**Output:** markdown report with:
- Score: `<passing>/8`.
- Per-check verdict (✅ / ⚠️ / ❌) with offending excerpt quoted.
- For each ⚠️/❌, a **suggested rewrite of that line only** (surgical, not a full regen).
- Bottom line: ✅ ship it / ⚠️ fix recommended / ❌ do not run.

### Mode 3 — Decompose

**Trigger phrases:** "this goal is too big", "decompose this", "help me split this work", "where does each piece belong".

**Input:** freeform description of a large initiative.

**Output:** four-bucket allocation:

1. **`CLAUDE.md`** — always-true project facts (stack, conventions, working dir, env vars). Ready-to-paste markdown snippets. Skill never writes the file; user pastes.
2. **`/plan`** — high-stakes / multi-file / architectural work. One-paragraph `/plan` prompt.
3. **`/batch`** — parallelizable units (5–30 independent items). List of unit names + `/batch` invocation sketch.
4. **`/goal`** — focused, in-session work. Hand off to Mode 1: *"Generate the /goal block for the goal bucket? (y/n)"*.

**Output format:** single markdown table (bucket / what / proposed invocation), followed by the four ready-to-use blocks.

### Cross-mode reuse

- Modes 1 and 2 both read `references/evaluator_rules.md` (the visibility rules live in one place).
- Mode 3 ends with an optional hand-off to Mode 1.

## 4. Canonical template (`references/template.md`)

Adapted directly from the `/goal` mega-prompt HTML reference (§03). Three deliberate changes from the HTML:

1. **Slot syntax** uses `<angle brackets>` instead of `[brackets]` — `[brackets]` collide with shell globs and Markdown link syntax; `<>` is cleaner for substitution.
2. **Success criteria 4 and 5 are hardcoded** in the template (runtime output in transcript / proof visible above). User-supplied criteria fill items 1–3. Modes 1 can never forget the visibility criteria.
3. **Length budget published** as a sidebar comment kept outside the substituted block: "Typical filled length: 1,800–3,000 chars / cap: 4,000".

Otherwise byte-identical to the HTML reference — directive wording, section headers, ordering all preserved.

Full template:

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

## 5. File layout

```
goal-metaprompt/
├── README.md
├── LICENSE                                  ← MIT, © 2026 ReturnMyTime
├── CHANGELOG.md                             ← Keep-a-Changelog
├── .gitignore                               ← dist/, .DS_Store, __pycache__, *.pyc, .env
├── .github/workflows/release.yml            ← release-on-v* tag
├── scripts/build-zip.sh                     ← produces 2 zips + checksums.txt
├── installer/
│   ├── install.sh                           ← macOS/Linux, Claude Code
│   ├── install.ps1                          ← Windows, Claude Code
│   └── README-INSTALL.md
├── docs/
│   └── superpowers/
│       ├── specs/                           ← this file
│       └── plans/                           ← writing-plans output
├── assets/
│   └── readme-hero.png                      ← placeholder, user may replace
└── skill/
    ├── SKILL.md                             ← frontmatter + thin mode router
    ├── references/
    │   ├── template.md                      ← canonical mega-prompt skeleton
    │   ├── generate_mode.md                 ← Mode 1
    │   ├── audit_mode.md                    ← Mode 2
    │   ├── decompose_mode.md                ← Mode 3
    │   └── evaluator_rules.md               ← shared visibility rules
    └── examples/
        ├── generate_example.md
        ├── audit_example.md
        └── decompose_example.md
```

**Deviations from `ai-tools-assessment`:**
- No `skill/scripts/` (no Python; text-in/text-out).
- No `skill/core/` (no JSON schemas).
- No `skill/config/` (stateless).

## 6. Skill router (`skill/SKILL.md`)

Frontmatter:

```yaml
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
```

Body: three mode triggers, each pointing to `references/<mode>_mode.md`. No logic in `SKILL.md` itself.

## 7. Build & install

### `scripts/build-zip.sh`

Produces in `dist/`:
1. **`goal-metaprompt-<TAG>.zip`** — top-level folder `goal-metaprompt/` containing contents of `skill/`. Canonical Anthropic skill ZIP. Uploadable to Cowork directly.
2. **`goal-metaprompt-installer-<TAG>.zip`** — wraps artifact #1 plus `install.sh`, `install.ps1`, `README-INSTALL.md`.
3. **`checksums.txt`** — SHA-256 for both ZIPs.

Pre-build checks:
- `skill/SKILL.md` exists.
- Frontmatter `name: goal-metaprompt`.
- Exclude `__pycache__`, `*.pyc`, `.DS_Store`, `.gitkeep`, `.env`.

### `installer/install.sh` (macOS / Linux)

- Auto-detects `~/.claude/skills/` for Claude Code.
- Unzips `goal-metaprompt.zip` → `~/.claude/skills/goal-metaprompt/`.
- If existing install found, prompts to overwrite. **No user config to preserve** (stateless).
- `--target=PATH` override for non-standard installs.
- On success: prints "Open Claude and say: *'Help me write a /goal'*".

### `installer/install.ps1` (Windows)

Same behavior in PowerShell. Same `-Target` override.

### `installer/README-INSTALL.md`

Three sections: Claude Code (mac/linux), Claude Code (Windows), Claude Cowork (upload `goal-metaprompt.zip`).

### Install paths

- **Claude Code:** `./install.sh` → `~/.claude/skills/goal-metaprompt/`.
- **Claude Cowork (Desktop):** upload `goal-metaprompt.zip` via Settings → Skills → Upload.

## 8. GitHub setup

- Repo: `github.com/ReturnMyTime/goal-metaprompt` (public, MIT).
- `.github/workflows/release.yml`: triggers on `v*` tag push, runs `./scripts/build-zip.sh "$GITHUB_REF_NAME"`, extracts matching `## [vX.Y.Z]` section from `CHANGELOG.md` for release notes (awk pattern from ai-tools-assessment), publishes Release with three assets.
- `CHANGELOG.md`: seeded with `## [v0.1.0] – 2026-05-13` and "Initial release. Three modes: Generate, Audit, Decompose."
- `LICENSE`: standard MIT, "Copyright (c) 2026 ReturnMyTime".

Release flow: edit `CHANGELOG.md` → commit → `git tag v0.1.0` → `git push --tags` → CI builds → Release published.

## 9. README outline

- One-line description: "Build, audit, and decompose `/goal` mega-prompts for Claude Code."
- Install block: Mac/Linux (`./install.sh`), Windows (`install.ps1`), Cowork (upload `.zip`).
- "After install, say: *'Help me write a /goal for…'*"
- Three-mode section (Generate / Audit / Decompose), one example invocation each.
- "Why this exists" — 4-line summary of the evaluator-visibility rule, links to `code.claude.com/docs/en/goal`.
- File table (same shape as ai-tools-assessment).
- Troubleshooting (skill not detected, install path override).
- Privacy: "Runs entirely locally. No telemetry, no network calls."
- **Compatibility** line: pinned to Claude Code v2.1.139, verified 2026-05-13. Version bump required if Anthropic changes the `/goal` spec.

## 10. Testing strategy

Manual acceptance, no automated test framework:

1. **Build smoke test:** `./scripts/build-zip.sh v0.1.0` produces both ZIPs without errors; `unzip -l` shows expected top-level folders.
2. **Install smoke test (Code):** `./installer/install.sh` installs to `~/.claude/skills/goal-metaprompt/`; Claude Code recognizes skill on restart.
3. **Install smoke test (Cowork):** Upload `goal-metaprompt.zip` via Settings → Skills → Upload; skill appears in skill list.
4. **Mode 1 acceptance:** invoke "build a /goal for shipping a passing test suite to staging" → goal block printed, passes all 8 audit checks when re-fed through Mode 2.
5. **Mode 2 acceptance:** paste a deliberately broken goal (no turn-cap, vague proof) → all defects flagged with surgical rewrites.
6. **Mode 3 acceptance:** describe a multi-week initiative → four-bucket output with non-empty `/plan` and `/batch` blocks.

Worked examples for each mode ship in `skill/examples/`.

## 11. Risks & open items

- **Anthropic `/goal` spec drift.** The HTML reference and this spec are pinned to Claude Code v2.1.139 (2026-05-13). If `/goal` changes (new flags, different evaluator behavior, raised char limit), the skill needs a version bump. Mitigated by the **Compatibility** README line and an `evaluator_rules.md` that names its source URL and verification date.
- **Cowork skill upload UX may change.** The current Settings → Skills → Upload flow is the documented path on 2026-05-13; if it moves, `installer/README-INSTALL.md` and the main README need an edit.
- **No `claude -p` integration yet.** Mode 1's `.cmd` sibling file is a convenience; the user still runs it manually. Future enhancement could shell out, but out of scope for v0.1.0.

## 12. Out of scope (explicit)

- Goal *execution* (this skill writes prompts; it does not run them).
- Automated regression tests (manual acceptance only).
- Multi-language support (English only).
- Telemetry, analytics, or any network call beyond what Claude itself does.
- A web UI or marketing site.
