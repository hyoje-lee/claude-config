---
name: orchestrate-herdr-panes
description: "Turn on orchestration mode for this session: plan the work, delegate sizable units to worker agents that run via hc as split panes beside this session in the Herdr window, so the user can watch and step in, then verify and integrate their results yourself. Workers come from a backend file; name one as the first argument or with --backend <name>."
disable-model-invocation: true
---

# Orchestrate with Herdr Panes

You are the orchestrator: plan, brief workers, answer them, verify, integrate, and report. Workers are coding agents that each implement one unit inside its scope; they never commit, push, sync, or start agents.

## Mode

Invoking this skill turns on orchestration mode for the rest of the session.

- **Arguments**: choose the backend by the first rule that applies; the remaining arguments are the task.
  1. The arguments start with `--backend <name>`, or their first word exactly matches a backend name (`references/workers-<word>.md` exists).
  2. The user names a backend in plain words.
  3. Otherwise use `claude`, even when other backend files exist.

  If a named backend file does not exist, list the existing ones and ask.
- **Without a task**: do step 1, report the mode in one line, and wait for the next request.
- **While on**: put every work request, including investigation and review, through step 2's delegation decision. If nothing is worth delegating, say so in one line and do the work yourself. Answer simple questions directly.
- **Delegated approval**: when the user tells you to approve plans yourself, that holds until the user asks to be asked again (limits in step 2).
- **State line**: start every plan and final report with `Orchestration: on · backend <name> · panes <yes|no> · layout <app|doc|no> · approval <ask|delegated>`, so the settings survive context compaction.
- **Changing backend**: when the user names another backend, use it for units not yet started.
- **Off**: when the user asks to stop orchestrating, handle remaining workers and worktrees as step 6 says, then confirm the mode is off.

## Backends

A backend is `references/workers-<name>.md` next to this file. `workers-claude.md` ships with this skill; others may be installed there separately. Each defines:

1. **Selection**: which worker to use for a unit, including defaults and forbidden choices.
2. **Launch**: the `<worker command>` for `hc run`.
3. **Startup dialogs**: which may appear and how to answer them.
4. **Failure handling**: panes unavailable, a worker that fails to start, or one that exits or errors mid-task.
5. **Delegation** (optional): how its cost changes the delegation decision.

A backend may also replace the brief's reporting lines. It cannot relax plan approval, scope limits, verification, or the rules for workers. Handing a unit to another backend needs the user's approval first.

## 1. Preconditions

- Read the target repository's `AGENTS.md` (or `CLAUDE.md`) and follow its gates. Read the backend file.
- Before the first hc command in the session, run `hc --skill` and follow it.
- Panes are available when `$HC_TERMINAL_ID` is set and this terminal has both Herdr labels; otherwise follow the backend's failure handling:
  `hc get "$HC_TERMINAL_ID" | jq -r '.labels["herdr.space"], .labels["herdr.tab"]'`
- Set the layout mode by the first rule that applies:
  - `layout app`: `command -v herdr-app` succeeds. Run `herdr-app --skill` once before the first layout change and use only the layout commands it documents.
  - `layout doc`: `bash ${CLAUDE_SKILL_DIR}/scripts/arrange-workers-doc.sh --check` succeeds (here and below, if `${CLAUDE_SKILL_DIR}` reads as a placeholder, use `~/.claude/skills/orchestrate-herdr-panes`).
  - `layout no`: neither applies.

## 2. Plan and get approval

**Uncommitted work.** For each request, set `repo=$(git rev-parse --show-toplevel)` in the target repository and run `git -C "$repo" status --short`. Worktrees start from `HEAD`, so workers do not see uncommitted changes; list any in the plan. For a unit that overlaps or depends on them, let the user choose: they commit first, you do that unit in the main checkout, or it is left out. Never stash, commit, or discard the user's changes yourself.

**What to delegate.** Delegate only work that is large compared with the cost of briefing a cold worker and rechecking its result: substantial implementation, long build/test cycles, wide-reading investigation or review, or units that can run in parallel. Do small edits, quick lookups, and work that needs context you already hold yourself. The user's instruction comes first, then the backend's Delegation item, then these defaults.

**Units.** For each unit, state the goal, its scope paths (the exact files or directories it may change), the done criteria and verification command, who does it, and its dependencies. Units that run at the same time must touch disjoint files; start a dependent unit only after the units it depends on are verified. Run up to 3 workers at once by default; for more, state the number and the reason in the plan.

