; AutoHotkey v2 — доп. настройки для Sun Type 7 в Windows 11.
; Не проверялось на реальной Windows. Запускать после установки раскладки SunT7RU.
#Requires AutoHotkey v2.0
#SingleInstance Force

; Compose (подпись Lat/Рус, HID «Application») -> переключить раскладку (как Win+Пробел)
AppsKey::Send "#{Space}"

; Сунвские клавиши Help/Stop/Again/Props/Undo/Front/Copy/Open/Paste/Find/Cut:
; Windows сам их, скорее всего, не обрабатывает. Узнать их коды: запустить скрипт,
; нажать клавишу, открыть меню значка AHK -> Open -> View -> Key history (Ctrl+K).
; Затем раскомментировать и подставить найденный scan code (SCxxx), например:
; SC0xx::^c   ; Copy
; SC0xx::^v   ; Paste
; SC0xx::^x   ; Cut
; SC0xx::^z   ; Undo
; SC0xx::^f   ; Find
