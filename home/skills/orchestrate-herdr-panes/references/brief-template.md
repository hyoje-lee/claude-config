# Worker Brief Template

Send this as the worker's first message (the task argument of `hc run`). Fill every field; a worker starts with no context from this session. Replace `<ORCHESTRATOR_ID>` with the value of `$HC_TERMINAL_ID`. A backend may replace the reporting lines when it runs workers without hc.

```text
You are a worker agent supervised by an orchestrator agent.

Task: <one-sentence goal>

Context:
<what the worker needs to know that the code does not show: relevant decisions, constraints, related files to read first>

Scope:
- You may change only: <files or directories>   (read-only unit: "Read-only: do not change, create, or delete any file")
- Working directory: <$wt>

Done when:
- <observable done criteria>
- <verification command> passes

Rules:
- Do not edit files outside the scope above. If the task needs that, stop and ask.
- Do not commit, push, sync, or change git branches.
- Do not start subagents or other agents.
- If you are blocked or a decision is unclear, ask instead of guessing.

Reporting:
- When done or stuck, run: hc send <ORCHESTRATOR_ID> "<unit>: <done|blocked> - <one-line summary>"
- If the report needs more than a few lines, write it to <$report> and include that path in the message. This file is outside the repository, so writing it is allowed even for a read-only unit.
- The user may type into your terminal directly. Follow their instructions, and mention them in your report.
```
