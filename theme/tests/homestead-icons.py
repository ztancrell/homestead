#!/usr/bin/env python3
"""Checks the Homestead icon theme lookup with GTK 3: every icon Homestead ships resolves to its own
file, a name only CommSol has falls back to CommSol, and a name CommSol lacks falls back to breeze.
Search path: this repo's theme/icons, then ~/.local/share/icons (CommSol), then /usr/share/icons.
Run: python3 theme/tests/homestead-icons.py"""
import os, sys
import gi
gi.require_version("Gtk", "3.0")
from gi.repository import Gtk

ICONS = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "icons")
HOME = os.path.realpath(os.path.join(ICONS, "Homestead"))
COMMSOL = os.path.expanduser("~/.local/share/icons/CommSol")

theme = Gtk.IconTheme()
theme.set_search_path([os.path.realpath(ICONS), os.path.expanduser("~/.local/share/icons"), "/usr/share/icons"])
theme.set_custom_theme("Homestead")


def lookup(name, size):
    info = theme.lookup_icon(name, size, 0)
    return os.path.realpath(info.get_filename()) if info else None


fails = 0
checks = []
for d, _, files in os.walk(HOME):
    size = int(os.path.basename(d)) if os.path.basename(d).isdigit() else None
    for f in sorted(files):
        if f.endswith(".svg"):
            checks.append((f[:-4], size, HOME))
checks += [("folder", 22, COMMSOL), ("edit-copy", 22, "/usr/share/icons/breeze")]
for name, size, want in sorted(checks, key=lambda c: (c[2] != HOME, c[0])):
    got = lookup(name, size)
    ok = got is not None and got.startswith(os.path.realpath(want) + "/")
    fails += not ok
    print(f"{'ok  ' if ok else 'FAIL'} {name} @{size} -> {got}")
print(f"{len(checks) - fails}/{len(checks)} passed")
sys.exit(1 if fails else 0)
