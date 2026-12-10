#!/usr/bin/env python3
"""Generates SunT7RU.klc / SunT7BY.klc (source of a Microsoft Keyboard Layout Creator layout)
from the XKB Sun Type 6/7 Russian layout (sun_vndr/ru) or the Belarusian one (sunby) on Linux.
Run:  python3 -I make_klc.py [ru|by] [output.klc]
Requires: setxkbmap, xkbcomp, /usr/include/X11/keysymdef.h
 - "by" needs the sunby XKB layout installed (see install-sunby.sh in the repo root).
Difference from XKB: the key right of Yu gives Cyrillic yo (xkeyboard-config wrongly ships a Latin e-diaeresis there).
"""
import re, subprocess, sys

args = sys.argv[1:]
VARIANT = "ru"
if args and args[0] in ("ru", "by"):
    VARIANT = args.pop(0)
OUT = args[0] if args else ("SunT7RU.klc" if VARIANT == "ru" else "SunT7BY.klc")
XKB_LAYOUT = "ru" if VARIANT == "ru" else "sunby"
if VARIANT == "ru":
    KBD, TITLE, LOCALE, LCID, LANGID, LANGNAME = "SunT7RU", "Russian (Sun Type 7)", "ru-RU", "00000419", "0419", "Russian (Russia)"
else:
    KBD, TITLE, LOCALE, LCID, LANGID, LANGNAME = "SunT7BY", "Belarusian (Sun Type 7)", "be-BY", "00000423", "0423", "Belarusian (Belarus)"

# keysym -> Unicode from keysymdef.h
uni = {}
for line in open("/usr/include/X11/keysymdef.h", encoding="utf-8"):
    m = re.match(r"#define XK_(\w+)\s+0x[0-9a-fA-F]+\s+/\*\s*U\+([0-9A-F]{4,6})", line)
    if m:
        uni.setdefault(m.group(1), int(m.group(2), 16))
uni.update({"space": 0x20})

xkb = subprocess.run(
    f"setxkbmap -model sun_type7_usb -layout {XKB_LAYOUT} -print | xkbcomp -w0 -xkb - -",
    shell=True, capture_output=True, text=True, check=True).stdout
keys = {}
for m in re.finditer(r"key <(\w+)>\s*\{(.*?)\};", xkb, re.S):
    s = re.search(r"symbols\[Group1\]\s*=\s*\[([^\]]*)\]", m.group(2)) or re.match(r"\s*\[([^\]]*)\]", m.group(2))
    if s:
        keys[m.group(1)] = [x.strip() for x in s.group(1).split(",")]

# Fix: Cyrillic yo on AB10
keys["AB10"][0:2] = ["Cyrillic_io", "Cyrillic_IO"]

# XKB name -> (Windows scan code, VK)
rows = ["TLDE:29:OEM_3", "AE01:02:1", "AE02:03:2", "AE03:04:3", "AE04:05:4", "AE05:06:5",
        "AE06:07:6", "AE07:08:7", "AE08:09:8", "AE09:0a:9", "AE10:0b:0",
        "AE11:0c:OEM_MINUS", "AE12:0d:OEM_PLUS",
        "AD01:10:Q", "AD02:11:W", "AD03:12:E", "AD04:13:R", "AD05:14:T", "AD06:15:Y",
        "AD07:16:U", "AD08:17:I", "AD09:18:O", "AD10:19:P", "AD11:1a:OEM_4", "AD12:1b:OEM_6",
        "AC01:1e:A", "AC02:1f:S", "AC03:20:D", "AC04:21:F", "AC05:22:G", "AC06:23:H",
        "AC07:24:J", "AC08:25:K", "AC09:26:L", "AC10:27:OEM_1", "AC11:28:OEM_7",
        "BKSL:2b:OEM_5",
        "LSGT:56:OEM_102",
        "AB01:2c:Z", "AB02:2d:X", "AB03:2e:C", "AB04:2f:V", "AB05:30:B", "AB06:31:N",
        "AB07:32:M", "AB08:33:OEM_COMMA", "AB09:34:OEM_PERIOD", "AB10:35:OEM_2"]

