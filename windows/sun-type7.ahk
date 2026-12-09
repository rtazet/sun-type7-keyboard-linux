; AutoHotkey v2 - extra settings for the Sun Type 7 keyboard on Windows 11.
; NOT tested on real Windows. Run it after installing the SunT7RU layout.
#Requires AutoHotkey v2.0
#SingleInstance Force

; Compose (legend "Lat/Rus", HID "Application") -> switch the input language (same as Win+Space)
AppsKey::Send "#{Space}"

; The Sun left-hand keys Help/Stop/Again/Props/Undo/Front/Copy/Open/Paste/Find/Cut:
; Windows most likely does not handle them itself. To find their codes: run this script,
; press a key, open the AHK tray icon menu -> Open -> View -> Key history (Ctrl+K).
; Then uncomment a line and put the scan code you found (SCxxx), for example:
; SC0xx::^c   ; Copy
; SC0xx::^v   ; Paste
; SC0xx::^x   ; Cut
; SC0xx::^z   ; Undo
; SC0xx::^f   ; Find
