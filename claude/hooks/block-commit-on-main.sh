#!/usr/bin/env bash
#
# Global PreToolUse hook (matcher: Bash). Blocks `git commit` while the target
# repo is on main or master, so a feature branch gets created first.
#
# Finds the repo from `git -C <dir> commit`, else the last `cd <dir>` before the
# commit, else the payload's cwd.
#
# Allowed anyway when:
#   - the repo sets `git config claude.allowCommitOnMain true` (e.g.
#     home-assistant, whose snapshots commit straight to main), or
#   - the command passes `-c claude.allowCommitOnMain=true` for a one-off the
#     user explicitly asked for ("commit on main").
#
# Exit 2 = block, with the reason on stderr (shown to the model).
#
# Stdin: Claude Code PreToolUse payload
#   { "cwd": "...", "tool_name": "Bash", "tool_input": { "command": "..." } }

set -uo pipefail

input=$(cat)
command=$(printf '%s' "$input" | jq -r '.tool_input.command // empty')

# Only commands that run `git ... commit`.
printf '%s' "$command" | grep -Eq '(^|[;&|(][[:space:]]*)git([[:space:]]+(-C[[:space:]]+[^[:space:]]+|-c[[:space:]]+[^[:space:]]+))*[[:space:]]+commit([[:space:]]|$)' || exit 0
printf '%s' "$command" | grep -q 'claude.allowCommitOnMain=true' && exit 0

dir=$(printf '%s' "$input" | jq -r '.cwd // empty')
c_dir=$(printf '%s' "$command" | grep -Eo 'git[[:space:]]+-C[[:space:]]+[^[:space:]]+' | tail -n 1 | awk '{print $3}')
cd_dir=$(printf '%s' "$command" | grep -Eo '(^|[;&|][[:space:]]*)cd[[:space:]]+[^;&|[:space:]]+' | tail -n 1 | awk '{print $NF}')
target="${c_dir:-${cd_dir:-$dir}}"
target="${target%\"}"; target="${target#\"}"; target="${target%\'}"; target="${target#\'}"
target="${target/#\~/$HOME}"
case "$target" in /*) ;; *) target="$dir/$target" ;; esac
[ -d "$target" ] || exit 0

branch=$(git -C "$target" symbolic-ref --quiet --short HEAD 2>/dev/null) || exit 0
case "$branch" in main|master) ;; *) exit 0 ;; esac
[ "$(git -C "$target" config --bool claude.allowCommitOnMain 2>/dev/null)" = "true" ] && exit 0

cat >&2 <<EOF
block-commit-on-main: $target is on '$branch'. Create a feature branch first
(git switch -c <type>/<scope>), matching the repo's branch naming. If the user
explicitly said to commit on $branch, rerun with: git -c claude.allowCommitOnMain=true commit ...
EOF
exit 2
