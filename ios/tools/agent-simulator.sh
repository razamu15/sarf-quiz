# The agents' simulator, and the lock that gives it to one run at a time.
#
# Sourced, never run. The owner's booted iPhone 17 Pro is never used by agents.
#
# Used by: agent-app-test.sh, agent-gallery-shot.sh and agent-screen-shot.sh.

AGENTS_SIMULATOR="0BEF86C1-E8E7-444C-85EF-6E11E0066962"   # "Awzan Agents", iPhone 17 Pro, iOS 26.5

# One fixed path, so every agent waits on the same lock whatever its TMPDIR.
# A test can point it at a lock of its own.
AGENTS_SIMULATOR_LOCK="${AWZAN_AGENTS_SIMULATOR_LOCK:-$HOME/Library/Caches/awzan-agents-simulator.lock}"

# How long a run waits for its turn before it gives up, in seconds.
AGENTS_SIMULATOR_LOCK_WAIT=1500
