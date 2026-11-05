#!/bin/bash
# Lists every file a sprint unit changed, split into its own commits and its
# wiring commits, so a checker can compare them with the unit's brief.
#
#   ios/tools/unit-files.sh /abs/path/to/worktree <base-commit>
#
# A wiring commit is one whose subject starts "wiring:". Checker commits, which
# change only the card, are left out.
#
# Used by: every sprint checker's scope check.

set -euo pipefail

WORKTREE="${1:?usage: unit-files.sh /abs/path/to/worktree <base-commit>}"
BASE="${2:?usage: unit-files.sh /abs/path/to/worktree <base-commit>}"

# The files changed by the commits whose subject the given grep (with its flags) keeps.
files_of() {
  git -C "$WORKTREE" log --format='%H %s' "$BASE..HEAD" \
    | grep "$@" \
    | while read -r sha _; do git -C "$WORKTREE" show --name-only --format= "$sha"; done \
    | sed '/^$/d' | sort -u
}

echo "## Changed by the unit's own commits"
files_of -vE '^[0-9a-f]+ (wiring|checker):' || true

echo
echo "## Changed by wiring: commits (shared files only)"
files_of -E '^[0-9a-f]+ wiring:' || true
