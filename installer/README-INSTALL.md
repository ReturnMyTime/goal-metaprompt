# goal-metaprompt — Install Instructions

This bundle contains everything you need to install the goal-metaprompt skill.

## What's in this bundle

- `install.sh` — installer for macOS / Linux (Claude Code)
- `install.ps1` — installer for Windows (Claude Code)
- `goal-metaprompt.zip` — the canonical skill ZIP (also for direct upload to Claude Desktop / Cowork)
- `README-INSTALL.md` — this file

## For Claude Code users (Mac / Linux)

```bash
cd goal-metaprompt-installer
./install.sh
```

The installer will:
1. Detect your Claude Code install at `~/.claude/skills/`.
2. Unzip the skill into `~/.claude/skills/goal-metaprompt/`.

After install, open Claude Code and say:
> **"Help me write a /goal for [your task]"**

## For Claude Code users (Windows)

```powershell
cd goal-metaprompt-installer
.\install.ps1
```

If you get a script execution policy error, run:
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```
Then retry.

## For Claude Desktop / Cowork users

1. Open Claude Desktop / Cowork.
2. Go to **Settings → Skills → Upload**.
3. Select **`goal-metaprompt.zip`** from inside this bundle.
4. Once uploaded, in any chat say:
   > **"Help me write a /goal for [your task]"**

## Troubleshooting

**`./install.sh: Permission denied`** — Run `chmod +x install.sh` first, then `./install.sh`.

**`goal-metaprompt.zip not found`** — This bundle is incomplete. Re-download.

**Installer can't find Claude Code** — Use `./install.sh --target=/path/to/.claude/skills` (or `-Target` on Windows) to specify the location.

## What's installed

The installer places the skill at:
- macOS / Linux: `~/.claude/skills/goal-metaprompt/`
- Windows: `%USERPROFILE%\.claude\skills\goal-metaprompt\`

The skill is fully self-contained. It does not phone home, send telemetry, or contact any servers.
