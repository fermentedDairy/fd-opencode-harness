# fd-opencode-harness

A small repository for housing authored **OpenCode agent definition files**
(`*.md`) and moving them between this repo and your local OpenCode installation.

Think of it as a version-controlled stash + deploy tool for your agents: you author
and iterate on agent definitions here, then push them into place with a single
command — and pull any runtime edits back when needed.

## Layout

| Item | Purpose |
| --- | --- |
| `agents/` | Directory of authored agent `*.md` files. Currently holds the four canonical examples (`agent-author`, `agent-author-reviewer`, `question-answerer`, `question-answerer-reviewer`) — see [Agents](#agents). |
| `install-agents.sh` | Owns all copy logic. Syncs `./agents/` ↔ `~/.config/opencode/agents`. Direction is controlled by flags. |
| `Makefile` | Thin wrapper around that script. Use these targets instead of re-implementing copies. |

## Install

Install every agent under `agents/`:

```bash
make install-all
```

Install a single agent (use the variable form — trailing args are swallowed by GNU Make):

```bash
make install MODEL=spec-author      # ".md" suffix optional too
```

Pull currently-installed `*.md` files back into `agents/`:

```bash
make sync-back
```

You can also call the script directly:

```bash
./install-agents.sh                 # copy every agents/*.md -> install dir
./install-agents.sh spec-author.md  # copy only named file(s); missing ones error out
./install-agents.sh --sync-from-oc  # reverse direction: install dir -> agents/
```

Override the destination with `OC_AGENTS_DEST`, e.g.:

```bash
OC_AGENTS_DEST=~/.agents make install-all
```

The default destination is `~/.config/opencode/agents` (OpenCode's interactive and
reusable subagent location).

## Working through the factory plan

The [`docs/software-factory-plan.md`](./docs/software-factory-plan.md) is worked phase by phase
(0→7); each phase maps to concrete agents and their model assignments tracked in
[`docs/agents-bom.md`](./docs/agents-bom.md). Git branches mirror that progression:

- **Each new phase starts on its own branch**, created from the *previous* phase's branch
  (Phase 0 off `main`). Each completed phase therefore builds directly on the last.
- **When a phase completes, commit all changes and push** before starting the next phase's
  branch — so every finished phase lives on its own pushed, reviewable branch.
- Author/edit/install under that branch; sync-back (`make sync-back`) first if picking up
  someone's in-flight work on the prior phase branch.

This keeps each phase independently reviewable and leaves nothing unfinished un-pushed.

## Agents

Two canonical pairs ship here as living examples you can read or reuse; the software-factory
plan that builds them lives in [`docs/`](./docs) (see below):

- **`agent-author.md`** — guides building another agent through a structured interview
  (name, triggers, scope, boundaries, review rules), then runs an adversarial review loop over
  its output and auto-fixes high-priority issues before shipping.
  - **`agent-author-reviewer.md`** — scores `agent-author`'s responses across accuracy, completeness,
    boundary respect, and tone/format; proposes fixes but never applies them itself, so the primary
    controls the edits.
- **`question-answerer.md`** — gives fast, accurate, sourced answers to simple factual questions,
  searching the web when information may have changed since training cutoff.
  - **`question-answerer-reviewer.md`** — adversarially reviews `question-answerer`'s outputs for
    accuracy/completeness/boundaries/tone before they ship.

These are the canonical format for new agents here — mirror their structure rather than inventing
a new one. See [`AGENTS.md`](./AGENTS.md) for layout conventions.

## Gotchas

- **Use `MODEL=` for single-agent selection.** `make install MODEL=spec-author` works;
  `make install spec-author` fails, because GNU Make treats words after the goal as
  extra targets. This applies to any target that takes a name.
- **Direction matters.** Without `--sync-from-oc`, everything copies from `agents/`
  *into* your OpenCode install — not the other way around.
- **Named-file mode errors if any requested file is missing** — nothing gets copied
  for that run, so double-check filenames first.

For more detail on these behaviors and conventions, see [`AGENTS.md`](./AGENTS.md).
