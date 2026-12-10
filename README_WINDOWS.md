# Sun Type 7 on Windows 11 (Russian and Belarusian legends)

## Status (2026-12-10)
- **Done and tested in a Windows 11 VM (VirtualBox):** the Russian layout `SunT7RU` and the Belarusian layout `SunT7BY`, built with MSKLC from the `.klc` files in `windows/`. Letters, `ё`, `ъ э ж х`, `/ ? \ |`, Belarusian `ў і`, the empty `Ъ` key, and `Ctrl+C / Ctrl+V / Ctrl+Z` work. The keyboard was used as the host's keyboard (not USB passthrough).
- **NOT implemented yet: the Sun left-hand keys** (Help, Stop, Again, Props, Undo, Front, Copy, Open, Paste, Find, Cut). On Linux they are handled by `keyd`; on Windows nobody has checked yet what codes the keys send. A layout (`.klc`) cannot turn a key into a shortcut such as `Undo -> Ctrl+Z`, so this needs a separate mechanism (registry `Scancode Map`, or a key-hook script).
- **Not tested:** AltGr (right Alt) layer, the Compose key as a language switch (`sun-type7.ahk`), real corporate machines (WDAC/AppLocker policies, signing of the layout DLL).
- A solution that needs no administrator rights is still being worked on. Installing a keyboard layout needs admin rights; this document describes the approach where an admin installs a ready-made package.

## What to know
- Windows sees the keyboard as a generic USB HID keyboard. No driver is needed, and there is no "Sun model" as in XKB.
- The standard Windows Russian layout differs from the Sun one (top-row digits `4 %`, `5 :`, `6 ,`, `7 .`, `8 ;`; `/ ?` on its own key; `\ |` next to the left Shift; `ё` right of `ю`), so a custom layout is needed.
- Keep the standard "English (US)" layout.
- Keys: the diamond keys = Win, Alt Graph = right Alt, Compose / "Lat/Рус" = Menu (Application).

Prebuilt packages (unsigned): [https://github.com/rtazet/sun-type7-keyboard-linux/releases/tag/windows-layouts-v0.1](https://github.com/rtazet/sun-type7-keyboard-linux/releases/tag/windows-layouts-v0.1) - archives `sunt7ru-windows-layout.zip`, `sunt7by-windows-layout.zip` and `SHA256SUMS`.

## Files (`windows/`)
- `SunT7RU.klc` - layout source "Russian (Sun Type 7)" for MSKLC (UTF-16 with BOM, as MSKLC requires).
- `SunT7BY.klc` - layout source "Belarusian (Sun Type 7)": same as the Russian one, but `ў/Ў` instead of `щ/Щ`, `і/І` instead of `и/И`, the `Ъ` key is empty.
- `make_klc.py` - generates both `.klc` files from the XKB layouts on Linux (`python3 -I make_klc.py ru` / `python3 -I make_klc.py by`).
- `sun-type7.ahk` - AutoHotkey v2: Compose -> language switch; templates for the Sun left-hand keys (untested).

## Building the package (one machine, needs admin rights and .NET 3.5)
MSKLC 1.4 is an old tool (it needs .NET Framework 3.5). It is used only to build the package; it is not needed on the machines that receive it.
1. Install Microsoft Keyboard Layout Creator 1.4. It asks to enable .NET 3.5 if it is missing.
2. MSKLC -> File -> Load Source File -> `SunT7RU.klc` (or `SunT7BY.klc`).
3. Project -> Validate Layout. Expected result: "succeeded, but with warnings": duplicated characters (the AltGr layer repeats digits and punctuation) and "`<Ctrl>` state for VK_A.. contains a control character". All harmless in the tests so far.
4. Project -> Build DLL and Setup Package. The output folder contains `setup.exe`, `SunT7RU_amd64.msi`, `SunT7RU_i386.msi`, `SunT7RU_ia64.msi` and `amd64\SunT7RU.dll` (plus the other architectures).

## Installing the package (requires administrator rights)
1. Run `setup.exe` (or deploy `SunT7RU_amd64.msi` through GPO / Intune / SCCM). It prints "Russian (Sun Type 7) has been successfully installed".
2. Settings -> Time & language -> Language & region -> Russian -> Language options -> Add a keyboard -> "Russian (Sun Type 7)". For `SunT7BY`: add the language Belarusian first (the language pack is downloaded from the internet), then add "Belarusian (Sun Type 7)".
3. Switch with Win+Space or Alt+Shift. For the Compose key, `sun-type7.ahk` (AutoHotkey v2) can map it to Win+Space; not tested.

## VM testing
- Testing the layout does not need USB passthrough: it works when the keyboard is simply the host's keyboard and the VM window has focus.
- The Sun left-hand keys are probably intercepted on the host (on Linux by `keyd`), so testing them needs the USB keyboard passed through to the VM. That detaches it from the host: keep a second keyboard around.
- A VirtualBox NAT guest reaches the host at `10.0.2.2`, but loopback-only services were not reachable in the test; a service bound to the host's LAN address was.

## What to test
`ё` (right of `ю`), `ъ`, `э`, `/ ?` (key below `Ъ`), `\ |` (next to the left Shift), the digit row with Shift, AltGr + a letter, `Ctrl+C/V/Z`; for Belarusian also `ў`, `і`, and the empty `Ъ` key.
