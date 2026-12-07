# Backend: claude

Workers are Claude Code sessions. This is the default backend.

## Selection

- Use Sonnet for every delegated unit unless the user names another Claude model for this run or for a unit.
- Never use a Haiku model as a worker, even if asked through a rule or plan default; say so in the plan and use Sonnet.
- Name the chosen model for each unit in the plan.

## Launch

- `<worker command>`: `claude --model sonnet` (or `claude --model <model>` for a model the user named).
- The worker inherits the user's Claude Code settings, including the default permission mode, so it needs no permission flags.

## Startup dialogs

- **Folder trust**: Claude Code asks whether to trust every new worktree path; hc reports the worker as blocked with "trust this folder". Read the screen. If the dialog names the target repository you planned for, accept it with `hc keys <unit> down enter` (the trust option is the second choice); the worker then processes its brief. If it names any other path, ask the user.
- Any other dialog: read the screen and ask the user.

## Failure handling

- **Panes unavailable**: run the same flow with built-in subagents instead of hc. See below.
- **Worker does not start** after its dialogs are handled: read the screen, then kill, remove, and relaunch it once with the same brief. If it fails again, stop that unit and report the screen contents to the user.
- **Worker exits or errors mid-task**: read its last screen and history. Relaunch it once in the same worktree with the brief plus a short note of what was already done; if that fails too, stop that unit and report.
- There is no automatic handoff to another backend.

### Built-in subagents (panes unavailable)

Tell the user in one line that panes are unavailable and workers will run as built-in subagents without a live view. Then follow the core steps with these changes:

- **Start**: use the Agent tool with the brief as the prompt, `model: sonnet` (or the named model), and `isolation: "worktree"` for units that change files. Skip the manual `git worktree add`; when a worker finishes with changes, the Agent tool reports its worktree path and branch, which take the place of `$wt` and `orch/<unit>`.
- **Brief reporting lines**: replace the hc reporting lines with: "When done or stuck, end your turn with a report: `<unit>: <done|blocked>`, a short summary, the files you changed, and the checks you ran with their results."
- **Supervise**: workers run in the background and you are notified when each finishes; send follow-ups to the same worker with `SendMessage`. Skip the pane-input check.
- **Clean up**: there are no hc terminals to remove; remove each reported worktree and branch as in step 6.
