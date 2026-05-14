# goal-metaprompt v0.2 — Design Spec

- **Date:** 2026-05-14
- **Target version:** v0.2.0 (minor bump from v0.1.0)
- **Repo:** `github.com/ReturnMyTime/goal-metaprompt`
- **Authoritative source for `/goal` semantics:** `https://code.claude.com/docs/en/goal` (verified 2026-05-14, Claude Code v2.1.139)
- **Authoritative source for Superpowers semantics:** the installed `superpowers:*` skills at the time of implementation. Documented skills used: `brainstorming`, `writing-plans`, `subagent-driven-development`.

## 1. Purpose & motivation

v0.1.0 ships a standalone skill that produces an evaluator-safe `/goal` mega-prompt. It works, but three limitations are blocking the next step of usefulness:

1. **No staged Research → Design → Implementation flow.** v0.1.0 jumps from "what do you want done?" straight to filling the template. There is no exploratory phase where Claude understands the codebase or produces a checked-in plan that `/goal` can verify against.
2. **Decompose mode is orphaned.** It emits `/plan` and `/batch` prompts that were inferred from a third-party HTML reference, not from Anthropic docs. Superpowers actually owns the real autonomous-execution workflow.
3. **The mega-prompt re-litigates discipline.** The 10 Operating Directives ("PLAN FIRST", "SELF-VERIFY", etc.) duplicate what Superpowers' `subagent-driven-development` skill already enforces when the user has Superpowers installed.

`/goal` is autonomous execution. Superpowers is the autonomous-execution framework. The two should compose. v0.2 makes that composition explicit.

## 2. Scope

**In scope:**
- Soft-detect Superpowers at runtime. Two paths: **powered** (Superpowers present) and **standalone** (no Superpowers).
- Collapse three modes to two: **Build** and **Audit**.
- Build mode walks three optional stages: **Research → Design → Wrap**.
- A second template variant — the **plan-pointer** `/goal` — that references a Superpowers plan file instead of inlining task detail.
- Audit gains a 9th check verifying plan-pointer integrity for powered goals.
- Backward-compatible mode triggers (old phrases still work).
- One-shot offer to install Superpowers when missing.

**Out of scope (v0.2):**
- Auto-running `/goal` itself. The skill still produces the prompt; the user invokes.
- Multi-language plans (English only).
- Integrations beyond `superpowers:brainstorming`, `superpowers:writing-plans`, `superpowers:subagent-driven-development`.
- A web UI, telemetry, or any network call beyond the optional Superpowers install command.

## 3. File layout

```
skill/
├── SKILL.md                                 # thin router, two modes
├── references/
│   ├── build_mode.md                        # unified Build (both paths, three stages)
│   ├── audit_mode.md                        # Audit with check #9
│   ├── template.md                          # BOTH variants in one file (POWERED + STANDALONE)
│   ├── evaluator_rules.md                   # eight checks + new check #9
│   └── superpowers_bridge.md                # detection, install offer, handoff phrases
└── examples/
    ├── powered_example.md                   # worked example WITH Superpowers
    └── standalone_example.md                # worked example WITHOUT
```

**Removed from v0.1.0:**
- `skill/references/generate_mode.md` (merged into `build_mode.md`)
- `skill/references/decompose_mode.md` (triage logic now ~15 lines inside `build_mode.md` Stage 0)
- `skill/examples/{generate,audit,decompose}_example.md` (consolidated to two examples)

**Net:** 9 files → 7 files. Estimated ~500 lines vs 738 in v0.1.0.

## 4. Superpowers detection & install offer

`references/superpowers_bridge.md` carries the detection logic, install command, and handoff phrases. Both Build and Audit modes read it.

### Detection order (first match wins)

1. Read `./.goal-metaprompt.state` in cwd. If it contains `superpowers=yes` or `superpowers=skip` → use that.
2. Check `~/.claude/plugins/cache/claude-plugins-official/superpowers/` exists.
3. Check `~/.claude/plugins/superpowers/` exists.
4. Check `~/.claude/skills/superpowers/` exists.
5. Check whether `superpowers:brainstorming` is listed in the current session's available skills.

