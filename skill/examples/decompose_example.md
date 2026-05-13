# Worked Example — Mode 3: Decompose

## User invocation

> "We're migrating our React app from class components to hooks. There are 47 components in `src/components/`. The stack is React 18, Vite, Vitest. We need to update the eslint config to enforce hooks-only, run a codemod across all components, fix the ~12 components that have stateful logic the codemod can't handle, and update the storybook setup to use the new patterns. Don't touch `src/legacy/`. CI must stay green throughout."

## Decomposition

```markdown
# Decomposition Plan

| Bucket | What lives here | Proposed invocation |
|---|---|---|
| `CLAUDE.md` | Stack (React 18 + Vite + Vitest), hooks-only convention, `src/legacy/` off-limits | (paste contents below) |
| `/plan` | Overall migration strategy + storybook rework | `/plan migrate React class components to hooks across `src/components/`, including eslint enforcement and storybook updates. Output a numbered plan with file-level granularity.` |
| `/batch` | 47 component codemod runs | `/batch src/components/**/*.tsx` |
| `/goal` | Fix the 12 stateful components the codemod can't handle | `/goal Refactor the 12 components in `src/components/` that the codemod flagged as manual-only … (see block below)` |
```

## Ready-to-paste blocks

### CLAUDE.md

```markdown
## Stack
- React 18
- Vite
- Vitest
- TypeScript

## Conventions
- All new components are function components with hooks. No new class components.
- `src/legacy/` is off-limits to migration work — code there stays class-based.

## CI
- CI must stay green throughout the migration. Run `npm test && npm run lint` before each commit.
```

### `/plan`

```
/plan Migrate React class components to hooks across src/components/ (47 components). Include eslint config update to enforce hooks-only on new code, storybook setup updates for new patterns, and a list of components requiring manual intervention. Do not touch src/legacy/. Output a numbered plan with file-level granularity and CI-green checkpoints.
```

### `/batch`

```
/batch src/components/**/*.tsx
For each component file:
  - Run the codemod: `npx react-codemod class-to-function-component <file>`
  - Run `npm test -- <file>` and capture output
  - If tests pass, commit. If they fail, mark the component as manual-only and skip.
  - Verify: `git status` shows only the codemodded file changed
```

### `/goal` (preview)

```
Refactor the 12 manual-only components flagged by the codemod batch run. Each must compile, `npm test -- <file>` exits 0, and `npm run lint -- <file>` exits 0. Or stop after 30 turns.
```

> Generate the full `/goal` mega-prompt for the goal bucket? (y/n)

---

- **Never auto-write `CLAUDE.md`.** Review the snippets above and paste them yourself.
- **Run `/plan` before `/goal`** for high-stakes work — `/goal` then drives execution against the reviewed plan.
- **Use `/batch` only when units are truly independent.** Sequential dependencies still belong in a single `/goal`.
