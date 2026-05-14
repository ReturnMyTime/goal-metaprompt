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
