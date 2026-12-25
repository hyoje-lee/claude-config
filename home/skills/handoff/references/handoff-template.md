# Handoff Template

Always keep Task Mission, Decision Record, Verified Current State, Open Questions, Safety Boundaries, and Next Actions, writing "none" where empty. Drop other parts that do not apply. Add detail wherever continuing depends on it.

````markdown
# [Task] - HANDOFF

- **Created**: YYYY-MM-DD HH:MM KST
- **Source session**: [session ID, or "not recorded"]
- **Previous handoff**: [path, or "none"; provenance only, this file stands alone]

## Task Mission

- **User goal**: [what and why]
- **Success criteria**: [observable conditions, required validation, deliverables]
- **In scope / out of scope**:
- **User constraints and preferences**: [exact wording where it matters]

## Decision Record

### Accepted

1. [Decision]
   - **Why**:
   - **Consequence**: [what it enables or rules out]

### Rejected or Deferred

1. [Alternative]
   - **Reason**:
   - **Revisit when**:

## Verified Current State

- **Last verified**: YYYY-MM-DD HH:MM KST
- **Repository root**: `/absolute/path`
- **Branch / HEAD**: `[branch]` / `[SHA]` [or "not a Git repository"]
- **Worktree**: [staged, unstaged, untracked, or clean]
- **External or sync state**:
- **Likely to drift**: [claims the next agent must re-check]

| Check run (exact command) | Observed result | What it establishes |
|---|---|---|

## Work Progress

- **Completed**:
- **In progress**: [with the exact stopping point]
- **Pending**: [not started, or awaiting a decision]

## Key Artifacts

| Path | State (modified/new/reference-only) | What changed or why it matters |
|---|---|---|

[Inline code only if it exists in no durable file and is needed to continue]

## Session-Only Context

- **Discoveries**: [not evident from the repository]
- **What worked**: [and why]
- **Failed approaches**: [attempt, observed result, cause (verified or inferred), lesson]

## Assumptions and Unverified Claims

- [Claim]
  - **Basis**:
  - **How to verify**:

## Open Questions and Required Decisions

1. [Question]
   - **Owner**: user / agent / external party
   - **Blocks**: [work that must wait]
   - **Options and tradeoffs**:

## Safety Boundaries and Approval Gates

- **Do not**:
- **Requires explicit approval**: [sync, commit, deploy, destructive operations, ...]
- **Preserve**: [user work or state that must not be overwritten]

## Next Actions

### 1. [Highest priority; repeat these fields for each action]

- **Objective**:
- **Files/area**:
- **Steps or commands**:

  ```bash
  ```

- **Expected result and how to verify it**:
- **Stop and ask when**:

## Resume Checklist

1. Read the applicable agent instructions and this handoff.
2. Compare the recorded state with the current environment, and report and resolve meaningful drift before relying on it.
3. Honor the constraints, rejected alternatives, and approval gates above.
4. Propose Next Action 1 and wait unless the user has already told you in this session to continue or named the next action. In that case, report drift and proceed, stopping only if it makes the action unclear or unsafe. Prior-session approvals do not authorize gated actions here; honor current-session authorization and applicable approval rules.
````
