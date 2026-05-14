# Mode 2: Audit

Review an existing `/goal` block for evaluator-safety. Output a scored report with surgical rewrites for each failing check.

## Inputs

Either:
- A pasted `/goal` block in the user's message, or
- A path to a file (e.g., `./goals/2026-05-14-auth-refactor.md`) — read the file and treat its contents as the goal block.

## Required reads

- `references/evaluator_rules.md` — checks 1–8, plus optional check #9 for powered goals.
- `references/template.md` — for the trimming priority if length is over the cap.

## Flow

### Step 1: Acknowledge and locate

Confirm what you're auditing. If a file path was given, read it and quote the first line of the goal back to the user.

### Step 2: Detect variant

Inspect the goal body:
- If the condition mentions `docs/superpowers/plans/` or the phrase "execute plan ... all checkboxes" → **powered variant**. Run all 9 checks.
- Otherwise → **standalone variant**. Run checks 1–8 only.

### Step 3: Run the checks

Apply each check from `references/evaluator_rules.md`. For every check, record:

- **Verdict:** ✅ pass / ⚠️ warning / ❌ fail.
- **Evidence:** the exact excerpt from the goal that triggered the verdict (or "absent" if missing).
- **Surgical rewrite:** the smallest possible edit that flips the verdict to ✅. Use the rewrite patterns table at the bottom of `evaluator_rules.md`.

### Step 4: Render the report

Output structure:

```markdown
# /goal Audit Report

**Variant:** powered | standalone
**Score:** <N>/<TOTAL> checks passing.   (TOTAL is 9 for powered, 8 for standalone)
**Verdict:** ✅ Ship it. / ⚠️ Fix recommended. / ❌ Do not run.

---

## 1. Length
- **Verdict:** ✅ / ⚠️ / ❌
- **Length:** <exact count> / 4,000 chars.
- **Evidence:** <if over, quote the section that pushed it over>
- **Rewrite:** <if needed>

[...checks 2 through 8...]

## 9. Plan-pointer integrity (powered only — omit section entirely for standalone)
- **9a Path resolvable:** ✅/❌ — `<path>` <found / not found>
- **9b Standard header:** ✅/❌
- **9c Has tasks:** ✅/❌ — `<count>` task headers
- **9d Has checkboxes:** ✅/❌ — `<count>` unchecked checkboxes
- **Overall verdict:** ✅ / ⚠️ / ❌
- **Rewrite:** <if needed>
```

### Step 5: Verdict thresholds

| Variant | Score | Verdict |
|---|---|---|
| Powered | 9/9 | ✅ Ship it |
| Powered | 6–8 / 9 | ⚠️ Fix recommended |
| Powered | 0–5 / 9 | ❌ Do not run |
| Standalone | 8/8 | ✅ Ship it |
| Standalone | 5–7 / 8 | ⚠️ Fix recommended |
| Standalone | 0–4 / 8 | ❌ Do not run |

### Step 6: Offer next step

After the report, ask:

> Want me to apply the suggested rewrites and re-audit? (y/n)

If yes:
- For checks 1–8: apply the rewrite inline and re-run Steps 3–5.
- For check 9 failures (9a/9b/9c/9d): the rewrites recommend re-running Build mode Stage 2, not an inline edit. Tell the user, then end.

Repeat until the score reaches the max for the variant or no more rewrites apply.

## What this mode does NOT do

- Does not regenerate the goal from scratch (use Build mode if the user wants a full rebuild).
- Does not execute the goal.
- Does not save to disk unless the user explicitly asks (`save the audited goal to ./goals/<slug>.md`).
