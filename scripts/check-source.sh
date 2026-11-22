#!/usr/bin/env bash
set -euo pipefail
repo=${1:?Usage: check-source.sh /absolute/path/to/deepseek-harness [upstream-ref] [candidate-ref]}
upstream=$(git -C "$repo" rev-parse --verify --end-of-options "${2:-shiguredo/shiguredo}^{commit}")
candidate=$(git -C "$repo" rev-parse --verify --end-of-options "${3:-HEAD}^{commit}")
expected_message='https://github.com/akiyan/deepseek-harness-ops/blob/main/dsh_akiyan_fork.md'

if [[ $(git -C "$repo" show -s --format=%P "$candidate") != "$upstream" ||
      $(git -C "$repo" rev-list --count "$upstream..$candidate") != 1 ]]; then
  printf 'Refusing publication: %s must be exactly one commit with sole parent %s.\n' "$candidate" "$upstream" >&2
  exit 1
fi
if [[ $(git -C "$repo" show -s --format=%B "$candidate") != "$expected_message" ]]; then
  printf 'Refusing publication: the commit message must be the fork changes URL only.\n' >&2
  exit 1
fi

git -C "$repo" status --short --branch
printf 'Upstream: %s\n' "$upstream"
git -C "$repo" log -1 --format='%H %s' "$candidate"
