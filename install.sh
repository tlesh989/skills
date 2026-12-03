#!/usr/bin/env bash
# Symlink every skill in this repo into a Claude config dir's skills/ folder.
# Usage: ./install.sh [-f] [config_dir ...]   (default: $CLAUDE_CONFIG_DIR or ~/.claude)
#   -f  replace existing real directories (moved to <config_dir>/skills-backup/<name>,
#       outside skills/ so Claude doesn't load the old copy as a duplicate skill)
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
[[ ${#targets[@]} -gt 0 ]] || targets=("${CLAUDE_CONFIG_DIR:-${HOME}/.claude}")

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
