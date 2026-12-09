#!/usr/bin/env bash
# Ставит белорусскую раскладку для Sun Type 6/7 (файл /usr/share/X11/xkb/symbols/sunby)
# и включает раскладки us,ru,sunby в системе.
# Запуск (rclone-папка недоступна для root, поэтому запускать копию с обычного диска):
#   sudo bash ~/Claude/install-sunby.sh [compose|altshift|caps]
#   sudo bash ~/Claude/install-sunby.sh remove      — удалить и вернуть us,ru
set -euo pipefail
F=/usr/share/X11/xkb/symbols/sunby
[ "$(id -u)" -eq 0 ] || { echo "Нужен root: sudo bash $0 ${1:-}"; exit 1; }

case "${1:-compose}" in
  compose) TOG=grp:menu_toggle ;;
  altshift) TOG=grp:alt_shift_toggle ;;
  caps) TOG=grp:caps_toggle ;;
  remove)
    localectl set-x11-keymap us,ru sun_type7_usb "" "grp:menu_toggle"
    rm -f "$F"; echo "Удалено, возвращено us,ru."; exit 0 ;;
  *) echo "Неизвестный параметр: $1"; exit 2 ;;
esac

cat > "$F" <<'XKB'
// Belarusian layout for Sun Type 6/7 keyboards: same key positions as sun_vndr/ru,
// with the three Belarusian substitutions (as in the standard "by" layout):
//   щ -> ў,  и -> і,  ъ -> (nothing; AltGr still gives ] }).  ё stays on the key right of ю.
default partial alphanumeric_keys
xkb_symbols "basic" {
    include "sun_vndr/ru(sun_type6)"
    name[Group1]= "Belarusian (Sun Type 6/7)";

    key <AD09> { [ Byelorussian_shortu, Byelorussian_SHORTU, o, O ] };
    key <AB05> { [ Ukrainian_i,         Ukrainian_I,         b, B ] };
    key <AD12> { [ VoidSymbol,         VoidSymbol,          bracketright, braceright ] };
    // ё/Ё (xkeyboard-config ships a Latin ë here; keep the Cyrillic letter regardless)
    key <AB10> { [ Cyrillic_io,         Cyrillic_IO,         slash, question ] };
};
XKB
chmod 644 "$F"
localectl set-x11-keymap us,ru,sunby sun_type7_usb ",," "$TOG"
echo "Готово. Теперь от обычного пользователя:  bash sun-type7-keyboard.sh live"
