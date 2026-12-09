#!/usr/bin/env bash
# Fixes the Sun Russian XKB layout: the key right of "Yu" types a Latin e-diaeresis; this makes it a Cyrillic yo.
# Run as root:  sudo bash fix-sun-ru-io.sh        - apply and install a pacman hook (survives package updates)
#               sudo bash fix-sun-ru-io.sh undo   - revert and remove the hook
set -euo pipefail
F=/usr/share/X11/xkb/symbols/sun_vndr/ru
HOOK=/etc/pacman.d/hooks/sun-ru-io.hook
[ "$(id -u)" -eq 0 ] || { echo "Root required: sudo bash $0 ${1:-}"; exit 1; }

if [ "${1:-}" = "undo" ]; then
  sed -i 's/Cyrillic_io,      Cyrillic_IO,/ediaeresis,      Ediaeresis,/' "$F"
  rm -f "$HOOK"
  echo "Reverted (e-diaeresis again), hook removed."
  exit 0
fi

sed -i 's/ediaeresis,      Ediaeresis,/Cyrillic_io,      Cyrillic_IO,/' "$F"
grep -n "AB10" "$F"

mkdir -p /etc/pacman.d/hooks
cat > "$HOOK" <<'HOOK'
[Trigger]
Operation = Install
Operation = Upgrade
Type = Package
Target = xkeyboard-config

[Action]
Description = Sun Type 7: Cyrillic yo instead of e-diaeresis in sun_vndr/ru
When = PostTransaction
Exec = /usr/bin/sed -i 's/ediaeresis,      Ediaeresis,/Cyrillic_io,      Cyrillic_IO,/' /usr/share/X11/xkb/symbols/sun_vndr/ru
HOOK
echo "Done. Hook: $HOOK. Now, as a normal user: bash sun-type7-keyboard.sh live"
