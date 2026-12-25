# Target Resolution

## GitHub Access

Use `gh` only to read, with these subcommands: `gh auth status`, `gh repo view`,
`gh pr view`, `gh pr diff`, `gh pr list`, and `gh pr checks`. If `gh` is not
usable, fall back to local git. If neither can reach the change, say what failed
and ask the user to set up `gh` (`gh auth login`) or check out the branch.

With several remotes, use the one where the branch or PR actually exists and
pass `--repo <host>/<owner>/<repo>`, because `gh` may pick a different one. Do
not run `gh repo set-default`; it writes to the local git config. If the branch
or PR exists on more than one remote and they differ, ask which one to review.

## Fetching

Prefer local refs when they are current. Fetch only the single ref you need,
when it is missing, stale, or its freshness matters, and mention the fetch in
the review.

Each fetch overwrites `FETCH_HEAD`, so run `git rev-parse FETCH_HEAD` right
after each successful fetch and write the printed SHA literally into later
commands. Shell variables do not survive between separate commands, and an empty
one turns `git show <sha>:<path>` into `git show :<path>`, which silently reads
the local index. Do not rely on `<remote>/<branch>` having been created or
updated: single-branch clones and restricted fetch mappings may leave it absent
or stale. If a fetch fails, stop and report the limitation instead of comparing
stale refs or a previous `FETCH_HEAD`.

## PR

Use this for a PR number or URL, or a branch that turns out to have an open PR.

```bash
gh pr view <N> --json number,title,body,url,baseRefName,headRefName,headRefOid,isCrossRepository
gh pr checks <N>
git fetch <remote> refs/heads/<baseRefName>
git rev-parse FETCH_HEAD        # <base-sha>
git fetch <remote> pull/<N>/head
git rev-parse FETCH_HEAD        # <head-sha>
git diff <base-sha>...<head-sha>
```

`<remote>` is the PR's base repository; `pull/<N>/head` exists there even for
PRs from forks. Without `gh`, the fetches still give the diff and files but not
the title, body, or base branch: say so in the review, and ask the user for the
base unless it is otherwise verified.

## Branch

Compare with `git diff <base>...<target>` and `git log <base>..<target>`.

- Current branch is the default branch: review the commits not yet on its
  upstream (`git log @{upstream}..HEAD`) plus working-tree changes. If there is
  no upstream or nothing to review, say so and ask for a target.
- Local branch: no remote is required. If `gh` is usable, look for an open PR
  with `gh pr list --head <branch>` and read its title and body as the change's
  stated intent.
- Branch only on GitHub: if it has a PR, continue as a PR review. Otherwise
  `git fetch <remote> refs/heads/<branch>` and use the captured SHA as `<target>`.
- Local and GitHub copies differ: compare the local branch with the PR's
  `headRefOid` (or `<remote>/<branch>` without `gh`, noting that it is only as
  fresh as the last fetch). Local ahead: review the local branch and say the PR
  does not include those commits yet. Local behind: review the GitHub version
  and say the local copy is stale. Diverged: ask which one to review.

## Commit, Range, Or Local Changes

- Single commit: `git diff <commit>^!`
- Explicit range: exactly `git diff <from>..<to>`; do not convert it to a
  three-dot, branch-style comparison.
- Staged: `git diff --staged`. Working tree: `git diff`.

## Choosing The Base

A PR's base is `baseRefName`. Otherwise, when the user does not name one, use
the first that exists:

1. The default branch of the target branch's remote (`refs/remotes/<remote>/HEAD`)
2. Another unambiguous remote default branch, such as `refs/remotes/origin/HEAD`
3. A local `main`, `master`, or `develop`

If more than one is reasonable and the choice affects the review, ask.

The target branch's upstream tracking ref (`origin/feature/login` for
`feature/login`) is **not** its review base.
