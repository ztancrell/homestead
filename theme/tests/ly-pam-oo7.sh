#!/bin/sh
# Check for scripts/ly-pam-oo7: on a copy of ly's stock /etc/pam.d/ly it adds the oo7-wait-sock
# line exactly once, just before the -session pam_oo7.so line; a second run changes nothing; a file
# without a pam_oo7 session line is left untouched. Temp files go under the repo's build/.
# Run: sh theme/tests/ly-pam-oo7.sh  (exit 0 and "ok" on a pass, the reason on a failure)
here=$(dirname "$0")
tool="$here/../scripts/ly-pam-oo7"
dir="$here/../../build/ly-pam-oo7-test"
mkdir -p "$dir"
fail=0
bad() { echo "FAIL: $1"; fail=1; }
cat > "$dir/stock" <<'PAM'
#%PAM-1.0

auth       include      login
-auth      optional     pam_gnome_keyring.so
-auth      optional     pam_kwallet5.so
-auth      optional     pam_oo7.so

account    include      login

password   include      login
-password  optional     pam_gnome_keyring.so use_authtok

-session   optional     pam_systemd.so       class=greeter
-session   optional     pam_elogind.so
session    include      login
-session   optional     pam_gnome_keyring.so auto_start
-session   optional     pam_kwallet5.so      auto_start
-session   optional     pam_oo7.so
PAM
line='session    optional     pam_exec.so quiet /usr/share/homestead/scripts/oo7-wait-sock'

cp "$dir/stock" "$dir/pam"
sh "$tool" "$dir/pam"
[ "$(grep -c 'oo7-wait-sock' "$dir/pam")" = 1 ] || bad "line not added exactly once"
[ "$(grep -A1 -F -x "$line" "$dir/pam" | tail -n 1)" = '-session   optional     pam_oo7.so' ] ||
    bad "line is not just before the pam_oo7 session line"
[ "$(grep -v -F -x "$line" "$dir/pam")" = "$(cat "$dir/stock")" ] || bad "other lines changed"

cp "$dir/pam" "$dir/once"
sh "$tool" "$dir/pam"
cmp -s "$dir/pam" "$dir/once" || bad "second run changed the file"

grep -v 'pam_oo7' "$dir/stock" > "$dir/no-oo7"
cp "$dir/no-oo7" "$dir/no-oo7.orig"
sh "$tool" "$dir/no-oo7" 2>/dev/null
cmp -s "$dir/no-oo7" "$dir/no-oo7.orig" || bad "file without pam_oo7 was changed"

rm -rf "$dir"
[ "$fail" = 0 ] && echo ok
exit "$fail"
