# AGENTS.md

This repo **houses authored agent definition files** (`*.md`) for an OpenCode
installation, plus the tooling to move them between here and your machine.

## What this repo contains

- `install-agents.sh` — owns all copy logic. Syncs `./agents/` <->
  `~/.config/opencode/agents` (default install dir). Direction is controlled by
  flags, not arguments alone.
- `Makefile` — thin wrapper around that script. Delegate copying here; don't
  re-implement it.
- `agents/` — the directory of authored `*.md` agent files. It **now contains** two agents (`agent-author.md`, `agent-author-reviewer.md`) that author and adversarially review other agents; treat those as the canonical in-repo example when writing new ones. See below for format conventions.

## Commands

Install everything:

```bash
make install-all
```

Install one agent (note the variable form below):

```bash
make install MODEL=spec-author      # .md suffix optional: also accepts spec-author.md
```

Pull currently-installed `*.md` back into `agents/`:

```bash
make sync-back
```

Directly via the script:

```bash
./install-agents.sh                 # every agents/*.md -> install dir
./install-agents.sh spec-author.md  # only named file(s); missing ones error out
./install-agents.sh --sync-from-oc  # reverse direction
```

Override the destination with `OC_AGENTS_DEST=/path` (also works as an env var on
the bare script).

## Gotchas (easy to get wrong)

- **Single-agent selection uses `MODEL=`, never trailing args.** GNU Make swallows
  words after the goal and treats them as extra targets, so `make install
  spec-author` fails. Use `make install MODEL=spec-author`. This applies to *every*
  target that takes a name.
- The `Makefile` normalizes `MODEL`, stripping/re-adding `.md`, so both spellings
  work — but keep names simple (`<id>.md`). Don't pass paths.
- Direction is not implied by the filename alone; `--sync-from-oc` reverses it.
- Named-file mode errors if any requested file is absent — nothing gets copied for
  that run. Verify filenames before installing.

## Adding or editing an agent

Author/modify files under `agents/`, then `make install-all` (or sync back first if
you're picking up someone else's in-flight changes). No build, lint, test, or
typecheck steps exist here.

Format conventions (verified against this OpenCode build):

- Frontmatter: `description:` must contain actionable triggers ("Use when…"), `mode:` ∈ {primary, subagent, all}, optional `temperature`, and `tools:` as a **nested object** (`bash: false`) — never a bare string like `read-only`, which silently fails to load.
- Body starts with `# Agent Profile` + Role & Purpose; order process → reference material → boundaries.
- Use `<id>.md`; keep names simple so `install-agents.sh` can resolve them without paths.
- The two agents already in `agents/` are the canonical examples — mirror their structure rather than inventing a new format.
