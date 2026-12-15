# Claude Code Config Repo — Work Guide

A standalone repo; it may also be embedded as a submodule of a meta-repo. For the overview (structure, scripts, machine-specific mechanism, etc.), see [README.md](./README.md). This document holds only the rules an agent must follow when editing/managing this repo.

Path map: only `home/` syncs to `~/.claude/` · `home/settings.json` is the shared baseline · `local/` is the machine override (merge input, git-ignored).

## Work rules

- **Sync gate**: applying to `~/.claude/` (whether via `claude-sync-to-home` or a manual copy) happens **only when the user explicitly says so**. Normally just check the diff with `claude-diff-with-home` and share it.
- **Sync-area boundary**: do not move files outside `home/` into the sync target, or vice versa.
- **Sync-script validation**: change sync logic in `claude-sync-to-home` and merge logic in `claude-merge-settings` (`claude-diff-with-home` is only a dry-run wrapper). After changing either, run `for script in claude-sync-to-home claude-merge-settings tests/*.sh; do bash -n "$script"; done`, `./tests/settings-merge.sh`, and `./tests/sync-home.sh` (the sync test uses a temporary HOME; never touches `~/.claude`).
- **settings.json is merged**: `home/settings.json` is the shared baseline; do not put machine-specific values in it.
- **Machine-specific values**: real values live in ignored `local/`; commit only templates in `local.example/`. Do not commit the real `settings.override.json`, and keep it **strict JSON** (no comments). See [README.md](./README.md).
- **History of `local/`**: if `local/` needs history, keep it in an optional machine-local git repo created with `git init local`. Before running `git -C local ...`, confirm `git -C local rev-parse --show-toplevel` prints `local/` itself; otherwise the command hits this repo. Never add a remote or push it, and committing there still needs approval. Keep `.git` and `.gitignore` excluded from the `local/` sync in `claude-sync-to-home`. See [README.md](./README.md).
- **`home/CLAUDE.md` is intentionally empty** — do not fill it (global instructions are managed in `home/rules/`).
- **Scope context-specific rules with `paths:`**: add `paths:` frontmatter to a `home/rules/` rule only if its use case starts by Reading a matching file (Python: yes; AGENTS.md/CLAUDE.md authoring: no). Keep other rules global. See [README.md](./README.md) for the trigger limits.
- **Do not port mechanisms blindly**: Claude uses JSON settings merge; Codex uses TOML config merge plus separate runtime wrapper handling. Convert semantics intentionally when moving rules between tools.
- **Authoring skills**: build new skills using the official examples in `reference-skills/` (a reference-only submodule — do not edit it directly).
- **Explicit-invocation-only skills**: set `disable-model-invocation: true` in `SKILL.md` frontmatter. Do not rely on wording in `description` to prevent automatic invocation.
