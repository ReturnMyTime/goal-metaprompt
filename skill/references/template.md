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