If any of 2–5 hits → **powered path**. Silently write `superpowers=yes` to `./.goal-metaprompt.state`. No user prompt.

If none hit → ask the user **once**:

> "I don't see Superpowers installed locally. With it, I can give you a research-design-implement pipeline that produces a much tighter `/goal`. Three options:
> 1. Install it for me (I'll run the install command)
> 2. I'll install it myself (here's the link)
> 3. Skip — just use the standalone path
>
> Pick 1, 2, or 3."

### Answer handling

- **1 → install for me.** Run the documented Superpowers install command. As of the v0.1.0 session's environment, that path is `claude /plugin install superpowers@claude-plugins-official`. **Implementation note:** verify against the live plugin marketplace at the time of building v0.2. If install succeeds → write `superpowers=yes`, continue on powered path. If install fails → print the error verbatim and fall back to standalone for this session only (do not write the state file).
- **2 → I'll install myself.** Print the install instructions URL (`https://github.com/anthropics/superpowers`, or the current canonical link verified at implementation time) and a "re-run this skill after installing" message. Do NOT write the state file.
- **3 → skip.** Write `superpowers=skip` to `./.goal-metaprompt.state`. Standalone path for this and all future invocations in this cwd. To override, the user deletes the file or says "re-detect Superpowers".

### State file format (`./.goal-metaprompt.state`)

```
# Created by goal-metaprompt v0.2.0 on YYYY-MM-DD
superpowers=yes|skip
```

Single key-value line. Skill prints a one-line hint suggesting `echo .goal-metaprompt.state >> .gitignore`.

### Handoff phrases

When invoking Superpowers skills mid-flow, the skill announces:

- Research stage → "I'm using superpowers:brainstorming to explore intent."
- Design stage → "I'm using superpowers:writing-plans to produce the plan."
- Wrap stage → no Superpowers handoff; this skill produces the `/goal` block itself.

If Anthropic renames any of the three Superpowers skills referenced above, the skill needs a version bump and updates to `superpowers_bridge.md`.

## 5. SKILL.md — router

Frontmatter:

```yaml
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
```

Body: two mode triggers, each pointing to `references/<mode>_mode.md`. Trigger phrases include both old (v0.1.0) and new (v0.2) phrasing for backward compatibility:

- **Build mode** triggers: "build a /goal", "write a goal mega-prompt", "draft a /goal", "generate a /goal" (legacy), "decompose this" / "split this" (legacy — routes to Build Stage 0 triage), "wrap my plan as /goal".
- **Audit mode** triggers: "audit this /goal", "is this goal evaluator-safe", "check this mega-prompt", "review my /goal before I run it".

No logic in `SKILL.md` itself — pure router.

## 6. Build mode (`references/build_mode.md`)

Single file describes both paths. Branching happens at Stage 1 based on the detection result from `superpowers_bridge.md`.

### Stage 0 — Triage (always runs, ~15 lines)

After reading the user's initial ask, classify:

| Signal | Action |
|---|---|
| Single, focused, completable in one session (e.g. "ship branch X to staging") | Continue to Stage 1 as a normal Build. |
| Bundles 2+ parallel objectives ("ship X AND migrate Y") | Output the bucket list (`CLAUDE.md` / `/plan` / Superpowers plan / `/goal` for powered; CLAUDE.md / spec / goal for standalone), recommend running Build once per bucket, **stop here unless user says continue**. |
| Already-large initiative the user labels as "too big" | Same as bundle case. |
| Vague "make X better" with no measurable end state | Surface the gap, ask for a concrete completion condition before proceeding. |

This is the only surviving residue of v0.1.0's Decompose mode.

### Stage 1 — Research (optional)

Ask: *"Want to research first, or skip straight to design?"*

Default: research for codebases the skill hasn't seen this session; skip when the user's initial message already names a concrete completion condition.

- **Powered path:** invoke `superpowers:brainstorming`. Brainstorm output (typically a committed spec file under `docs/superpowers/specs/`) becomes Stage 2's input.
- **Standalone path:** ask 3 quick questions (project, current state, off-limits items). Save answers as an in-memory `context` blob; no file written.

### Stage 2 — Design (optional)

Ask: *"Generate a fresh plan, point at an existing plan file, or write a quick spec inline?"*

