import SwiftUI
import WatchKit

// Shared store: the grid appends without observing (so a pick never
// re-renders the 1,898-button grid); only PickedStrip observes changes.
final class PickedStore: ObservableObject {
    static let shared = PickedStore()
    private static let key = "picked"

    @Published var picked: String = UserDefaults.standard.string(forKey: key) ?? "" {
        didSet { UserDefaults.standard.set(picked, forKey: Self.key) }
    }

    func append(_ emoji: String) {
        picked += emoji
        WKInterfaceDevice.current().play(.click)
    }

    func deleteLast() {
        guard !picked.isEmpty else { return }
        picked.removeLast() // removes the whole grapheme cluster, i.e. one emoji
        WKInterfaceDevice.current().play(.directionDown)
    }

    func clear() {
        picked = ""
        WKInterfaceDevice.current().play(.success)
    }
}

struct ContentView: View {
    var body: some View {
        VStack(spacing: 2) {
            PickedStrip()
            EmojiGrid()
        }
        .padding(.top, 32) // just below the system clock
        .ignoresSafeArea(edges: [.top, .bottom])
    }
}

struct PickedStrip: View {
    @ObservedObject private var store = PickedStore.shared

    var body: some View {
        HStack(spacing: 2) {
            scroller
            backspacePad
        }
        .frame(height: 30)
        .padding(.horizontal, 2)
    }

    // Separate backspace pad so the scroller carries no custom gestures at
    // all (a long-press attached to the ScrollView swallows its drags on
    // watchOS). Tap deletes the last emoji; hold 1s clears everything.
    private var backspacePad: some View {
        Image(systemName: "delete.left")
            .font(.system(size: 13))
            .foregroundStyle(.white.opacity(0.4))
            .frame(width: 30, height: 30)
            .background(.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 10))
            .onTapGesture {
                store.deleteLast()
            }
            .onLongPressGesture(minimumDuration: 1.0) {
                store.clear()
            }
    }

    private var scroller: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 1) {
                    // Leading inset so the first emoji sits past the fade when
                    // the strip isn't overflowing; when it is, earlier emojis
                    // scroll under the fade instead of hard-clipping.
                    Color.clear.frame(width: 22, height: 1)
                    ForEach(Array(store.picked.map(String.init).enumerated()), id: \.offset) { _, emoji in
                        Text(emoji)
                            .font(.system(size: 18)) // smaller than the grid, so more fit
                    }
                    // One emoji's worth of trailing space, so a full strip
                    // shows room for the next pick.
                    Color.clear
                        .frame(width: 20, height: 1)
                        .id("stripEnd")
                }
                .padding(.trailing, 6)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 30)
            // Soft fade on the left so overflowing emojis dissolve instead of
            // clipping to a hard edge. Applied before .background so the
            // rounded container itself stays solid.
            .mask(
                HStack(spacing: 0) {
                    LinearGradient(colors: [.clear, .black], startPoint: .leading, endPoint: .trailing)
                        .frame(width: 18)
                    Rectangle()
                }
            )
            .background(.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 10))
            .onChange(of: store.picked) {
                proxy.scrollTo("stripEnd", anchor: .trailing)
            }
            .onAppear {
                proxy.scrollTo("stripEnd", anchor: .trailing)
            }
        }
    }
}

struct EmojiGrid: View {
    private let columns = [GridItem(.adaptive(minimum: 40), spacing: 2)]

    var body: some View {
        ScrollViewReader { proxy in
            VStack(spacing: 0) {
                grid
                categoryBar(proxy)
            }
        }
    }

    private var grid: some View {
        ScrollView {
            LazyVStack(spacing: 2) {
                ForEach(EmojiSupport.categories) { category in
                    LazyVGrid(columns: columns, spacing: 2) {
                        ForEach(category.emojis, id: \.self) { emoji in
                            Button {
                                PickedStore.shared.append(emoji)
                            } label: {
                                Text(emoji)
                                    .font(.system(size: 30))
                                    .frame(minWidth: 40, minHeight: 40)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .id(category.id)
                }
            }
        }
        .clipped()
    }

    private func categoryBar(_ proxy: ScrollViewProxy) -> some View {
        HStack(spacing: 0) {
            ForEach(EmojiSupport.categories) { category in
                Button {
                    proxy.scrollTo(category.id, anchor: .top)
                    WKInterfaceDevice.current().play(.click)
                } label: {
                    Text(category.icon)
                        .font(.system(size: 15))
                        .frame(maxWidth: .infinity, minHeight: 24)
                }
                .buttonStyle(.plain)
            }
        }
        // Wide side padding keeps the end icons clear of the display's
        // rounded bottom corners.
        .padding(.horizontal, 14)
        .background(Color(white: 0.12))
    }
}

#Preview {
    ContentView()
}
