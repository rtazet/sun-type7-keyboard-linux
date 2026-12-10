# Sun/Oracle Type 7 USB (русская) в Linux

Клавиатура: Sun/Oracle Type 7, Oracle PN 320-1358-04, подпись «Универсальная клавиатура».
USB-ID: `0430:00a2` (в `lsusb` — «Fujitsu Component Limited Type 7 Keyboard», в ядре — «Sun USB Keyboard»).

## Проблема
Железо определяется правильно. «Мак» появлялся из-за настроек X11/XKB: модель `pc105` и раскладка `ru+mac`.
Надписи на клавишах не совпадали с тем, что печаталось.

## Правильные параметры XKB
| Параметр | Значение |
|---|---|
| Модель | `sun_type7_usb` |
| Раскладки | `us,ru` (вариант пустой — берётся родная `sun_vndr/ru`) |
| Опции | только переключатель языка. **Без `solaris:sun_compat`**: он превращает Copy/Paste/Cut в F16/F18/F20 и верхние F11/F12 в SunF36/SunF37 |

Переключатель языка (выбрать один):
- `grp:menu_toggle` — клавиша Compose (справа, подпись **Lat/Рус**, код 135). Выбрано по умолчанию.
- `grp:alt_shift_toggle` — Alt+Shift.
- `grp:caps_toggle` — Caps Lock.

## Быстрое применение
Скрипт `sun-type7-keyboard.sh` (запускать через `bash`, т.к. папка на rclone-монтировании без права исполнения):

```bash
bash sun-type7-keyboard.sh status
bash sun-type7-keyboard.sh live          # пробно, без sudo
bash sun-type7-keyboard.sh apply         # навсегда (sudo)
bash sun-type7-keyboard.sh apply altshift # другой переключатель
bash sun-type7-keyboard.sh revert        # откат
```

После `apply` — выйти из сессии и зайти снова.

## То же вручную
```bash
sudo localectl set-x11-keymap us,ru sun_type7_usb "" grp:menu_toggle
```
Команда пишет `/etc/X11/xorg.conf.d/00-keyboard.conf`. Откат:
```bash
sudo localectl set-x11-keymap us,ru pc105 "" grp:alt_shift_toggle
```

## Особенности окружений
- **Cinnamon / X11** (проверено на Arch): модель в настройках пользователя не хранится, постоянно — только через Xorg-конфиг (`localectl`).
  Раскладку `ru+mac` в Cinnamon заменить на обычную `ru` (скрипт делает это сам).
- **GNOME (X11/Wayland)**: не проверялось. В настройках GNOME выбора модели нет; на Wayland системный `localectl` может не применяться — проверять `setxkbmap -query` / `xev` на конкретной машине.
- **KDE Plasma**: не проверялось. Модель обычно выбирается в «Параметры системы → Клавиатура → Оборудование».
- **Консоль (TTY)**: `KEYMAP=ru` в `/etc/vconsole.conf`, Sun-модель не используется.
- Для работы нужен пакет с XKB-данными (`xkeyboard-config`); в нём есть `sun_vndr/*` и модели `sun_type7_*`.

