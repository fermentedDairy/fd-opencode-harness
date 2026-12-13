# AGENTS.md

Author home for OpenCode agent definitions (`*.md`) and the deploy/sync tooling that moves
them into `~/.config/opencode/agents`. Overview: [`README.md`](./README.md). Factory plan +
status tracker: [`docs/software-factory-plan.md`](./docs/software-factory-plan.md),
[`docs/agents-bom.md`](./docs/agents-bom.md). There is no build/lint/test pipeline — authoring
*and* installing are the work.

## Install / sync

Full command list lives in [`README.md`](./README.md). The non-obvious bits worth keeping here:

- **Single-agent selection uses `MODEL=`**, never trailing args — GNU Make swallows words after
  the goal and treats them as extra targets (`make install author` fails). Applies to *every*
  target that takes a name. Keep names simple (`id.md`) so the `Makefile` normalizes `.md`; don't
  pass paths.
- **Direction is a flag, not implied.** Without `--sync-from-oc`, everything copies *into* your
  OpenCode install, not back into this repo.
- **Named-file mode errors if any requested file is absent** — nothing gets copied for those, so
  verify filenames first.
- Default destination is `~/.config/opencode/agents`. Override with `OC_AGENTS_DEST=/path`.

## Adding or editing an agent

Author under `agents/`, then install (`make install-all`; sync-back first when picking up
someone's in-flight changes). **Define or change an agent via the agent authorer
(`agent-author`) rather than hand-writing** — it drives the required interview (name → description
→ scope → boundaries → automatic-review rules), enforces frontmatter shape + nested-object
`tools:` rule, encodes review loops in the hardened form, and asks for confirmation before writing.

Mirror canonical examples rather than inventing format: `agent-author.md`,
`agent-author-reviewer.md`, `question-answerer.md`, `question-answerer-reviewer.md`.

Verified against this OpenCode build:

- Frontmatter: `description:` with actionable triggers ("Use when…"), `mode:` ∈ {primary, subagent, all}, optional `temperature`, and `tools:` as a **nested object** (`bash: false`) — never a bare string like `read-only`, which silently fails to load on this build.
- Body starts with `# Agent Profile` + Role & Purpose; order process → reference material → boundaries.
- Use `<id>.md`; keep names simple so `install-agents.sh` resolves them without paths.
- For any role driving its own review loop, write the reviewer section in the *hardened* form. If unsure how to phrase it, mirror `question-answerer.md`'s Automatic Review Loop line-for-line and adjust only the reviewer name/domain specifics.
