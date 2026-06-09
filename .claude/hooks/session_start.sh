#!/usr/bin/env bash
# SessionStart hook: inject current working state (bootstrap + progress) into the session.
# FAIL-OPEN by design — if anything here breaks, the session must still start (just without context).
# Output on stdout is added to the session context by Claude Code's SessionStart hook.

set +e  # never let an error abort the session

# Resolve repo root: prefer Claude Code's project dir, else this script's grandparent.
ROOT="${CLAUDE_PROJECT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"

BOOTSTRAP="$ROOT/state/bootstrap.md"
PROGRESS="$ROOT/state/progress.md"

emit() { [ -f "$1" ] && { echo; cat "$1"; }; }

echo "<assistant-session-context source=\"SessionStart hook\">"
emit "$BOOTSTRAP"
emit "$PROGRESS"
echo
echo "</assistant-session-context>"

exit 0
