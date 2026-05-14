# Evaluator-Visibility Rules

The `/goal` evaluator is a small fast model (default Haiku) with **no tool access**. It can only judge completion from what Claude has surfaced in the transcript. These eight checks define an evaluator-safe goal.

Source: `https://code.claude.com/docs/en/goal` (verified 2026-05-14, Claude Code v2.1.139).

Modes 1 and 2 both apply these checks: Mode 1 as a validation pass before returning a generated goal; Mode 2 as the canonical audit.

---

## The eight checks

### 1. Length — condition ≤ 4,000 characters

The `/goal` condition has a hard cap of 4,000 characters. Count from the start of the condition line through the end of the prompt block. Report exact count.

### 2. Imperative first line

The first line is a directive, not a description. Setting a `/goal` starts a turn immediately with the condition as the prompt — so it must read as instructions to Claude.

- ✅ "Ship the auth refactor to staging — `curl https://staging/health` returns 200 — or stop after 25 turns."
- ❌ "This goal is about Claude shipping the auth refactor."

### 3. Turn or time bound in the condition

The condition must end with a runaway-safe bound. Without one, only Ctrl+C or `/goal clear` stops it.

Acceptable bounds:
- "…or stop after N turns" (N typically 10–50)
- "…or stop after N minutes"
- "…or stop when [explicit hard stop condition]"

### 4. Every success criterion is surfaceable

Each numbered Success Criterion must reference an artifact the evaluator can read in the transcript: a command + exit code, a `git status` line, a screenshot path, a deployed URL.

Bad: "Tests pass and the build is clean."
Good: "`npm test` exits 0 with all suites green; `npm run lint` exits 0; both outputs printed in this conversation."

### 5. No third-person language

"Claude will…" / "The assistant should…" / "Once Claude has…" — all wrong. Write as imperatives addressed to the agent.

### 6. No placeholders or TODOs in the goal body

No `<TODO>`, no `[fill in later]`, no `# stub`. The goal body is the directive — placeholders mean Claude is being told to do something underspecified.

### 7. `SURFACE PROOF` directive (or equivalent) present

The goal must explicitly remind Claude to print proof. Look for `SURFACE PROOF`, `print to transcript`, `surface to transcript`, or equivalent imperative.

### 8. Single objective per goal

Only one goal per session. Detect bundled parallel objectives (e.g., "ship the auth refactor AND migrate the payments service"). When detected, recommend `/batch` instead.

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

---

## Surgical rewrite patterns

When a check fails, suggest the smallest possible fix — not a full regen.

| Failure | Surgical rewrite |
|---|---|
| Missing turn bound | Append ` or stop after 25 turns.` to the condition. |
| Vague proof ("tests pass") | Replace with `\`<test command>\` exits 0, output printed to transcript`. |
| Third-person voice | Rewrite as imperative ("Claude will build X" → "Build X"). |
| Placeholder in body | Either fill the placeholder with a concrete value or ask the user for it. |
| Missing SURFACE PROOF | Append directive #10 from the template. |
| Bundled objectives | Recommend `/batch` and offer to decompose via Mode 3. |
| Over 4,000 chars | Apply the trimming priority in `references/template.md`. |
| Plan path not found (9a) | Plan file not found at `<path>`. Either correct the path in the /goal condition or regenerate the plan with Build mode. |
| Plan missing agentic header (9b) | Plan is missing the standard agentic header. Run Build mode Stage 2 to regenerate. |
| Plan has no executable tasks (9c/9d) | Plan has no executable tasks. Run Build mode Stage 2 to regenerate. |
