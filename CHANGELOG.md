# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [v0.2.0] – 2026-05-14

### Added

- **Superpowers integration.** Build mode detects `superpowers:*` skills at runtime. When present, lifts Research and Design into `superpowers:brainstorming` and `superpowers:writing-plans` and emits a short plan-pointer `/goal`.
- **Plan-pointer `/goal` template variant** (~700 chars filled). Points at a checked-in plan file; relies on `superpowers:subagent-driven-development` for task-level discipline.
- **Three-stage Build pipeline:** Research → Design → Wrap. First two stages are optional.
- **Stage 0 triage** inside Build mode. Detects bundled objectives, "too big" initiatives, or vague asks. Replaces v0.1.0's Decompose mode.
- **Audit check #9** (powered goals only). Verifies the referenced plan file exists, has the standard agentic header, has tasks, and has at least one unchecked checkbox.
- **Install-Superpowers offer.** When Superpowers isn't detected, the skill offers to install it (one command), point at install instructions, or proceed standalone.
- **State file** `./.goal-metaprompt.state` remembers the user's Superpowers preference per-cwd.
- New worked examples: `examples/powered_example.md`, `examples/standalone_example.md`.

### Changed

- **Modes:** 3 → 2. Generate folds into Build; Decompose folds into Build Stage 0 triage.
- **Template:** single file with two variants (POWERED + STANDALONE). STANDALONE is byte-identical to v0.1.0.
- **Audit scoring:** 8 checks for standalone goals (unchanged), 9 checks for powered goals.
- **File layout:** 9 files → 7 files. ~738 lines → ~500 lines.
- **README:** rewritten to describe the two-mode shape, the Superpowers section, and the new troubleshooting entries.
- **Compatibility verification date:** 2026-05-13 → 2026-05-14.

### Removed

- `skill/references/generate_mode.md` (merged into `build_mode.md`).
- `skill/references/decompose_mode.md` (replaced by Stage 0 triage inside `build_mode.md`).
- `skill/examples/{generate,audit,decompose}_example.md` (consolidated to two new examples).

### Backward compatibility

- All v0.1.0 trigger phrases still route correctly: "Generate a /goal" → Build, "Decompose this" → Build Stage 0, "Audit this /goal" → Audit.
- Standalone-path users get exactly v0.1.0's `/goal` output (template variant B is byte-identical).
- No build/install pipeline changes. Cowork upload path unchanged.

## [v0.1.0] – 2026-05-13

### Added

- Initial release.
- Mode 1: Generate — hybrid one-shot + targeted interview that produces an evaluator-safe `/goal` mega-prompt.
- Mode 2: Audit — eight-check evaluator-safety review of an existing `/goal` block.
- Mode 3: Decompose — split a large initiative into `CLAUDE.md` / `/plan` / `/batch` / `/goal` buckets.
- Installer bundle for Claude Code (macOS / Linux / Windows).
- Direct ZIP upload path for Claude Cowork (Desktop).
