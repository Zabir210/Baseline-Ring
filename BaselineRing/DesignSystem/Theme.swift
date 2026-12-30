import SwiftUI
import UIKit
import BaselineCore

// MARK: - Design tokens
//
// One place for every color, type style, spacing step and corner radius the phone app uses.
// Surfaces and ink adapt to light and dark mode. The "signature" colors (forest and mint)
// stay fixed so the Body Brief card looks the same in both modes.

enum Theme {

    // MARK: Surfaces

    /// Screen background.
    static let canvas = Color.adaptive(light: 0xF2F5F1, dark: 0x0A1512)
    /// Cards and list rows.
    static let surface = Color.adaptive(light: 0xFFFFFF, dark: 0x13221D)
    /// Wells inside a card: ring tracks, bar tracks, stat cells.
    static let surfaceSunken = Color.adaptive(light: 0xE9EFEA, dark: 0x1B2E27)
    /// 1 pt card outline.
    static let hairline = Color.adaptive(light: 0x0E2620, lightAlpha: 0.09, dark: 0xB8E8C9, darkAlpha: 0.10)

    // MARK: Ink

    static let ink = Color.adaptive(light: 0x0F1F1A, dark: 0xEDF5F0)
    static let inkSecondary = Color.adaptive(light: 0x4C5F58, dark: 0xA2B7AE)
    static let inkTertiary = Color.adaptive(light: 0x7D8E87, dark: 0x6F857C)

    // MARK: Brand

    /// Interactive tint: links, toggles, icons.
    static let accent = Color.adaptive(light: 0x1C7550, dark: 0x9AD9B4)
    static let accentSoft = Color.adaptive(light: 0x1C7550, lightAlpha: 0.10, dark: 0x9AD9B4, darkAlpha: 0.14)

    /// Signature card gradient. Fixed in both modes.
    static let forest = Color(hex: 0x0E2A21)
    static let forestDeep = Color(hex: 0x0B3528)
    /// Text and strokes on the signature card.
    static let mint = Color(hex: 0xB8E8C9)
    static let mintSoft = Color(hex: 0xB8E8C9).opacity(0.72)

    static var signatureGradient: LinearGradient {
        LinearGradient(colors: [forest, forestDeep], startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    // MARK: Status

    /// Adaptive status color for cards on `canvas` / `surface`.
    static func status(_ status: BaselineStatus) -> Color {
        switch status {
        case .clear: Color.adaptive(light: 0x1E8656, dark: 0x7FD8A4)
        case .learning: Color.adaptive(light: 0x6B7C76, dark: 0x93A79F)
        case .info: Color.adaptive(light: 0x2D6BAA, dark: 0x8DB9EA)
        case .warn: Color.adaptive(light: 0xB0640F, dark: 0xF2B66B)
        case .high: Color.adaptive(light: 0xB43A3A, dark: 0xF08C82)
        }
    }

    /// Fixed status color for use on the signature (always dark) card.
    static func statusOnSignature(_ status: BaselineStatus) -> Color {
        switch status {
        case .clear: Color(hex: 0x7FD8A4)
        case .learning: Color(hex: 0x93A79F)
        case .info: Color(hex: 0x8DB9EA)
        case .warn: Color(hex: 0xF2B66B)
        case .high: Color(hex: 0xF08C82)
        }
    }

    /// Band for a 0–100 score. Matches the Watch complication thresholds (70 / 50).
    static func scoreBand(_ score: Int?) -> BaselineStatus {
        guard let score else { return .learning }
        if score >= 70 { return .clear }
        if score >= 50 { return .warn }
        return .high
    }

    static func scoreTint(_ score: Int?) -> Color {
        status(scoreBand(score))
    }
}

// MARK: - Type scale

enum TypeScale {
    /// Screen titles in the masthead.
    static let display = Font.system(.largeTitle, design: .serif).weight(.semibold)
    /// Card headlines such as the Body Brief title.
    static let title = Font.system(.title, design: .serif).weight(.medium)
    /// Section headings.
    static let section = Font.system(.title3, design: .serif).weight(.semibold)
    static let headline = Font.headline
    static let body = Font.subheadline
    static let caption = Font.footnote
    static let micro = Font.caption2
    /// Small uppercase labels. Pair with `.tracking(Theme.eyebrowTracking)`.
    static let eyebrow = Font.caption.weight(.semibold).monospaced()
    /// Big numbers: scores and readings.
    static let metricLarge = Font.system(.largeTitle, design: .rounded).weight(.semibold).monospacedDigit()
    static let metric = Font.system(.title3, design: .rounded).weight(.semibold).monospacedDigit()
    static let metricSmall = Font.system(.subheadline, design: .rounded).weight(.semibold).monospacedDigit()
}

extension Theme {
    static let eyebrowTracking: CGFloat = 1.6
}

// MARK: - Spacing and shape

enum Space {
    static let xxs: CGFloat = 4
    static let xs: CGFloat = 8
    static let s: CGFloat = 12
    static let m: CGFloat = 16
    static let l: CGFloat = 20
    static let xl: CGFloat = 24
    static let xxl: CGFloat = 32
}

enum Radius {
    static let card: CGFloat = 22
    static let tile: CGFloat = 18
    static let control: CGFloat = 12
}

// MARK: - Metric presentation

extension MetricKind {
    var symbol: String {
        switch self {
        case .hrv: "waveform.path.ecg"
        case .rhr: "heart"
        case .sleep: "moon.zzz"
        case .steps: "figure.walk"
        }
    }

    /// Longer name for sentences and headings.
    var longName: String {
        switch self {
        case .hrv: "Heart rate variability"
        case .rhr: "Resting heart rate"
        case .sleep: "Sleep duration"
        case .steps: "Steps"
        }
    }
}

extension BaselineStatus {
    var symbol: String {
        switch self {
        case .clear: "checkmark"
        case .learning: "circle.dotted"
        case .info: "info"
        case .warn: "exclamationmark"
        case .high: "exclamationmark.2"
        }
    }
}

extension DayTagKind {
    var symbol: String {
        switch self {
        case .alcohol: "wineglass"
        case .lateMeal: "fork.knife"
        case .travel: "airplane"
        case .stress: "bolt.heart"
        case .illness: "thermometer.medium"
        case .custom: "tag"
        }
    }
}

// MARK: - Freshness

extension BaselineSnapshot {
    /// True when the snapshot was computed on the current calendar day.
    var isFromToday: Bool {
        hasBeenWritten && Calendar.current.isDateInToday(updatedAt)
    }

    /// True when there is data, but it was computed on an earlier day.
    var isStale: Bool {
        hasBeenWritten && !isFromToday
    }

    /// "2 hours ago", "yesterday".
    var freshnessText: String {
        updatedAt.formatted(.relative(presentation: .named))
    }
}

// MARK: - Color helpers

extension Color {
    init(hex: UInt32, alpha: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: alpha
        )
    }

    /// Adaptive color from two hex values: one for light mode, one for dark mode.
    static func adaptive(light: UInt32, lightAlpha: CGFloat = 1, dark: UInt32, darkAlpha: CGFloat = 1) -> Color {
        let lightColor = UIColor(hex: light, alpha: lightAlpha)
        let darkColor = UIColor(hex: dark, alpha: darkAlpha)
        return Color(uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark ? darkColor : lightColor
        })
    }
}

extension UIColor {
    convenience init(hex: UInt32, alpha: CGFloat = 1) {
        self.init(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: alpha
        )
    }
}
