# Skills repo

Personal AI agent skills (Antigravity, Claude Code, Codex, etc.), published publicly and installed by symlink.

- Each skill is `skills/<name>/SKILL.md`. Frontmatter needs `name` equal to the directory and a
  `description`; spell it `user-invocable`, not `user-invokable`.
- Skills are public and generic: no project-specific paths, hostnames, secrets, or employer details.
- Verify with `pre-commit run --all-files` (runs `scripts/validate.sh` and ShellCheck; CI runs the same).
- Shell scripts use `#!/usr/bin/env bash` and `set -euo pipefail`.
- GitHub Actions: pin third-party actions to a full commit SHA; keep `permissions` least-privilege.
- Branches `feat/`, `fix/`, `chore/`; conventional commits with the skill as scope
  (`feat(fix-pr): ...`); PRs to `main`. CodeRabbit reviews PRs on GitHub (`.coderabbit.yaml`).
- `install.sh` symlinks every skill into one or more agent config dirs (e.g. `~/.gemini/config`, `~/.claude`),
  so the installed skills are whatever this checkout has: switching branches here changes them for
  every session. Renaming or removing a skill is cleaned up by rerunning `install.sh`, which prunes
  its own dangling links.
