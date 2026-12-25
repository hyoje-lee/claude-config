---
name: draft-prompt
description: "Turn a rough request into a prompt for a reader without this conversation, confirm requirements before doing the work here, or improve an existing prompt."
disable-model-invocation: true
---

# Draft Prompt

Turn a rough description of work that has not started yet into what the next step needs. To pass on work already in progress, use the `handoff` skill instead.

The value comes from surfacing what only the user knows and from giving the receiver a way to check its result, not from rewording.

Pick the mode from the request. Ask only when more than one fits and the choice would change the output.

## Handoff Prompt

The receiver lacks this conversation: another Claude session, a subagent, Codex or another agent, or a system prompt sent through the API. Write a prompt it can act on with nothing else.

- Cover what the task needs of: the goal and its purpose, context only the user or this session has (including decisions made and approaches ruled out), scope and constraints with their non-obvious reasons, and the shape of the deliverable.
- Include completion criteria and a check the receiver can run. If no check exists, say so in the prompt so the receiver knows its result is unchecked.
- For Claude, structure longer prompts with XML tags such as `<context>`, `<task>`, and `<constraints>`. For Codex or other GPT-family models, use Markdown sections such as `# Context` and `# Task`. A short task needs only a paragraph. If the user does not name the receiver, assume another Claude session and say so in one line above the prompt.
- Describe outcomes rather than scripting steps, and leave out emphasis, generic advice such as "be thorough", and scaffolds for older models such as "think step by step" or response prefills.

## Confirm Here

The user wants the work done in this session. Skip the prompt. In a few lines, restate the goal, what done looks like and how it will be checked, and the assumptions you would otherwise act on. Ask only the questions whose answers would change the result, and wait for the user to confirm or correct before starting the work.

## Improve

The user supplies an existing prompt, pasted or as a file path. Fix what would keep its receiver from a good result, keep the author's wording where it already works, and follow the revised prompt with a short list of what changed and why.

When the prompt shows patterns written for older Claude models, such as heavy emphasis, step scripts for judgment tasks, scratchpad tags, or prefills, point the user to `/claude-api prompt-audit <path>` instead of reproducing that audit here.

## Output

For the handoff and improve modes:

- Give the best draft first instead of opening with questions. Afterward, add one to three questions only when an answer would materially change the prompt.
- Put the prompt in a single fenced code block so it can be copied. If the prompt contains fences, use a longer outer fence.
- Add no facts the user did not provide. Name missing material, such as documents, data, or logs, instead of writing around it.
- Write the prompt in the language the user asks for, or else in the language the user writes in.
