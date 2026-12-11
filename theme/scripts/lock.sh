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

# The lock screen is a fake terminal login, drawn by i3lock-color (zpt-artix-desktop's i3lock): a
# near-black screen with a greeter top-left (Artix banner with the real kernel and hostname, a
# login line, "Last login" with the lock time, a `lock` command at a shell prompt), then
# "Password:" (the clock option with a fixed time string) and a thin input line after it, which
# turns firebrick while verifying and dark red on a wrong password, with "lock: Authentication
# failure" below. The numbers were tuned by rendering in Xephyr.
font=monospace
size=18    # font size
line=14    # px per text line
x=40       # left margin
y=60       # baseline of the first line
user=$(id -un)
host=$(uname -n)
greeter="Artix Linux $(uname -r) ($host) (tty7)

$host login: $user
Last login: $(date '+%a %d %b %H:%M:%S') on tty7
[$user@$host ~]\$ lock
session locked"
pw_y="y+$y+$((9 * line))"    # 9 greeter lines down: the Password: line

# -n keeps i3lock in the foreground, so wait returns on unlock
i3lock -n -c 0d0d0dff \
  --greeter-text="$greeter" --greeter-font=$font --greeter-size=$size \
  --greeter-color=b0b0b0ff --greeter-align=1 --greeter-pos="x+$x:y+$y" \
  --clock --time-str="Password:" --date-str="" \
  --time-font=$font --time-size=$size --time-color=e0e0e0ff --time-align=1 \
  --time-pos="x+$x:$pw_y" \
  --bar-indicator --indicator --bar-pos="x+$x+130:$pw_y+2" --bar-total-width=200 \
  --bar-base-width=3 --bar-max-height=6 --bar-direction=1 \
  --bar-color=2a2a2aff --ringver-color=b22222ff --ringwrong-color=8b0000ff \
  --verif-text="" --noinput-text="" --lock-text="" \
  --wrong-text="lock: Authentication failure" --wrong-font=$font --wrong-size=$size \
  --wrong-color=b0b0b0ff --wrong-align=1 --wrong-pos="x+$x:$pw_y+$line" \
  --modif-color=b22222ff &
lock_pid=$!

# xss-lock --transfer-sleep-lock passes its sleep-delay lock as fd $XSS_SLEEP_LOCK_FD; i3lock
# closes its copy once the lock is up, but the suspend waits until every copy is closed, so
# close ours now. Only a plain number reaches eval. Unset on the W-l path.
if [[ "$XSS_SLEEP_LOCK_FD" =~ ^[0-9]+$ ]]; then
    eval "exec $XSS_SLEEP_LOCK_FD<&-"
fi

wait "$lock_pid"
