#!/bin/bash
# Tests agent-gallery-shot.sh: it waits while another run holds the agents'
# simulator, it saves a page the gallery knows, and it saves nothing when the
# app quits before the screenshot.
#
#   ios/tools/agent-gallery-shot.test.sh /abs/path/to/worktree
#
# The lock test uses a lock of its own and takes about five seconds. The other
# two build and launch the app, so they wait their turn like any shot.
#
# Used by: whoever changes agent-gallery-shot.sh, before committing it.

set -euo pipefail

WORKTREE="${1:?usage: agent-gallery-shot.test.sh /abs/path/to/worktree}"
SHOT="$WORKTREE/ios/tools/agent-gallery-shot.sh"
SCRATCH="$(mktemp -d)"
trap 'rm -rf "$SCRATCH"' EXIT
FAILED=0
pass() { echo "ok    $*"; }
fail() { echo "FAIL  $*" >&2; FAILED=1; }

# 1 · It waits for the lock. A TMPDIR of its own gives this test a lock that no
# other run takes, so nobody else is held up.
PRIVATE_TMP="$SCRATCH/tmp"
mkdir "$PRIVATE_TMP"
/usr/bin/lockf -k "$PRIVATE_TMP/awzan-agents-simulator.lock" sleep 60 &
HOLDER=$!
sleep 1
env -u AWZAN_HOLDS_SIMULATOR_LOCK TMPDIR="$PRIVATE_TMP" \
  "$SHOT" "$WORKTREE" "$SCRATCH/never.png" > "$SCRATCH/lock.log" 2>&1 &
WAITER=$!
sleep 3
# While it waits, it is still lockf, with nothing started under it.
if [[ "$(ps -o comm= -p "$WAITER")" == *lockf ]] && ! pgrep -P "$WAITER" > /dev/null; then
  pass "it waits while another run holds the lock"
else
  fail "it went ahead while another run held the lock"
fi
# The waiter is stopped first, or it would take the lock and start a build.
{
  pkill -P "$WAITER" || true
  kill "$WAITER" || true
  wait "$WAITER" || true
  pkill -P "$HOLDER" || true
  kill "$HOLDER" || true
  wait "$HOLDER" || true
} 2> /dev/null

# 2 · A page the gallery knows is saved as a PNG.
if "$SHOT" "$WORKTREE" "$SCRATCH/shadow.png" dark shadow > "$SCRATCH/known.log" 2>&1 \
   && file -b "$SCRATCH/shadow.png" | grep -q '^PNG image'; then
  pass "a page the gallery knows is saved"
else
  fail "a page the gallery knows was not saved: $(tail -3 "$SCRATCH/known.log")"
fi

# 3 · A page the gallery doesn't know stops the app, and nothing is saved.
if "$SHOT" "$WORKTREE" "$SCRATCH/unknown.png" light no-such-page > "$SCRATCH/unknown.log" 2>&1; then
  fail "a page the gallery doesn't know exited 0"
elif [ -e "$SCRATCH/unknown.png" ]; then
  fail "a page the gallery doesn't know saved a screenshot"
elif ! grep -q "The app quit before the screenshot" "$SCRATCH/unknown.log"; then
  fail "a page the gallery doesn't know failed another way: $(tail -3 "$SCRATCH/unknown.log")"
else
  pass "a page the gallery doesn't know saves nothing"
fi

exit "$FAILED"
