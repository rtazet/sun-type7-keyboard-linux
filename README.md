<p align="center"><img src="docs/logo.png" alt="logo" width="160"></p>

# Sun/Oracle Type 7 USB keyboard (Russian) on Linux and Windows

Keyboard: Sun/Oracle Type 7, Oracle PN 320-1358-04, labelled "Универсальная клавиатура" (Russian legends).
USB ID `0430:00a2` (`lsusb`: "Fujitsu Component Limited Type 7 Keyboard", kernel name: "Sun USB Keyboard").

Goal: make the keyboard behave like a real Sun keyboard (not a Mac-like layout), with every key typing what its legend says, plus working extra keys and a Belarusian layout that uses the same key positions as the Russian Sun layout.

Status: **Linux (Arch, Cinnamon, X11) is done and verified by hand. Windows 11: the Russian and Belarusian layouts are built and tested in a VM; the Sun left-hand keys (Help, Stop, Again, Props, Undo, Front, Copy, Open, Paste, Find, Cut) are NOT covered on Windows; see below.**

## What was wrong
The hardware is detected correctly. The problem was the X11/XKB configuration: model `pc105` and layout `ru+mac`, so the legends did not match what was typed. Two more problems were found along the way:

1. The option `solaris:sun_compat` (it was already set) rewrites the left-hand keys to legacy Solaris codes: Copy/Paste/Cut become `F16`/`F18`/`F20`, and the top-row `F11`/`F12` become `SunF36`/`SunF37`. Applications understand none of that. **Do not use it.**
2. In xkeyboard-config the Sun Russian layout (`sun_vndr/ru`) puts a Latin `ë` (`ediaeresis`) on the key right of `Ю` instead of Cyrillic `ё`.

## Final Linux setup
| Item | Value |
|---|---|
| XKB model | `sun_type7_usb` |
| Layouts | `us,ru,sunby` (variant empty; `ru` resolves to the native `sun_vndr/ru`) |
| Options | `grp:menu_toggle` only (no `solaris:sun_compat`) |
| Language switch | the right-most key (legend "Lat/Рус", the Compose key, keycode 135), cycles us → ru → by |
| Extra keys | `keyd` config for the left-hand block |

System-wide setting (writes `/etc/X11/xorg.conf.d/00-keyboard.conf`):
```bash
sudo localectl set-x11-keymap us,ru,sunby sun_type7_usb ",," grp:menu_toggle
```
Cinnamon does not store the keyboard model itself; the model must come from the Xorg config (`localectl`).

## Files
| File | Purpose |
|---|---|
| `sun-type7-keyboard.sh` | `status`, `live` (this session only, no sudo), `apply`, `revert`. Run with `bash`. |
| `fix-sun-ru-io.sh` | root: replaces `ediaeresis` by `Cyrillic_io` in `sun_vndr/ru`; installs a pacman hook so xkeyboard-config updates do not undo it |
| `sunby` | the Belarusian Sun layout (XKB symbols) |
| `install-sunby.sh` | root: installs `sunby` into `/usr/share/X11/xkb/symbols/` and enables `us,ru,sunby` |
| `register-sunby.sh` | root: registers `sunby` in `rules/base.xml` and `rules/evdev.xml` (+ pacman hook). Required: without it Cinnamon silently drops the layout from the switcher. |
| `sun7-keyd.conf` | `keyd` config for the left-hand keys (Sun device only) |
| `README_WINDOWS.md` | Windows notes (English) |
| `README_RU.md`, `README_WINDOWS_RU.md` | Russian docs |
| `windows/` | `SunT7RU.klc`, `SunT7BY.klc` (MSKLC sources), `make_klc.py` (generator from XKB), `sun-type7.ahk` |

**Important:** `root` cannot read the rclone FUSE mount (`~/Rclone/...`). Copy any script you run with `sudo` to a local disk first (e.g. `~/sun-type7/`) and run it from there: `sudo bash ~/sun-type7/install-sunby.sh`.

## Belarusian layout (`sunby`)
Same key positions as the Russian Sun layout, three substitutions (same as the standard XKB `by` layout, except the last):

| Russian key | Belarusian |
|---|---|
| `Щ` | `Ў` / `ў` |
| `И` | `І` / `і` |
| `Ъ` | nothing (`VoidSymbol`); AltGr still gives `]` `}` |

`Ё` stays on the key right of `Ю`. The layout name appears as "Belarusian (Sun Type 6/7)" (`sunby`).

**This is not an original Sun layout.** To the author's knowledge, Sun never made a Belarusian keyboard; this is a community adaptation of the Sun Russian layout, made so that the key positions on the physical keyboard stay the same.

## Left-hand keys
`Copy`, `Paste`, `Cut` produce `XF86Copy`/`XF86Paste`/`XF86Cut` and work in applications as they are (tested in GTK text fields and in an Electron app). The rest are mapped with **keyd** (kernel-level, also works on Wayland), only for the device `0430:00a2`:

| Key | Action |
|---|---|
| Undo | Ctrl+Z |
| Again | Ctrl+Shift+Z |
| Find | Ctrl+F |
| Open | Ctrl+O |
| Stop | Esc |
| Help | F1 |
| Props | Alt+Enter |
| Front | Ctrl+Alt+Down (Cinnamon "Scale": show all windows, like Exposé on macOS) |

```bash
sudo pacman -S keyd
sudo cp ~/sun-type7/sun7-keyd.conf /etc/keyd/default.conf
sudo systemctl enable --now keyd
```
Emergency exit from keyd: press Backspace + Escape + Enter together. After editing the config: `sudo keyd reload`.

