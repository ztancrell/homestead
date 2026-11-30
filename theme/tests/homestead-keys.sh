#!/bin/sh
# Check for scripts/homestead-keys: --print on the fixture rc.xml, at a wide and a narrow width,
# must match the expected layouts (sections side by side; Other stacks under Media & System; the
# narrow one wraps into bands).
# Run: theme/tests/homestead-keys.sh  (exit 0 and "ok" on a pass, a diff on a failure)
here=$(dirname "$0")
fail=0
check() { # columns expected
    actual=$(COLUMNS=$1 "$here/../scripts/homestead-keys" --print "$here/homestead-keys.rc.xml") || exit 1
    [ "$actual" = "$2" ] && return
    printf '%s\n' "$2" > "$here/expected.out"; printf '%s\n' "$actual" > "$here/actual.out"
    echo "COLUMNS=$1:"; diff -u "$here/expected.out" "$here/actual.out"
    rm -f "$here/expected.out" "$here/actual.out"; fail=1
}
check 200 "$(cat <<'EOF'
Desktops                             Windows                                         Apps                              Media & System
Super+F2       Desktop 2             Ctrl+Alt+Tab   NextWindow panels=yes desktop~   Super+T        kitty              Super+L        lock.sh
Super+F1       Desktop               Alt+Escape     Lower; Unfocus                   Alt+Shift+Tab  sh -c 'echo a b'   XF86AudioPlay  ShowMenu root-menu
Ctrl+Alt+Left  DesktopLeft wrap=no   Ctrl+X then K  Close
                                                                                                                       Other
                                                                                                                       Ctrl+X  (chain)
EOF
)"
check 70 "$(cat <<'EOF'
Desktops
Super+F2       Desktop 2
Super+F1       Desktop
Ctrl+Alt+Left  DesktopLeft wrap=no

Windows
Ctrl+Alt+Tab   NextWindow panels=yes desktop~
Alt+Escape     Lower; Unfocus
Ctrl+X then K  Close

Apps                              Media & System
Super+T        kitty              Super+L        lock.sh
Alt+Shift+Tab  sh -c 'echo a b'   XF86AudioPlay  ShowMenu root-menu

                                  Other
                                  Ctrl+X  (chain)
EOF
)"
[ "$fail" = 0 ] && echo ok
exit "$fail"
