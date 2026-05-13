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
