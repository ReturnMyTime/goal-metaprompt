#!/usr/bin/env bash
# build-zip.sh — build release artifacts for goal-metaprompt
#
# Produces three files in dist/:
#   1. goal-metaprompt-<TAG>.zip            (canonical Anthropic skill ZIP)
#   2. goal-metaprompt-installer-<TAG>.zip  (installer bundle wrapping #1)
#   3. checksums.txt                        (SHA-256 of both ZIPs)
#
# Usage:
#   ./scripts/build-zip.sh             # builds with tag = "dev"
#   ./scripts/build-zip.sh v1.0.0      # builds with tag = "v1.0.0"

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TAG="${1:-dev}"
DIST="$REPO_ROOT/dist"

# Validate frontmatter
if [ ! -f "$REPO_ROOT/skill/SKILL.md" ]; then
  echo "ERROR: skill/SKILL.md missing." >&2
  exit 1
fi
if ! head -5 "$REPO_ROOT/skill/SKILL.md" | grep -q "^name: goal-metaprompt$"; then
  echo "ERROR: skill/SKILL.md frontmatter missing or wrong name." >&2
  exit 1
fi

rm -rf "$DIST"
mkdir -p "$DIST"

# Artifact 1: canonical skill ZIP
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

mkdir -p "$WORK/goal-metaprompt"
rsync -a \
  --exclude '__pycache__' \
  --exclude '*.pyc' \
  --exclude '.DS_Store' \
  --exclude '.gitkeep' \
  --exclude '.env' \
  "$REPO_ROOT/skill/" "$WORK/goal-metaprompt/"

SKILL_ZIP="goal-metaprompt-${TAG}.zip"
( cd "$WORK" && zip -qr "$DIST/$SKILL_ZIP" "goal-metaprompt" )
echo "✓ Built $DIST/$SKILL_ZIP"

# Artifact 2: installer bundle
INSTALLER_DIR="$WORK/goal-metaprompt-installer"
mkdir -p "$INSTALLER_DIR"
cp "$REPO_ROOT/installer/install.sh"        "$INSTALLER_DIR/install.sh"
cp "$REPO_ROOT/installer/install.ps1"       "$INSTALLER_DIR/install.ps1"
cp "$REPO_ROOT/installer/README-INSTALL.md" "$INSTALLER_DIR/README-INSTALL.md"
cp "$DIST/$SKILL_ZIP"                       "$INSTALLER_DIR/goal-metaprompt.zip"
chmod +x "$INSTALLER_DIR/install.sh"

INSTALLER_ZIP="goal-metaprompt-installer-${TAG}.zip"
( cd "$WORK" && zip -qr "$DIST/$INSTALLER_ZIP" "goal-metaprompt-installer" )
echo "✓ Built $DIST/$INSTALLER_ZIP"

# Checksums
( cd "$DIST" && shasum -a 256 "$SKILL_ZIP" "$INSTALLER_ZIP" > checksums.txt )
echo "✓ Wrote $DIST/checksums.txt"

echo
echo "Release artifacts ready in $DIST/:"
ls -lh "$DIST"
