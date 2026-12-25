# Defaults

Use these when `.loop/context.md` does not set a slot, and list every default used in the spec package.

## Gates and Judges by Task Type

| Task | 5-a gates (cheap, deterministic) | 5-b judges (external) |
|---|---|---|
| Code change | Lint, type check, unit tests on touched code | Before/after output diff, baseline comparison, `verifier` |
| Report or plan | Coverage against the spec, source traceability, reproducible numbers | `verifier` checks sources and counter-evidence; domain and data owners in in mode |
| Data analysis | Re-running the query yields the same values; period and row counts match | Recompute with `verifier`; data owner in in mode |
| Summary | Every sentence traces to the source text | `verifier` compares against the source; source author in in mode |
| Research | Every claim has a source link that resolves | `verifier` cross-checks claims |

## Risk Tiers

| Tier | Examples | 5-b requirement | Auto mode |
|---|---|---|---|
| Low | Meeting summary, wording edits | Source comparison | Allowed |
| Medium | Interview analysis, plan draft, refactoring | Sources, counter-evidence, one reviewer | Allowed |
| High | Prioritization, metric conclusions, schema changes | Cross-team review and explicit user approval | Refused |
| Very high | Pricing, legal, personal data, automated execution | Approved sources only, audit log, owner approval | Refused |

When a task matches no example, pick the tier whose examples would cost about as much if the result were wrong, and say why in the spec package. Take the higher tier only when two fit equally well.

## Limits

| Limit | Default |
|---|---|
| K (re-runs per slice after 5-a failures) | 3 for documents and analysis, 6 for code |
| Plan-review rounds at [2] | 2 |
| R (automatic 5-b send-backs per approved spec) | 2 |
| Retries of a run that failed for reasons unrelated to the work | 1 |
| Questions per intent stop | 4 (one AskUserQuestion call) |