## Wayland (план на будущее, НЕ проверено на этой машине)
Важно: модель `sun_type7_usb` нужна не ради картинки — через правила XKB она подтягивает родную раскладку `sun_vndr/ru`
(с `Ё` рядом с `Ю`, `/ ?` на `\`-клавише и т.д.). Если Wayland-композитор модель игнорирует, русская раскладка станет обычной `ru`, и надписи на клавишах разойдутся.
Поэтому после перехода обязательно проверить `Ё`, `Ъ`, `Э`, `/ ? \ |`.

Что удалось найти (по поиску, сам не проверял):
- **sway**: модель задаётся на устройство: `input type:keyboard { xkb_model sun_type7_usb; xkb_layout us,ru; xkb_options grp:menu_toggle }`; переменные `XKB_DEFAULT_*` тоже работают, но конфиг приоритетнее. Источник: Arch Wiki Sway.
- **Hyprland**: аналогичная опция `kb_model` в блоке `input` — по памяти, в поиске не подтверждена.
- **KDE Plasma (Wayland)**: баг KDE 500836 — выбор модели в настройках на Wayland не действует (закрыт как «не баг»). KWin читает `XKB_DEFAULT_*` только при `KWIN_XKB_DEFAULT_KEYMAP=1`.
- **GNOME**: в старых версиях модель не менялась; есть merge request с ключом dconf `xkb-model` — принят ли, не знаю.
- **Cinnamon Wayland**: сессия экспериментальная, раскладки там раньше не поддерживались (только US); по новостям 2025–2026 поддержку добавляют, про модель клавиатуры сведений нет.

Если модель не применится, запасной путь — своя раскладка в `~/.config/xkb/symbols/` (libxkbcommon читает её на Wayland), но это отдельная работа, и при необходимости её надо делать и проверять.

Источники:
- https://wiki.archlinux.org/title/Sway
- https://bugs.kde.org/show_bug.cgi?id=500836
- https://commits.kde.org/kwin/eb69e87288d37fdb13eca32ca807ed8279f912af
- https://gitlab.gnome.org/GNOME/gnome-shell/-/merge_requests/2583
- https://gitlab.gnome.org/GNOME/gnome-control-center/-/issues/1867
- https://github.com/xkbcommon/libxkbcommon/blob/master/doc/user-configuration.md

## Левые Sun-клавиши (Undo, Again, Find, Open, Stop, Help, Props)
Копирование/вставка/вырезание (`XF86Copy/Paste/Cut`) приложения понимают сами, если НЕ включена опция `solaris:sun_compat`.
Остальные клавиши приложения не используют, а Cinnamon не умеет ловить голую клавишу без модификатора (проверено: привязки через gsettings не срабатывают).
Рабочее решение — **keyd** (уровень ядра, годится и для Wayland): конфиг `sun7-keyd.conf`, только для устройства `0430:00a2`.
```bash
sudo pacman -S keyd
sudo cp sun7-keyd.conf /etc/keyd/default.conf     # копию с обычного диска (~/sun-type7), root не читает rclone-папку
sudo systemctl enable --now keyd
```
Соответствия: Undo=Ctrl+Z, Again=Ctrl+Shift+Z, Find=Ctrl+F, Open=Ctrl+O, Stop=Esc, Help=F1, Props=Alt+Enter, Front=Ctrl+Alt+Вниз (Cinnamon Scale: все окна, как Exposé в Mac).
Аварийный выход из keyd: одновременно Backspace+Escape+Enter. Проверено 2026-12-09: работает.

### Возможное решение для US-клавиатуры (только левые клавиши, без раскладки)
Конфиг keyd не содержит ничего про раскладку: он привязан только к USB-ID `0430:00a2` и работает на уровне ядра, до XKB. Поэтому владельцу Sun Type 7 с обычной US-раскладкой, скорее всего, достаточно **только этих трёх команд** (см. выше), без `sunby`, без модели `sun_type7_usb`, без `fix-sun-ru-io.sh` и без правок `rules/*.xml`. Ставить раскладку не нужно.

**Статус: не проверено.** Проверялось только на машине с моделью `sun_type7_usb` и раскладками `us,ru,sunby`. Не проверено: понимают ли приложения Copy/Paste/Cut сами с обычной моделью `pc105`; нужна ли модель для других особых клавиш (Compose, Meta и т. п.); работа под Wayland.

## Проверка
```bash
setxkbmap -query
# model: sun_type7_usb / layout: us,ru / options: grp:menu_toggle
xev -event keyboard   # нажать нужную клавишу и посмотреть keycode/keysym
```
Особые клавиши (после применения): Help, Stop (`Cancel`), Again (`Redo`), Props (`SunProps`), Undo, Front (`SunFront`), Copy (`SunCopy`), Open (`SunOpen`), Paste (`SunPaste`), Find, Cut (`SunCut`), Compose/Lat/Рус (переключатель), Alt Graph (`ISO_Level3_Shift`).
Для работы Sun-клавиш (Copy/Paste/Cut и т.п.) приложениям, как правило, нужны отдельные привязки.

## Проверено 2026-12-09
`ë`, `ъ`, `э`, `/ ? \ |` печатаются по надписям, но:
**Известная проблема:** в Sun-русской раскладке xkeyboard-config клавиша справа от `Ю` даёт латинскую `ë` (keysym `ediaeresis`), а не кириллическую `ё`.
Исправление Linux — отдельная задача (нужна правка `/usr/share/X11/xkb/symbols/sun_vndr/ru`, sudo пользователя, затирается при обновлении пакета).
Для Windows в `windows/make_klc.py` уже стоит кириллическая `ё`.
