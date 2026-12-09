#!/usr/bin/env bash
# Sun/Oracle Type 7 USB keyboard setup (Russian legends, 0430:00a2) on Linux/X11.
# Usage:
#   sun-type7-keyboard.sh status                 - show the current state
#   sun-type7-keyboard.sh apply [toggle]         - apply system-wide (uses sudo)
#   sun-type7-keyboard.sh live  [toggle]         - current X session only, no sudo
#   sun-type7-keyboard.sh revert                 - back to pc105 + us,ru
# toggle: compose (default: the Lat/Rus key right of Alt Graph),
#         altshift, caps
set -euo pipefail

MODEL="sun_type7_usb"
LAYOUT="us,ru"
VARIANT=""
VARIANTS=","
# The Belarusian layout (installed by install-sunby.sh) is added automatically if present
if [ -f /usr/share/X11/xkb/symbols/sunby ]; then LAYOUT="us,ru,sunby"; VARIANTS=",,"; fi
BASE_OPT=""   # do NOT use solaris:sun_compat: it breaks Copy/Paste/Cut and F11/F12

toggle_opt() {
  case "${1:-compose}" in
    compose) echo "grp:menu_toggle" ;;
    altshift) echo "grp:alt_shift_toggle" ;;
    caps) echo "grp:caps_toggle" ;;
    *) echo "Unknown toggle: $1 (compose|altshift|caps)" >&2; exit 2 ;;
  esac
}

status() {
  echo "== USB =="; lsusb | grep -iE "0430:|sun|oracle" || echo "Sun keyboard not found in lsusb"
  echo "== Kernel ==";  grep -A1 -i 'Name="Sun USB Keyboard"' /proc/bus/input/devices || true
  echo "== X11 (current) =="; setxkbmap -query 2>&1 || true
  echo "== localectl =="; localectl status 2>&1 | grep -E "Keymap|X11" || true
  echo "== Xorg config =="; cat /etc/X11/xorg.conf.d/00-keyboard.conf 2>/dev/null || echo "none"
  echo "== XKB: is the sun_type7_usb model available? =="
  grep -q "sun_type7_usb" /usr/share/X11/xkb/rules/evdev && echo "yes" || echo "NO - the xkeyboard-config package is required"
}

live() {
  local opt; opt="$(toggle_opt "${1:-compose}")"
  setxkbmap -model "$MODEL" -layout "$LAYOUT" -variant "$VARIANTS" -option "" -option "${BASE_OPT:+$BASE_OPT,}$opt"
  setxkbmap -query
}

apply() {
  local opt; opt="$(toggle_opt "${1:-compose}")"
  sudo localectl set-x11-keymap "$LAYOUT" "$MODEL" "$VARIANT" "$opt"
  # Console (TTY) stays a plain Russian keymap; no Sun-specific handling there.
  # Cinnamon: replace the Mac-style ru+mac variant with plain layouts, if it was set
  if command -v gsettings >/dev/null 2>&1; then
    SRC="[('xkb', 'us'), ('xkb', 'ru')]"
    [ "$LAYOUT" = "us,ru,sunby" ] && SRC="[('xkb', 'us'), ('xkb', 'ru'), ('xkb', 'sunby')]"
    gsettings set org.cinnamon.desktop.input-sources sources "$SRC" 2>/dev/null || true
    gsettings set org.cinnamon.desktop.input-sources xkb-options "['$opt']" 2>/dev/null || true
  fi
  echo "Done. Log out and back in, then run: $0 status"
}

revert() {
  sudo localectl set-x11-keymap us,ru pc105 "" grp:alt_shift_toggle
  echo "Reverted: pc105, us,ru, Alt+Shift. Log out and back in."
}

case "${1:-status}" in
  status) status ;;
  apply)  apply "${2:-compose}" ;;
  live)   live "${2:-compose}" ;;
  revert) revert ;;
  *) sed -n 2,10p "$0"; exit 2 ;;
esac
