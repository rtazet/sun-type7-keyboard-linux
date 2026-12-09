#!/usr/bin/env bash
# Исправляет Sun-русскую раскладку XKB: клавиша справа от «Ю» давала латинскую ë, станет кириллическая ё.
# Запуск (от root):  sudo bash fix-sun-ru-io.sh        — применить + поставить pacman-хук (переживёт обновления)
#                    sudo bash fix-sun-ru-io.sh undo   — вернуть как было и убрать хук
set -euo pipefail
F=/usr/share/X11/xkb/symbols/sun_vndr/ru
HOOK=/etc/pacman.d/hooks/sun-ru-io.hook
[ "$(id -u)" -eq 0 ] || { echo "Нужен root: sudo bash $0 ${1:-}"; exit 1; }

if [ "${1:-}" = "undo" ]; then
  sed -i 's/Cyrillic_io,      Cyrillic_IO,/ediaeresis,      Ediaeresis,/' "$F"
  rm -f "$HOOK"
  echo "Возвращено (ë), хук удалён."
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
Description = Sun Type 7: ё вместо ë в sun_vndr/ru
When = PostTransaction
Exec = /usr/bin/sed -i 's/ediaeresis,      Ediaeresis,/Cyrillic_io,      Cyrillic_IO,/' /usr/share/X11/xkb/symbols/sun_vndr/ru
HOOK
echo "Готово. Хук: $HOOK. Теперь от обычного пользователя: bash sun-type7-keyboard.sh live"
