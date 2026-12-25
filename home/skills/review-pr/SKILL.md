---
name: review-pr
description: "Review a pull request the way a reviewer would, for someone else's PR or your own branch before you open one: find bugs and regressions, check that the change does what it claims and is scoped and tested well enough to merge, and, when the user asks, draft a PR title and body they can paste themselves. Accepts a GitHub PR number or URL, a local or GitHub branch, a commit range, or staged changes. Never posts, pushes, or opens the PR. Trigger on requests like 'review my branch and draft a PR' or 'give me a PR title and body for this branch'. Do not use for simple change summaries, commit-message drafting alone, or general codebase exploration without a concrete change set."
---

# Pull Request Review (and Optional PR Draft)

Review a change set the way a pull request reviewer would: someone else's PR
before it merges, or the user's own branch before they open one.

Look for bugs first, then judge the change as a PR: whether it does what its
description or commits claim, whether anything unrelated is mixed in, whether
anything it needs is missing (docs, migrations, config, rollout notes), and
whether it is tested well enough to merge. Skip cosmetic nits unless the user
asks for style feedback.

The skill may read from GitHub but never writes to it: it never posts comments
or reviews, approves, merges, pushes, or opens a PR. Review without checking out
other branches, so the user's working tree and current branch stay as they are.

## Arguments

- `/review-pr` — current branch vs the repository's default branch
- `/review-pr <pr-number>` or `/review-pr <pr-url>` — a GitHub PR vs its base branch
- `/review-pr <branch>` — `<branch>`, local or only on GitHub, vs the default branch
- `/review-pr <target> <base>` — `<target>` vs `<base>`
- `/review-pr <commit>` or `/review-pr <from>..<to>` — a commit or an explicit range
- `/review-pr --staged` — staged changes only
- Append `draft` to any of the above to also draft a PR title and body

Arguments may come mixed with natural language. Ask only when an ambiguity would change which changes get reviewed.

## Review

- Resolve the target and base with [references/target-resolution.md](references/target-resolution.md). When a PR exists, read its title and body first.
- Read the surrounding code for risky hunks, not only the patch. For a ref that is not checked out, use `git show <ref>:<path>`. For a large or risky diff, also use [references/review-checklist.md](references/review-checklist.md).
- When the user is checking their own branch before opening a PR, also look for leftovers (debug output, commented-out code, stray TODOs, local-only settings) and for related uncommitted changes that the PR would not include.
- Write the review using [references/report-format.md](references/report-format.md), in the user's explicitly requested language or else their preferred language. For someone else's PR, phrase each finding so the user can paste it as a review comment at that `path:line`.

## Draft PR Content (only on explicit user request)

- When the user asks for a review and a draft together (including the `draft`
  argument), run the full review first, report the findings, and carry risks
  that matter for merging or rollout into the draft's Risk section.
- When the user asks only for the PR title or body, keep the pass light: read
  the diff, the commit messages, and enough surrounding code to describe the
  change accurately, and skip the findings report. If you notice a
  merge-blocking problem along the way, mention it in one line after the draft.
- Do not run builds or tests on your own for a draft. If the user or the
  repository's PR template or contribution checklist calls for checks that were
  not run, list them after presenting the draft and ask the user whether to run
  them.
- If the target was a commit range or staged diff with no committed branch, ask
  the user which branch will be the PR head — its name often shapes the title.
- **Title**: ≤70 chars, matching the conventions in `git log --oneline` on the
  base branch.
- **Body**: follow the repository's own PR template or contribution checklist
  if it has one (`.github/`, `CONTRIBUTING.md`), checking only the items that
  were actually done. Otherwise use
  [references/pr-body-template.md](references/pr-body-template.md). Keep it
  short and plain, and use the same language rule as the review.
- Claim only testing that was actually done, and say so if coverage is thin.
  Mention related issues or docs only if the user or commit messages do.

Present the title and body as one block the user can copy as-is, then note that
the PR has not been opened; the user pushes the branch and opens it.
