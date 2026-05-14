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
