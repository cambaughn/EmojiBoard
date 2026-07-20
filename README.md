# EmojiBoard

A dead-simple watchOS app: a scrollable strip of picked emojis on top, the full
emoji picker below with an iOS-style category shortcut bar. Built so a toddler can
browse and collect emojis on the Apple Watch (which has no system emoji picker).

## Structure

- `EmojiBoard/ContentView.swift` — the whole UI (strip + grid + category bar).
- `EmojiBoard/EmojiData.swift` — **generated**, do not hand-edit. All standard
  emojis in Apple-picker category order.
- `EmojiBoard/EmojiSupport.swift` — at launch, filters `EmojiData` down to what the
  running OS's emoji font can actually draw (drops glyphs newer than the OS).
- `scripts/generate_emoji_data.py` — regenerates `EmojiData.swift` from
  `scripts/emoji-test.txt` (Unicode's official emoji ordering).

## Regenerate the emoji list

```sh
python3 scripts/generate_emoji_data.py
```

To bump the Unicode version, replace `scripts/emoji-test.txt` from
<https://unicode.org/Public/emoji/> and rerun.

## Build & run in the simulator

```sh
xcodebuild -project EmojiBoard.xcodeproj -scheme EmojiBoard \
  -destination 'platform=watchOS Simulator,name=Apple Watch Series 9 (45mm)' \
  -derivedDataPath build CODE_SIGNING_ALLOWED=NO build
```

Launch with `EMOJI_SELFTEST=1` (via `SIMCTL_CHILD_EMOJI_SELFTEST=1`) to replay a
burst of appends for verifying the strip without touching the screen (debug builds
only).
