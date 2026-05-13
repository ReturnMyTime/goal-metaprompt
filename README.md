# goal-metaprompt

Build, audit, and decompose `/goal` mega-prompts for Claude Code. Installable as a skill in Claude Code and Claude Cowork (Claude Desktop).

> **License:** MIT. Free for any use. See [LICENSE](LICENSE).

## Why this exists

`/goal` is a Claude Code command that keeps Claude working until a completion condition is met. After each turn, a small fast evaluator model checks the condition. **The evaluator has no tool access** — it can only judge from what Claude has surfaced in the transcript. Most hand-written goals fail this rule silently. This skill enforces evaluator-visibility at generation time and offers an audit pass for goals written elsewhere.

Verified against the Claude Code `/goal` docs on 2026-05-13 (v2.1.139): https://code.claude.com/docs/en/goal

## Install

Download the latest `goal-metaprompt-installer-vX.Y.Z.zip` from the [releases page](https://github.com/ReturnMyTime/goal-metaprompt/releases).

### Claude Code (Mac / Linux)

```bash
unzip goal-metaprompt-installer-vX.Y.Z.zip
cd goal-metaprompt-installer
./install.sh
```

### Claude Code (Windows)

Unzip the bundle, then in PowerShell:

```powershell
cd goal-metaprompt-installer
.\install.ps1
```

### Claude Desktop / Cowork

1. Unzip the installer bundle.
2. Open Claude Desktop → **Settings → Skills → Upload**.
3. Select `goal-metaprompt.zip` (the file inside the unzipped bundle).

## After install

Open Claude and say:
> **"Help me write a /goal for [your task]"**

## Three modes

### Mode 1: Generate
Build an evaluator-safe `/goal` mega-prompt via a hybrid one-shot + targeted interview.

> "Build a /goal for shipping the auth refactor to staging."

### Mode 2: Audit
Review an existing `/goal` block against eight evaluator-safety checks. Get surgical rewrites for each failing check.

> "Audit this /goal: [paste]"

### Mode 3: Decompose
Split a large initiative into `CLAUDE.md`, `/plan`, `/batch`, and `/goal` buckets, with ready-to-paste content for each.

> "This goal is too big — help me split it: [paragraph of context]"

## Compatibility

Pinned to Claude Code **v2.1.139** (verified 2026-05-13). If Anthropic changes the `/goal` spec — char limits, evaluator behavior, command surface — bump the skill version. The `references/evaluator_rules.md` file documents the verification date and source URL.

## Files

| Path | Purpose |
|---|---|
| `skill/SKILL.md` | Mode router |
| `skill/references/template.md` | Canonical `/goal` mega-prompt skeleton |
| `skill/references/evaluator_rules.md` | Eight evaluator-safety checks |
| `skill/references/generate_mode.md` | Mode 1 instructions |
| `skill/references/audit_mode.md` | Mode 2 instructions |
| `skill/references/decompose_mode.md` | Mode 3 instructions |
| `skill/examples/` | Worked examples for each mode |
| `installer/` | macOS/Linux/Windows installers + bundle README |
| `scripts/build-zip.sh` | Builds the release artifacts |
| `.github/workflows/release.yml` | Tag-triggered GitHub Release |

## Troubleshooting

**Claude doesn't seem to know about the skill** — Check that the skill folder is at `~/.claude/skills/goal-metaprompt/` (Claude Code) or uploaded via Settings (Desktop). Restart Claude.

**Installer can't find Claude Code** — Use `./install.sh --target=/path/to/.claude/skills` (or `-Target` on Windows) to specify the location.

**Goal too long (>4,000 chars)** — Mode 1 trims automatically. If trimming hits the cutoff line, the skill flags it; you'll need to remove a Success Criterion or shorten Context.

## Privacy

Runs entirely locally inside Claude Code or Claude Desktop. No telemetry, no analytics, no phone-home. The skill writes only to `./goals/` (when you opt in via Mode 1's save step).

## Contributing

Issues and PRs welcome at https://github.com/ReturnMyTime/goal-metaprompt.