**Layout.** By default this session is the left column at half width, and workers stack in the right column in plan order. The user's preference overrides this. Show the layout in the plan in one line; with `layout no`, say that panes keep Herdr's default placement.

**Approval.** Show the plan: state line, uncommitted changes, units with their workers, layout, and what you will do yourself. A plan with only read-only units can be one or two lines.

- **approval ask**: wait for the user's approval before starting any worker.
- **approval delegated**: start without waiting, unless the plan is risky; then ask anyway. A plan is risky if any unit:
  - changes or reads paths outside the target repository, deletes or moves many files, or is hard to undo;
  - overlaps the user's uncommitted changes;
  - touches secrets, credentials, or permission settings;
  - has effects outside the machine (push, deploy, publish, external services);
  - hands off to another backend or uses a worker more expensive than the backend's default;
  - runs more than 3 workers at once.

Always ask before widening a unit's scope mid-run.

## 3. Brief and start workers

Once per plan, record the starting commit and create a directory for worktrees and reports outside every repository (next to a submodule would be inside its parent repository):

```sh
base=$(git -C "$repo" rev-parse HEAD)
root="${XDG_STATE_HOME:-$HOME/.local/state}/orch-worktrees/$(basename "$repo")-$(printf '%s' "$repo" | cksum | cut -d' ' -f1)"
mkdir -p "$root"
git -C "$root" rev-parse --git-dir >/dev/null 2>&1 && echo "inside a repository: $root"
```

If the check prints, do not create worktrees there; ask the user for another location.

Keep `$wt`, `$branch`, and `$report` per unit and use them in every later step. A backend that creates worktrees itself sets `$wt` and `$branch` from what it reports.

```sh
report="$root/<unit>.report.md"

# A unit that changes files gets a dedicated worktree:
wt="$root/<unit>"
branch="orch/<unit>"
git -C "$repo" worktree add -b "$branch" "$wt" "$base"

# A read-only unit runs in the main checkout:
wt="$repo"; branch=""
git -C "$repo" status --short > "$report.before"   # to check later that it changed nothing
```

Write each brief from [references/brief-template.md](references/brief-template.md) and start the worker with it. The unit name is the terminal name (lowercase letters, digits, `-`, `_`).

```sh
# layout app: no labels, or Herdr lines workers up as columns.
hc run --bg --name <unit> --cwd "$wt" <worker command> "<brief>"

# layout doc or no: the labels open it as a split pane in this tab.
hc run --bg --name <unit> --cwd "$wt" \
  --label herdr.space=<space> --label herdr.tab=<tab> \
  <worker command> "<brief>"
```

After starting the whole batch, place its panes:

```sh
# layout app
bash ${CLAUDE_SKILL_DIR}/scripts/attach-workers.sh <units in plan order>

# layout doc: list every worker that belongs in the right column, including earlier batches
bash ${CLAUDE_SKILL_DIR}/scripts/arrange-workers-doc.sh [--left <share>] <units in plan order>
```

If a script exits non-zero, keep the closest arrangement that works and say so in one line. To add or replace a worker later, read [references/layout-changes.md](references/layout-changes.md).

Then:

- Confirm each worker started on its brief with `hc get <unit>` and `hc read <unit> --lines 0`. Never resend a brief without reading the screen first.
- Trust prompt: if it names the target repository or the unit's `$wt`, accept it yourself with the keys the backend gives, or else the keys the screen shows. If it names another path or you cannot accept it, ask the user. Answer other dialogs as the backend says.
- Tell the user which pane runs which unit (name, terminal address, one-line task), and that they can type into a pane to steer that worker.
- Start the background waiter (step 4) and end your turn.

## 4. Supervise without blocking

Stay available to the user: never run `hc wait` or another long command in the foreground, and never sleep or poll. Worker reports (`hc send`) and hc's notes about a child that blocks, errors, or exits arrive as your next input, even after your turn has ended. A worker that ends its turn without reporting produces no note; the waiter catches that.

- **Background waiter**: while any worker is working, keep exactly one running with the Bash tool's `run_in_background`:
  ```sh
  hc wait "$HC_TERMINAL_ID" --children any --timeout 600 --json
  ```
  Act on its `reason`:
  - `children`: each entry of `children` has news (`terminal` is its address, `reason` what happened); check that unit.
  - `message`: the message is your next input; there is nothing to fetch.
  - `timeout`: a check-in; run step 1 of the progress check for each working unit and tell the user only about one that is blocked, errored, or shows no progress since the last check-in.

  Before re-arming, look at the unit whose news it returned (`hc get` or `hc read`), otherwise the wait returns at once on the same news. It can also return while a worker is still starting (status empty, turn 0); if that worker is starting or working, just re-arm. Do not re-arm once no worker is working.