CTRL = {"Q": 0x11, "W": 0x17, "E": 0x05, "R": 0x12, "T": 0x14, "Y": 0x19, "U": 0x15, "I": 0x09,
        "O": 0x0F, "P": 0x10, "A": 0x01, "S": 0x13, "D": 0x04, "F": 0x06, "G": 0x07, "H": 0x08,
        "J": 0x0A, "K": 0x0B, "L": 0x0C, "Z": 0x1A, "X": 0x18, "C": 0x03, "V": 0x16, "B": 0x02,
        "N": 0x0E, "M": 0x0D, "OEM_4": 0x1B, "OEM_6": 0x1D, "OEM_5": 0x1C, "OEM_102": 0x1C}

def cp(sym):
    if sym in ("NoSymbol", "VoidSymbol"):
        return None
    if sym in uni:
        return uni[sym]
    raise SystemExit(f"no Unicode value for keysym {sym}")

def col(c):
    return "-1" if c is None else f"{c:04x}"

def is_letter(c):
    return c is not None and 0x0400 <= c <= 0x045F

lines = []
for r in rows:
    xk, sc, vk = r.split(":")
    s = keys[xk]
    n, sh = cp(s[0]), cp(s[1])
    ag, sag = cp(s[2]) if len(s) > 2 else None, cp(s[3]) if len(s) > 3 else None
    cap = "1" if (is_letter(n) or (vk.isalpha() and len(vk) == 1)) else "0"
    ctrl = CTRL.get(vk)
    name = " / ".join(filter(None, [chr(n) if n else "", chr(sh) if sh else ""]))
    lines.append(f"{sc}\t{vk}\t\t{cap}\t{col(n)}\t{col(sh)}\t{col(ctrl)}\t{col(ag)}\t{col(sag)}\t// {name}")
lines.append("39\tSPACE\t\t0\t0020\t0020\t0020\t-1\t-1\t// SPACE")
lines.append("53\tDECIMAL\t\t0\t002c\t002c\t-1\t-1\t-1\t// COMMA")

keyname = """01	Esc
0e	Backspace
0f	Tab
1c	Enter
1d	Ctrl
2a	Shift
36	"Right Shift"
37	"Num *"
38	Alt
39	Space
3a	"Caps Lock"
3b	F1
3c	F2
3d	F3
3e	F4
3f	F5
40	F6
41	F7
42	F8
43	F9
44	F10
45	Pause
46	"Scroll Lock"
47	"Num 7"
48	"Num 8"
49	"Num 9"
4a	"Num -"
4b	"Num 4"
4c	"Num 5"
4d	"Num 6"
4e	"Num +"
4f	"Num 1"
50	"Num 2"
51	"Num 3"
52	"Num 0"
53	"Num Del"
54	"Sys Req"
57	F11
58	F12
"""
text = f"""KBD	{KBD}	"{TITLE}"

COPYRIGHT	"MIT License"

COMPANY	"Home"

LOCALENAME	"{LOCALE}"

LOCALEID	"{LCID}"

VERSION	1.0

SHIFTSTATE

0	//Column 4
1	//Column 5 : Shft
2	//Column 6 :       Ctrl
6	//Column 7 :       Ctrl Alt
7	//Column 8 : Shft  Ctrl Alt

LAYOUT		;an extra '@' at the end is a dead key

//SC	VK_		Cap	0	1	2	6	7
//--	----		----	----	----	----	----	----

""" + "\n".join(lines) + f"""

KEYNAME

{keyname}
DESCRIPTIONS

{LANGID}	{TITLE}

LANGUAGENAMES

{LANGID}	{LANGNAME}

ENDKBD
"""
with open(OUT, "w", encoding="utf-16", newline="\r\n") as f:   # MSKLC requires UTF-16 with BOM
    f.write(text)
print("written", OUT, len(lines), "keys")
