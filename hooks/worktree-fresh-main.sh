#!/bin/bash
# After a git worktree is created, fetch origin's default branch and, if the
# new worktree's branch has no commits of its own and a clean tree, fast-forward
# it to the fetched tip. Never rewrites history or touches local changes.
#
# Claude Code hook wired for PostToolUse(EnterWorktree), PostToolUse(Bash
# "git worktree add") and SessionStart(startup), for worktrees the desktop
# app creates. Requires git, jq and timeout (coreutils) on PATH.
set -u
in=$(cat)
event=$(jq -r '.hook_event_name // ""' <<<"$in")
tool=$(jq -r '.tool_name // ""' <<<"$in")
cwd=$(jq -r '.cwd // ""' <<<"$in")

dir=""
case "$tool" in
  EnterWorktree)
    dir=$(jq -r '.tool_response | if type=="object" then (.worktreePath // .worktree_path // .path // "") else "" end' <<<"$in")
    [ -z "$dir" ] && dir="$cwd"
    ;;
  Bash)
    cmd=$(jq -r '.tool_input.command // ""' <<<"$in")
    grep -q 'git[^|;&]*worktree add' <<<"$cmd" || exit 0
    # Find the worktree whose path appears in the command (relative or absolute).
    while IFS= read -r p; do
      base=$(basename "$p")
      if grep -qF -- "$p" <<<"$cmd" || grep -qE -- "(^|[ /\"'])${base//./\\.}([\"' ]|$)" <<<"$cmd"; then dir="$p"; fi
    done < <(git -C "$cwd" worktree list --porcelain 2>/dev/null | sed -n 's/^worktree //p' | tail -n +2)
    ;;
  *)
    dir="$cwd"
    ;;
esac

[ -n "$dir" ] && [ -d "$dir" ] || exit 0
cd "$dir" || exit 0
git rev-parse --is-inside-work-tree >/dev/null 2>&1 || exit 0

# Only act inside a linked worktree, not the main checkout.
gd=$(git rev-parse --path-format=absolute --git-dir 2>/dev/null)
cd_=$(git rev-parse --path-format=absolute --git-common-dir 2>/dev/null)
[ "$gd" != "$cd_" ] || exit 0

git remote get-url origin >/dev/null 2>&1 || exit 0
def=$(git symbolic-ref --quiet --short refs/remotes/origin/HEAD 2>/dev/null | sed 's#^origin/##')
[ -n "$def" ] || def=main

if ! out=$(timeout 45 git fetch --quiet origin "$def" 2>&1); then
  jq -nc --arg m "worktree hook: git fetch origin $def failed: $out" '{systemMessage:$m}'
  exit 0
fi

msg="Fetched origin/$def ($(git rev-parse --short "origin/$def"))."
ahead=$(git rev-list --count "origin/$def..HEAD" 2>/dev/null || echo 1)
behind=$(git rev-list --count "HEAD..origin/$def" 2>/dev/null || echo 0)
if [ "$behind" -gt 0 ]; then
  if [ "$ahead" -eq 0 ] && [ -z "$(git status --porcelain)" ] && git symbolic-ref -q HEAD >/dev/null; then
    git merge --ff-only --quiet "origin/$def" && msg="$msg Fast-forwarded $(git branch --show-current) by $behind commit(s) to origin/$def."
  else
    msg="$msg Branch is $behind behind origin/$def but has own commits or local changes; left as is."
  fi
fi

jq -nc --arg m "$msg" --arg e "$event" '{systemMessage:$m, hookSpecificOutput:{hookEventName:$e, additionalContext:$m}}'
