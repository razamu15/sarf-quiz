#!/bin/bash
# Runs the app's tests for one worktree on the agents' simulator, one run at a time.
#
#   ios/tools/agent-app-test.sh /abs/path/to/worktree [extra xcodebuild args]
#
# Every agent's app tests go through here, so two runs never share the simulator
# and nobody touches the booted iPhone 17 Pro. Each worktree builds into its own
# ios/DerivedData, which is ignored by git.
#
# Used by: every sprint unit's gate 1 (docs/max/BRIEF.md).

set -euo pipefail

WORKTREE="${1:?usage: agent-app-test.sh /abs/path/to/worktree [xcodebuild args]}"
shift

AGENTS_SIMULATOR="0BEF86C1-E8E7-444C-85EF-6E11E0066962"   # "Awzan Agents", iPhone 17 Pro, iOS 26.5
LOCK="${TMPDIR:-/tmp}/awzan-agents-simulator.lock"

cd "$WORKTREE/ios"
exec /usr/bin/lockf -k "$LOCK" xcodebuild test \
  -project Awzan.xcodeproj -scheme Awzan \
  -destination "id=$AGENTS_SIMULATOR" \
  -derivedDataPath "$WORKTREE/ios/DerivedData" \
  "$@"
