#!/usr/bin/env bash
set -euo pipefail

project_root=$(cd -- "${1:?Usage: setup-skills.sh PROJECT_ROOT}" && pwd)
source_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
skills_dir="$project_root/.agents/skills"

# Older shells linked the whole directory into the read-only Nix store.
if [ -L "$skills_dir" ]; then
    rm -- "$skills_dir"
fi
mkdir -p "$skills_dir"

for skill in "$source_root"/skills/*; do
    [ -f "$skill/SKILL.md" ] || continue
    name=${skill##*/}
    target="$skills_dir/$name"
    if [ -d "$HOME/.agents/niteo/skills" ]; then
        if [ -L "$target" ]; then
            rm -- "$target"
        fi
    elif [ ! -e "$target" ] || [ -L "$target" ]; then
        ln -sfn -- "$skill" "$target"
    fi
done

for skill in "$project_root"/.agents/skills-local/*; do
    [ -f "$skill/SKILL.md" ] || continue
    target="$skills_dir/${skill##*/}"
    if [ ! -e "$target" ] || [ -L "$target" ]; then
        ln -sfn -- "$skill" "$target"
    fi
done
