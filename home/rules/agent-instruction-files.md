# Agent Instruction File Authoring

Defaults for creating or extending AGENTS.md / CLAUDE.md; explicit user or project instructions override them.

## 1. Content and Scope

Limit AGENTS.md to build/test/run commands, work rules, and conventions and decisions an agent cannot learn by reading the code. Point to canonical documents instead of copying them, and move a topic that outgrows a few lines into a separate doc with a one-line pointer. Skip trivial or throwaway repos.

## 2. Single Source of Truth

Use the single-source pattern (real content in AGENTS.md; CLAUDE.md is the single line `@AGENTS.md`) only when the user asks for both files or the repo already uses it. Otherwise write only the file you were asked for, and do not add or restructure instruction files the user did not ask you to change. Exception: when you create an AGENTS.md and a CLAUDE.md exists in a parent directory, also add a CLAUDE.md containing only `@AGENTS.md` next to it, because Claude Code skips AGENTS.md whenever a CLAUDE.md exists in the working directory or above it.

## 3. Language

Write these files in English by default, even when the conversation is in another language. When extending an existing instruction file, match its current language instead.
