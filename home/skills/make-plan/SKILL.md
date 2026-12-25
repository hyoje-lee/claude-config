---
name: make-plan
description: "Create a versioned implementation plan as a markdown file in the workspace's .plans/ directory."
disable-model-invocation: true
---

# Make Plan

Save an implementation plan in the workspace's `.plans/` directory, for the user to review and for future Claude sessions or other coding agents to work from.

Explore the relevant code first. Read any referenced material and prior plans from any author, and verify their claims against the current code; do not copy unverified claims into the plan. After writing the file, report its path with a short summary.

If plan mode is active, the `.plans/` file cannot be written yet: present the plan the way plan mode asks, and create the file after the user approves the plan and plan mode ends.

## Path and Version

```text
.plans/YYMMDD-{task-name}/claude-plan.md        # first plan
.plans/YYMMDD-{task-name}/claude-plan-v2.md     # next version, then -v3, ...
```

- The date is KST, from `TZ='Asia/Seoul' date +"%y%m%d"`. `{task-name}` is a lowercase, hyphen-separated slug such as `api-auth`; the full folder name is `260413-api-auth`.
- If the task already has a folder, under any date, put the new version there. List `.plans/` and match by meaning, because another session may have chosen a different slug.
- Never modify an existing plan file, even one created earlier in this session. Write the next version instead.
- Plan files from other agents, such as `codex-plan.md`, share the version sequence: after `codex-plan.md` alone, the next file is `claude-plan-v2.md`. The `claude-` prefix identifies the author.

## Plan Template

Write headings and prose in the language the user explicitly requests, otherwise the user's preferred language. Keep file paths, code identifiers, and commands unchanged. The Context section is required.

```markdown
# {Task Title}

> **Description**: {original description from user}
> **Date**: {YYYY-MM-DD}
> **Version**: {v1, v2, ...; match the filename's version}
> **Previous**: {path to previous version, if any}

## Overview

## Context

[Why this work is needed: problems found, what was tried, conclusions reached. Write for a reader without this conversation.]

## Current State

## Implementation Plan

### Phase 1: {title}

1. **{task}**
   - File: `path/to/file`
   - Change: {specific change}

## Key Decisions

[With rationale]

## Risks & Considerations

## Out of Scope
```
