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

### The flow it orchestrates (end to end)

The orchestrator doesn't produce any of the work itself — it runs a supervisor loop that moves an objective through five phases and holds human gates at the right moments. Each phase owns one **lead** agent that fans out to specialists; every hand-off travels through an explicit **artifact store** (`spec → design → PR`) so each downstream role starts with prior decisions already in hand rather than re-deriving them. The loop is:

1. **Receive the goal.** Restate it back in one sentence and pin which phase it actually enters (1 core → 2 design → 3 build → 4 verify → 5 ship). If scope is vague, start in requirements and route forward from there instead of pretending scope is settled.
2. **Dispatch the owning lead** via `tools.subagent`, attaching the relevant artifact-store entry as context. Within a phase the lead spawns its own specialists (e.g. build = backend + frontend + test-author + integrator running in parallel), then reconciles their outputs into one coherent hand-off naming who owns the final word.
3. **Hold the gate where it belongs.** After architecture is defined but before build proceeds, pause for architect sign-off. Before any release/publish/deploy, pause again. Neither gate is auto-proceeded past — even headless.
4. **Reconcile & advance.** Merge multiple specialists' deliverables into a single hand-off, keep the artifact store honest (record only confirmed state), then move to the next phase's lead.
5. **Close with open questions** when autonomous — list remaining blockers at the end rather than pausing mid-output for back-and-forth.

**When an autonomous run hits a hard stall** (compile blocker nobody can clear, repeated identical failures across specialists, or output that fails its own review), it doesn't spin forever: it recovers by undoing bad state instead — identify the last known-good commit, dispatch `git-interface` to roll back that slice under explicit caller authorization, re-dispatch fresh subagents carrying prior context to fix the exact defect, re-run and re-verify green, and escalate to a human only if steps 2–4 fail. See [`agents/orchestrator.md`](../agents/orchestrator.md) → "Failure Recovery — Rollback Then Redispatch".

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
