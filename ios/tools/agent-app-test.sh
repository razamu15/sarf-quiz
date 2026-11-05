#!/bin/bash
# Runs the app's tests for one worktree on the agents' simulator, one run at a time.
#
#   ios/tools/agent-app-test.sh /abs/path/to/worktree [extra xcodebuild args]
#
# Every agent's app tests go through here, so two runs never share the simulator
# and nobody touches the booted iPhone 17 Pro. Each worktree builds into its own
# folder in Xcode's usual DerivedData, keyed by the project's path. Build output
# must stay out of ~/Desktop: the simulator cannot read there without a macOS
# permission prompt, and the test runner hangs waiting for it.
#
# Used by: every sprint unit's gate 1 (docs/max/BRIEF.md).

set -euo pipefail

WORKTREE="${1:?usage: agent-app-test.sh /abs/path/to/worktree [xcodebuild args]}"

AGENTS_SIMULATOR="0BEF86C1-E8E7-444C-85EF-6E11E0066962"   # "Awzan Agents", iPhone 17 Pro, iOS 26.5
LOCK="${TMPDIR:-/tmp}/awzan-agents-simulator.lock"

# Take the lock first, then run the rest of this script while holding it.
if [ -z "${AWZAN_HOLDS_SIMULATOR_LOCK:-}" ]; then
  export AWZAN_HOLDS_SIMULATOR_LOCK=1
  exec /usr/bin/lockf -k "$LOCK" "$0" "$@"
fi
shift

# The token files must be what generate-tokens.mjs writes from tokens.json.
node "$WORKTREE/ios/tools/generate-tokens.test.mjs"

# A simulator that was never booted makes the test runner hang, so boot it and wait.
xcrun simctl bootstatus "$AGENTS_SIMULATOR" -b > /dev/null

cd "$WORKTREE/ios"
exec xcodebuild test \
  -project Awzan.xcodeproj -scheme Awzan \
  -destination "id=$AGENTS_SIMULATOR" \
  "$@"
