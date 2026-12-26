# ColorSym symbols

The SVG files in this folder are the ColorSym symbols, unmodified.

- Project: ColorSym, an open color-identification system (https://colorsym.com)
- Creators: Chris Eastridge (original symbol system for Parks & Potions) and Luis Francisco (ColorSym)
- Source: https://github.com/luisfrancisco/colorsym
- License: CC BY-SA 4.0 (https://creativecommons.org/licenses/by-sa/4.0/), "© 2026 ColorSym"
- The ColorSym font is separately released under the SIL Open Font License (not used by this app)

| File | Color |
|---|---|
| icon_R | Red |
| icon_Y | Yellow |
| icon_B | Blue |
| icon_K | Black |
| icon_W | White |
| icon_O | Orange |
| icon_G | Green |
| icon_N | Brown |
| icon_V | Violet |
| icon_P | Pink |
| icon_A | Gray |

CC BY-SA 4.0 requires attribution (this file and the About page) and that adaptations
of the symbols be shared under the same license. The symbols are not redrawn or changed in this app:
they are only recolored at render time with a color filter (stroke color from the app theme),
and scaled evenly.

The game mode (`assets/game/index.html`) holds a copy of the same path data, also unchanged.
A test in `test/game_test.dart` checks that the copy matches these files.
