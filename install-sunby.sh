#!/usr/bin/env bash
# Installs the Belarusian layout for Sun Type 6/7 (/usr/share/X11/xkb/symbols/sunby)
# and enables the layouts us,ru,sunby system-wide.
# Run a copy on a local disk (root cannot read FUSE mounts such as rclone):
#   sudo bash ~/sun-type7/install-sunby.sh [compose|altshift|caps]
#   sudo bash ~/sun-type7/install-sunby.sh remove      - uninstall and go back to us,ru
set -euo pipefail
F=/usr/share/X11/xkb/symbols/sunby
[ "$(id -u)" -eq 0 ] || { echo "Root required: sudo bash $0 ${1:-}"; exit 1; }

case "${1:-compose}" in
  compose) TOG=grp:menu_toggle ;;
  altshift) TOG=grp:alt_shift_toggle ;;
  caps) TOG=grp:caps_toggle ;;
  remove)
    localectl set-x11-keymap us,ru sun_type7_usb "" "grp:menu_toggle"
    rm -f "$F"; echo "Removed, back to us,ru."; exit 0 ;;
  *) echo "Unknown argument: $1"; exit 2 ;;
esac

cat > "$F" <<'XKB'
// Belarusian layout for Sun Type 6/7 keyboards: same key positions as sun_vndr/ru,
// with the three Belarusian substitutions (as in the standard "by" layout):
//   shcha -> short u,  i -> Belarusian i,  hard sign -> (nothing; AltGr still gives ] }).  yo stays on the key right of yu.
default partial alphanumeric_keys
xkb_symbols "basic" {
    include "sun_vndr/ru(sun_type6)"
    name[Group1]= "Belarusian (Sun Type 6/7)";

    key <AD09> { [ Byelorussian_shortu, Byelorussian_SHORTU, o, O ] };
    key <AB05> { [ Ukrainian_i,         Ukrainian_I,         b, B ] };
    key <AD12> { [ VoidSymbol,         VoidSymbol,          bracketright, braceright ] };
    // yo (xkeyboard-config ships a Latin e-diaeresis here; keep the Cyrillic letter regardless)
    key <AB10> { [ Cyrillic_io,         Cyrillic_IO,         slash, question ] };
};
XKB
chmod 644 "$F"
localectl set-x11-keymap us,ru,sunby sun_type7_usb ",," "$TOG"
echo "Done. Now, as a normal user:  bash sun-type7-keyboard.sh live"
