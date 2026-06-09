# Memory format

The agent writes and maintains these files itself. This is the self-iterating layer.

## Layout
- `MEMORY.md` — the **index**, loaded into context every session. One line per memory. Never put memory *content* here, only pointers.
- `<type>_<slug>.md` — one **topic file** per fact/lesson, loaded on demand when relevant.
- `examples/` — one fictional memory per type, as a writing guide. Delete when you've got your own.

## File schema

Each memory is one file holding one fact, with frontmatter:

```markdown
---
name: <short-kebab-case-slug>
description: <one-line summary — used to decide relevance during recall>
metadata:
  type: user | feedback | project | reference
---

<the fact. For feedback/project, follow with **Why:** and **How to apply:** lines.
Link related memories with [[their-name]].>
```

Link liberally with `[[name]]` (the other memory's `name:` slug). A link to a memory that doesn't exist yet is fine — it marks something worth writing later.

## The four types

- **user** — who the user is: role, expertise, durable preferences.
- **feedback** — how the agent should work: corrections and confirmed approaches. **Always include the *why*** — a rule without its reason gets misapplied. Add a **How to apply** line.
- **project** — ongoing work, goals, or constraints not derivable from the code/repo or version history. Convert relative dates ("next week") to absolute.
- **reference** — pointers to external resources (URLs, dashboards, tickets, CLI usage).

## When to write (and not)

Write when: the user corrects you, says "remember X", confirms an approach, or reveals a durable preference/constraint. Capture the non-obvious part.

Don't write: things the repo/code/version-history already records; one-off details that only matter to the current conversation. Before saving, check for an existing file that already covers it — update that instead of duplicating. Delete memories that turn out to be wrong.

## Index discipline

After writing a topic file, add a one-line pointer to `MEMORY.md`. Keep the index lean — if it grows long, the model may stop reliably attending to the bottom of it. Cap and prune.

## A note on trust

Recalled memories reflect what was true *when written*. If a memory names a file, flag, or person, verify it still exists before acting on it.
