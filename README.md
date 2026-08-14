<div align="center">

<img src="docs/icon.png" width="120" alt="EmojiBoard icon" />

# EmojiBoard

**A dead-simple emoji playground for Apple Watch.**

<img src="docs/screenshot.png" width="240" alt="EmojiBoard on Apple Watch" />

</div>

## Why

My three-year-old daughter loves scrolling through emojis and picking her
favorites. On iPhone she does it in Notes — but the Apple Watch has no
free-form space like that, and no system emoji picker at all. EmojiBoard is
that space: a strip of the emojis she's picked up top, and the entire emoji
catalog below to browse and tap.

## What it does

- **Pick strip** — a horizontally scrollable row of everything she's tapped,
  always scrolled to the newest with room for one more. Scroll back to admire
  the collection.
- **Full picker** — all ~1,900 standard emojis in Apple's own category order,
  with an iOS-style shortcut bar to jump between sections.
- **Backspace pad** — tap to remove the last emoji, press-and-hold to clear
  (a hold, so a stray tap can't wipe the collection).
- **Persists** — the collection survives relaunches.
- Toddler-proofed: no navigation, no settings, no way to get lost.

## How it's built

- **SwiftUI, watch-only**, no iOS companion app.
- The grid and the pick strip are fully decoupled, so tapping an emoji never
  re-renders the ~1,900-button grid — taps stay instant.
- [`EmojiData.swift`](EmojiBoard/EmojiData.swift) is **generated**, not hand-written:
  [`scripts/generate_emoji_data.py`](scripts/generate_emoji_data.py) parses
  Unicode's official [`emoji-test.txt`](https://unicode.org/Public/emoji/) —
  the same ordering Apple's picker uses.
- [`EmojiSupport.swift`](EmojiBoard/EmojiSupport.swift) asks the running OS's
  emoji font, at launch, which emojis it can actually draw — so glyphs newer
  than the watch's OS are hidden instead of rendering as broken boxes.
- The app icon is a real Apple emoji rendered to PNG via
  [`scripts/render_icon.swift`](scripts/render_icon.swift) (AppKit/CoreText).

## Build & run

```sh
xcodebuild -project EmojiBoard.xcodeproj -scheme EmojiBoard \
  -destination 'platform=watchOS Simulator,name=Apple Watch Series 9 (45mm)' \
  -derivedDataPath build CODE_SIGNING_ALLOWED=NO build
```

Regenerate the emoji list after bumping `scripts/emoji-test.txt`:

```sh
python3 scripts/generate_emoji_data.py
```
