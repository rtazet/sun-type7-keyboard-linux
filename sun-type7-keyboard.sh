#!/usr/bin/env bash
# Настройка клавиатуры Sun/Oracle Type 7 USB (русская, 0430:00a2) в Linux/X11.
# Использование:
#   sun-type7-keyboard.sh status                 — показать текущее состояние
#   sun-type7-keyboard.sh apply [toggle]         — применить (нужен sudo)
#   sun-type7-keyboard.sh live  [toggle]         — только в текущей X-сессии, без sudo
#   sun-type7-keyboard.sh revert                 — вернуть pc105 + us,ru
# toggle: compose (по умолчанию, клавиша Lat/Рус справа от Alt Graph),
#         altshift, caps
set -euo pipefail

MODEL="sun_type7_usb"
LAYOUT="us,ru"
VARIANT=""
VARIANTS=","
# Белорусская раскладка (файл ставит install-sunby.sh) подключается автоматически, если есть
if [ -f /usr/share/X11/xkb/symbols/sunby ]; then LAYOUT="us,ru,sunby"; VARIANTS=",,"; fi
BASE_OPT=""   # solaris:sun_compat НЕ нужен: он ломает Copy/Paste/Cut и F11/F12

toggle_opt() {
  case "${1:-compose}" in
    compose) echo "grp:menu_toggle" ;;
    altshift) echo "grp:alt_shift_toggle" ;;
    caps) echo "grp:caps_toggle" ;;
    *) echo "Неизвестный toggle: $1 (compose|altshift|caps)" >&2; exit 2 ;;
  esac
}

status() {
  echo "== USB =="; lsusb | grep -iE "0430:|sun|oracle" || echo "Sun-клавиатура не найдена в lsusb"
  echo "== Ядро ==";  grep -A1 -i 'Name="Sun USB Keyboard"' /proc/bus/input/devices || true
  echo "== X11 (сейчас) =="; setxkbmap -query 2>&1 || true
  echo "== localectl =="; localectl status 2>&1 | grep -E "Keymap|X11" || true
  echo "== Xorg-конфиг =="; cat /etc/X11/xorg.conf.d/00-keyboard.conf 2>/dev/null || echo "нет"
  echo "== XKB: модель sun_type7_usb доступна? =="
  grep -q "sun_type7_usb" /usr/share/X11/xkb/rules/evdev && echo "да" || echo "НЕТ — нужен пакет xkeyboard-config"
}

live() {
  local opt; opt="$(toggle_opt "${1:-compose}")"
  setxkbmap -model "$MODEL" -layout "$LAYOUT" -variant "$VARIANTS" -option "" -option "${BASE_OPT:+$BASE_OPT,}$opt"
  setxkbmap -query
}

apply() {
  local opt; opt="$(toggle_opt "${1:-compose}")"
  sudo localectl set-x11-keymap "$LAYOUT" "$MODEL" "$VARIANT" "$opt"
  # Консоль (TTY) — просто русская, без Sun-специфики
  # Cinnamon/GNOME: убрать мак-вариант ru+mac, если он был
  if command -v gsettings >/dev/null 2>&1; then
    SRC="[('xkb', 'us'), ('xkb', 'ru')]"
    [ "$LAYOUT" = "us,ru,sunby" ] && SRC="[('xkb', 'us'), ('xkb', 'ru'), ('xkb', 'sunby')]"
    gsettings set org.cinnamon.desktop.input-sources sources "$SRC" 2>/dev/null || true
    gsettings set org.cinnamon.desktop.input-sources xkb-options "['$opt']" 2>/dev/null || true
  fi
  echo "Готово. Выйдите из сессии и зайдите снова, затем: $0 status"
}

revert() {
  sudo localectl set-x11-keymap us,ru pc105 "" grp:alt_shift_toggle
  echo "Возвращено: pc105, us,ru, Alt+Shift. Перелогиньтесь."
}

case "${1:-status}" in
  status) status ;;
  apply)  apply "${2:-compose}" ;;
  live)   live "${2:-compose}" ;;
  revert) revert ;;
  *) sed -n 2,10p "$0"; exit 2 ;;
esac
