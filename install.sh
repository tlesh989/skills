#!/usr/bin/env bash
# Symlink every skill in this repo into one or more agent config dirs' skills/ folder
# (e.g. ~/.gemini/config for Antigravity, ~/.claude for Claude Code, ~/.agents).
# Usage: ./install.sh [-f] [config_dir ...]
#   With no directories: uses $CLAUDE_CONFIG_DIR if set; otherwise targets any
#   existing ~/.gemini/config and ~/.claude dirs (defaulting to ~/.gemini/config).
#   -f  replace existing real directories (moved to <config_dir>/skills-backup/<name>,
#       outside skills/ so agents don't load the old copy as a duplicate skill)
# Also removes this repo's own dangling links (a skill renamed or deleted here).
set -euo pipefail

force=0
while getopts "f" opt; do
  case "${opt}" in
    f) force=1 ;;
    *) echo "usage: $0 [-f] [config_dir ...]" >&2; exit 2 ;;
  esac
done
shift $((OPTIND - 1))

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
targets=("$@")
if [[ ${#targets[@]} -eq 0 ]]; then
  if [[ -n "${CLAUDE_CONFIG_DIR:-}" ]]; then
    targets=("${CLAUDE_CONFIG_DIR}")
  else
    [[ -d "${HOME}/.gemini/config" ]] && targets+=("${HOME}/.gemini/config")
    [[ -d "${HOME}/.claude" ]] && targets+=("${HOME}/.claude")
    [[ ${#targets[@]} -gt 0 ]] || targets=("${HOME}/.gemini/config")
  fi
fi

for cfg in "${targets[@]}"; do
  mkdir -p -- "${cfg}/skills"
  for link in "${cfg}"/skills/*; do
    # Only dangling links that point into this repo's skills/: never touch anything else.
    if [[ -L "${link}" && ! -e "${link}" && "$(readlink "${link}")" == "${repo}/skills/"* ]]; then
      rm -- "${link}"
      echo "pruned ${link}"
    fi
  done
  for src in "${repo}"/skills/*/; do
    name="$(basename "${src}")"
    dest="${cfg}/skills/${name}"
    if [[ -L "${dest}" ]]; then
      [[ "$(readlink "${dest}")" == "${src%/}" ]] && continue # already linked: stay silent so callers can detect changes
      ln -sfn "${src%/}" "${dest}"
    elif [[ -e "${dest}" ]]; then
      if (( ! force )); then
        echo "skip ${dest} (exists; rerun with -f to replace)" >&2
        continue
      fi
      backup="${cfg}/skills-backup/${name}"
      if [[ -e "${backup}" ]]; then
        echo "skip ${dest} (${backup} already exists; remove it first)" >&2
        continue
      fi
      mkdir -p -- "${cfg}/skills-backup"
      mv -- "${dest}" "${backup}"
      ln -s "${src%/}" "${dest}"
    else
      ln -s "${src%/}" "${dest}"
    fi
    echo "linked ${dest}"
  done
done
