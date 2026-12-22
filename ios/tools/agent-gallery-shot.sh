#!/bin/bash
# Builds one worktree's app, opens the design-system gallery on the agents'
# simulator, and saves a screenshot of it.
#
#   ios/tools/agent-gallery-shot.sh /abs/path/to/worktree /abs/path/out.png [light|dark] [page]
#
# light is Paper and dark is Night. page is what AWZAN_GALLERY shows: type,
# colour, shadow, components (every bench), or one bench's id.
# CHOICE: left out, they are light and components.
#
# It holds the same lock as agent-app-test.sh from the build to the screenshot,
# so no test run or other shot can change the screen in between, and it puts the
# simulator's appearance back when it is done. It builds where agent-app-test.sh
# does: the worktree's own folder in Xcode's usual DerivedData, out of ~/Desktop.
#
# A light picture after asking for dark means the simulator has stopped passing
# its appearance on to apps, which one left running for days can do (its own
# Settings app stays light too). Restart it and shoot again:
#   xcrun simctl shutdown "$AGENTS_SIMULATOR"   (the id is in agent-simulator.sh)
#
# FUTURE FIX, scroll and tap: it saves one screen and does not scroll, so a page taller than the
# screen is cut off (the Tables bench shows only the first row of its list).
#
# FUTURE FIX, slow page: components draws every bench at once and stays blank
# for over ten seconds, so the shot can be of a blank page. Name one bench.
#
# Used by: anyone checking a component or a gallery page by eye in Paper and
# Night without opening Xcode; agent-gallery-shot.test.sh.

set -euo pipefail

USAGE="usage: agent-gallery-shot.sh /abs/path/to/worktree out.png [light|dark] [page]"
WORKTREE="${1:?$USAGE}"
OUT="${2:?$USAGE}"
APPEARANCE="${3:-light}"
PAGE="${4:-components}"

case "$APPEARANCE" in
  light|dark) ;;
  *) echo "The appearance is light or dark, not '$APPEARANCE'. $USAGE" >&2; exit 64 ;;
esac

SELF="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/$(basename "${BASH_SOURCE[0]}")"
source "$(dirname "$SELF")/agent-simulator.sh"
BUNDLE_ID="com.awzan.Awzan"
SETTLE_SECONDS=15

# Take the lock, then run this whole script again inside it. The variable is the
# one agent-app-test.sh sets, so neither waits on a lock its caller already holds.
if [ -z "${AWZAN_HOLDS_SIMULATOR_LOCK:-}" ]; then
  export AWZAN_HOLDS_SIMULATOR_LOCK=1
  exec /usr/bin/lockf -k -t "$AGENTS_SIMULATOR_LOCK_WAIT" "$AGENTS_SIMULATOR_LOCK" /bin/bash "$SELF" "$@"
fi

# The gallery only exists in a Debug build.
BUILD=(-project "$WORKTREE/ios/Awzan.xcodeproj" -scheme Awzan -configuration Debug
       -destination "id=$AGENTS_SIMULATOR")
xcodebuild build "${BUILD[@]}" -quiet
APP="$(xcodebuild -showBuildSettings -json "${BUILD[@]}" 2> /dev/null | python3 -c '
import json, sys
app = [e["buildSettings"] for e in json.load(sys.stdin) if e["target"] == "Awzan"][0]
print(app["TARGET_BUILD_DIR"] + "/" + app["WRAPPER_NAME"])')"

# Boots the simulator if nothing has yet, and waits until it is ready.
xcrun simctl bootstatus "$AGENTS_SIMULATOR" -b > /dev/null
xcrun simctl install "$AGENTS_SIMULATOR" "$APP"

SHOTS="$(mktemp -d)"
APPEARANCE_BEFORE="$(xcrun simctl ui "$AGENTS_SIMULATOR" appearance)"
trap 'xcrun simctl ui "$AGENTS_SIMULATOR" appearance "$APPEARANCE_BEFORE"; rm -rf "$SHOTS"' EXIT
xcrun simctl ui "$AGENTS_SIMULATOR" appearance "$APPEARANCE"

# simctl prints "com.awzan.Awzan: <pid>".
LAUNCHED="$(SIMCTL_CHILD_AWZAN_GALLERY="$PAGE" \
  xcrun simctl launch --terminate-running-process "$AGENTS_SIMULATOR" "$BUNDLE_ID")"
APP_PID="${LAUNCHED##*: }"

# CHOICE: the frame is ready when two screenshots a second apart are the same,
# after 2 s, so the launch animation and the first layout are over.
sleep 2
xcrun simctl io "$AGENTS_SIMULATOR" screenshot "$SHOTS/before.png" > /dev/null 2>&1
for _ in $(seq "$SETTLE_SECONDS"); do
  sleep 1
  xcrun simctl io "$AGENTS_SIMULATOR" screenshot "$SHOTS/after.png" > /dev/null 2>&1
  if cmp -s "$SHOTS/before.png" "$SHOTS/after.png"; then
    # A gallery that crashed leaves a still home screen, which would pass as settled.
    if ! kill -0 "$APP_PID" 2> /dev/null; then
      echo "The app quit before the screenshot. Is AWZAN_GALLERY=$PAGE a page the gallery knows?" >&2
      exit 1
    fi
    mkdir -p "$(dirname "$OUT")"
    mv "$SHOTS/after.png" "$OUT"
    echo "$OUT ($APPEARANCE, $PAGE)"
    exit 0
  fi
  mv "$SHOTS/after.png" "$SHOTS/before.png"
done

echo "The screen was still changing after $SETTLE_SECONDS seconds; no screenshot saved." >&2
exit 1
