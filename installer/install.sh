#!/usr/bin/env bash
# install.sh — goal-metaprompt skill installer (offline, macOS/Linux)
#
# Locates goal-metaprompt.zip in the same directory as this script,
# detects Claude Code at ~/.claude/skills/, and unzips the skill into
# the right location.
#
# Usage:
#   ./install.sh                  # auto-detect
#   ./install.sh --target=PATH    # custom path

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_ZIP="$SCRIPT_DIR/goal-metaprompt.zip"
SKILL_NAME="goal-metaprompt"

TARGET=""
for arg in "$@"; do
  case "$arg" in
    --target=*) TARGET="${arg#--target=}" ;;
    -h|--help)
      cat <<EOF
Usage: $0 [--target=PATH]

Installs the goal-metaprompt skill into the appropriate Claude skills
directory. With no arguments, auto-detects Claude Code at ~/.claude/skills/.

Options:
  --target=PATH    Install to a custom directory.
  -h, --help       Show this help.
EOF
      exit 0
      ;;
  esac
done

if [ ! -f "$SKILL_ZIP" ]; then
  echo "ERROR: $SKILL_ZIP not found." >&2
  echo "This installer is incomplete. Re-download the bundle." >&2
  exit 1
fi

if [ -z "$TARGET" ]; then
  CC_DIR="$HOME/.claude/skills"
  if [ -d "$HOME/.claude" ]; then
    TARGET="$CC_DIR"
  else
    cat <<EOF
Could not auto-detect a Claude Code install at $HOME/.claude.

If you're using Claude Desktop / Cowork:
  1. Open Claude Desktop -> Settings -> Skills -> Upload.
  2. Select the file: $SKILL_ZIP

If you're using Claude Code with a non-standard install path, re-run with:
  ./install.sh --target=/path/to/.claude/skills
EOF
    exit 1
  fi
fi

mkdir -p "$TARGET"
INSTALL_PATH="$TARGET/$SKILL_NAME"

if [ -d "$INSTALL_PATH" ]; then
  echo "Existing install detected at $INSTALL_PATH."
  printf "Overwrite? [y/N] "
  read -r ANSWER
  if [[ ! "$ANSWER" =~ ^[Yy]$ ]]; then
    echo "Aborted."
    exit 1
  fi
  rm -rf "$INSTALL_PATH"
fi

TMP_EXTRACT="$(mktemp -d)"
unzip -q "$SKILL_ZIP" -d "$TMP_EXTRACT"

if [ -d "$TMP_EXTRACT/$SKILL_NAME" ]; then
  mv "$TMP_EXTRACT/$SKILL_NAME" "$INSTALL_PATH"
else
  echo "ERROR: ZIP did not contain expected top-level folder $SKILL_NAME." >&2
  echo "Contents:" >&2
  ls -la "$TMP_EXTRACT" >&2
  exit 1
fi
rm -rf "$TMP_EXTRACT"

cat <<EOF
✓ Installed goal-metaprompt skill to $INSTALL_PATH

Next: open Claude Code and say:
  "Help me write a /goal for ..."

Three modes:
  Generate  — "Build a /goal for [your task]"
  Audit     — "Audit this /goal: [paste]"
  Decompose — "This goal is too big — help me split it: [paste]"

Detailed mode docs are inside the skill at:
  $INSTALL_PATH/SKILL.md
EOF
