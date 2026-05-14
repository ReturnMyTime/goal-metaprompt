# goal-metaprompt

Build and audit `/goal` mega-prompts for Claude Code. Installable as a skill in Claude Code and Claude Cowork (Claude Desktop).

> **License:** MIT. Free for any use. See [LICENSE](LICENSE).

## Why this exists

`/goal` is a Claude Code command that keeps Claude working until a completion condition is met. After each turn, a small fast evaluator model checks the condition. **The evaluator has no tool access** — it can only judge from what Claude has surfaced in the transcript. Most hand-written goals fail this rule silently. This skill enforces evaluator-visibility at generation time and offers an audit pass for goals written elsewhere.

v0.2 adds optional integration with the **Superpowers** framework. When Superpowers is installed, the Build mode walks the user through a Research → Design → Wrap pipeline (using `superpowers:brainstorming` and `superpowers:writing-plans`) and emits a short "plan-pointer" `/goal` that drives autonomous execution against a checked-in plan file via `superpowers:subagent-driven-development`. When Superpowers is absent, a leaner standalone path produces the full self-contained `/goal`. The skill detects which path applies automatically.

Verified against the Claude Code `/goal` docs on 2026-05-14 (v2.1.139): https://code.claude.com/docs/en/goal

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

## Two modes

### Mode 1: Build
Produce an evaluator-safe `/goal` via Research → Design → Wrap. Detects Superpowers automatically.

> "Build a /goal for shipping the auth refactor to staging."

### Mode 2: Audit
Review an existing `/goal` block against 8 evaluator-safety checks (plus a 9th check for powered goals that verifies the referenced plan file is intact). Get surgical rewrites for each failing check.

> "Audit this /goal: [paste]"

## Optional: Superpowers integration

If you have the `superpowers` plugin installed (`claude /plugin install superpowers@claude-plugins-official`), Build mode will automatically:
- Invoke `superpowers:brainstorming` for the Research stage.
- Invoke `superpowers:writing-plans` for the Design stage.
- Emit a short plan-pointer `/goal` whose Operating Directives delegate task-level discipline to `superpowers:subagent-driven-development`.

If you don't have Superpowers, the skill offers to install it for you on first run. You can also skip the offer — the standalone path produces a fully self-contained `/goal` without any external dependency.

The choice is remembered per-cwd in `./.goal-metaprompt.state`. Add that file to `.gitignore`.

## Compatibility

Pinned to Claude Code **v2.1.139** (verified 2026-05-14). v0.2.0 adds optional Superpowers integration (uses `superpowers:brainstorming`, `superpowers:writing-plans`, `superpowers:subagent-driven-development`). If Anthropic changes any of those skill names or the `/goal` spec, bump the skill version.

## Files

| Path | Purpose |
|---|---|
| `skill/SKILL.md` | Mode router |
| `skill/references/template.md` | Canonical `/goal` mega-prompt skeleton (POWERED + STANDALONE variants) |
| `skill/references/evaluator_rules.md` | Nine evaluator-safety checks |
| `skill/references/build_mode.md` | Mode 1 instructions |
| `skill/references/audit_mode.md` | Mode 2 instructions |
| `skill/references/superpowers_bridge.md` | Superpowers detection + install offer |
| `skill/examples/powered_example.md` | Worked Build example (Superpowers present) |
| `skill/examples/standalone_example.md` | Worked Build example (Superpowers absent) |
| `installer/` | macOS/Linux/Windows installers + bundle README |
| `scripts/build-zip.sh` | Builds the release artifacts |
| `.github/workflows/release.yml` | Tag-triggered GitHub Release |

## Troubleshooting

**Claude doesn't seem to know about the skill** — Check that the skill folder is at `~/.claude/skills/goal-metaprompt/` (Claude Code) or uploaded via Settings (Desktop). Restart Claude.

**Installer can't find Claude Code** — Use `./install.sh --target=/path/to/.claude/skills` (or `-Target` on Windows) to specify the location.

**Skill keeps asking about Superpowers** — Delete `./.goal-metaprompt.state` to retrigger detection, or set `superpowers=skip` manually to disable the prompt.

**Goal too long (>4,000 chars)** — Mode 1 trims automatically (standalone variant only). The powered variant is rarely large enough to need trimming.

## Privacy

Runs entirely locally inside Claude Code or Claude Desktop. No telemetry, no analytics, no phone-home. The skill writes only to `./goals/`, `./docs/superpowers/{specs,plans}/`, `./docs/specs/`, and `./.goal-metaprompt.state`. The optional Superpowers install command is the only outbound network call, and only when you explicitly approve it.

## Contributing

Issues and PRs welcome at https://github.com/ReturnMyTime/goal-metaprompt.
