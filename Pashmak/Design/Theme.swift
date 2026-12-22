import SwiftUI
import PashmakKit
import UIKit
import CoreText

extension UIColor {
    convenience init(hex: UInt32) {
        self.init(red: CGFloat((hex >> 16) & 0xFF) / 255,
                  green: CGFloat((hex >> 8) & 0xFF) / 255,
                  blue: CGFloat(hex & 0xFF) / 255,
                  alpha: 1)
    }
}

extension Color {
    /// One color for light mode and one for dark mode.
    static func pair(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(UIColor { $0.userInterfaceStyle == .dark ? UIColor(hex: dark) : UIColor(hex: light) })
    }

    init(hex: UInt32) { self.init(UIColor(hex: hex)) }
}

/// Kāshi palette: glazed tiles on kaolin. Contrast pairs are checked in the design kit (WCAG AA).
enum Palette {
    static let background = Color.pair(0xF2F0EA, 0x0E1830)   // kaolin / night
    static let surface = Color.pair(0xFFFDF8, 0x172645)      // glaze
    static let ink = Color.pair(0x13254A, 0xF2EEE4)          // 13.3:1 / 15.2:1
    static let ink2 = Color.pair(0x4A5470, 0xB4BDD3)         // 6.6:1 / 9.4:1
    static let line = Color.pair(0xE0DACB, 0x2A3A5E)
    static let lapis = Color.pair(0x1E3A6E, 0x2B4C8C)        // tile body
    static let turquoise = Color.pair(0x176B6B, 0x4FC1BE)    // text-safe turquoise
    static let turquoiseDecor = Color(hex: 0x1F8A8A)          // large shapes only
    static let saffron = Color.pair(0xE0A526, 0xE8B24A)      // primary action, ink text on it
    static let pomegranate = Color.pair(0xB3342B, 0xF07A6E)
    static let primaryText = Color(hex: 0x13254A)             // text on saffron, both modes
    static let onTile = Color(hex: 0xFFFDF8)                  // text on lapis
    static let cream = Color(hex: 0xF3E6CF)                   // Pashmak's fur
}

enum Face {
    static let persianName = "NotoNaskhArabic-Regular"
    static let displayName = "DMSerifDisplay-Regular"

    private static func scaled(_ size: CGFloat, _ style: UIFont.TextStyle) -> CGFloat {
        UIFontMetrics(forTextStyle: style).scaledValue(for: size)
    }

    /// Persian text. Noto Naskh Arabic is variable; the weight axis is set directly.
    /// Naskh reads small next to Latin text, so sizes run about 1.3 times the Latin size.
    static func persian(_ size: CGFloat, weight: CGFloat = 500) -> Font {
        let weightAxis = 2_003_265_652 // 'wght'
        let variation = UIFontDescriptor.AttributeName(rawValue: kCTFontVariationAttribute as String)
        let descriptor = UIFontDescriptor(fontAttributes: [.name: persianName, variation: [weightAxis: weight]])
        return Font(UIFont(descriptor: descriptor, size: scaled(size, .title1)) as CTFont)
    }

    /// Headlines. DM Serif Display has no Cyrillic, so Russian uses the system serif (New York), which does.
    static func display(_ size: CGFloat) -> Font {
        guard L.language == .ru else { return .custom(displayName, size: size, relativeTo: .largeTitle) }
        let base = UIFont.systemFont(ofSize: scaled(size, .largeTitle), weight: .semibold)
        let descriptor = base.fontDescriptor.withDesign(.serif) ?? base.fontDescriptor
        return Font(UIFont(descriptor: descriptor, size: 0) as CTFont)
    }

    static func ui(_ size: CGFloat, weight: Font.Weight = .semibold) -> Font {
        .system(size: size, weight: weight)
    }
}

enum Haptic {
    static func tap() { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
    static func join() { UIImpactFeedbackGenerator(style: .rigid).impactOccurred() }
    static func good() { UINotificationFeedbackGenerator().notificationOccurred(.success) }
}

/// The motion recipes from the design kit. With Reduce Motion on, everything becomes a 200 ms crossfade.
enum Motion {
    static let join = Animation.timingCurve(0.22, 1, 0.36, 1, duration: 0.42)
    static let tileIn = Animation.timingCurve(0.22, 1, 0.36, 1, duration: 0.32)
    static let reglaze = Animation.easeInOut(duration: 0.6)
    static let complete = Animation.timingCurve(0.22, 1, 0.36, 1, duration: 0.9)
    static let reduced = Animation.easeInOut(duration: 0.2)

    static func pick(_ animation: Animation, reduce: Bool) -> Animation { reduce ? reduced : animation }
}

/// Main action: saffron, 56 pt, one per screen.
struct PrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var enabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Face.ui(17, weight: .bold))
            .foregroundStyle(Palette.primaryText)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Palette.saffron))
            .opacity(enabled ? (configuration.isPressed ? 0.85 : 1) : 0.45)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
            .contentShape(Rectangle())
    }
}

/// Secondary action: outlined, same height.
struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Face.ui(16, weight: .semibold))
            .foregroundStyle(Palette.ink)
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Palette.surface))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(Palette.line, lineWidth: 1.5))
            .opacity(configuration.isPressed ? 0.8 : 1)
            .contentShape(Rectangle())
    }
}

/// A plain text button for Show sound, Restore Purchases and the like.
struct QuietButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Face.ui(15, weight: .semibold))
            .foregroundStyle(Palette.turquoise)
            .frame(minHeight: 44)
            .opacity(configuration.isPressed ? 0.6 : 1)
            .contentShape(Rectangle())
    }
}

struct Card: ViewModifier {
    var padding: CGFloat = 18

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Palette.surface))
            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(Palette.line, lineWidth: 1))
    }
}

extension View {
    func card(padding: CGFloat = 18) -> some View { modifier(Card(padding: padding)) }

    /// Error feedback from the kit: three 4 pt shakes in 240 ms, no sound, no red.
    func shake(_ trigger: Int) -> some View { modifier(Shake(animatableData: CGFloat(trigger))) }
}

struct Shake: GeometryEffect {
    var animatableData: CGFloat

    func effectValue(size: CGSize) -> ProjectionTransform {
        ProjectionTransform(CGAffineTransform(translationX: 4 * sin(animatableData * .pi * 6), y: 0))
    }
}

/// Interface text in English, Turkish, German, Russian, Spanish or French. Persian content is never translated.
enum L {
    static let language = AppLanguage.current
    static let isTurkish = language == .tr

    /// Starts with a left-to-right mark: a sentence that opens with a Persian letter would otherwise be laid out right to left.
    /// Fixed text: German, Russian, Spanish and French come from PashmakKit's tables.
    static func t(_ en: String, _ tr: String) -> String { "\u{200E}" + Localized.pick(en, tr, in: language) }

    /// Text with values in it, so every language is written out here.
    static func t(_ en: String, _ tr: String, de: String, ru: String, es: String, fr: String) -> String {
        let text: String
        switch language {
        case .en: text = en
        case .tr: text = tr
        case .de: text = de
        case .ru: text = ru
        case .es: text = es
        case .fr: text = fr
        }
        return "\u{200E}" + text
    }
}
