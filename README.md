# homestead

My patched X11 desktop stack, running daily on Artix Linux (OpenRC). It is installed as pacman packages
built from these forks by [zpt-artix](https://github.com/ztancrell/zpt-artix) (`zpt-artix-desktop`).
Superseded (2026-11-21): on CachyOS it was packaged by zpt-cachy (GitHub repo deleted 2026-11-23).
Each component is its own fork, tracked here as a git submodule.

| Component | Fork | What it is |
|---|---|---|
| `xserver` | [ztancrell/xserver](https://github.com/ztancrell/xserver) | [XLibre](https://github.com/X11Libre/xserver) X server |
| `xf86-input-libinput` | [ztancrell/xf86-input-libinput](https://github.com/ztancrell/xf86-input-libinput) | libinput input driver |
| `openbox` | [ztancrell/openbox-patchwork](https://github.com/ztancrell/openbox-patchwork) | Openbox window manager |
| `fastcompmgr` | [ztancrell/fastcompmgr](https://github.com/ztancrell/fastcompmgr) | compositor |
| `tint2` | [ztancrell/tint2](https://github.com/ztancrell/tint2) | panel |

`theme/` holds the Homestead look as system defaults, and `wallpapers/` the wallpapers
(most are other artists' work, published as-is). The Artix repo
[zpt-artix](https://github.com/ztancrell/zpt-artix) packages them as `homestead-theme` and
`homestead-wallpapers`:

| `theme/` | Installed to |
|---|---|
| `themes/Homestead` (GTK 3/4, Openbox) | `/usr/share/themes/Homestead` |
| `icons/{Homestead,Homestead-Cursor,KDE-classic}` | `/usr/share/icons/` |
| `gtk-3.0/settings.ini`, `gtk-4.0/settings.ini` | `/etc/gtk-3.0/`, `/etc/gtk-4.0/` |
| `openbox/{autostart,rc.xml,menu.xml,environment}` | `/etc/xdg/openbox/` |
| `tint2/tint2rc`, `kitty/`, `obmenu-generator/` | `/etc/xdg/tint2/`, `/etc/xdg/kitty/`, `/etc/xdg/obmenu-generator/` |
| `dunst/50-homestead.conf` | `/etc/dunst/dunstrc.d/` |
| `fastfetch/config.jsonc` | `/etc/xdg/fastfetch/` |
| `kde/kdeglobals`, `kde/Homestead.colors` | `/etc/xdg/kdeglobals`, `/usr/share/color-schemes/` |
| `sounds/`, `scripts/` | `/usr/share/homestead/` |
| `pacman/homestead-ly-pam.hook` | `/usr/share/libalpm/hooks/` |
| `../wallpapers/` | `/usr/share/backgrounds/homestead/` |

They are my `~/.config` files made machine-neutral: no monitor layout (xrandr), Synergy or
redshift script, paths under `/usr/share/homestead`, `loginctl suspend`, and the cursor set by
`XCURSOR_THEME` in the Openbox `environment`. Files in `~/.config` still override them.
The autostart sets a random wallpaper from `/usr/share/backgrounds/homestead` with feh; a
`~/.config/homestead/wallpaper-dirs` file listing folders (absolute paths, one per line) makes it
pick from those instead, and it falls back to the Homestead set if feh loads none of them.
The autostart starts `xss-lock --transfer-sleep-lock -- /usr/share/homestead/scripts/lock.sh`:
the screen locks (i3lock-color drawn as a fake terminal login: greeter with the real kernel and
hostname, `Password:` and a thin input line) before every suspend, including the sleep key's
`loginctl suspend`, on `loginctl lock-session`, and when the X screensaver starts (X's default:
after 10 idle minutes). W-l and the screensaver key in `rc.xml` run the same `scripts/lock.sh`.
It pauses dunst while locked, so notifications don't show over the lock screen, and resumes it
after unlock (dunst then shows the held notifications).
The Login keyring (oo7) unlocks at login through ly's PAM file, `/etc/pam.d/ly`: a `pam_exec`
line runs `scripts/oo7-wait-sock` just before `pam_oo7`'s session step, which waits for
oo7-daemon's PAM socket (OpenRC starts oo7 in the background, so it may not be up yet). ly's
upgrades overwrite that file, so the `pacman/homestead-ly-pam.hook` pacman hook runs
`scripts/ly-pam-oo7` to put the line back; `theme/tests/ly-pam-oo7.sh` checks that script.
The autostart starts tint2 with `$HOMESTEAD_TINT2RC` when it is set, and the `environment` keeps
an `XCURSOR_SIZE` set before it (24 otherwise); zpt-artix's `homestead-hidpi` sets both.
The volume, screen brightness and keyboard backlight keys in `rc.xml` run
`scripts/homestead-osd` (`volume up|down|mute`, `brightness up|down`, `kbd up|down`): amixer
Master in 5% steps with the click sound, brightnessctl on the backlight (5%, never below 1%) or on
`*kbd_backlight` (1/16 steps), then a short dunst popup with a level bar (notify-send, with an
`x-dunst-stack-tag` so repeated presses replace one popup). Without a backlight device the
brightness keys do nothing.
The screenshot keys run `scripts/homestead-shot`: Print captures the whole screen, Shift+Print a
dragged rectangle (or a clicked window; Esc cancels), Alt+Print the focused window. scrot saves a
PNG to `~/Pictures/Screenshots/` (the XDG pictures dir), xclip copies its path to the clipboard,
and a dunst popup names the file, so a screenshot is one paste away from a Claude Code prompt.
W-F12 runs `scripts/homestead-keys`: a borderless, translucent kitty popup (class `homestead-keys`,
centred and kept above by an `<applications>` rule in `rc.xml`) listing every `<keybind>` in the
Openbox `rc.xml` in use (`~/.config/openbox/rc.xml`, else `/etc/xdg/openbox/rc.xml`), grouped by
action into Desktops, Windows, Apps, Media & System and Other columns (W- shows as Super+, A- Alt+,
C- Ctrl+, S- Shift+). Any key or a second W-F12 closes it; only one is open at a time.
`homestead-keys --print [rc.xml]` prints the same layout, `$COLUMNS` wide;
`theme/tests/homestead-keys.sh` checks it against a fixture.
The media keys (play/pause, next, previous, stop) run `playerctl`, so they control whichever MPRIS
player is running (mpv with mpv-mpris). W-m opens mpv with `--player-operation-mode=pseudo-gui`,
an empty window you can drop files on.
The autostart then runs `dex -a -e Openbox` for the XDG autostart entries (nm-applet,
blueman-applet, pasystray...): openbox-autostart's own `openbox-xdg-autostart` needs python-pyxdg
and runs nothing without it. The `environment` sets `QT_QPA_PLATFORMTHEME=gtk3` and unsets
`QT_STYLE_OVERRIDE`, so Qt apps follow the GTK theme (Artix's `/etc/environment` sets both to
`gtk4`, which is no Qt plugin). Notifications use the Homestead colours through a dunst drop-in
(dunst reads `/etc/dunst`, not `/etc/xdg`, when `XDG_CONFIG_DIRS` is unset), and KDE apps through
`/etc/xdg/kdeglobals`, which repeats the `Homestead` colour scheme's colours (KDE apps read them
from kdeglobals, not from the scheme file).
The `Homestead` icon theme (`theme/icons/Homestead`) holds original icons drawn in the style of the
hand-drawn Commonality Sol theme, for names Commonality Sol lacks: tray volume, network and battery
icons; Thunar's drive and media icons, drawn separately at 16 px (sidebar) and 48 px; the Thunar sidebar
icons Commonality Sol lacks, at 16 px (computer, recent, network, remote folder) and the trash, whose Commonality Sol
drawing is too dark on a dark background; common menu and toolbar actions at 16 px (new, open,
save, print, cut, copy, paste, undo, find, refresh and others) and the dialog icons at 48 px; and common file
types at 64 px. It inherits `CommSol`, then `breeze` as the last resort, then `hicolor`, and the dunst
drop-in looks icons up in the same order. `CommSol` is not packaged: it is expected installed by hand
in `~/.local/share/icons/CommSol`. `theme/tests/homestead-icons.py` prints which file each Homestead
icon name resolves to and checks the fallback order.
Superseded (2026-12-10): `Homestead` shipped no icons and inherited `Papirus-Dark`
(papirus-icon-theme), then `hicolor`; see `theme/icons/Homestead/index.theme` for the current order.

`notes/` holds investigation notes. `synergy/` holds my Synergy 3 setup (desktop shares
keyboard/mouse with a MacBook Pro 2019, macOS + Boot Camp). `CLAUDE.md` has build details and how a change gets shipped.

```sh
git clone --recurse-submodules https://github.com/ztancrell/homestead.git
```

## License

GPL-3.0; see [LICENSE](LICENSE). It covers my own work in this repo. The wallpapers, the `KDE-classic` icons and the
submodules keep their own authors' licences.
