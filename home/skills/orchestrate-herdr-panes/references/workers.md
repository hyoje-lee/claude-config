# Workers

Every worker gets the same brief and rules from [brief-template.md](brief-template.md).

## Selection order

For each delegated unit, pick the first that applies:

1. A worker, template, agent, or model the user named for this run.
2. **Local rules**: worker choices stated in the instructions already loaded in this session, such as user-level rules or the target repository's `AGENTS.md`/`CLAUDE.md`. Follow them as written, including which kinds of units go to which worker. Do not search for templates or agents on your own.
3. The default: Sonnet.

Name the chosen worker for each unit in the plan so the user can change it before approval.

Never use a Haiku model as a worker, even if a local rule names one; say so in the plan and use the default instead.

## Launch commands

How to start a worker once it is chosen:

| Worker kind | Pane mode: `<worker command>` in `hc run` | Subagent mode: Agent tool |
|---|---|---|
| Default (Sonnet) | `claude --model sonnet` | `model: sonnet` |
| Claude custom agent | `claude --agent <name>`, plus `--model sonnet` when the agent's `model` is missing or `inherit` | `subagent_type: <name>`, plus `model: sonnet` when the agent's `model` is missing or `inherit` |
| hc template | `<template-name>` | not available; report it in the plan |
| Other command a local rule gives | that command, run interactively | not available; report it in the plan |

- In pane mode every worker runs interactively, never in a one-shot print mode.
- An hc template already carries its model and role instructions; hc combines them with your brief into the first message.
- A Claude custom agent without its own model would otherwise inherit the session's model, which may be a more expensive one; pin it to Sonnet as shown.
- A Claude worker inherits the user's Claude Code settings, including the default permission mode, so it needs no permission flags here.
