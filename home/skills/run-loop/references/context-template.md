# Context File Template

Template for `.loop/context.md`. Keep the `##` headings as written so later loops can find each section; write the bodies in the user's language.

- Fill a section only with facts found in the repo, and cite the path for each. Anything inferred goes under "Unverified assumptions".
- Gates, Judges, Limits, and Agent roster hold choices rather than facts. In a draft, propose values and mark each line `(proposed)`; remove the marks when the approved draft becomes `.loop/context.md`. For the roster, propose only the host default or values the user named.
- Leave a section with `-` when nothing is known yet.
- Record locations of secrets, never their values.

```markdown
# Loop Context

## Terms
- <term an outsider would misread>: <meaning>

## Sources
- <what>: <path or location> (original | derived)

## Decisions
- YYYY-MM-DD <decision>. Why: <reason>. Do not revert: <yes/no>.

## Output formats
- <artifact type>: <standard shape, with one example path>

## Forbidden
- <what must not be done or touched>

## Unverified assumptions
- <assumption>. How to verify: <check>.

## Gates
- <task type>: `<5-a command>`

## Judges
- <task type>: <5-b judge: before/after diff, baseline comparison, reviewer agent, owner review>

## Limits
- K: <re-runs one slice may use; leave the section out to use the default>

## Agent roster
- implementer: runner=agent
- plan-reviewer: runner=agent
- verifier: runner=agent, model=<a different model than implementer>
```

Auto mode needs `verifier` and `implementer` to be shown to run on different models, so set `model` for both when the roster uses `runner=claude-cli`.
