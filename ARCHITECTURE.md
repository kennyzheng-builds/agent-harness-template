# Architecture

> Design rationale for the three-layer self-iterating harness. This is the *why*; the files are the *what*.

## The problem

A capable agent that forgets everything between sessions makes you its full-time briefer. Every session you re-explain who you are, what you're working on, how you like things done, and which mistakes not to repeat. The harness exists to drive that re-briefing cost toward zero — while keeping the agent's always-on context small.

There are three kinds of knowledge an assistant needs, and they have different shelf lives and different owners. Conflating them is the usual mistake. So we separate them.

## Three layers

### 1. Instructions — `CLAUDE.md`
Stable rules that rarely change: identity, operating principles, working style, privacy boundaries, and routing ("for X, do Y"). Written and curated **by the human**. Keep it **thin** — every line here is loaded on every turn, so it competes for attention with the actual task. When something here starts feeling situational or operational, it probably belongs in memory instead.

**Advisory.** The model usually follows it, but "usually" is the operative word.

### 2. Memory — `memory/`
Durable facts and lessons the agent learns over time: user preferences, decisions, standard operating procedures for recurring tasks, reference pointers, and an organizational/relationship map. **The agent writes these itself** — this is what makes the harness *self-iterating* rather than a static config.

Structure: a small `MEMORY.md` index (one line per memory, loaded every session) plus topic files (loaded on demand when relevant). This keeps recall cheap: the index is always present; the detail is pulled in only when the current task touches it.

Memory types (see `memory/README.md` for the schema):
- **user** — who the user is.
- **feedback** — how the agent should work; corrections and confirmed approaches, *with the reason why*.
- **project** — ongoing work, goals, constraints not derivable from the code/repo.
- **reference** — pointers to external resources.

**Advisory**, and that's by design — memory is a growing, fallible knowledge base, not a contract.

### 3. State + Hooks — `state/` + `.claude/`
Volatile working state: the current in-flight goals and todos (`bootstrap.md`) and a rolling work log (`progress.md`). A `SessionStart` hook injects both at the start of every session, deterministically.

**This is the only deterministic layer.** Instructions and memory are suggestions; a hook is code that *runs*. The rule of thumb:

> Anything that absolutely must happen can only be guaranteed by a hook.

So: rehydrating context (must happen every session) is a hook. A non-negotiable safety invariant (must never be violated) should be a hook if your runtime allows it — not a sentence in `CLAUDE.md`, because a sentence gets skipped under the wrong branch. If you find yourself writing "always remember to…" in instructions and it keeps not happening, that's a signal it wants a hook.

## The self-iterating loop

```
  ┌─ Capture ──────────────────────────────────────────┐
  │  user corrects / says "remember" / confirms approach │
  │  → agent writes a memory file immediately            │
  └──────────────────────┬─────────────────────────────┘
                         │
  ┌─ Persist ────────────▼─────────────────────────────┐
  │  meaningful task done → append to progress.md        │
  │  goals/todos changed → update bootstrap.md           │
  └──────────────────────┬─────────────────────────────┘
                         │
  ┌─ Rehydrate ──────────▼─────────────────────────────┐
  │  next session → SessionStart hook injects            │
  │  bootstrap.md + progress.md → agent resumes in flow  │
  └────────────────────────────────────────────────────┘
```

Capture and persist are advisory (the agent does them); rehydrate is deterministic (the hook does it). That asymmetry is intentional: you can tolerate the agent occasionally forgetting to write a memory, but you cannot tolerate it starting every session blind.

## Context-cost discipline

The whole point collapses if rehydration bloats the prompt. Keep always-on injection small:
- `progress.md` rolls ~7 days, **append-only** (newest on top); prune older entries. It's a log, not an archive. Append-only matters if multiple sessions can run concurrently — a full rewrite clobbers a parallel session's entry.
- `bootstrap.md` holds only *current* in-flight state. Reconcile it at the start of work — injected state can be stale; clear finished items before acting on them.
- `MEMORY.md` is an index (cap it; truncate if it grows long). Topic files load on demand.

Target: stable injected context stays a small fraction of the window. Detail lives in on-demand memory, recalled only when relevant.

## What to enforce with hooks (and what not to)

Good hook candidates (deterministic, must-happen):
- `SessionStart` → inject `bootstrap.md` + `progress.md`. **Always.**
- A guard for a safety invariant your runtime can intercept (e.g. validating or stripping an outbound control token before it leaks to a user).

Deliberately *not* hooks:
- Auto-summarizing work into `progress.md` on stop. Tempting, but a generated summary is low-signal and risky to get wrong; instruction-driven, human-quality log entries beat an automated one. Maintain it by instruction, accept occasional lag.

Make hooks **fail-open**: if the injection script errors, the session should still start, just without the extra context. A harness that bricks the agent when a helper script breaks is worse than no harness.

## Adapting to a non-Claude-Code runtime

The three primitives are portable. Map them:
- **Instructions file** — system prompt / project instructions.
- **Memory store** — any directory the agent can read/write, with an always-loaded index.
- **Lifecycle hooks** — whatever your runtime offers for "on session start" / "on stop". If it offers none, simulate `SessionStart` by prepending the state files to the first message of each session.

## Acknowledgements

The three-layer split (durable instructions / agent-written memory / deterministic lifecycle hooks), session-start context injection, and long-task recovery via a persisted log + version control all follow patterns from Anthropic's published guidance on Claude Code memory and hooks. Consult the current official docs for the exact hook events and memory mechanics your runtime supports.
