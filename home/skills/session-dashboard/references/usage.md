# Dashboard operations

## Commands

```bash
dashboard_skill="$HOME/.claude/skills/session-dashboard"   # or the actual skill directory
dashboard_options=(--self 'SESSION_ID_FROM_SKILL_MD')
dashboard() { python3 -B "$dashboard_skill/scripts/dashboard.py" "${dashboard_options[@]}" "$@"; }

dashboard summary-input
dashboard summary-import --input "$dashboard_payload"
dashboard start
dashboard status
dashboard stop
dashboard export --output "$PWD/session-dashboard.html"
```

- Global options go before the subcommand; `--help` lists them. Keep them **identical** across all commands: they determine the private runtime directory that holds the summaries and server. Shell variables and functions do not persist between Bash calls, so define them again.
- Only the standard library is needed, plus the sibling skill's `../inspect-session/scripts/session_digest.py`. If that parser is missing or incompatible, export fails too: report it and restore the matching `inspect-session` through the user's approved installation workflow. Do not substitute a parser or install packages.
- A custom `--runtime-dir` must be user-owned with mode `0700`.

## Selection

The default is the last 24 hours, at most 20 sessions, for the current Git (or worktree) root. A session belongs to the project of its first recorded cwd; nested repositories, other projects, and subagents are excluded.

- `--project PATH` (repeatable) replaces the default root. Paths are taken as given, so omit it rather than passing a subdirectory.
- `--session ID` (repeatable, unique prefix allowed) selects sessions regardless of project, window, and count; self and subagent exclusion still apply.
- `--home PATH` changes the source home (default `CLAUDE_CONFIG_DIR` or `~/.claude`), not the skill location.
- If the session ID was not substituted, omit `--self`. The script ignores a shell `CLAUDE_SESSION_ID`.

## Summaries

`summary-input` returns `{"schema":1,"inputs":[...],"warnings":[...]}`. Each input has `session_id`, `snapshot_id`, `sequence`, `issued_at`, `source_revision`, `title`, `recorded_turn`, and `evidence` events with `id`, `kind`, `timestamp`, and `text`. Evidence is bounded and may omit earlier requests or long text; a title alone cannot establish the goal.

Write one JSON file **per session**, not the `inputs` envelope or a list:

```json
{
  "session_id": "COPY_FROM_INPUT",
  "snapshot_id": "COPY_FROM_INPUT",
  "fields": {
    "goal": [{"text": "검색 결과의 정렬 오류를 수정합니다.", "refs": ["12"]}],
    "completed": [{"text": "동일한 시각의 결과를 구분하는 정렬 조건을 추가했습니다.", "refs": ["18", "21"]}],
    "current": [],
    "remaining": [{"text": "사용자가 제시한 재현 사례로 결과를 확인해야 합니다.", "refs": ["12", "21"]}],
    "attention": [],
    "decisions": []
  }
}
```

- Each field holds at most 20 `{text, refs}` claims, each with nonempty text and at least one evidence ID (a string) from that input. An empty array means unknown, not that all is well. If nothing is supported, import empty fields and say so.
- A successful tool call, last response, or finished turn does not mean the user's goal is completed.
- Payloads contain user data: keep them in a private temporary directory (`mktemp -d`), never in a repository.
- If a session yields no input, disclose the error and continue with the others.
- Import rejects a mismatched snapshot, unknown reference, broken source continuity, or a snapshot no newer than the accepted one. Issue a fresh snapshot and reassess the claims.
- A summary may be `stale` right after import because the session kept appending. Say so; do not chase a changing session.

## Server and page

- `start` returns `{status, reused, url, runtime_dir}`. Return the URL exactly, including `/#token=...`, which authenticates the page. After an authentication failure, use the URL from a new `start`.
- A running server picks up imports at its next collection. The page's “기록 새로고침” updates records only, never summaries.
- Do not stop an unrelated instance to resolve a conflict.
- The exported HTML works from `file://` without a network. It is a snapshot, so later changes need another export.

| Summary state | Meaning |
| --- | --- |
| `fresh` | Source still matches the input; not proof of live execution or of every claim. |
| `stale` | Records were appended; claims describe the older evidence. |
| `invalid` | The source was replaced or rolled back; the page hides the claims. |

## Source limits

- Titles come from the custom title, then the registry name, the agent name, the first retained user request (marked automatic), and the short ID.
- Recorded turn state is unknown when the last conversational record is a user request or a tool result without a response.
- Sources over 32 MiB (after gzip expansion) are skipped; the options in `--help` raise this and the other limits. The page reports omissions and skipped sources.
- Evidence omits reasoning, system instructions, attachment bodies, peer messages, raw tool input/output, and compaction summaries.
