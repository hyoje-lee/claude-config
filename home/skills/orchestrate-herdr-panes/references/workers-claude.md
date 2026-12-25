# Backend: claude

Workers are Claude Code sessions. This is the default backend.

## Selection

- Use Sonnet unless the user names another Claude model for this run or for a unit. Name the model for each unit in the plan.
- Never use a Haiku model as a worker, even if a rule or plan default asks for it; say so in the plan and use Sonnet.

## Launch

`<worker command>`: `claude --model <sonnet|named model> --permission-mode auto`. Always pass the permission flag: the target repository's settings can change the default mode.

## Startup dialogs

- **Folder trust** (hc reports the worker as blocked with "trust this folder"): appears when the repository is not trusted yet; worktrees of a trusted repository start without it. Under the core trust rule, accept with `hc keys <unit> down enter` (the trust option is the second choice); the worker then processes its brief.
- Any other dialog: read the screen and ask the user.

## Failure handling

- **Panes unavailable**: use built-in subagents, as below.
- **Worker does not start** after its dialogs are handled: read the screen, then kill, remove, and relaunch it once with the same brief. If it fails again, stop that unit and report the screen contents to the user.
- **Worker exits or errors mid-task**: read its screen and history, then relaunch it once in the same worktree with the brief plus a note of what was already done. If that fails too, stop that unit and report.
- There is no automatic handoff to another backend.

### Built-in subagents (panes unavailable)

Tell the user in one line that workers will run as built-in subagents without a live view. Follow the core steps with these changes:

- **Start**: use the Agent tool with the brief as the prompt and `model: sonnet` (or the named model). For a unit that changes files, add `isolation: "worktree"` instead of running `git worktree add`, and set `$wt` and `$branch` to the path and branch the tool reports when the worker finishes. If it reports no changes, its worktree is already gone, so set `$branch` to empty.
- **Brief reporting lines**: replace them with: "When done or stuck, end your turn with a report: `<unit>: <done|blocked>`, a short summary, the files you changed, and the checks you ran with their results."
- **Supervise**: you are notified when each worker finishes; send follow-ups with `SendMessage`. Skip the waiter, the hc progress checks, and the pane-input check; progress is not visible until a worker finishes, so say that if the user asks. Run your own slow commands with the Bash tool's `run_in_background`.
- **Clean up**: there are no hc terminals to remove; the rest of step 6 applies.
