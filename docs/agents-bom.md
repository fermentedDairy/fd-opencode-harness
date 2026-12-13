# Software Factory — Agents Bill of Materials

Status tracker for the software factory roster. See
[`software-factory-plan.md`](./software-factory-plan.md) for phase rationale and ordering.

Legend: ✅ implemented · 🛠 in progress · ⬜ not started · ➖ deferred / out of scope

| Phase | Agent id | File (`~/.config/opencode/agents/`) | Mode | Model | Status | Notes |
| --- | --- | --- | --- | --- | --- | --- |
| 0 | *(foundations)* | — | — | — | ⬜ | Format/host/naming conventions locked first |
| 1 | requirements-analyst | `agent-requirements-analyst.md` | subagent | fd-ornith1.5-35b-smallC | ⬜ | intent → user stories + acceptance criteria |
| 1 | solution-architect | `agent-solution-architect.md` | all | fd-qwen4-35b | ⬜ | stack, boundaries, interface contracts (long context); `all` so orchestrator can route to it |
| 1 | tech-lead | `agent-tech-lead.md` | all | fd-ornith1.5-35b-smallC | ⬜ | owns canonical spec artifact; `all` so orchestrator can route to it |
| 2 | ui-designer | `agent-ui-designer.md` | subagent | fd-ornith1.5-35b-smallC | ⬜ | wireframes, component inventory |
| 2 | data-modeler | `agent-data-modeler.md` | subagent | fd-ornith1.5-35b-smallC | ⬜ | schemas/migrations vs API contracts |
| 2 | risk-security-reviewer | `agent-risk-security-reviewer.md` | subagent | fd-qwen4-35b | ⬜ | early threat model + compliance (long context) |
| 3 | backend-engineer | `agent-backend-engineer.md` | subagent | fd-qwen4-35b | ⬜ | implements services against contracts (prompt-in framework) |
| 3 | frontend-engineer | `agent-frontend-engineer.md` | subagent | fd-qwen4-35b | ⬜ | UI per designer, parallel with stubs (prompt-in framework) |
| 3 | test-author | `agent-test-author.md` | subagent | fd-ornith1.5-35b-smallC | ⬜ | tests alongside features |
| 3 | integrator | `agent-integrator.md` | subagent | fd-ornith1.5-35b-smallC | ⬜ | wires modules at contract seams |
| 4 | qa-agent | `agent-qa-agent.md` | subagent | fd-agents-A1-35B | ⬜ | runs suites, triages by severity (verify loop) |
| 4 | reviewer | `agent-reviewer.md` | subagent | fd-ornith1.5-35b-smallC | ⬜ | adversarial PR / code review |
| 4 | perf-security-linter | `agent-perf-security-linter.md` | subagent | fd-agents-A1-35B | ⬜ | static analysis, CVE scan, secrets (verify loop) |
| 5 | release-manager | `agent-release-manager.md` | primary | fd-ornith1.5-35b-smallC | ⬜ | versioning, changelog, CI/CD gating |
| 5 | docs-writer | `agent-docs-writer.md` | subagent | fd-ornith1.5-35b-smallC | ⬜ | API/runbook/user guides from code |
| 5 | incident-response | `agent-incident-response.md` | primary | fd-agents-A1-35B | ⬜ | production triage + hotfix (verify loop) |
| 6 | orchestrator | `agent-orchestrator.md` | primary | fd-ornith1.5-35b-smallC | ⬜ | supervisor/router; config-level, not a new agent per se |

## Reviewers (hardened form) — authored alongside each producer

Every role that emits output has a paired `<id>-reviewer.md`, written and installed during the
same phase as its parent via `agent-author` (see "Authoring reviewers alongside agents" in
[`software-factory-plan.md`](./software-factory-plan.md)). The reviewer's hardened review loop
tracks the exact contract its parent hands off. Status here reflects the **parent** row; the
paired reviewer shares it. All reviewers from a completed phase get batch-reviewed together at
phase end, then remain improvable thereafter.

| Parent | Reviewer id | File | Status |
| --- | --- | --- | --- |
| *(all producers)* | `<id>-reviewer` | `<id>-reviewer.md` | ⬜ |

---

### How to use this BOM

1. Pick the next unimplemented row in phase order and author its `.md` under `agents/` **exclusively via `agent-author` — never create or edit an agent file by hand**, mirroring `agent-author.md`'s structure (process → reference material → boundaries).
2. **Assign a model** before marking it done — set the Model cell from `—` to the concrete
   model id you want for that agent, and mirror it in the file's frontmatter/body if the agent
   drives its own session. The current roster uses a tight **three-model cluster** to keep LLM
   switch-penalties low (see below); reuse those models rather than introducing new ones unless
   a task genuinely needs them.
3. Set the status cell to `🛠` while editing, then `✅` once installed & load-verified.
4. For any role driving its own review loop, write the reviewer section in the hardened form
   and create the paired `<id>-reviewer.md` (see Phase 7 of the plan).
5. Keep mode realistic: most specialists are `subagent`; interactive leads/most-operated roles
   may be `primary`.

**Mode & orchestration.** When Phase 6 wires up the orchestrator router (which calls other
roles via `tools.subagent`), any role it needs to route *to* must be invocable as a subagent — so
technical leads that also run interactively should be `mode: all`, not `primary`. Currently
`solution-architect` and `tech-lead` are `all` for this reason. **Operational / high-blast-radius
roles (`release-manager`, `incident-response`) stay `primary` on purpose**: they sit behind a
human gate before execution and shouldn't be auto-fired by an unsupervised loop. The `orchestrator`
itself stays `primary` unless something above it ever routes through it.

#### Current model assignments

Three models cover all sixteen slots; every non-default runs at ≥79 tok/s alongside the default
so switches stay cheap on this card.

| Role | Model | Decode | Notes |
| --- | --- | --- | --- |
| Fleet default (~10 agents) | `fd-ornith1.5-35b-smallC` | ~79 tok/s | Agentic RL recipe — tuned for search→tool→verify fan-out. Covers requirements-analyst, tech-lead, ui-designer, data-modeler, test-author, integrator, reviewer, release-manager, docs-writer, orchestrator. |
| Long-context / unknown-stack coding | `fd-qwen4-35b` | ~51 tok/s | Native M-token context via hybrid attention + n-gram embeddings → best fit for whole-repo design or prompt-in-unfamiliar-framework work. Slower decode is acceptable where capacity dominates rate. Architecture verified A3B-active (256 experts top-8). |
| Tool-chain verify loops | `fd-agents-A1-35B` | ~79 tok/s | Purpose-built search→tool→verify chains. Covers qa-agent, perf-security-linter, incident-response. Short 16k context is fine for focused tool runs; not for long-spec tasks. |

> `Model = —` means "not yet assigned." Fill it in during authoring rather than leaving rows
> half-configured at completion.
