# Software Factory Agent Plan

A software factory works best as a pipeline of specialized agents that hand off work
between them. This doc describes the phased build-out;
[`agents-bom.md`](../agents-bom.md) tracks which roles are implemented.

## Orchestration model

- **Supervisor / router**: a lightweight orchestrator receives the request and
  dispatches to a phase lead.
- Each phase has one **lead** agent that fans out to specialists and reconciles outputs.
- Hand-offs go through an explicit **artifact store** (spec → design → PR), so each
  agent sees prior context without re-deriving it.
- Human gates sit at architect sign-off and before release.

---

## Phase 0 — Foundations & guardrails (do first)

Lock down conventions *before* authoring anything:

- Format against existing canonical files (`agent-author.md`, `question-answerer.md`):
  - `description:` with actionable triggers ("Use when…").
  - `mode:` ∈ {`primary`, `subagent`, `all`}.
  - optional `temperature`.
  - `tools:` declared as a **nested object** (`bash: false`) — never a bare string like
    `read-only`, which silently fails to load on this build.
- Decide target home per role:
  - interactive/subagent roles → `~/.config/opencode/agents/<id>.md`
  - prompt-driven capabilities → `~/.agents/skills/<id>/SKILL.md`
- Naming/id rules (kebab-case, no collisions in the install dir).

1. Lock format conventions by diffing against `agent-author.md` / `question-answerer.md`.
2. Pick and record the target home for each planned role.
3. Finalize kebab-case id/naming rules; confirm no collisions against installed agents.

## Phase 1 — Core pipeline roster

The essential vertical-slice agents. Author these first so one slice can run end to end.

| Agent | Responsibility | Key capability |
| --- | --- | --- |
| Requirements Analyst | Vague asks → clear specs | Ambiguous intent → user stories + acceptance criteria |
| Solution Architect | Stack choice, system boundaries & APIs | Constraints → architecture diagram + interface contracts |
| Tech Lead / Spec Owner | Owns canonical spec others follow | Single source of truth for downstream work |

1. Author `requirements-analyst` (intent → user stories + acceptance criteria).
2. Author `solution-architect` (stack, boundaries, interface contracts).
3. Author `tech-lead` (owns canonical spec artifact).
4. Install all three (`make install MODEL=<id>`), verify they load.

> **Model** (from [`agents-bom.md`](../agents-bom.md)): `requirements-analyst` = ornith1.5-smallC, `solution-architect` = qwen4-35b (long context), `tech-lead` = ornith1.5-smallC. Author each under its assigned model.

## Phase 2 — Design

- **UI/UX Designer** — wireframes, component inventory, accessibility rules from the spec.
- **Data Modeler** — schemas, migrations, relationships; validates against architect's API contracts.
- **Risk / Security Reviewer** — threat-models early, flags compliance concerns before code exists.

1. Author `ui-designer`.
2. Author `data-modeler`; confirm it checks schemas against architect's contracts.
3. Author `risk-security-reviewer`.
4. Install and review each with its `<id>-reviewer.md`.

> **Model** (from [`agents-bom.md`](../agents-bom.md)): all Phase 2 = ornith1.5-smallC except `risk-security-reviewer` = qwen4-35b (long context).

## Phase 3 — Build

| Agent | Responsibility |
| --- | --- |
| Backend Engineer | Implements services against the architect's contracts |
| Frontend Engineer | Implements UI per designer, consuming backend stubs in parallel |
| Test Author | Writes unit/integration/e2e tests alongside features (not after) |
| Integrator | Wires modules together, resolves conflicts at contract seams |

1. Author `backend-engineer` (implements against contracts).
2. Author `frontend-engineer` (parallel with backend stubs).
3. Author `test-author` (tests authored alongside features).
4. Author `integrator` (resolves conflict at contract seams).
5. Install all four and verify load.

> **Model** (from [`agents-bom.md`](../agents-bom.md)): `backend-engineer`, `frontend-engineer` = qwen4-35b (prompt-in-unfamiliar-framework); `test-author`, `integrator` = ornith1.5-smallC.

## Phase 4 — Verify

| Agent | Responsibility |
| --- | --- |
| QA Agent | Runs test suites, reproduces failures, triages by severity |
| Reviewer (PR critic) | Adversarial review: correctness, edge cases, style drift vs spec |
| Perf / Security Linter | Static analysis, dependency CVE scan, secret detection |

