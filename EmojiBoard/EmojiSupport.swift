import CoreText
import Foundation

// Filters the generated emoji list down to what the running OS's
// Apple Color Emoji font can actually draw. Emojis newer than the OS
// (e.g. Emoji 15.1 ZWJ sequences on watchOS 10) would otherwise render
// as decomposed glyph pairs or tofu boxes in the grid.
enum EmojiSupport {
    static let categories: [EmojiCategory] = {
        let font = CTFontCreateWithName("AppleColorEmoji" as CFString, 12, nil)
        let filtered = EmojiData.categories.map { category in
            EmojiCategory(
                name: category.name,
                icon: category.icon,
                emojis: category.emojis.filter { renders($0, with: font) }
            )
        }
        #if DEBUG
        let dropped = zip(EmojiData.categories, filtered).flatMap { full, kept in
            full.emojis.filter { !kept.emojis.contains($0) }
        }
        print("EmojiSupport: dropped \(dropped.count) unsupported: \(dropped.joined(separator: " "))")
        #endif
        return filtered
    }()

    // A supported emoji typesets as exactly one glyph from the emoji font
    // itself; unsupported ones split into multiple glyphs, map to the
    // missing-glyph slot, or fall back to a substitute font.
    private static func renders(_ emoji: String, with font: CTFont) -> Bool {
        let attributed = NSAttributedString(
            string: emoji,
            attributes: [NSAttributedString.Key(kCTFontAttributeName as String): font]
        )
        let line = CTLineCreateWithAttributedString(attributed)
        guard let runs = CTLineGetGlyphRuns(line) as? [CTRun],
              runs.count == 1,
              CTRunGetGlyphCount(runs[0]) == 1
        else { return false }

        var glyph = CGGlyph(0)
        CTRunGetGlyphs(runs[0], CFRange(location: 0, length: 1), &glyph)
        guard glyph != 0 else { return false }

        let attrs = CTRunGetAttributes(runs[0]) as NSDictionary
        guard let runFontValue = attrs[kCTFontAttributeName as String] else { return false }
        let runFont = runFontValue as! CTFont
        return CTFontCopyPostScriptName(runFont) as String == "AppleColorEmoji"
    }
}
