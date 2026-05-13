# Worked Example — Mode 2: Audit

## User invocation

> "Audit this /goal:
>
> /goal Make sure everything works and the tests pass."

## Audit report

```markdown
# /goal Audit Report

**Score:** 2/8 checks passing.
**Verdict:** ❌ Do not run.

---

## 1. Length

- **Verdict:** ✅
- **Length:** 51 / 4,000 chars.

## 2. Imperative first line

- **Verdict:** ✅
- **Evidence:** "Make sure everything works and the tests pass."

## 3. Turn or time bound

- **Verdict:** ❌
- **Evidence:** absent.
- **Rewrite:** Append `or stop after 25 turns.` → "Make sure everything works and the tests pass, or stop after 25 turns."

## 4. Surfaceable proof

- **Verdict:** ❌
- **Evidence:** "everything works" is unverifiable; "the tests pass" has no command.
- **Rewrite:** Replace with `\`npm test\` exits 0 and \`npm run lint\` exits 0 — both outputs printed to transcript.`

## 5. Third-person voice

- **Verdict:** ✅
- **Evidence:** No "Claude will…" phrasing.

## 6. No placeholders

- **Verdict:** ❌
- **Evidence:** "everything works" is a hidden placeholder — there's no spec for what "works" means.
- **Rewrite:** Define the proof method explicitly (see check 4).

## 7. SURFACE PROOF directive

- **Verdict:** ❌
- **Evidence:** absent. No Operating Directives section.
- **Rewrite:** Append the full Operating Directives block from `references/template.md`, especially directive 10.

## 8. Single objective

- **Verdict:** ❌
- **Evidence:** "everything works AND the tests pass" — two implicit objectives ("everything" is open-ended).
- **Rewrite:** Replace "everything works" with a single concrete deliverable (e.g., "ship branch X to staging").

---

Want me to apply the suggested rewrites and re-audit? (y/n)
```
