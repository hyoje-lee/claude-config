# Claude Code Config Repo — Work Guide

Rules for editing this repo. Structure, scripts, and mechanisms are described in [README.md](./README.md). The repo must work standalone, even when embedded as a submodule of a meta-repo.

Path map: only `home/` syncs to `~/.claude/` · `home/settings.json` is the shared baseline · `local/` is the machine override (git-ignored).

## Work rules

- **Sync gate**: apply to `~/.claude/` (via `claude-sync-to-home` or a manual copy) **only when the user explicitly says so**. Normally check the diff with `claude-diff-with-home` and share it. Do not move files across the `home/` boundary.
- **Sync scripts**: sync logic lives in `claude-sync-to-home`, merge logic in `claude-merge-settings`; `claude-diff-with-home` is only a dry-run wrapper. After changing either, run:
  `for script in claude-sync-to-home claude-merge-settings tests/*.sh; do bash -n "$script"; done; ./tests/settings-merge.sh; ./tests/sync-home.sh`
- **Machine-specific values**: keep them out of `home/settings.json` and out of commits. Real values go in `local/settings.override.json` (strict JSON, no comments); commit only templates in `local.example/`.
- **`local/` git history** (optional, machine-local repo): before any `git -C local ...`, confirm `git -C local rev-parse --show-toplevel` prints `local/` itself; otherwise the command hits this repo. Never add a remote or push it; commits there still need approval. Keep `.git` and `.gitignore` excluded from the `local/` sync.
- **`home/CLAUDE.md` is intentionally empty**: put global instructions in `home/rules/`.
- **Rules with `paths:`**: add this frontmatter only if the rule's use case starts by Reading a matching file (Python: yes; AGENTS.md/CLAUDE.md authoring: no).
- **Moving rules between Claude and Codex**: convert the semantics; do not copy mechanisms (Claude merges JSON settings, Codex merges TOML and handles runtime wrappers separately).
- **Skills**: build new ones from the official examples in `reference-skills/` (reference-only; do not edit). For explicit-invocation-only skills, set `disable-model-invocation: true` instead of relying on `description` wording.
