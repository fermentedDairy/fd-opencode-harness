# Software Factory — Agents Bill of Materials

Status tracker for the software factory roster. See
[`software-factory-plan.md`](./software-factory-plan.md) for phase rationale and ordering.

Legend: ✅ implemented · 🛠 in progress · ⬜ not started · ➖ deferred / out of scope

| Phase | Agent id | File (`~/.config/opencode/agents/`) | Mode | Status | Notes |
| --- | --- | --- | --- | --- | --- |
| 0 | *(foundations)* | — | — | ⬜ | Format/host/naming conventions locked first |
| 1 | requirements-analyst | `agent-requirements-analyst.md` | subagent | ⬜ | intent → user stories + acceptance criteria |
| 1 | solution-architect | `agent-solution-architect.md` | primary | ⬜ | stack, boundaries, interface contracts |
| 1 | tech-lead | `agent-tech-lead.md` | primary | ⬜ | owns canonical spec artifact |
| 2 | ui-designer | `agent-ui-designer.md` | subagent | ⬜ | wireframes, component inventory |
| 2 | data-modeler | `agent-data-modeler.md` | subagent | ⬜ | schemas/migrations vs API contracts |
| 2 | risk-security-reviewer | `agent-risk-security-reviewer.md` | subagent | ⬜ | early threat model + compliance |
| 3 | backend-engineer | `agent-backend-engineer.md` | subagent | ⬜ | implements services against contracts |
| 3 | frontend-engineer | `agent-frontend-engineer.md` | subagent | ⬜ | UI per designer, parallel with stubs |
| 3 | test-author | `agent-test-author.md` | subagent | ⬜ | tests alongside features |
| 3 | integrator | `agent-integrator.md` | subagent | ⬜ | wires modules at contract seams |
| 4 | qa-agent | `agent-qa-agent.md` | subagent | ⬜ | runs suites, triages by severity |
| 4 | reviewer | `agent-reviewer.md` | subagent | ⬜ | adversarial PR / code review |
| 4 | perf-security-linter | `agent-perf-security-linter.md` | subagent | ⬜ | static analysis, CVE scan, secrets |
| 5 | release-manager | `agent-release-manager.md` | primary | ⬜ | versioning, changelog, CI/CD gating |
| 5 | docs-writer | `agent-docs-writer.md` | subagent | ⬜ | API/runbook/user guides from code |
| 5 | incident-response | `agent-incident-response.md` | primary | ⬜ | production triage + hotfix |
| 6 | orchestrator | `agent-orchestrator.md` | primary | ⬜ | supervisor/router; config-level, not a new agent per se |

## Reviewers (hardened form) — attach to each factual/behavioral producer

Every role that emits output should have an `<id>-reviewer.md`. Status below is the **parent**
role only; reviewers are optional but recommended for all ✅ / 🛠 rows.

| Parent | Reviewer id | File | Status |
| --- | --- | --- | --- |
| *(all producers)* | `<id>-reviewer` | `<id>-reviewer.md` | ⬜ |

---

### How to use this BOM

1. Pick the next unimplemented row in phase order and author its `.md` under `agents/`,
   mirroring `agent-author.md` structure (process → reference material → boundaries).
2. Set the status cell to `🛠` while editing, then `✅` once installed & load-verified.
3. For any role driving its own review loop, write the reviewer section in the hardened form
   and create the paired `<id>-reviewer.md` (see Phase 7 of the plan).
4. Keep mode realistic: most specialists are `subagent`; interactive leads/most-operated roles
   may be `primary`.
