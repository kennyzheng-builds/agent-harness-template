#!/usr/bin/env bash
# One-shot adoption helper. Run from the repo root after cloning.
set -e
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

chmod +x "$ROOT/.claude/hooks/session_start.sh"

cat <<EOF
✓ Hook made executable.

Next steps:
  1. Edit CLAUDE.md — replace every {{PLACEHOLDER}} (assistant name, who you are,
     principles, privacy boundaries, recurring tasks).
  2. Don't add a "model" to .claude/settings.json — a project-level model overrides
     your global setting and pins the project to one model. Inherit the global
     config; switch per-session with /model.
  3. Point your agent runtime at this directory as its working dir / project so it
     loads CLAUDE.md and runs the SessionStart hook.
     (Claude Code reads .claude/settings.json automatically from the project dir.)
  4. Fill in state/bootstrap.md with your current goals; leave progress.md to grow.
  5. Read memory/README.md, then delete memory/examples/ once you have real memories.

The agent maintains memory/ and state/ from here on. Version-control this repo so your
harness is portable across machines: a fresh 'git clone' restores the whole setup.
EOF