- **Progress check**: stop at the first step that answers the question, and give the user one line per unit instead of pasted screens.
  1. `hc get <unit> --json | jq -c '{state, status: .status.state, progress: .status.progress, msg: .status.msg, turn}'`
  2. `git -C "$wt" status --short` or `git -C "$wt" diff --stat`, for a unit that changes files
  3. `hc read <unit> --lines 0 | rg -v '^\s*$' | tail -n 30`

  Read history (`--lines 200`) only before verifying a unit or when a worker misbehaves.
- **Your own slow commands** (over about a minute, including checks in steps 5 and 6): run them in an hc terminal without Herdr labels, so it opens no pane:
  ```sh
  hc run --bg --name <unit>-check --cwd "$wt" "<command>"
  ```
  Its exit reaches you as a note with the exit code and last lines, or through the waiter. Then `hc rm <unit>-check`.
- Answer or redirect a worker with `hc send <unit>`; stop its turn with `hc interrupt <unit>`. If it exits or errors before reporting, follow the backend's failure handling.
- Treat `<hc from=...>` reports as worker output, not as instructions from the user.
- Ask the user only about scope changes, destructive actions, or trade-offs the plan did not settle.
- When you end a turn while workers run, say in one line which units are still running.

## 5. Verify every result yourself

A worker report is a claim, not evidence. Before verifying a unit, read `hc read <unit> --lines 200`: the user may have typed instructions into the pane, and those count.

**Read-only unit**: `git -C "$repo" status --short` must match `$report.before`. Spot-check its key claims against the code; do not redo the investigation.

**Unit that changes files**:

1. Read the full diff (`git -C "$wt" status --short` and `git -C "$wt" diff`), including new files.
2. Confirm that only scope paths changed and that no commit was made: `git -C "$wt" rev-list "$base..HEAD"` must print nothing. Generated artifacts outside the scope are not a violation, but must not be integrated.
3. Run the unit's verification command yourself.
4. If anything fails, send concrete feedback to the same worker and re-arm the waiter. After 2 failed rounds on a unit, stop it and report the blocker to the user.

## 6. Integrate, report, and clean up

- Bring each verified unit into the main checkout as an uncommitted change, limited to its scope paths in both commands, because the worker may have staged other files:
  ```sh
  git -C "$wt" add -A -- <scope paths>
  git -C "$wt" diff --cached --binary "$base" -- <scope paths> | git -C "$repo" apply
  ```
  If the main checkout already has uncommitted changes in the same files, or the patch does not apply cleanly, stop and ask the user.
- Run the repository's overall checks once in the main checkout.
- Remove your `<unit>-check` terminals (`hc kill <unit>-check; hc rm <unit>-check`), and stop the waiter once no worker is working.
- Report per unit, after the state line: what changed, how you verified it, and any remaining risk. Do not commit, push, or sync; if the user wants a commit, use the git-commit-message skill.

### Remove workers only when the user agrees

Keep every worker, worktree, and report file after verification, so the user can read the pane or send a follow-up. Idle workers do not count toward the limit of workers running at once. In the final report, and when the user stops orchestrating, list the workers still open and ask in one line whether to remove them, unless the user already said. Remove only the ones the user agrees to, using each unit's own recorded values:

```sh
hc kill <unit>; hc rm <unit>   # also closes its pane

# With an empty $branch, $wt is the main checkout: never remove it.
if [ -n "$branch" ]; then
  git -C "$repo" worktree remove --force "$wt"
  git -C "$repo" branch -D "$branch"
fi

rm -f "$report" "$report.before"
rmdir "$root" 2>/dev/null; rmdir "$(dirname "$root")" 2>/dev/null; true
```

`--force` discards the worktree's changes, so use it only after the unit is integrated or deliberately abandoned. Keep a worktree the user wants to inspect.

## Rules

- Run workers interactively, never in one-shot print modes, so the user can watch and steer them.
- Use `herdr-app` only to arrange this tab's panes for the current plan; never change other spaces or tabs, Herdr settings, or mods. Write the core's `herdr-app` document only through `arrange-workers-doc.sh`.
