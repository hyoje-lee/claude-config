---
name: handoff
description: "Write a self-contained handoff file under .handoffs/ so a fresh session or another coding agent can continue the current work."
disable-model-invocation: true
---

# Handoff

Write a file from which a fresh session, possibly a different coding agent, can continue the work without the original conversation.

## Path

In the project root, not `~/.claude/`; other agents share the folder with their own prefix (e.g. `codex-handoff-*.md`):

```
.handoffs/YYMMDD-{task-slug}/claude-handoff-YYYY-MM-DD-HHMMSS.md
```

- `{task-slug}`: lowercase, hyphenated task name
- Dates are KST: `TZ='Asia/Seoul' date +"%y%m%d"` for the folder, `TZ='Asia/Seoul' date +"%Y-%m-%d-%H%M%S"` for the file. If the filename exists, append `-2`, `-3`, ...

## Workflow

1. **Merge earlier handoffs**: when continuing a task, find its folders under any date (`ls -dt .handoffs/*-{task-slug}`), read the most recent handoff from any author, and carry over what still matters. The reader must not have to follow a chain of handoffs.
2. **Verify the live state**: check branch, `HEAD`, worktree, and referenced paths now rather than from memory, and re-run safe checks whose recorded results may be stale. Do not change the work (edit, sync, commit) to prepare the handoff.
3. **Write the file** following [references/handoff-template.md](references/handoff-template.md). Record `${CLAUDE_SESSION_ID}` if it expands to a nonempty ID; otherwise use the `CODEX_THREAD_ID` environment variable. If neither provides an ID, write "not recorded".
4. **Reread it as someone who never saw the conversation**, fill the gaps, then give the user the path and a brief overview.

## Content rules

- Completeness beats brevity. Prioritize what the repository cannot show: user intent, constraints, decision rationale, rejected alternatives, approval gates, failed attempts. Link to repository documents instead of copying them.
- Keep verified state, user decisions, assumptions, and open questions distinguishable. Never present an assumption as current state.
- Quote the user where paraphrasing could change the meaning.
- Anchor claims to paths, symbols, commit IDs, exact commands, and observed results, not line numbers.
- Keep instructions tool-neutral.
- Write headings and prose in the language the user requested, otherwise the user's preferred language; leave paths, identifiers, and commands unchanged.
