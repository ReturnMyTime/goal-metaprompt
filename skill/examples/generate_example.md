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
