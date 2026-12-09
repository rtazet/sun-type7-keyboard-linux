# Sun Type 7 on Windows 11 (Russian legends)

**Status: prepared on Linux, NOT tested on Windows.** A different Windows solution that does not need admin rights or third-party tools is planned; this document describes the interim MSKLC approach.

## What to know
- Windows sees the keyboard as a generic USB HID keyboard. No driver is needed, and there is no "Sun model" as in XKB.
- The standard Windows Russian layout differs from the Sun one (top-row digits `4 %`, `5 :`, `6 ,`, `7 .`, `8 ;`; `/ ?` on its own key; `\ |` next to the left Shift; `ё` right of `ю`), so a custom layout is needed.
- Keep the standard "English (US)" layout.
- Keys: the diamond keys = Win, Alt Graph = right Alt (AltGr exists in this layout), Compose / "Lat/Рус" = Menu (Application).

## Files (`windows/`)
- `SunT7RU.klc` - layout source "Russian (Sun Type 7)" for MSKLC (UTF-16, as MSKLC requires).
- `make_klc.py` - generates the `.klc` from the XKB layout on Linux (`python3 -I make_klc.py SunT7RU.klc`).
- `sun-type7.ahk` - AutoHotkey v2: Compose -> language switch; templates for the Sun left-hand keys.

## Installing the layout (requires administrator rights)
1. Install Microsoft Keyboard Layout Creator 1.4 (MSKLC). It needs .NET Framework 3.5. Whether MSKLC 1.4 works on Windows 11 is unverified.
2. MSKLC -> File -> Load Existing Keyboard -> `SunT7RU.klc`.
3. Project -> Validate Layout.
4. Project -> Build DLL and Setup Package -> run the generated `setup.exe`.
5. Settings -> Time & language -> Language & region -> Russian -> Language options -> Add a keyboard -> "Russian (Sun Type 7)". The stock Russian one can be removed.
6. Switch with Win+Space or Alt+Shift. For the Compose key, install AutoHotkey v2 and run `sun-type7.ahk`.

## VM testing
- Testing the layout probably does not need USB passthrough (the hypervisor receives physical key codes). This is an assumption, not verified.
- Passing `0430:00a2` through to a VM detaches the keyboard from the Linux host; keep a second keyboard or mouse around.

## What to test
`ё` (right of `ю`), `ъ`, `э`, `/ ?` (key below `Ъ`), `\ |` (next to the left Shift), the digit row with Shift, and AltGr + a letter (should give Latin letters).
