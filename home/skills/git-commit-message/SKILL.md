---
name: git-commit-message
description: "Analyze repository changes, separate staged, unstaged, untracked, and partially staged work, then propose logical commit groups and messages. Use when the user requests 'generate commit message', 'create commit', 'git commit', or wants a commit plan for current changes."
---

# Plan Git Commits

## Approval

- Never run `git commit` on your own initiative. When asked to commit or to generate a message, propose the message first and run `git commit` only after the user approves. Ambiguous phrasing like "sync to git" does not mean commit. An approval covers only the proposal it answers, because later edits change what the commit would contain; after further edits, propose again even if the user earlier said to commit and push.
- Do not run `git add`, `git restore --staged`, or otherwise change the index until the user approves an exact commit plan.

## Scope

- Follow the repository's agent instructions and commit rules, including repository boundaries and submodule commit order.
- Inventory the whole working tree with `git status --short --branch`: staged, unstaged, untracked, partially staged, and submodule state (inner changes versus the parent pointer).
- The index is the user's intended commit boundary. When staged changes exist, propose exactly the staged diff; never silently mix unstaged or untracked work into its message or scope. You may recommend related additions, or splitting unrelated staged concerns.
- When nothing is staged, select exact files or hunks based on the work completed in this session and logical cohesion.
- Beyond the staged diff, inspect the content of other changes only when it bears on the proposal: nothing is staged, the file is partially staged, the change looks related, or you made it in this session. Do not open likely secret or credential files; report the path and risk instead.
- List each path only once, under `Scope` or `Not included`. For a partially staged path in the scope, describe its remaining unstaged hunks in the same entry, and never stage the whole file merely to include one hunk.

## Message

- Always write commit messages in English, even when the conversation is in another language.
- Use conventional commit format, with an imperative title under 50 characters; mark breaking changes explicitly.
- Use a subject-only message only for small, obvious changes such as typo fixes, formatting-only edits, or narrow single-file docs updates. Add a body when the change affects behavior, sync/install flows, configuration, security/secrets handling, migration policy, multiple files, or multiple repositories/submodules, or when the "why" is not obvious from the title. Judge each commit of a multi-commit plan separately.
- Do not add AI co-author trailers (e.g., `Co-Authored-By: Claude`, `Co-Authored-By: Codex`) or generator footers (e.g., `🤖 Generated with ...`).

## After Approval

Apply only the approved staging changes, then re-check `git status --short --branch` and `git diff --staged` immediately before committing. If the staged scope differs from the approved plan, stop and propose the updated plan. After committing, report the commit hash and what remains uncommitted.

## Response Format

````markdown
## Proposed Commit

Branch: `<current branch>`

Scope:
- `path/to/file-a.ext` — [brief change summary]

Why: [why these changes belong together; omit when obvious]

Message:

```
type: brief description

(body only when non-trivial: relevant why/how and impact)
```

## Not included

- `path/to/file-c.ext` (unstaged) — [brief description]; [why it is excluded or suggested next step]
````

Write paths relative to the repository root. Omit `Not included` when nothing relevant remains outside the scope. For multiple commits, repeat the scope and message for each. Write the analysis in the user's preferred language.
