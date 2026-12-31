# skills

Personal AI agent skills (Antigravity, Claude Code, Codex, etc.): `open-pr`, `fix-pr`, `pre-commit-fix`, `context-audit`, `settled`.

## Install

```bash
git clone https://github.com/tlesh989/skills ~/repos/tlesh989/skills
~/repos/tlesh989/skills/install.sh                                  # $CLAUDE_CONFIG_DIR, else existing ~/.gemini/config and ~/.claude (fallback: ~/.gemini/config)
~/repos/tlesh989/skills/install.sh ~/.gemini/config                 # Antigravity (use ~/.agents or ~/.gemini for Codex / Gemini CLI)
~/repos/tlesh989/skills/install.sh ~/.claude-personal ~/.claude-work
```

Skills are symlinked, so `git pull` updates every profile. Existing real directories are skipped;
`-f` moves them to `<config_dir>/skills-backup/<name>` and links the repo version.

After a skill is renamed or removed (`ship` became `open-pr`), rerun `install.sh` for each
profile: it links the new name and prunes its own dangling links. Links that point anywhere else
are left alone.

Repo-specific rules (protected files, extra checks) belong in each project's `AGENTS.md` / `CLAUDE.md`, not here.
