#!/usr/bin/env bash
# Registers the sunby layout in the XKB registry (base.xml, evdev.xml) so Cinnamon lists it in the switcher
# instead of silently dropping it. Installs a pacman hook that repeats the registration after xkeyboard-config updates.
# Run as root, from a copy on a local disk:  sudo bash ~/sun-type7/register-sunby.sh
#                                            sudo bash ~/sun-type7/register-sunby.sh undo
set -euo pipefail
R=/usr/share/X11/xkb/rules
PY=/usr/local/bin/sunby-register.py
HOOK=/etc/pacman.d/hooks/sunby-register.hook
[ "$(id -u)" -eq 0 ] || { echo "Root required: sudo bash $0 ${1:-}"; exit 1; }

if [ "${1:-}" = "undo" ]; then
  for f in "$R/base.xml" "$R/evdev.xml"; do
    python3 - "$f" <<'PYU'
import re, sys
p = sys.argv[1]; s = open(p, encoding="utf-8").read()
s = re.sub(r"<layout><configItem><name>sunby</name>.*?</layout>\n", "", s, flags=re.S)
open(p, "w", encoding="utf-8").write(s)
PYU
  done
  rm -f "$PY" "$HOOK"; echo "Removed from the registry, hook deleted."; exit 0
fi

cat > "$PY" <<'PYEOF'
#!/usr/bin/env python3
"""Adds the sunby layout to the XKB registry (base.xml / evdev.xml) so Cinnamon/GNOME list it.
Idempotent; checks that the XML is still well-formed before writing."""
import sys, xml.etree.ElementTree as ET
ENTRY = ("<layout><configItem><name>sunby</name><shortDescription>by</shortDescription>"
         "<description>Belarusian (Sun Type 6/7)</description>"
         "<languageList><iso639Id>bel</iso639Id></languageList></configItem><variantList/></layout>\n")
for p in sys.argv[1:]:
    s = open(p, encoding="utf-8").read()
    if "<name>sunby</name>" in s:
        print("already present:", p); continue
    i = s.index("</layoutList>")
    new = s[:i] + ENTRY + s[i:]
    ET.fromstring(new.encode("utf-8"))      # raises if the XML is broken
    open(p, "w", encoding="utf-8").write(new)
    print("added:", p)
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
Description = Sun Type 7: register the sunby layout in the XKB registry
When = PostTransaction
Exec = /usr/bin/python3 /usr/local/bin/sunby-register.py /usr/share/X11/xkb/rules/base.xml /usr/share/X11/xkb/rules/evdev.xml
HOOK

python3 "$PY" "$R/base.xml" "$R/evdev.xml"
echo "Done. Log out and back in (or restart Cinnamon: Ctrl+Alt+Esc)."
