# Backend: claude

Workers are Claude Code sessions. This is the default backend.

## Selection

- Use Sonnet for every delegated unit unless the user names another Claude model for this run or for a unit.
- Never use a Haiku model as a worker, even if asked through a rule or plan default; say so in the plan and use Sonnet.
- Name the chosen model for each unit in the plan.

## Launch

- `<worker command>`: `claude --model sonnet --permission-mode auto` (or `claude --model <model> --permission-mode auto` for a model the user named).
- Workers run in auto mode so they work without permission prompts. Pass the flag explicitly: otherwise the worker takes the default mode from settings, which the target repository's own settings can change.

## Startup dialogs

- **Folder trust**: Claude Code shows it when the target repository has not been trusted yet; trust is recorded per repository, so worktrees of a trusted repository start without it. hc reports the worker as blocked with "trust this folder". Follow the core trust rule: read the screen, and accept with `hc keys <unit> down enter` (the trust option is the second choice); the worker then processes its brief.
- Any other dialog: read the screen and ask the user.

## Failure handling

- **Panes unavailable**: run the same flow with built-in subagents instead of hc. See below.
- **Worker does not start** after its dialogs are handled: read the screen, then kill, remove, and relaunch it once with the same brief. If it fails again, stop that unit and report the screen contents to the user.
- **Worker exits or errors mid-task**: read its last screen and history. Relaunch it once in the same worktree with the brief plus a short note of what was already done; if that fails too, stop that unit and report.
- There is no automatic handoff to another backend.

### Built-in subagents (panes unavailable)

Tell the user in one line that panes are unavailable and workers will run as built-in subagents without a live view. Then follow the core steps with these changes:

- **Start**: use the Agent tool with the brief as the prompt and `model: sonnet` (or the named model). For a unit that changes files, add `isolation: "worktree"` and skip the manual `git worktree add` and `$branch="orch/<unit>"`: when the worker finishes with changes, set `$wt` and `$branch` to the worktree path and branch the Agent tool reports; if it reports no changes, the tool has already removed its worktree, so set `$branch` to empty. A read-only unit runs without isolation, with `$wt` set to `$repo` and `$branch` empty, as in the core.
- **Brief reporting lines**: replace the hc reporting lines with: "When done or stuck, end your turn with a report: `<unit>: <done|blocked>`, a short summary, the files you changed, and the checks you ran with their results."
- **Supervise**: workers run in the background and you are notified when each finishes; send follow-ups to the same worker with `SendMessage`. Skip the background waiter, the hc progress checks, and the pane-input check; a subagent's progress is not visible until it finishes, so tell the user that when they ask. Run your own slow commands with the Bash tool's `run_in_background` instead of an hc terminal.
- **Clean up**: there are no hc terminals to remove; remove worktrees and branches with each unit's `$wt` and `$branch` as in step 6.
