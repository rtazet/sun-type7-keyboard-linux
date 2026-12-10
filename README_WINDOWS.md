# Sun Type 7 on Windows 11 (Russian and Belarusian legends)

## Status (2026-12-10)
- **Done and tested in a Windows 11 VM (VirtualBox):** the Russian layout `SunT7RU` and the Belarusian layout `SunT7BY`, built with MSKLC from the `.klc` files in `windows/`. Letters, `ё`, `ъ э ж х`, `/ ? \ |`, Belarusian `ў і`, the empty `Ъ` key, and `Ctrl+C / Ctrl+V / Ctrl+Z` work. The keyboard was used as the host's keyboard (not USB passthrough).
- **NOT covered by these layouts: the Sun left-hand keys** (Help, Stop, Again, Props, Undo, Front, Copy, Open, Paste, Find, Cut). On Linux they are handled by `keyd`. A layout (`.klc`) cannot turn a key into a shortcut such as `Undo -> Ctrl+Z`, and these keys need a separate mechanism that, as far as we know, requires administrator rights (see "Corporate / locked-down machines" below).
- **Not tested:** AltGr (right Alt) layer, the Compose key as a language switch (`sun-type7.ahk`), real corporate machines (WDAC/AppLocker policies, signing of the layout DLL).
- **There is no known solution that works without administrator rights.** Installing a keyboard layout needs admin rights, and so does the only known way to handle the left-hand keys. This document describes the approach where an admin installs a ready-made package.

## Two independent parts
The Windows support is split on purpose; install only what you need.
1. **Layouts** - Russian `SunT7RU` and Belarusian `SunT7BY`, two separate packages. They change what the letter and symbol keys type. They know nothing about the left-hand keys.
2. **Left-hand keys** (Help, Stop, Again, Props, Undo, Front, Copy, Open, Paste, Find, Cut) - a separate mechanism that does not depend on the layout. It must work the same with the US layout, with `SunT7RU` and with `SunT7BY`, because it reacts to the raw USB key codes, not to characters. (On Linux this is `keyd`.) On Windows it is not done yet; see below for the only known method.

## Corporate / locked-down machines (what is and is not possible)
Short version: **on a machine where you have no administrator rights and cannot get anything installed, the Sun layout and the left-hand keys cannot be made to work with software alone** - as far as we know. This is not a formal proof; it is what we found and what the tools' authors say.

Why:
- **Layouts:** a Windows keyboard layout is a system-wide DLL registered under `HKLM`; installing it needs admin rights. There is no per-user installation.
- **Left-hand keys:** the keyboard sends the standard HID usage codes `0x74` Open, `0x75` Help, `0x76` Props, `0x77` Front, `0x78` Stop, `0x79` Again, `0x7A` Undo, `0x7B` Cut, `0x7C` Copy, `0x7D` Paste, `0x7E` Find (confirmed by a USB capture in the GeekHack thread, Reply #31). The Windows keyboard driver ignores them and does not pass them to applications (stated by the author of `usbrawmap`; we have not yet confirmed it ourselves). If so, nothing that works on Windows key events (registry `Scancode Map`, AutoHotkey, PowerShell hooks) can see these keys.
- **The only known working method** is [`usbrawmap`](https://github.com/zdimension/usbrawmap) (MIT): it reads the raw USB traffic through the [USBPcap](https://desowin.org/usbpcap/) kernel driver and injects the shortcut. Both need administrator rights, and the program has to run elevated. Smart App Control / reputation-based protection on Windows 11 can block `usbrawmap` (unsigned, rarely downloaded).

What you can do, by situation:
1. **You are the administrator of your PC.** Install the layout package (below), then USBPcap and `usbrawmap` with a mapping for codes 116-126 (decimal) as in the `usbrawmap` README. Run it at logon through Task Scheduler "with highest privileges", hidden. If you move the keyboard to another USB port, the USBPcap hub number (`driver = N` in `usbrawmap.toml`) may change and has to be updated.
2. **You have an administrator who can install things.** Give them this repository: the layout package is built from readable `.klc` sources, and `usbrawmap` is about 750 lines of Rust (MIT) that can be reviewed and built from source. Things they should know after reading the code: it is a console program; it selects the USB hub by number, not by VID/PID; it reads every 8-byte keyboard report on that hub; its `program` mapping starts the given executable with the elevated rights of the process, so the program and its config file must live in a folder that normal users cannot write to. A hardened build (no console window, no `program` action, detection of the hub number) would be possible but does not exist yet.
3. **No administrator at all.** We know of no software way. The only idea (not tested, from memory): a small USB-to-USB hardware converter on a microcontroller (for example an RP2040 running an open-source HID remapper firmware) that rewrites the codes before Windows sees them. That is extra hardware and would remap only the left-hand keys, not install the layout.

## What to know
- Windows sees the keyboard as a generic USB HID keyboard. No driver is needed, and there is no "Sun model" as in XKB.
- The standard Windows Russian layout differs from the Sun one (top-row digits `4 %`, `5 :`, `6 ,`, `7 .`, `8 ;`; `/ ?` on its own key; `\ |` next to the left Shift; `ё` right of `ю`), so a custom layout is needed.
- Keep the standard "English (US)" layout.
- Keys: the diamond keys = Win, Alt Graph = right Alt, Compose / "Lat/Рус" = Menu (Application).

Prebuilt packages (unsigned): [https://github.com/rtazet/sun-type7-keyboard-linux/releases/tag/windows-layouts-v0.1](https://github.com/rtazet/sun-type7-keyboard-linux/releases/tag/windows-layouts-v0.1) - archives `sunt7ru-windows-layout.zip`, `sunt7by-windows-layout.zip` and `SHA256SUMS`.

## Files (`windows/`)
- `SunT7RU.klc` - layout source "Russian (Sun Type 7)" for MSKLC (UTF-16 with BOM, as MSKLC requires).
- `SunT7BY.klc` - layout source "Belarusian (Sun Type 7)": same as the Russian one, but `ў/Ў` instead of `щ/Щ`, `і/І` instead of `и/И`, the `Ъ` key is empty. This is not an original Sun layout: to the author's knowledge, Sun never made a Belarusian keyboard; it is a community adaptation of the Sun Russian layout.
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
