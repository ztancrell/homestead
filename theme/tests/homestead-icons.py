#!/usr/bin/env python3
"""Checks the Homestead icon theme lookup with GTK 3: every icon Homestead ships resolves to its own
file, a name only CommSol has falls back to CommSol, and a name neither draws falls back to breeze (or breeze-dark, when the local CommSol
inherits that).
Two fallback checks follow what Thunar asks for: drive-harddisk-system at 16 px drops its last -suffix
to Homestead's 16 px drive-harddisk, and a MIME type's GIO icon (text/javascript) reaches Homestead's
generic text-x-script, ahead of breeze's own text-javascript.
Thunar's sidebar icons CommSol lacks (computer, network-workgroup) reach Homestead's 16 px drawings, not
breeze; names CommSol has (folder) stay CommSol's, except the trash, which Homestead draws because
CommSol's is too dark on a dark background.
Menu and dialog icons CommSol lacks (edit-copy @16, dialog-warning @48) reach Homestead's drawings;
zoom-in, still undrawn, falls back to breeze.
Search path: this repo's theme/icons, then ~/.local/share/icons (CommSol), then /usr/share/icons.
Run: python3 theme/tests/homestead-icons.py"""
import os, sys
import gi
gi.require_version("Gtk", "3.0")
from gi.repository import Gio, Gtk

ICONS = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "icons")
HOME = os.path.realpath(os.path.join(ICONS, "Homestead"))
COMMSOL = os.path.expanduser("~/.local/share/icons/CommSol")

theme = Gtk.IconTheme()
theme.set_search_path([os.path.realpath(ICONS), os.path.expanduser("~/.local/share/icons"), "/usr/share/icons"])
theme.set_custom_theme("Homestead")


def lookup(name, size, flags=0):
    """A name with a slash is a MIME type, looked up through its GIO icon (as Thunar does)."""
    if "/" in name:
        info = theme.lookup_by_gicon(Gio.content_type_get_icon(name), size, flags)
    else:
        info = theme.lookup_icon(name, size, flags)
    return os.path.realpath(info.get_filename()) if info else None


fails = 0
checks = []
for d, _, files in os.walk(HOME):
    size = int(os.path.basename(d)) if os.path.basename(d).isdigit() else None
    for f in sorted(files):
        if f.endswith(".svg"):
            checks.append((f[:-4], size, HOME, 0))
checks += [("folder", 22, COMMSOL, 0), ("zoom-in", 16, ("/usr/share/icons/breeze", "/usr/share/icons/breeze-dark"), 0),
           ("edit-copy", 16, f"{HOME}/actions/16/edit-copy.svg", 0),
           ("dialog-warning", 48, f"{HOME}/status/48/dialog-warning.svg", 0),
           ("drive-harddisk-system", 16, f"{HOME}/devices/16/drive-harddisk.svg", Gtk.IconLookupFlags.GENERIC_FALLBACK),
           ("text/javascript", 64, f"{HOME}/mimetypes/64/text-x-script.svg", 0),
           ("computer", 16, f"{HOME}/devices/16/computer.svg", 0),
           ("network-workgroup", 16, f"{HOME}/places/16/network-workgroup.svg", 0),
           ("user-trash", 16, f"{HOME}/places/16/user-trash.svg", 0)]
for name, size, want, flags in sorted(checks, key=lambda c: (c[2] != HOME, c[0])):
    got = lookup(name, size, flags)
    wants = [os.path.realpath(w) for w in (want if isinstance(want, tuple) else (want,))]
    ok = got is not None and any(got == w or got.startswith(w + "/") for w in wants)
    fails += not ok
    print(f"{'ok  ' if ok else 'FAIL'} {name} @{size} -> {got}")
print(f"{len(checks) - fails}/{len(checks)} passed")
sys.exit(1 if fails else 0)
