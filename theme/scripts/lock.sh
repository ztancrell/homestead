#!/bin/bash
# Screen lock for every lock path: xss-lock (suspend, lock-session, X screensaver), W-l and
# the screensaver key. Pauses dunst so notifications don't draw over i3lock, and resumes it
# after unlock; dunst then shows the notifications it held back.

# Resume dunst when the script ends, unless i3lock is still up (the script was killed while
# locked): then dunst stays paused, so notifications never draw over the lock; run
# `dunstctl set-paused false` or lock and unlock again to release them. INT and TERM exit, which
# runs the EXIT trap; kill -9 runs no trap and also leaves dunst paused. Failures are ignored,
# e.g. when dunst isn't running.
trap '[[ -n $lock_pid ]] && kill -0 "$lock_pid" 2>/dev/null || dunstctl set-paused false >/dev/null 2>&1' EXIT
trap 'exit 1' INT TERM

dunstctl set-paused true >/dev/null 2>&1

# -n keeps i3lock in the foreground, so wait returns on unlock
i3lock -n -c 0d0d0d &
lock_pid=$!

# xss-lock --transfer-sleep-lock passes its sleep-delay lock as fd $XSS_SLEEP_LOCK_FD; i3lock
# closes its copy once the lock is up, but the suspend waits until every copy is closed, so
# close ours now. Only a plain number reaches eval. Unset on the W-l path.
if [[ "$XSS_SLEEP_LOCK_FD" =~ ^[0-9]+$ ]]; then
    eval "exec $XSS_SLEEP_LOCK_FD<&-"
fi

wait "$lock_pid"
