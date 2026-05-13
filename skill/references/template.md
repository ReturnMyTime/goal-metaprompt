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
