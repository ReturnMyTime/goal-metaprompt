# Mode 2: Audit

Review an existing `/goal` block for evaluator-safety. Output a scored report with surgical rewrites for each failing check.

## Inputs

Either:
- A pasted `/goal` block in the user's message, or
- A path to a file (e.g., `./goals/2026-05-13-auth-refactor.md`) — read the file and treat its contents as the goal block.

## Required reads

- `references/evaluator_rules.md` — the eight checks live here.
- `references/template.md` — for the trimming priority if the user wants help with length.

## Flow

### Step 1: Acknowledge and locate

Confirm what you're auditing. If a file path was given, read it and quote the first line of the goal back to the user so they see the same input you have.

### Step 2: Run the eight checks

Apply each check from `references/evaluator_rules.md`. For every check, record:

- **Verdict:** ✅ pass / ⚠️ warning / ❌ fail.
- **Evidence:** the exact excerpt from the goal that triggered the verdict (or "absent" if missing).
- **Surgical rewrite:** the smallest possible edit that flips the verdict to ✅. Use the rewrite patterns table at the bottom of `evaluator_rules.md`.

### Step 3: Render the report

Output in this exact structure:

```markdown
# /goal Audit Report

**Score:** <N>/8 checks passing.
**Verdict:** ✅ Ship it. / ⚠️ Fix recommended. / ❌ Do not run.

---

## 1. Length

- **Verdict:** ✅ / ⚠️ / ❌
- **Length:** <exact count> / 4,000 chars.
- **Evidence:** <if over, quote the section that pushed it over>
- **Rewrite:** <if needed, name which trim level to apply>

## 2. Imperative first line

- **Verdict:** ✅ / ⚠️ / ❌
- **Evidence:** "<first line of goal>"
- **Rewrite:** <if needed, the corrected first line>

[…repeat for checks 3 through 8…]
```

### Step 4: Verdict thresholds

- `8/8`: ✅ Ship it.
- `5–7 / 8`: ⚠️ Fix recommended. Apply the rewrites before running.
- `0–4 / 8`: ❌ Do not run. Too many evaluator-blind criteria — the goal will loop without converging.

### Step 5: Offer next step

After the report, ask:

> "Want me to apply the suggested rewrites and re-audit? (y/n)"

If yes: apply each rewrite in order, then re-run Step 2. Stop when the score reaches 8/8 or no more rewrites apply.

## What this mode does NOT do

- Does not regenerate the goal from scratch (use Mode 1 if the user wants a full rebuild).
- Does not execute the goal.
- Does not save to disk unless the user explicitly asks ("save the audited goal to ./goals/<slug>.md").