### Possible solution for a plain US layout (left-hand keys only, no layout to install)
The keyd config contains nothing about keyboard layouts: it matches only the USB ID `0430:00a2` and works at kernel level, below XKB. So someone with a Sun Type 7 and an ordinary US layout should, in principle, need **only the three commands above**: no `sunby`, no `sun_type7_usb` model, no `fix-sun-ru-io.sh`, no edits to `rules/*.xml`.

**Status: untested.** It was only tried on a machine with the `sun_type7_usb` model and the `us,ru,sunby` layouts. Not verified: whether applications handle Copy/Paste/Cut by themselves with the stock `pc105` model; whether the model is needed for other special keys (Compose, Meta, etc.); behaviour under Wayland.
Note: in a terminal, Undo sends Ctrl+Z and suspends the foreground program.
The top-right block (mute, volume down/up, moon) works without any extra configuration.

## Install on a new Linux machine (Arch + X11)
```bash
git clone https://github.com/rtazet/sun-type7-keyboard-linux ~/sun-type7   # local disk copy (root cannot read FUSE mounts)
sudo bash ~/sun-type7/fix-sun-ru-io.sh
sudo bash ~/sun-type7/install-sunby.sh
sudo bash ~/sun-type7/register-sunby.sh
sudo pacman -S keyd && sudo cp ~/sun-type7/sun7-keyd.conf /etc/keyd/default.conf && sudo systemctl enable --now keyd
bash ~/sun-type7/sun-type7-keyboard.sh live
```
Log out and back in, then check `setxkbmap -query` (expect `model: sun_type7_usb`, `layout: us,ru,sunby`, `options: grp:menu_toggle`).
Cinnamon's input sources must contain `('xkb','us'), ('xkb','ru'), ('xkb','sunby')`
(`gsettings set org.cinnamon.desktop.input-sources sources "[('xkb', 'us'), ('xkb', 'ru'), ('xkb', 'sunby')]"`).

Undo of the system changes: `sudo localectl set-x11-keymap us,ru pc105 "" grp:alt_shift_toggle`,
`sudo bash fix-sun-ru-io.sh undo`, `sudo bash register-sunby.sh undo`, `sudo bash install-sunby.sh remove`, `sudo systemctl disable --now keyd`.

## Windows 11 (layouts tested in a VM; left-hand keys not implemented)
Windows sees a generic HID keyboard; there is no "Sun model", so a custom layout is needed.
`windows/SunT7RU.klc` and `windows/SunT7BY.klc` are sources for Microsoft Keyboard Layout Creator (generated from the XKB Sun layouts by `make_klc.py`, with Cyrillic `ё`; the Belarusian one has `ў`, `і` and an empty `Ъ` key). MSKLC (old, needs .NET 3.5) is used only on one machine to build the package; the resulting `setup.exe` / `.msi` is installed by an administrator, and MSKLC is not needed there. Then add "Russian (Sun Type 7)" or "Belarusian (Sun Type 7)" under Settings → Time & language.

Prebuilt (unsigned, admin rights needed to install): [Releases → windows-layouts-v0.1](https://github.com/rtazet/sun-type7-keyboard-linux/releases/tag/windows-layouts-v0.1), with `SHA256SUMS`.

Tested in a Windows 11 VM (VirtualBox): both layouts install and type correctly (`ё`, `ъ э ж х`, `/ ? \ |`, `ў`, `і`), `Ctrl+C/V/Z` work.

**Not covered on Windows: the Sun left-hand keys** (Help, Stop, Again, Props, Undo, Front, Copy, Open, Paste, Find, Cut). A layout cannot turn a key into a shortcut. The keyboard sends the standard HID codes `0x74`-`0x7E`, but the Windows keyboard driver ignores them; the only known working method is USBPcap + [`usbrawmap`](https://github.com/zdimension/usbrawmap), and both need administrator rights. `windows/sun-type7.ahk` (AutoHotkey v2) only maps the Compose/Lat/Рус key (`AppsKey`) to Win+Space (untested).

**Locked-down corporate PCs without administrator rights:** as far as we know, neither the layout nor the left-hand keys can be made to work by software alone (a layout is a system-wide DLL; the left-hand keys need a kernel-level USB capture). `README_WINDOWS.md` lists what is possible for an administrator and what is not.
Also not tested: AltGr layer, WDAC/AppLocker/Smart App Control behaviour on real corporate PCs, signing of the layout DLL.

## Wayland (future, not tested)
The model `sun_type7_usb` matters because XKB rules use it to pick the native `sun_vndr/ru` layout; if a Wayland compositor ignores the model, `ru` becomes the plain Russian layout and legends no longer match. Re-check `Ё Ъ Э / ? \ |` after moving.
Found by search only: sway has `xkb_model`; KDE ignores the model in settings (bug 500836); GNOME merge request adds `xkb-model` (status unknown); Cinnamon Wayland is experimental. Fallback: own layout in `~/.config/xkb/symbols/`. `keyd` works on Wayland.
Sources: Arch Wiki "Sway", KDE bug 500836, KWin commit eb69e87, GNOME shell MR 2583, libxkbcommon `doc/user-configuration.md`.

## Verified by hand (2026-12-09)
us/ru/by layouts, `ё`, `ў`, `і`, empty `Ъ`, `ъ э / ? \ |`, Copy/Paste/Cut, left-hand keys via keyd, Front, volume keys.
Not verified: the pacman hooks (they fire on the next xkeyboard-config update; check that `grep AB10 /usr/share/X11/xkb/symbols/sun_vndr/ru` still shows `Cyrillic_io`), Wayland, and on Windows the left-hand keys, AltGr, the Compose switch and corporate machines (see above).
