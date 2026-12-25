# Decision Packages

Every stop shows the user one package in their language.

## How to Present a Stop

The user decides from what is on their screen and has not opened the stage files. Users have approved specs they never saw because a package pointed at `2-spec.md` or named an ID range, or because the dialog opened with no package before it.

- **Write out what is being decided**, item by item. A stage-file path or an ID range such as `S1-S6` never stands in for the content. Keep the package short by leaving out how you got there, not what the user is approving.
- **Print the package as message text first, then call AskUserQuestion in the same turn.** Never ask for a decision on content that message did not print. Before asking, record in `state.md` which stop the loop is waiting at.
- **Make each question readable on its own**, because the dialog can cover the text above it: say in a sentence or two what is being decided, not an ID range.

## Shared Shape

1. **First line:** what is being decided and your recommendation.
2. **What is being decided:** the content listed for that package below.
3. **Verified by agents:** what was checked, by which judge (name the model when known), and the result. Include known weaknesses such as "same-model reviewer" or "no integrity checks".
4. **Needs your decision:** only items agents could not settle, each with a recommendation.
5. **Files:** paths to the stage files for detail.
6. **Ask:** at most 4 questions, recommended option first.

## Intent Stop ([1])

For each open unknown, state what was already checked and why it did not settle the question, in the message and briefly in the question or its options.

## Spec Package ([2])

- Goal restated in one sentence.
- Every spec item: its ID, the requirement in one line, and how it is checked. Facts, hypotheses, decisions, and unknowns stay separate, with each decision and unknown written out too.
- Slots: 5-a gates, 5-b judges, done definition, K, and risk tier, each marked as from the context file or a default.
- Mode the run will use. If auto mode was requested and refused, name the failed precondition.
- Resolved roster: runner and model per role, marking any model that is assumed, and how you read any roster request. Say that it can be changed here in plain words.
- Slices, parallel groups, dependencies.
- Plan-review result: verdict per round, what it caught and fixed, findings applied without re-review, and any open disagreement.
- A context-file draft, if [0] created one: its rules and unverified assumptions in a few lines, plus its path.
- Options: approve, change (say what), stop.

## Final Package ([5-b], in mode)

- Verdict of the judges and the recommendation.
- 5-a results: commands and exit codes.
- 5-b results: deterministic judges, then `verifier` findings with severity.
- Every finding fixed automatically, with the spec item it cited and how it was fixed.
- Spec gaps, spec items the reviewer could not check, and residual risks. Each spec gap needs a decision: add it to the spec, or accept the work as is.
- Reviewer notes, copied as written.
- Integrity-check results: the change list, and any violation that was repaired.
- Each proposed change to `.loop/context.md`, written out as it stands in `6-context-proposal.md`.
- Options: accept, send back to the spec (say what is wrong), stop. Accepting does not approve a commit; propose the commit separately.
- A second question in the same call: apply the context proposal, apply it with changes, or leave the context file as it is.

## Escalation

- What stopped the loop.
- What was tried, and the evidence (attempt count, gate output excerpt, finding).
- Options to continue, with a recommendation.

## Delivered Report (auto mode)

The same content as the final package, written to `6-report.md` and summarized at the end of the run. The user then decides on `6-context-proposal.md` and the commit.
