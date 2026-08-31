# twitchchkr

**This is very buggy and barely works.** Treat it as a good foundation to build on, not as a reliable tool.

Windows AutoHotkey v2 script that types names from `names.txt` into the Twitch signup Username field and looks for the red “unavailable” error. If it does not see that error, it copies the name and stops.

Pixel-color checks, mouse position, and browser timing make this fragile. Expect missed detections, false positives, and the script losing the input field.

## Requirements

- Windows
- [AutoHotkey v2](https://www.autohotkey.com/)
- Chrome, Edge, Firefox, or Brave

## Usage

1. Put one username per line in `names.txt` (same folder as the script). Lines starting with `#` are ignored.
2. Open [twitch.tv/signup](https://www.twitch.tv/signup) and get to the Username field.
3. Put the mouse on the Username field.
4. Run `twitch-username-checker.ahk` and press **F8**.

| Key | Action |
| --- | --- |
| F8 | Start (mouse must be on the Username field) |
| F9 / Esc | Stop |
| F4 | Sample the red “unavailable” color if the script keeps missing it (hover that text first) |

## Why it barely works

The script does not use the Twitch API. It clicks, types, waits 1.5–2 seconds, then searches a box under the mouse for a few shades of Twitch error red. Layout, zoom, theme, animation, or a slightly different red will throw it off.
