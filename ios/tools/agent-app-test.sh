#!/bin/bash
# Runs the app's tests for one worktree on the agents' simulator, one run at a time.
#
#   ios/tools/agent-app-test.sh /abs/path/to/worktree [extra xcodebuild args]
#
# A run waits its turn for the simulator (up to 25 minutes), then builds and
# tests. A cold build and test took 78 s on 2026-11-04. Each worktree builds into
# its own folder in Xcode's usual DerivedData, keyed by the project's path. Build
# output must stay out of ~/Desktop: the simulator cannot read there without a
# macOS permission prompt, and the test runner hangs waiting for it.
#
# Used by: every sprint agent's app-test run.

set -euo pipefail

SELF="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/$(basename "${BASH_SOURCE[0]}")"
source "$(dirname "$SELF")/agent-simulator.sh"

WORKTREE="${1:?usage: agent-app-test.sh /abs/path/to/worktree [xcodebuild args]}"

# Take the lock first, then run the rest of this script while holding it.
if [ -z "${AWZAN_HOLDS_SIMULATOR_LOCK:-}" ]; then
  export AWZAN_HOLDS_SIMULATOR_LOCK=1
  exec /usr/bin/lockf -k -t "$AGENTS_SIMULATOR_LOCK_WAIT" "$AGENTS_SIMULATOR_LOCK" /bin/bash "$SELF" "$@"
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
