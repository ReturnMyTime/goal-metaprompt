# install.ps1 — goal-metaprompt skill installer (offline, Windows)
#
# Locates goal-metaprompt.zip in the same directory as this script,
# detects Claude Code at $env:USERPROFILE\.claude\skills\, and unzips
# the skill into the right location.
#
# Usage:
#   .\install.ps1                      # auto-detect
#   .\install.ps1 -Target "C:\path"    # custom path

param(
    [string]$Target = ""
)

$ErrorActionPreference = "Stop"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$SkillZip  = Join-Path $ScriptDir "goal-metaprompt.zip"
$SkillName = "goal-metaprompt"

if (-not (Test-Path $SkillZip)) {
    Write-Host "ERROR: $SkillZip not found." -ForegroundColor Red
    Write-Host "This installer is incomplete. Re-download the bundle." -ForegroundColor Red
    exit 1
}

if ($Target -eq "") {
    $ClaudeDir = Join-Path $env:USERPROFILE ".claude"
    if (Test-Path $ClaudeDir) {
        $Target = Join-Path $ClaudeDir "skills"
    } else {
        Write-Host @"
Could not auto-detect a Claude Code install at $ClaudeDir.

If you're using Claude Desktop / Cowork:
  1. Open Claude Desktop -> Settings -> Skills -> Upload.
  2. Select: $SkillZip

If you're using Claude Code with a non-standard install path, re-run with:
  .\install.ps1 -Target "C:\path\to\.claude\skills"
"@
        exit 1
    }
}

New-Item -ItemType Directory -Force -Path $Target | Out-Null
$InstallPath = Join-Path $Target $SkillName

if (Test-Path $InstallPath) {
    Write-Host "Existing install detected at $InstallPath."
    $Answer = Read-Host "Overwrite? [y/N]"
    if ($Answer -notmatch "^[Yy]$") {
        Write-Host "Aborted."
        exit 1
    }
    Remove-Item -Recurse -Force $InstallPath
}

$TmpExtract = New-Item -ItemType Directory -Force -Path (Join-Path $env:TEMP ("goal-metaprompt-" + [guid]::NewGuid().ToString()))
Expand-Archive -Path $SkillZip -DestinationPath $TmpExtract.FullName -Force

$ExtractedSkill = Join-Path $TmpExtract.FullName $SkillName
if (Test-Path $ExtractedSkill) {
    Move-Item -Path $ExtractedSkill -Destination $InstallPath
} else {
    Write-Host "ERROR: ZIP did not contain expected top-level folder $SkillName." -ForegroundColor Red
    Get-ChildItem $TmpExtract.FullName
    exit 1
}
Remove-Item -Recurse -Force $TmpExtract.FullName

Write-Host ""
Write-Host "Installed goal-metaprompt skill to $InstallPath" -ForegroundColor Green
Write-Host ""
Write-Host "Next: open Claude Code and say:"
Write-Host "  ""Help me write a /goal for ..."""
Write-Host ""
Write-Host "Detailed mode docs are inside the skill at:"
Write-Host "  $InstallPath\SKILL.md"
