# Triggering the Orchestrator Agent

The orchestrator is the software-factory supervisor/router. You don't set a separate
"goal" setting — **the goal IS your prompt**. Hand the orchestrator an objective and it drives
routing across phases 1–5, dispatching specialists as subagents and holding human gates.

Agent definition: `agents/orchestrator.md` · mode: `primary` · model: `fd-ornith1.5-35b-bigC` (provider `ollama_smart`). Routing quality outweighs dispatch cost here; ollama_smart models charge per model switch, not per token. The agent name comes purely from the filename
minus `.md`, so this agent is referenced as `--agent orchestrator`.

## 1. One-shot headless run (scripts / CI)

```bash
opencode run --agent orchestrator "We should build a billing service"
opencode run -m fd-ornith1.5-35b-bigC --agent orchestrator "Plan shipping v2 of the API"
opencode run --agent orchestrator -f spec_draft.md --format json "Route this through phases 1–3"
```

`--agent <name>` selects the agent; the message after is your prompt. Works because OpenCode discovers
custom agents under the current project (`agents/`).

## 2. In the TUI (interactive)

On V2 the root `opencode` command has **no** `--agent` flag. Start normally, then switch mid-session with
the `/agents` slash command → pick **orchestrator**:

```bash
opencode .            # open TUI in this directory
> /agents             # choose orchestrator
> Coordinate building X across design and build phases
```

Or launch straight into an orchestrated session:

```bash
opencode mini --agent orchestrator "Start phase 1 requirements analysis"
```

## 3. Make it the default in config

Set `default_agent` so every new session starts as orchestrator. Put this in global
`~/.config/opencode/opencode.json(c)` or a project `opencode.jsonc`:

```jsonc
{
  "$schema": "https://opencode.ai/config.json",
  "default_agent": "orchestrator"
}
```

Config changes apply live — OpenCode watches the file. Do not restart to activate.

## What using the orchestrator on a goal actually does

| Stage | What happens |
| --- | --- |
| Receive goal | Restates it into one sentence, pins which phase it enters (1 core → 2 design → 3 build → 4 verify → 5 ship) |
| Dispatch | Spawns the right specialist(s) as background subagents with prior context attached |
| Reconcile | Merges multiple specialists' outputs into one hand-off; names who owns the final word |
| Hold gates | Pauses for **architect sign-off before build** and **release confirmation before any ship/publish** |

Phase → lead mapping: core pipeline = `requirements-analyst → solution-architect → tech-lead`; design =
`ui-designer, data-modeler, risk-security-reviewer`; build = `backend-engineer, frontend-engineer, test-author, integrator`;
verify = `qa-agent, reviewer, perf-security-linter`; ship & operate = `release-manager, docs-writer, incident-response`.

## Caveats

- **It routes — it doesn't execute.** No code edits, deploys, version bumps, publishing, or CI/CD triggers.
  Every mutating action belongs to a role behind its own human gate.
- **Gates still fire in an unsupervised run.** Even headless (`opencode run`), nothing auto-proceeds past
  architect sign-off or release publish — it pauses and states what it's waiting on. It does not silently
  complete a full "build-and-ship" loop on its own.
- **No fabricated verification.** Only confirmed state from upstream verdicts (QA pass/fail, review verdicts,
  linter results) is recorded; presumed/"should be fine" stays unverified.
- **Autonomous runs don't finish silently.** If something genuinely blocks the next step, open questions are
  listed at the end rather than mid-output — but routing scope creep and inventing new agents/roles are defects too.