1. Author `qa-agent` (suite runner + severity triage).
2. Author `reviewer` (adversarial PR/code review vs spec).
3. Author `perf-security-linter` (static analysis, CVE, secrets).
4. Install all four; confirm they're wired as subagents.

> **Model** (from [`agents-bom.md`](../agents-bom.md)): `qa-agent`, `perf-security-linter` = fd-agents-A1-35B (verify loops); `reviewer` = ornith1.5-smallC.

## Phase 5 — Ship & Operate

| Agent | Responsibility |
| --- | --- |
| Release Manager | Version bumps, changelog, CI/CD gating |
| Docs Writer | API docs, runbooks, user guides derived from actual code |
| Incident Response | Triage + hotfix on production signals |

1. Author `release-manager` (versioning, changelog, CI/CD gating).
2. Author `docs-writer` (API/runbook/user guides from real code).
3. Author `incident-response` (production triage + hotfix).
4. Install and gate release actions behind human confirmation.

> **Model** (from [`agents-bom.md`](../agents-bom.md)): `release-manager`, `docs-writer` = ornith1.5-smallC; `incident-response` = fd-agents-A1-35B (verify loop).

## Phase 6 — Orchestration layer

- The supervisor/router that dispatches phases and routes hand-offs.
- Implemented as orchestration config/guidance rather than a new "agent" per se.

1. Define the orchestrator's phase-dispatch routing rules.
2. Specify the artifact store contract (spec → design → PR) between leads.
3. Place human gates at architect sign-off and before release.
4. Implement orchestration as guidance/config; verify with one vertical slice.

> **Model** (from [`agents-bom.md`](../agents-bom.md)): `orchestrator` = `fd-ornith1.5-35b-bigC` (provider `ollama_smart`) — route on the reasoning model; ollama_smart charges per switch, not per token, so dispatch quality outweighs cost.

## Authoring reviewers alongside agents (every phase)

Every agent that produces factual or behavioral output gets an adversarial reviewer
(`<id>-reviewer.md`) written and installed **at the same time as its parent**, during the
phase that authors the parent — never deferred to a later "Phase 7" pass. The parent and
its reviewer are authored together with `agent-author`, then committed, pushed, and reviewed
as a pair at the end of the phase. Keepers of this rule: write the reviewer while still inside
the same authoring session so its language tracks the exact contract its parent hands off.

The reviewer uses the **hardened** form so it can't be silently skipped:

- Direct prohibition on skipping for speed/brevity/confidence; even a one-line answer
  requires the reviewer call.
- Explicit step ordering ("do these steps in order, do not reorder them").
- Closed escape hatch: a tool error is *not* permission to ship quietly reviewed-less —
  retry within budget; only after genuine exhaustion may you surface the blocker.
- Trigger stated as automatic/unconditional under the agent's scope.

Mirror `question-answerer.md`'s Automatic Review Loop section line-for-line when writing
this body into each child authoring its own review loop.

Per-phase checklist (fold into whichever phase authors each producer):

1. Author `<id>-reviewer.md` alongside `<id>` via `agent-author`; both live under `agents/`.
2. Write every review-loop body in the hardened form above.
3. Sanity-check each loop against the four hardened criteria before pushing that phase.

> Reviewers are authored per-parent but **reviewed together**: at the end of a phase, batch-review
> all just-authored reviewers as one pass rather than reviewing each immediately. They can be
> iterated on later — this keeps Phase-by-Phase authoring lean while still surfacing systemic
> issues across the whole set at once.

---

## Install & test workflow

1. Pick the next unimplemented row in [`agents-bom.md`](../agents-bom.md); each phase above names its agents and their assigned models.
2. Author/edit those agent files under `agents/` **only through `agent-author` and never by hand**, mirroring `agent-author`'s structure (see AGENTS.md), using the **Model** listed per role.
3. Install with `make install MODEL=<id>` (or `make install-all`).
4. Validate load — watch for the nested-object `tools:` rule failing silently.
5. Run one end-to-end vertical slice through all phases.
6. `make sync-back` to pull installed files back into `agents/`.

See [`AGENTS.md`](../AGENTS.md) and [`README.md`](../README.md) for harness mechanics.
