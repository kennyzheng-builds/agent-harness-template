# Agent Harness Template

A portable, **self-iterating harness** for a personal AI assistant built on [Claude Code](https://claude.com/claude-code) (or any agent runtime with the same primitives: a system/instructions file, a memory store, and lifecycle hooks).

It encodes one idea: **an assistant should get better at working with *you* without you repeating yourself.** Corrections become durable memory; in-progress state survives across sessions; only the truly non-negotiable actions are enforced deterministically.

This repo is a **clean template** — structure and methodology only, no personal data. Clone it, fill in the placeholders, and your agent starts accumulating its own memory.

## The core model: three layers

| Layer | Holds | Who writes it | Enforcement | File |
|---|---|---|---|---|
| **Instructions** | Identity, principles, working style, routing, hard rules | Human (keep it thin) | Advisory | `CLAUDE.md` |
| **Memory** | Durable facts & lessons: preferences, decisions, SOPs, references | **The agent, itself** | Advisory | `memory/` (index + topic files) |
| **State + Hooks** | Volatile working state: in-flight goals, work log | Hook + agent | Hook injection is **deterministic** | `state/`, `.claude/` |

The key insight: **anything that *must* happen can only be guaranteed by a hook.** Instructions and memory are suggestions the model usually follows; hooks are code that always runs. Put stable rules in instructions, let the agent grow its own memory, and reserve hooks for the few invariants you can't afford to have skipped.

## The self-iterating loop

1. **Capture** — when the user corrects you, says "remember X", or confirms an approach → the agent writes it to `memory/` on the spot.
2. **Persist** — after a meaningful task → append to `state/progress.md` (outputs + key references); update `state/bootstrap.md` if goals/todos changed.
3. **Rehydrate** — next session, a `SessionStart` hook injects `bootstrap.md` + `progress.md` → the agent resumes with full context, no re-briefing.

## Quick start

```bash
git clone <this-repo> my-assistant && cd my-assistant
./setup.sh          # copies files into place, prints next steps
```

Then:
1. Fill in `CLAUDE.md` — replace every `{{PLACEHOLDER}}` (assistant name, who you are, principles, privacy boundaries).
2. Point your runtime at this directory as the working dir / project.
3. Wire the `SessionStart` hook (see `.claude/settings.json`).
4. Start working. The agent fills `memory/` and `state/` as it goes.

See [`ARCHITECTURE.md`](ARCHITECTURE.md) for the design rationale and [`memory/README.md`](memory/README.md) for the memory format.

## What's in here

```
CLAUDE.md                 # instructions template (placeholders)
ARCHITECTURE.md           # design rationale
setup.sh                  # one-shot adoption script
.claude/
  settings.json           # SessionStart hook wiring (no model pin — inherits global)
  hooks/session_start.sh  # injects bootstrap + progress (fail-open)
state/
  bootstrap.md            # current goals/todos/env (hook-injected each session)
  progress.md             # rolling work log (append-only, ~7 days)
memory/
  README.md               # memory format spec
  MEMORY.md               # the index loaded every session
  examples/               # one fictional memory per type, as a guide
```

## License

MIT — see [LICENSE](LICENSE). Adapt freely.