- **Powered path, fresh plan:** invoke `superpowers:writing-plans`. Plan lands at `docs/superpowers/plans/YYYY-MM-DD-<slug>.md` (Superpowers' default location).
- **Powered path, existing plan:** ask for the path. Verify file exists and contains the standard Superpowers header (`REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development`). If missing or malformed → fall back to "generate fresh plan."
- **Standalone path:** offer an inline-spec prompt with 5 fields — condition, proof, success criteria, constraints, turn cap. Optionally save to `./docs/specs/<slug>.md` (skipped if no writeable cwd).

**Skipping Stage 2:**
- On the **powered path**, Stage 2 cannot be skipped without naming a plan path — the powered template requires `<PLAN_PATH>`. If the user says "skip design", the skill asks "do you already have a plan file? if yes, paste the path; if no, I'll generate one." This is a soft requirement, not a re-mandate of Stage 2.
- On the **standalone path**, Stage 2 may be skipped. Stage 3 then collects only the minimum-required slots inline (condition, proof, turn cap); the remaining template slots get conservative defaults (`Project: <not specified>`, `Stack: <not specified>`, etc.). The audit still runs and will flag any ⚠️ on missing-but-required slots.

### Stage 3 — Wrap (mandatory)

The only stage that always runs. Produces the `/goal` block.

- **Powered path:** assemble the **plan-pointer variant** from `references/template.md` (Section 7 below). Condition cites the plan path; proof method is "all checkboxes in `<plan path>` are `- [x]`, all task verification commands exit 0." Success criteria mirror the plan's done-criteria. Typical filled length: 600–900 chars.
- **Standalone path:** assemble the **standalone variant** (byte-identical to v0.1.0's template). Typical filled length: 1,800–3,000 chars.

Both paths converge on the same output protocol:

1. Print the `/goal` block inline (fenced ` ```text `).
2. Print `Length: <n> / 4,000 chars.`
3. Print the run hint, branching on path:
   - Powered: `Run with: /goal <paste> — Claude will follow superpowers:subagent-driven-development to drive the plan.`
   - Standalone: `Run with: /goal <paste> — Claude executes end-to-end against the criteria inline.`
4. Offer save to `./goals/<date>-<slug>.md` plus `.cmd` sibling. CWD fallback per v0.1.0 — if no writeable cwd is detected, skip the save offer and tell the user the goal is inline-only.

### What Build does NOT do (unchanged from v0.1.0)

- Does not execute the goal.
- Does not call `claude -p`.
- Does not modify `CLAUDE.md`. (Stage 0 *suggests* CLAUDE.md content during triage; user pastes.)
- Does not write outside `./goals/`, `./docs/superpowers/specs/`, `./docs/superpowers/plans/`, and `./.goal-metaprompt.state`.

## 7. Template (`references/template.md`) — both variants in one file

One file. Two clearly-fenced sections.

### Variant A: POWERED (~700 chars filled)

```
/goal Execute the implementation plan at <PLAN_PATH> to completion using superpowers:subagent-driven-development. Done when (1) every `- [ ]` checkbox in that file is `- [x]`, (2) all task-level verification commands listed in the plan exit 0 with output printed to transcript, and (3) `git status` reports a clean working tree on the current branch. Or stop after <N> turns.

— PROOF METHOD (surface to transcript) —
· `grep -c "^- \[ \]" <PLAN_PATH>` prints `0`
· Each task's "Run:" command, run in order, exits 0 with output captured
· `git status --porcelain` prints empty

— PLAN POINTER —
· Path: <PLAN_PATH>
· Spec:  <SPEC_PATH> (if produced in Stage 1)
· Branch: <current branch>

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

Slots: `<PLAN_PATH>`, `<SPEC_PATH>` (optional — render the line only if a spec exists), `<current branch>`, `<N>` (turn cap, default 50).

Quality bar, Context, Audience sections are intentionally absent — they live in the plan and spec on disk.

### Variant B: STANDALONE (byte-identical to v0.1.0)

The full v0.1.0 template, unchanged. All 13 slots, 10 Operating Directives, 5 Success Criteria with #4 and #5 hardcoded, Quality Bar, Final Deliverable.

### Trimming priority

A single trimming-priority list at the bottom of `template.md`, scoped to the standalone variant (the powered variant rarely triggers trimming since it's 700–900 chars typical, well under 4,000). Same priority list as v0.1.0.

## 8. Audit mode (`references/audit_mode.md`)

Eight checks from v0.1.0 carry over byte-identical. One new check.

### Check #9 — Plan-pointer integrity (powered goals only)

Trigger heuristic: condition contains `docs/superpowers/plans/` or `.md` plus an "execute plan" / "all checkboxes" phrase. If triggered, run four sub-checks:

| Sub-check | Pass condition |
|---|---|
| 9a. Path resolvable | The plan file exists from cwd. |
| 9b. Standard header | First 5 lines contain `REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development` (or `executing-plans`). |
| 9c. Has tasks | `grep -c "^### Task " <path>` ≥ 1. |
| 9d. Has checkboxes | `grep -c "^- \[ \]" <path>` ≥ 1. |

Verdicts:
- All four pass → ✅.
- 9a or 9b fails → ❌ (goal will fail immediately; refuse to ship).
- 9c or 9d fails → ⚠️ (goal trivially "succeeds" without doing anything).

For standalone goals (no plan pointer in the condition), check 9 is skipped. Audit report says `<N>/8 checks passing` exactly like v0.1.0.

### Score thresholds

| Variant | Score | Verdict |
|---|---|---|
| Powered | 9/9 | ✅ Ship it |
| Powered | 6–8 / 9 | ⚠️ Fix recommended |
| Powered | 0–5 / 9 | ❌ Do not run |
| Standalone | 8/8 | ✅ Ship it |
| Standalone | 5–7 / 8 | ⚠️ Fix recommended |
| Standalone | 0–4 / 8 | ❌ Do not run |

### Surgical rewrites for check 9

- 9a fail → "Plan file not found at `<path>`. Either correct the path in the /goal condition or regenerate the plan with Build mode."
- 9b fail → "Plan is missing the standard agentic header. Run Build mode Stage 2 to regenerate."
- 9c/9d fail → "Plan has no executable tasks. Run Build mode Stage 2 to regenerate."

### Re-audit loop

Unchanged from v0.1.0. After the report, ask: *"Apply the suggested rewrites and re-audit? (y/n)"* For check 9 failures, "apply" recommends running Build mode rather than an inline edit.

## 9. evaluator_rules.md — updated

Adds an eighth section "### 9. Plan-pointer integrity (powered variant only)" with the four sub-checks above. Adds a surgical rewrite table row for each sub-check. Verification date in the file header updates to 2026-05-14.

## 10. Examples (`skill/examples/`)

Two example files, each a complete worked transcript:

- `powered_example.md` — user invokes Build for "ship the auth refactor to staging." Superpowers detected. Stage 1 brainstorming session produces `docs/superpowers/specs/2026-05-14-auth-refactor-design.md`. Stage 2 writing-plans produces `docs/superpowers/plans/2026-05-14-auth-refactor.md` with 7 tasks. Stage 3 emits the powered `/goal` block, ~720 chars, pointing at the plan.
- `standalone_example.md` — same user request but no Superpowers. Stage 1 asks 3 quick context questions. Stage 2 inline spec, 5 fields. Stage 3 emits the standalone `/goal` block, ~2,300 chars. Identical UX to v0.1.0 but with a clearer staging story.

Each example file is ≤ 120 lines.

## 11. Backward compatibility

- v0.1.0 users who type "Generate a /goal for X" route to Build mode. Same outcome they'd have gotten in v0.1.0, fewer questions.
- v0.1.0 users who type "Audit this /goal: [paste]" route to Audit mode. If the pasted goal is standalone, exactly v0.1.0 behavior. If somehow it's a powered goal, check 9 also runs.
- v0.1.0 users who type "Decompose this" route to Build mode entering at Stage 0 triage with bundled-objectives logic.
- No SKILL.md path changes; install paths and Cowork upload behavior unchanged.

## 12. Release & migration

**Version:** v0.2.0 (minor — adds powered path, doesn't break standalone).

**File changes:**
- New: `skill/references/build_mode.md`, `skill/references/superpowers_bridge.md`, `skill/examples/powered_example.md`, `skill/examples/standalone_example.md`.
- Edited: `skill/SKILL.md`, `skill/references/template.md`, `skill/references/evaluator_rules.md`, `skill/references/audit_mode.md`, `README.md`, `CHANGELOG.md`.
- Deleted: `skill/references/generate_mode.md`, `skill/references/decompose_mode.md`, `skill/examples/{generate,audit,decompose}_example.md`.

**README:** modes section rewritten (Build + Audit), Compatibility line updated to `v2.1.139, verified 2026-05-14; v0.2.0 adds Superpowers integration.` Compatibility section notes the three Superpowers skills used and the install command.

**CHANGELOG:** new `## [v0.2.0] – 2026-05-14` section. Subsections: Added (powered path, plan-pointer template, Stage 0 triage, check #9, Superpowers install offer), Changed (modes collapsed 3→2, template now has two variants, file layout simplified), Removed (Decompose mode as separate entry; three v0.1.0 example files). v0.1.0 entry preserved.

**Build/release plumbing unchanged:** `scripts/build-zip.sh`, `installer/install.sh`, `installer/install.ps1`, `installer/README-INSTALL.md`, `.github/workflows/release.yml` all stay byte-identical. The build script's frontmatter check (`name: goal-metaprompt`) still passes.

**Release flow:**
1. Implement v0.2 on a branch.
2. Smoke test powered path end-to-end inside this very repo (Superpowers is already installed).
3. Smoke test standalone path in a Cowork-shaped sandbox (`.goal-metaprompt.state` containing `superpowers=skip`).
4. Build artifacts via `./scripts/build-zip.sh v0.2.0` and confirm both zips include the new file layout.
5. Bump CHANGELOG, merge to main, tag `v0.2.0`, push tags. CI publishes Release.

## 13. Testing strategy

Manual acceptance, no automated test framework (matches v0.1.0):

1. **Build powered path:** invoke "Build a /goal for [task]" with Superpowers installed. Verify (a) brainstorming runs and produces a spec, (b) writing-plans runs and produces a plan, (c) the emitted `/goal` block references the plan and passes Audit at 9/9.
2. **Build standalone path:** invoke same with `superpowers=skip` in state file. Verify the inline 5-field interview runs, the emitted `/goal` block is standalone, and Audit passes at 8/8.
3. **Build with bundled objectives:** invoke "Build a /goal that ships X AND migrates Y" → Stage 0 triage outputs the bucket list and stops.
4. **Audit standalone goal:** paste a v0.1.0-style goal → 8/8 audit report exactly like v0.1.0.
5. **Audit powered goal with broken plan path:** paste a powered goal pointing at a missing file → check 9a fails with ❌ verdict.
6. **Install offer:** in a fresh sandbox without Superpowers, run Build. Confirm the three-option prompt appears once, state file is written on "skip", and re-running Build does not re-prompt.

## 14. Risks & open items

- **Superpowers install command stability.** The exact command (`claude /plugin install superpowers@claude-plugins-official` as of 2026-05-13) may change. The implementation needs to verify against the live plugin marketplace at build time and document the verified command in `superpowers_bridge.md` with a verification date.
- **Superpowers skill rename.** If Anthropic renames `brainstorming`, `writing-plans`, or `subagent-driven-development`, the bridge file and powered template need a coordinated update. Mitigation: the `superpowers_bridge.md` file names its source skill IDs explicitly and includes a verification date.
- **Plan file path drift.** `docs/superpowers/plans/` is Superpowers' current default. If the user has overridden it via Superpowers config, the powered `/goal`'s plan-pointer will still work (it captures the absolute path emitted by writing-plans), but the audit's check 9 needs the same path to verify. Mitigation: audit reads the path directly from the goal's "Path:" line in the PLAN POINTER section, not from a default location.

## 15. Out of scope (explicit)

- Goal execution (skill still produces prompts; user invokes).
- Automated regression tests (manual acceptance only).
- Multi-language support.
- Telemetry, analytics, network calls beyond the Superpowers install command.
- Integrations with non-Superpowers skill frameworks.
