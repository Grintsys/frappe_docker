#!/usr/bin/env bash
# Copy the LEAF ERP v12 agent system (.agents/rules + .agents/skills) into another repository.
#
# Why: Antigravity discovers `.agents/` by walking up from the working directory to the
# root of the *current* git repository. App repositories (frappe, erpnext, leaf_develop...)
# are separate repositories, so they do NOT see the `.agents/` of frappe_docker unless copied in.
#
# Usage:  scripts/sync-leaf-agents.sh <path-to-target-repo>
# The source of truth is always frappe_docker/.agents. Never edit the copies by hand.
set -euo pipefail

SRC_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TARGET="${1:-}"

if [[ -z "$TARGET" || ! -d "$TARGET" ]]; then
  echo "Usage: $0 <path-to-target-repo>" >&2
  exit 1
fi
if [[ ! -d "$TARGET/.git" && ! -f "$TARGET/.git" ]]; then
  echo "Target is not a git repository root: $TARGET" >&2
  exit 1
fi
TARGET="$(cd "$TARGET" && pwd)"
if [[ "$TARGET" == "$SRC_ROOT" ]]; then
  echo "Target is the source repository; nothing to do." >&2
  exit 1
fi

mkdir -p "$TARGET/.agents/rules" "$TARGET/.agents/skills"
cp -R "$SRC_ROOT/.agents/rules/." "$TARGET/.agents/rules/"
cp -R "$SRC_ROOT/.agents/skills/." "$TARGET/.agents/skills/"

SRC_COMMIT="$(git -C "$SRC_ROOT" rev-parse --short HEAD)"
{
  echo "source: Grintsys/frappe_docker (.agents)"
  echo "commit: $SRC_COMMIT"
  echo "synced: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
} > "$TARGET/.agents/LEAF_AGENTS_VERSION"

echo "Synced $(ls "$TARGET/.agents/rules" | wc -l | tr -d ' ') rules and $(ls "$TARGET/.agents/skills" | wc -l | tr -d ' ') skills into $TARGET/.agents (source commit $SRC_COMMIT)."
echo "Review with: git -C \"$TARGET\" status -s .agents"
