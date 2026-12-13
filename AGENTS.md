# AGENTS.md

This repo **houses authored OpenCode agent definition files** (`*.md`) plus the tooling
to move them between here and an install. There is no build/lint/test pipeline — authoring
*is* the work. See [`README.md`](./README.md) for overview and
[`docs/software-factory-plan.md`](./docs/software-factory-plan.md),
[`docs/agents-bom.md`](./docs/agents-bom.md) for what's being built and its status tracker.

## Commands

Install every agent under `agents/`:

```bash
make install-all
```

Install a single agent (**use the variable form**):

```bash
make install MODEL=spec-author      # .md suffix optional too
```

Pull currently-installed `*.md` back into this repo:

```bash
make sync-back
```

Or via the script directly (direction controlled by flags, not args alone):

```bash
./install-agents.sh                 # every agents/*.md -> install dir
./install-agents.sh spec-author.md  # only named file(s); missing ones error out
./install-agents.sh --sync-from-oc  # reverse direction: install dir -> agents/
OC_AGENTS_DEST=/tmp/oc ./install-agents.sh   # override destination
```

Default destination is `~/.config/opencode/agents`.

## Gotchas (easy to get wrong)

- **Single-agent selection uses `MODEL=`, never trailing args.** GNU Make swallows words
  after the goal and treats them as extra targets, so `make install spec-author` fails. Use
  `make install MODEL=spec-author`. Applies to *every* target that takes a name. Keep names
  simple (`<id>.md`) — don't pass paths; the `Makefile` normalizes `.md` anyway.
- **Direction is a flag, not implied by the filename.** Without `--sync-from-oc` everything
  copies *into* the OpenCode install, not back into this repo.
- **Named-file mode errors if any requested file is absent** — nothing gets copied for that
  run, so verify filenames first.
- **No build/lint/test/typecheck here.** Don't look for one; authoring + installing is it.

## Adding or editing an agent

Author under `agents/`, then `make install-all` (or sync-back first when picking up someone's
in-flight changes). **Whenever an agent is defined or changed, use the agent authorer
(`agent-author`)** — don't hand-write one. It drives the required interview (name →
description → scope → boundaries → automatic-review rules), enforces the correct frontmatter
shape and nested-object `tools:` rule, encodes review loops in the hardened form, and asks for
human confirmation before writing to disk.

Mirror the canonical examples rather than inventing format:
`agent-author.md`, `agent-author-reviewer.md`, `question-answerer.md`,
`question-answerer-reviewer.md`.

Format conventions (verified against this OpenCode build):

- Frontmatter: `description:` with actionable triggers ("Use when…"), `mode:` ∈ {primary, subagent, all}, optional `temperature`, and `tools:` as a **nested object** (`bash: false`) — never a bare string like `read-only`, which silently fails to load on this build.
- Body starts with `# Agent Profile` + Role & Purpose; order process → reference material → boundaries.
- Use `<id>.md`; keep names simple so `install-agents.sh` resolves them without paths.
- For any role driving its own review loop, write the reviewer section in the *hardened* form.
  If unsure how to phrase it, mirror `question-answerer.md`'s
  Automatic Review Loop line-for-line and adjust only the reviewer name/domain specifics.
