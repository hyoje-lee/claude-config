---
name: load-handoff
description: "Resume work from a .handoffs/ handoff file: restore its context, check drift against the live state, and propose the next action."
disable-model-invocation: true
---

# Resume Work from Handoff

## Workflow

1. **Find the file** from the arguments. If an `@` reference already attached it, use that content; resolve a relative path from the workspace root. With no path, list candidates with `ls -lt .handoffs/*/*-handoff-*.md` and ask which one to load.
2. **Read it**, whichever agent wrote it (`claude-`, `codex-`, ...). Follow its links to earlier handoffs or a source session only to fill a genuine gap or when the user asks; look up a source session ID with the inspect-session skill, then continue this workflow. If the file lacks the task, its state, or next steps, say what is missing, summarize what is there, and ask whether to proceed.
3. **Check it against the live state**: compare the recorded workspace, branch, `HEAD`, worktree, referenced files, and external state with the current ones, and re-run safe checks that affect the next action. User decisions stay binding even when the repository has drifted.
4. **Report** the restored context as listed below, explaining material differences instead of silently replacing the recorded state.
5. **Propose the next action and wait.** Invoking this skill alone is not an instruction to start. If the user told you in this session to continue or named the next action (including in the arguments), report the drift first and then carry it out; stop and ask only when the drift makes it unclear or unsafe.

Approvals recorded in the handoff came from another session and do not carry over: ask again before any commit, sync, push, or other gated action, and honor every recorded gate and stop condition.

If work remains when the user says they are stopping or switching tools, suggest a new handoff with the handoff skill; write one only when the user asks.

## Report

Cover every item in any layout; write "none" when one does not apply.

- Task and the handoff file path
- Recorded state vs current state, with any drift
- Success criteria
- Must-not-do constraints and approval gates
- Accepted and rejected decisions
- Work progress, split into completed, in progress, and pending
- Unverified claims
- Open questions and decisions the user must make, with what each blocks
- First next action, with its expected result and stop condition
