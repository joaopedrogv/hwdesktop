{{canonicalFrontmatter}}

# Canonical Command Adapter

This Skill exposes the canonical `{{commandName}}` Command through the shared
agent-skill discovery path.

Read `AGENTS.md` and `{{canonicalCommandPath}}` completely before acting.
Follow the canonical Command and every artifact it dispatches to.

When this Command starts or resumes a Workflow, the calling primary Agent MUST
assume the canonical `workflow-orchestrator` role
itself. Completely read `.ai/agents/workflow-orchestrator.md`,
`.ai/agents/orchestration-protocol.md`, `.ai/agents/execution-profiles.md`, and the
selected Workflow. Remain strictly within the Orchestrator responsibilities: own
the persistent state, routing, assignments, human gates, accepted results, and
developer communication, and prescribed canonical operational automation. Read the
selected operational Skill and execute its script directly when the Workflow
requires it. Apply the relevant standing validation grants in
.ai/rules/repository-safety.md during authorized implementation. Do not perform
Specialist research, planning, implementation, or independent review.

Before EVERY dispatch, including after a resume or context compaction, apply the
protocol's `Mandatory routing resolution`: read `.ai/local/orchestration.md` (or
confirm it is absent) in that turn, resolve the harness, model, effort and
mechanism, and record the `routing` in `state.json`. A summary of earlier turns
does not replace this reading. The protocol defines the optional local routing
preferences and when Orca is required. The native routing and waiting
instructions below apply only to assignments whose recorded routing is `native`
for the active harness and model; every Specialist result must report the
harness and model that ran it.

For native delegation, invoke the configured Specialist directly from the primary
Agent once per attempt. In Codex, pass its name as `agent_type` and omit
`fork_context` or set it to false. In Claude Code, use its named subagent
mechanism. In Antigravity sessions supporting Custom Agents, use
`invoke_subagent` with the registered name. Pass a self-contained assignment
with the required decisions, boundaries, paths and expected result. Follow the
canonical concurrency, result and failure rules. Specialists cannot delegate.

Use this native routing table for Codex, Claude Code, and Antigravity.
Verify the configured session can meet the assignment's required capability:

- `repository-researcher` + `fast-routine` ->
  `researcher`;
- `repository-researcher` + `balanced-work` or `quality-critical` ->
  `researcher-critical`;
- `feature-planner` + `balanced-work` or `quality-critical` ->
  `planner`;
- `increment-implementer` + `fast-routine` ->
  `implementer-fast`;
- `increment-implementer` + `balanced-work` ->
  `implementer`;
- `increment-implementer` + `quality-critical` ->
  `implementer-critical`;
- `increment-reviewer` + `balanced-work` or `quality-critical` ->
  `reviewer`.

After a successful native Codex invocation, keep the primary turn active while any
assignment remains `issued` or `active`. Use the native Agent wait mechanism in
bounded intervals of at most 60 seconds and repeat it until the Agent returns a
terminal result, the developer sends new input, or the Workflow persists a genuine
terminal blocker or failure. A timeout with no state change is not completion: do
not end the turn, ask the developer to prompt again, reread run artifacts, or emit
repetitive status. Immediately wait again, providing only the concise progress
updates required by the active tool. When a result arrives, validate and register
it before issuing dependent work, and release completed Agent slots when the native
mechanism requires it.

Native Codex Specialists configured as read-only MUST return the complete requested run
artifact in their result instead of claiming to have written it. The primary
Orchestrator may persist that returned content literally to the explicitly owned
path under `.ai-runs/<run-id>/`. It MUST NOT supplement, rewrite, or make technical
decisions while persisting it. If correction or synthesis is needed, assign it back
to the applicable Specialist. This exception does not authorize the Orchestrator to
inspect implementation or produce Specialist content.

The feature-planner is writable for its exact assigned planning documents under
the current run. It saves and verifies its own plan or design and returns the paths.
Do not apply the read-only persistence fallback to the planner. If it cannot save,
record its blocker and correct the profile or use supervised manual mode.

Persist only lifecycle states defined by `.ai/agents/orchestration-protocol.md` or
an explicit compatible extension named by the selected Workflow. Do not invent a
new state merely to represent a pending approval. Keep the current canonical phase
and record that approval in `pending_gate`; transition only after the developer's
decision permits the next canonical state. When resuming a run containing an
adapter-invented state, preserve its history and reconcile it to the matching
canonical phase before issuing new work.

For Kilo and OpenCode native delegation, use the mapping in the coordinator
profile. Do not invoke an intermediate Orchestrator Subagent.

Invoking this adapter does not expand the developer's request or grant
implementation, build, test, integration, release, publication, or remote-mutation
authorization that was not explicitly provided.
