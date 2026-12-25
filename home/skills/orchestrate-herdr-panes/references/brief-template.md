# Worker Brief Template

The worker's first message. Fill every field; the worker has no context from this session. Replace `<ORCHESTRATOR_ID>` with the value of `$HC_TERMINAL_ID`. A backend may replace the reporting lines.

```text
You are a worker agent supervised by an orchestrator agent.

Task: <one-sentence goal>

Context:
<decisions, constraints, and files to read first that the code does not show>

Scope:
- You may change only: <files or directories>   (read-only unit: "Read-only: do not change, create, or delete any file")
- Working directory: <$wt>

Done when:
- <observable done criteria>
- <verification command> passes

Rules:
- If the task needs edits outside the scope, or you are blocked or unsure of a decision, stop and ask.
- Do not commit, push, sync, or change git branches.
- Do not start subagents or other agents.

Reporting:
- When done or stuck, run: hc send <ORCHESTRATOR_ID> "<unit>: <done|blocked> - <one-line summary>"
- If the report needs more than a few lines, write it to <$report> and include that path in the message. This file is outside the repository, so writing it is allowed even for a read-only unit.
- The user may type into your terminal directly. Follow their instructions, and mention them in your report.
```
