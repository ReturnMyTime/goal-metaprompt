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
