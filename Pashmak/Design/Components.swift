import SwiftUI
import PashmakKit

enum TileState {
    case fresh, learned, faded(Double), locked
}

/// A glazed letter tile. Edges carry the joining rule: a saffron left edge joins the next letter,
/// a dark closed edge never joins. Layout is always left-to-right here and callers place tiles
/// right to left, so "left" means the visual left.
struct TileView: View {
    var glyph: String
    var caption: String? = nil
    var size: CGFloat = 72
    var state: TileState = .learned
    var joinsLeft: Bool = false
    var joinsRight: Bool = false
    var closedLeft: Bool = false

    private var radius: CGFloat { size * 0.2 }

    private var shape: UnevenRoundedRectangle {
        UnevenRoundedRectangle(
            topLeadingRadius: joinsLeft ? 3 : radius,
            bottomLeadingRadius: joinsLeft ? 3 : radius,
            bottomTrailingRadius: joinsRight ? 3 : radius,
            topTrailingRadius: joinsRight ? 3 : radius,
            style: .continuous)
    }

    var body: some View {
        VStack(spacing: 4) {
            ZStack(alignment: .leading) {
                switch state {
                case .locked:
                    shape.strokeBorder(Palette.line, style: StrokeStyle(lineWidth: 1.5, dash: [4, 4]))
                case .fresh:
                    shape.fill(Palette.lapis)
                    shape.strokeBorder(Palette.saffron, lineWidth: 3)
                case .learned:
                    shape.fill(Palette.lapis)
                case .faded(let amount):
                    shape.fill(Palette.lapis.opacity(1 - 0.55 * amount))
                    shape.strokeBorder(Palette.onTile.opacity(0.7), style: StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
                }
                if isLocked {
                    EmptyView()
                } else if joinsLeft {
                    Rectangle().fill(Palette.saffron).frame(width: 4).padding(.vertical, size * 0.22)
                } else if closedLeft {
                    Rectangle().fill(Palette.ink.opacity(0.55)).frame(width: 3).padding(.vertical, size * 0.18)
                }
                if !isLocked {
                    Text(glyph)
                        .font(Face.persian(size * 0.46, weight: 600))
                        .foregroundStyle(Palette.onTile)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .environment(\.layoutDirection, .rightToLeft)
                }
            }
            .frame(width: size, height: size)
            if let caption {
                Text(caption)
                    .font(Face.ui(12, weight: .medium))
                    .foregroundStyle(Palette.ink2)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var isLocked: Bool {
        if case .locked = state { return true }
        return false
    }
}

/// A word as a row of tiles, first letter on the right, with joins drawn between them.
struct WordTilesView: View {
    var word: String
    var size: CGFloat = 56
    var revealed: Int? = nil

    var body: some View {
        let tiles = Script.tiles(of: word)
        HStack(spacing: 0) {
            ForEach(Array(tiles.enumerated().reversed()), id: \.offset) { index, tile in
                let shown = revealed.map { index < $0 } ?? true
                TileView(glyph: tile.shownGlyph, size: size,
                         state: shown ? .learned : .locked,
                         joinsLeft: tile.joinsNext, joinsRight: tile.joinsPrevious,
                         closedLeft: !tile.joinsNext && Script.nonJoining.contains(tile.char))
                    .padding(.leading, tile.joinsNext ? 0 : 6)
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityLabel(word)
    }
}

/// Pashmak, the cream Persian cat, drawn from shapes so it scales and themes cleanly.
struct Mascot: View {
    var size: CGFloat = 64
    var happy = false

    var body: some View {
        ZStack {
            Ear().fill(Palette.cream).frame(width: size * 0.34, height: size * 0.36).offset(x: -size * 0.26, y: -size * 0.3)
            Ear().fill(Palette.cream).frame(width: size * 0.34, height: size * 0.36).scaleEffect(x: -1).offset(x: size * 0.26, y: -size * 0.3)
            Circle().fill(Palette.cream).frame(width: size * 0.86, height: size * 0.8).offset(y: size * 0.04)
            Circle().fill(Color.white.opacity(0.55)).frame(width: size * 0.5, height: size * 0.34).offset(y: size * 0.2)
            HStack(spacing: size * 0.22) {
                eye
                eye
            }
            .offset(y: -size * 0.02)
            Triangle().fill(Color(hex: 0xC98B8B)).frame(width: size * 0.1, height: size * 0.07).rotationEffect(.degrees(180)).offset(y: size * 0.12)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }

    @ViewBuilder private var eye: some View {
        if happy {
            Arc().stroke(Color(hex: 0x13254A), style: StrokeStyle(lineWidth: size * 0.04, lineCap: .round))
                .frame(width: size * 0.13, height: size * 0.07)
        } else {
            Capsule().fill(Color(hex: 0x13254A)).frame(width: size * 0.08, height: size * 0.12)
        }
    }

    private struct Ear: Shape {
        func path(in r: CGRect) -> Path {
            var p = Path()
            p.move(to: CGPoint(x: r.minX, y: r.maxY))
            p.addQuadCurve(to: CGPoint(x: r.minX + r.width * 0.2, y: r.minY), control: CGPoint(x: r.minX - r.width * 0.05, y: r.midY))
            p.addLine(to: CGPoint(x: r.maxX, y: r.maxY * 0.8))
            p.closeSubpath()
            return p
        }
    }

    private struct Triangle: Shape {
        func path(in r: CGRect) -> Path {
            var p = Path()
            p.move(to: CGPoint(x: r.midX, y: r.minY))
            p.addLine(to: CGPoint(x: r.maxX, y: r.maxY))
            p.addLine(to: CGPoint(x: r.minX, y: r.maxY))
            p.closeSubpath()
            return p
        }
    }

    private struct Arc: Shape {
        func path(in r: CGRect) -> Path {
            var p = Path()
            p.move(to: CGPoint(x: r.minX, y: r.maxY))
            p.addQuadCurve(to: CGPoint(x: r.maxX, y: r.maxY), control: CGPoint(x: r.midX, y: r.minY - r.height))
            return p
        }
    }
}

/// Plays a clip. Hidden when no clip is bundled for the text.
struct HearButton: View {
    var text: String
    var title: String = L.t("Hear it", "Dinle")
    var onPlay: (() -> Void)? = nil
    @EnvironmentObject private var speaker: Speaker

    var body: some View {
        if speaker.hasClip(for: text) {
            Button {
                if let onPlay { onPlay() } else { speaker.say(text) }
            } label: {
                Label(title, systemImage: "speaker.wave.2.fill")
            }
            .buttonStyle(QuietButtonStyle())
        }
    }
}

/// Thin progress for a session: one segment per step.
struct StepBar: View {
    var done: Int
    var total: Int

    var body: some View {
        HStack(spacing: 4) {
            ForEach(0..<max(total, 1), id: \.self) { i in
                Capsule().fill(i < done ? Palette.saffron : Palette.line).frame(height: 5)
            }
        }
        .accessibilityElement()
        .accessibilityLabel(L.t("Step \(min(done + 1, total)) of \(total)", "Adım \(min(done + 1, total)) / \(total)",
            de: "Schritt \(min(done + 1, total)) von \(total)",
            ru: "Шаг \(min(done + 1, total)) из \(total)",
            es: "Paso \(min(done + 1, total)) de \(total)",
            fr: "Étape \(min(done + 1, total)) sur \(total)"))
    }
}

/// Close button for full-screen flows.
struct CloseButton: View {
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "xmark")
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(Palette.ink2)
                .frame(width: 44, height: 44)
        }
        .accessibilityLabel(L.t("Close", "Kapat"))
    }
}
