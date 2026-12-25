---
name: review-independently
description: "Independently review pasted responses, files, documents, diffs, technical questions, or design decisions against primary evidence and give an opinion in chat; saves to .reviews/ only on request."
disable-model-invocation: true
---

# Review Independently

Review the supplied subject against primary evidence and give a reasoned opinion in chat. The subject may be pasted content, files, URLs, commits or diffs, a technical question, a system state, or a design decision. On a bare invocation, review the worktree's current changes, including untracked files; if there are none, ask for the subject. Also ask when two plausible readings would materially change the review.

## Boundaries

- The author, another agent's confidence, this session's prior involvement, and your own recollection are not evidence. Verify the claims that carry the conclusion against the actual artifact or source, not a summary or a diff hunk alone.
- Do not modify the subject or related artifacts, and run no state-mutating git commands. Any later edit needs a separate explicit request.
- Keep verification side-effect-free. Run builds, tests, or scripts only when confident they leave no trace, and say which important checks you could not perform safely.
- Do not read existing `.reviews/` contents unless the user names them; another reviewer's conclusions would anchor this one.
- Check authoritative external sources (specifications, official documentation, release notes, upstream repositories) whenever the judgment turns on an external tool's behavior, a version-specific detail, a cited source's content, or a fact that may have changed.

## Opinion

- Lead with the overall judgment. State what was examined, including what was found sound and the external sources consulted.
- Make the response stand on its own when copied out of this session: name the subject and artifacts explicitly instead of writing "the file above".
- Cite local evidence as `path:line`, other material by its own locator, and link external sources.
- Label inference and uncertainty. Make clear which points need correcting and which the recipient may weigh and decline; the review is an opinion, not an instruction to comply with.
- For code defects or concrete operational risks, use `critical` / `major` / `minor` / `question` / `nit` severities when they add information. Do not force them onto other subjects.
- Write in the language the user explicitly requests, otherwise the user's preferred language.

## Saving

Create no file unless the user explicitly asks to save, record, document, or write the review. Then create one file under the project root, never under `~/.claude/`, following [references/review-template.md](references/review-template.md):

```text
.reviews/YYMMDD-{topic-slug}/claude-review-YYYY-MM-DD-HHMMSS.md
```

- Use KST: `TZ='Asia/Seoul' date +"%y%m%d"` for the folder and `TZ='Asia/Seoul' date +"%Y-%m-%d-%H%M%S"` for the filename.
- `{topic-slug}` is a short, lowercase, hyphen-separated name for the subject. The `claude-` prefix identifies the reviewing agent; other agents use their own.
- If the filename exists, append `-2`, `-3`, and so on.
- Report the path, the overall conclusion, and any important limitation.
