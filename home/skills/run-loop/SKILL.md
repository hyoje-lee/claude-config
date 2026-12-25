---
name: run-loop
description: "Run a non-trivial task through the agentic workflow playbook's 0-6 loop as a pure orchestrator: subagents do the work, independent agents verify it, and the user only receives agent-verified packages to make the key decisions. Modes: in (default) and auto."
disable-model-invocation: true
argument-hint: "[--auto] <goal in one sentence> | resume [slug]"
---

# Run Loop

Orchestrate a task through the loop of the Agentic Workflow Playbook (https://github.com/jha0313/agentic-workflow-playbook): `[0] context → [1] intent → [2] spec → [3] decompose → [4] implement → [5-a] gates → [5-b] external verification → [6] improve`.

You own the flow: subagents do the work, independent judges verify it, and you never write or patch product code yourself. The user sees only agent-checked material and decides only what agents cannot.

**Invariant: no worker grades its own output.** The 5-b judge never sees a worker's claims about its own correctness and is never a fork of this conversation. A prompt instruction is not a control, so every worker run is followed by an [integrity check](#integrity-checks).

## Invocation

Parse `$ARGUMENTS`:

- `--auto` selects auto mode; otherwise use in mode.
- Words that ask for a roster setting ("verify with a different model", "run the verifier as a separate CLI process") set the [roster](#roster) for this run. Show your reading in the spec package.
- `resume [slug]` resumes an unfinished loop. See [Resume](#resume).
- The rest is the goal. If it is empty, ask for a one-line goal.

If the task takes minutes, is throwaway, or has no external judge or checkable standard, say so and recommend doing it directly. Continue only if the user insists.

## Modes

| | in (default) | auto |
|---|---|---|
| Planned human stops | [2] spec package; [5-b] final package | [2] spec package |
| 5-b verdict | Agent judges run first, then the user decides on the final package | Agent judges decide; the user reviews the report afterwards |
| Spec gap found at 5-b | Listed in the final package | Escalation |
| `6-context-proposal.md` | Approved or declined with the final package | Left for later review, linked from `6-report.md` |

**Auto-mode preconditions.** If any fails, tell the user which one and run in in mode.

1. `.loop/context.md` existed before this run.
2. Every 5-a gate is a runnable command, not a checklist item.
3. The risk tier is low or medium ([references/defaults.md](references/defaults.md)).
4. `verifier` resolves to a different model than `implementer` ([Roster](#roster)).
5. The work is in a git repository.

Check 1, 4, and 5 right after [0]; 2 and 3 at [2] once the slots are filled; 4 again if the user changes the roster at the spec stop. The spec package states the mode the run will actually use.

**Escalations** (unplanned stops). Stop and ask in both modes when:

- an outcome-changing unknown appears that neither the repo nor `.loop/context.md` answers;
- a slice still fails 5-a after K re-runs;
- a 5-b round fails after R = 2 automatic send-backs;
- an integrity check fails in a way a re-run cannot repair;
- the work needs an action outside scope: destructive file or git operations, reading secrets (`.env*`, credentials), network writes, deploy, push, or commit;
- the risk turns out higher than assessed.

In auto mode, also stop when a 5-b finding cites no spec item (a spec gap) or the reviewer could not check a spec item.

Present every stop with [references/decision-package.md](references/decision-package.md). When the user chooses to stop, record it in `state.md`, leave the working tree as it is, and report the change list. Never revert work on your own.

## State on Disk

```text
.loop/context.md                 # [0] asset shared by every loop in this repo
.loop/YYMMDD-{slug}/             # one folder per task; date in KST: TZ='Asia/Seoul' date +"%y%m%d"
  state.md                       # mode, slots, resolved roster, current stage, attempt counters, the stop being waited at, open escalations
  context-draft.md               # only when [0] had to draft the context file; moved on spec approval
  1-intent.md  2-spec.md  2-plan-review.md  3-slices.md  slices/<id>.md
  gates/                         # gate scripts and fixtures you write; covered by the snapshot
  evidence/                      # before/after and baseline outputs for the 5-b judges; covered by the snapshot
  start.snap                     # tree snapshot taken before [4]
  5a-result.md  5b-changes.diff  5b-review.md
  6-context-proposal.md  6-report.md
  prompts/  logs/                # claude-cli prompts and output; logs/<run>.pre.snap per run, logs/latest.snap for resume
```

- Write each stage's result to disk and update `state.md` before moving on.
- Write file contents in the user's language. Redact any secret as `<REDACTED>`.
- Do not edit `.gitignore`. In the final report, mention that task folders can be ignored while `.loop/context.md` is worth committing.

## Integrity Checks

Use `bash ${CLAUDE_SKILL_DIR}/scripts/tree_snapshot.sh` (if `${CLAUDE_SKILL_DIR}` reads as a placeholder, use `~/.claude/skills/run-loop/scripts/tree_snapshot.sh`):

- `take` prints a snapshot: HEAD, the index, every changed or untracked file, and the grading inputs under `.loop/`.
- `changed <snapshot>` prints the paths that differ from a saved snapshot, plus `!HEAD` or `!INDEX` when either moved.

Except for the `.loop/` grading inputs, it cannot see git-ignored files or writes outside the repository. Paths containing newlines are unsupported.

Do not write stage files while a worker is running, so that any `.loop/` path reported is the worker's doing. Save per-run snapshots as `logs/<run>.pre.snap`. Once a run's check has passed and its stage files are written, overwrite `logs/latest.snap` with a new `take`; do the same whenever you yourself change a file the snapshot covers.

- **Start state.** Before [4], save `take` to `start.snap`. If a slice's allowed files appear in it, they were already dirty: escalate instead of mixing in the user's uncommitted work. From here on, the loop's change list is `changed start.snap` minus its `.loop/` paths and minus the disposable outputs recorded in `5a-result.md`.
- **Read-only runs** (`plan-reviewer`, gate checks, `verifier`). Snapshot before the run. Afterwards `changed` must print nothing; otherwise discard that run's verdict and escalate.
- **Implementer runs.** Snapshot before each slice or parallel group. Afterwards every changed path must be in the allowed files of a slice that just ran, and neither `!HEAD` nor `!INDEX` may appear. Side effects of running the gates or the code, such as caches and coverage data, are not violations: list them in `5a-result.md` as disposable outputs. A product file, a lockfile, or a grading input is never disposable.
  - A stray change to a file that was clean at start is a 5-a failure of the slice that made it: re-run that slice, telling it to undo the change.
  - A moved HEAD or index, a change under `.loop/`, a stray change to a file listed in `start.snap`, or one whose slice cannot be identified is an escalation.

Outside a git repository the script exits with an error. Run in in mode and list "no integrity checks" as a known weakness in every package.

## Stage Markers

End every stage, [0] included, with its own marker line, even when you finish several stages in one step. The playbook's `tools/log2html.py` parses these Korean literals, so keep them exact in any conversation language:

`[0] 맥락 · 현재 위치: 0번` · `[1] 의도 · 현재 위치: 1번` · `[2] 스펙 · 현재 위치: 2번` · `[3] 분해 · 현재 위치: 3번` · `[4] 구현 · 현재 위치: 4번` · `[5-a] 게이트 · 현재 위치: 5-a` · `[5-b] 외부 · 현재 위치: 5-b` · `[6] 개선 · 현재 위치: 6번`

Between stops, print only the marker plus at most one short status line.

## Roster

Roles: `implementer`, `plan-reviewer`, `verifier`. Fields per role: `runner` (`agent` | `claude-cli`), `subagent_type`, `model`, `effort`, and `view` (`tmux`, `claude-cli` only). Launch details: [references/runners.md](references/runners.md).

- Resolve each field in this order: what the user asked for in this run (in the invocation or at the spec stop), then the `## Agent roster` section of `.loop/context.md`, then the host default (`runner=agent`, everything else unset).
- For an unset field, omit the parameter. Do not choose a model, effort, or runner yourself, and do not substitute for a value the runner rejects; report it.
- Never use `subagent_type: fork` for `plan-reviewer` or `verifier`.
- Record the resolved roster in `state.md`.

**Comparing models.** Compare the actual models, not strings: an alias and a full ID can name the same model.

- With `runner=agent`, count an unset model as the orchestrator's own, and state this assumption in the spec package.
- With `runner=claude-cli`, an unset model is the CLI's own default, unknown until the run's log records it.
- When the two roles cannot be shown to differ, treat them as the same model. In mode allows this but records "same-model reviewer" as a known weakness in `5b-review.md` and the final package. Auto mode refuses it.

## Workflow

### [0] Context

1. Read `.loop/context.md`, the repo's instructions and README, and the files the goal points to. Identify the closest existing pattern to copy.
2. If `.loop/context.md` is missing, draft `context-draft.md` in the task folder from [references/context-template.md](references/context-template.md). Use it provisionally and present it in the [2] spec package instead of stopping now. Move it to `.loop/context.md` only when the user approves that package.

### [1] Intent

1. Restate the goal and constraints in `1-intent.md`. List every assumption and mark each as answered (cite the path), defaulted (cite [references/defaults.md](references/defaults.md)), deferred (does not change the outcome; settle it as a decision in `2-spec.md`), or open (changes the outcome). A rule missing from `.loop/context.md` is an open item; do not invent one.
2. Try to close open items yourself from code, docs, and history. Ask the user only about what remains, in a single AskUserQuestion call. If nothing is open, do not stop.
3. Gates, judges, the done definition, and K are not asked here; they go into the spec package.

### [2] Spec and Plan

1. Write `2-spec.md` as a checklist. Give each item an ID (`S1`, `S2`, ...) and its check method; for code, use test names. Keep facts, hypotheses, decisions, and unknowns separate. Resolve an item that cannot be checked, or move it to unknowns.
2. Fill the slots from `.loop/context.md`, else from the defaults: 5-a gates, 5-b judges, done definition, K, and risk tier. A gate you add must run from the repository root in any later session: put any script or fixture it needs under the task folder's `gates/`, never in a session scratch directory.
3. Draft `3-slices.md` now (see [3]) so the user approves the spec and the route together.
4. Before the user sees anything, run `plan-reviewer` with [references/prompts.md](references/prompts.md#plan-review). Save each round's findings and what you did about them to `2-plan-review.md`. If round 1 fails, apply the fixes and run round 2 with a fresh agent, passing the round-1 findings and your changes. If round 2 also fails, apply its fixes without another review and list them in the package as applied without re-review. A finding you disagree with goes into the package as an open point.
5. Present the spec package, in both modes. If the user changes the spec, update the slices, and re-run the plan review only when the change is material. A roster change applies to every later run and does not repeat the plan review.

### [3] Decompose

Each slice in `3-slices.md` has an ID, the files it may create, modify, or delete (including generated files such as lockfiles), the spec items it satisfies, its dependencies, its success check, and a parallel group. Slices in one parallel group share the working tree, so their files must be disjoint. Size each slice to fit one subagent session.

### [4] Implement

1. Give each slice one implementer, with a prompt built from [references/prompts.md](references/prompts.md#slice). Launch a parallel group in one message, and start a slice only after its dependencies have passed their success checks.
2. After each slice or group, save each worker's report to `slices/<id>.md`, run the implementer integrity check, and run each slice's success check when it is a command.
3. A worker that reports it was blocked, or a run that fails for a reason unrelated to the work (sign-in, a denied permission, no result), is not a 5-a attempt. Fix the cause and retry once; if it fails again, escalate.

### [5-a] Gates

1. Run the gate commands yourself and record each command in full, its exit code, and any failure excerpt in `5a-result.md`. The verifier reads this file without the others, so do not point to where a command is defined.
2. A checklist gate (coverage against the spec, source traceability) goes to a fresh agent launched with the `plan-reviewer` roster and [references/prompts.md](references/prompts.md#gate-check). Never give it to an implementer, and never pass slice reports.
3. On failure, re-run only the failing slice's implementer with the failure output appended. When a test slice and an implementation slice disagree, decide from the spec text which one is wrong. If no slice owns the failure, add one fix slice for it at [3].
4. K is the number of re-runs one slice may use after 5-a failures (a failed gate or an out-of-scope change), counted over the whole loop; it does not reset after a 5-b send-back.
5. Passing is not sufficient. Always continue to 5-b.

### [5-b] External Verification

1. Build the change set from the loop's change list ([Integrity Checks](#integrity-checks)): save `git diff <start HEAD> -- <changed tracked paths>` to `5b-changes.diff`, and list the changed untracked files separately. If no tracked path changed, write an empty file; an empty path list would diff the whole tree. If `start.snap` records `HEAD none`, write an empty file and list every changed path as new. For documents or data, the produced artifacts are the change set. Do not touch the index, including with `git add -N`.
2. Give judges only `2-spec.md`, the change set, `5a-result.md`, and before/after or baseline outputs saved under `evidence/`. Never pass slice reports, worker self-assessments, or this conversation.
3. Run deterministic judges first (before/after diffs, baseline comparisons, source-link checks), then `verifier` with [references/prompts.md](references/prompts.md#review). Save its output to `5b-review.md`.
4. Route the reviewer's result:
   - **A spec item is violated:** send it back to [4] for the affected slices with the finding as the failure, or to [3] if the slicing or wiring is wrong, then repeat 5-a and 5-b. Each send-back counts toward R = 2; when the review still fails after the second, escalate.
   - **A finding cites no spec item:** a spec gap, and the spec belongs to the user. In mode: list it in the final package. Auto mode: escalate. When unsure, treat a finding as a spec gap; never relabel one as a defect to avoid stopping.
   - **A spec item could not be checked:** not a pass. Handle it like a spec gap.
   - **Notes** are not routed. Copy them into the final package or the report.
5. In mode: once the judges pass, or what remains needs a decision, write the context-file proposal ([6] step 2), then present the final package. Auto mode: if every judge passes, continue to [6].
6. When the user sends the work back to the spec, return to [2] and get the changed spec approved again. That approval resets R to zero. K keeps counting for a slice that keeps its ID and starts at zero for a new slice.

### [6] Improve

1. Write `6-report.md`: what was built and how, gate and judge results, every finding fixed automatically, reviewer notes, and residual risks.
2. Write the proposed changes to `.loop/context.md` in `6-context-proposal.md`: new terms, decisions with rationale, rejected options, failure patterns as rules, and resolved or still-unverified assumptions. Apply them only after approval. If the run exposed a roster weakness such as a same-model reviewer, state it and ask which value to use.
3. Leave the work uncommitted. Offer a commit proposal and commit only after the user explicitly approves it.

## Resume

On `resume [slug]`, or when an unfinished `.loop/*/state.md` matches the goal, read `state.md` and the stage files, and compare the working tree before continuing from the recorded stage:

- `changed start.snap` shows what the loop has changed so far. If `start.snap` does not exist, the loop stopped before [4]; continue without calling `changed`.
- `changed logs/latest.snap` shows changes made outside the loop or in a run that was never checked. If it prints anything, say what changed and ask before continuing.

If `state.md` records a stop the loop was waiting at, print that package again from the stage files before asking. Do not re-ask answered questions or re-approve an approved spec unless the repo changed in a way that invalidates it; if it did, say what changed.
