#!/usr/bin/env bash
# Регистрирует раскладку sunby в реестре XKB (base.xml, evdev.xml), чтобы Cinnamon показывал её в переключателе
# и не выбрасывал при применении. Ставит pacman-хук: повторяет регистрацию после обновления xkeyboard-config.
# Запуск (от root, копию на обычном диске):  sudo bash ~/Claude/register-sunby.sh
#                                            sudo bash ~/Claude/register-sunby.sh undo
set -euo pipefail
R=/usr/share/X11/xkb/rules
PY=/usr/local/bin/sunby-register.py
HOOK=/etc/pacman.d/hooks/sunby-register.hook
[ "$(id -u)" -eq 0 ] || { echo "Нужен root: sudo bash $0 ${1:-}"; exit 1; }

if [ "${1:-}" = "undo" ]; then
  for f in "$R/base.xml" "$R/evdev.xml"; do
    python3 - "$f" <<'PYU'
import re, sys
p = sys.argv[1]; s = open(p, encoding="utf-8").read()
s = re.sub(r"<layout><configItem><name>sunby</name>.*?</layout>\n", "", s, flags=re.S)
open(p, "w", encoding="utf-8").write(s)
PYU
  done
  rm -f "$PY" "$HOOK"; echo "Убрано из реестра, хук удалён."; exit 0
fi

cat > "$PY" <<'PYEOF'
#!/usr/bin/env python3
"""Добавляет раскладку sunby в реестр XKB (base.xml / evdev.xml), чтобы Cinnamon/GNOME её показывали.
Идемпотентно; перед записью проверяет, что XML остаётся корректным."""
import sys, xml.etree.ElementTree as ET
ENTRY = ("<layout><configItem><name>sunby</name><shortDescription>by</shortDescription>"
         "<description>Belarusian (Sun Type 6/7)</description>"
         "<languageList><iso639Id>bel</iso639Id></languageList></configItem><variantList/></layout>\n")
for p in sys.argv[1:]:
    s = open(p, encoding="utf-8").read()
    if "<name>sunby</name>" in s:
        print("уже есть:", p); continue
    i = s.index("</layoutList>")
    new = s[:i] + ENTRY + s[i:]
    ET.fromstring(new.encode("utf-8"))      # бросит исключение, если XML сломан
    open(p, "w", encoding="utf-8").write(new)
    print("добавлено:", p)
PYEOF
chmod 755 "$PY"

mkdir -p /etc/pacman.d/hooks
cat > "$HOOK" <<'HOOK'
[Trigger]
Operation = Install
Operation = Upgrade
Type = Package
Target = xkeyboard-config

[Action]
Description = Sun Type 7: регистрация раскладки sunby в реестре XKB
When = PostTransaction
Exec = /usr/bin/python3 /usr/local/bin/sunby-register.py /usr/share/X11/xkb/rules/base.xml /usr/share/X11/xkb/rules/evdev.xml
HOOK

python3 "$PY" "$R/base.xml" "$R/evdev.xml"
echo "Готово. Выйдите из сессии и зайдите снова (или перезапустите Cinnamon: Ctrl+Alt+Esc)."
