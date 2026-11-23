import AppKit
import SwiftUI

/// Adobe Color Warm Cream & OLED Dark Pastel Harmony design tokens ported from Sentor.
enum KastorTheme {
    private static let themeDefaultsKey = "kastor.themeMode"

    static var current: AppThemeMode {
        get {
            if let raw = UserDefaults.standard.string(forKey: themeDefaultsKey),
               let mode = AppThemeMode(rawValue: raw) {
                return mode
            }
            return .creamLight
        }
        set {
            UserDefaults.standard.set(newValue.rawValue, forKey: themeDefaultsKey)
        }
    }

    static func setTheme(_ mode: AppThemeMode) {
        current = mode
    }

    static var isDarkMode: Bool { current == .oledDark }
    private static var isDark: Bool { isDarkMode }

    // MARK: - Swiss Sage Neutral Surfaces
    static var canvasCream: Color { isDark ? Color(hex: 0x000000) : Color(hex: 0xF5F7F3) }
    static var cardIvory: Color { isDark ? Color(hex: 0x080B08) : Color(hex: 0xFCFDFB) }
    static var surfaceLinen: Color { isDark ? Color(hex: 0x101711) : Color(hex: 0xE4ECE0) }
    static var surfaceHover: Color { isDark ? Color(hex: 0x182219) : Color(hex: 0xD6E2D1) }
    static var borderWarm: Color { isDark ? Color(hex: 0x243025) : Color(hex: 0xC4D1BE) }
    static var gridStrong: Color { isDark ? Color(hex: 0x425A45) : Color(hex: 0x1C3018) }

    // MARK: - Pine & Sage Ink Hierarchy
    static var textCharcoal: Color { isDark ? Color(hex: 0xF2F6F0) : Color(hex: 0x1C3018) }
    static var textMuted: Color { isDark ? Color(hex: 0x8C9E8A) : Color(hex: 0x52644E) }
    static var textSubtle: Color { isDark ? Color(hex: 0x5E6E5C) : Color(hex: 0x7A8C75) }

    // MARK: - Swiss Sage Accents & Stats Bar
    static var sageAccent: Color { isDark ? Color(hex: 0x3D6E49) : Color(hex: 0x3A6845) }
    static var sageAccentFg: Color { Color(hex: 0xFCF8F4) }
    static var sageBarBg: Color { isDark ? Color(hex: 0x0B120C) : Color(hex: 0x1C3018) }
    static var sageBarFg: Color { Color(hex: 0xF5F8F3) }
    static var sageBarSubtle: Color { isDark ? Color(hex: 0x8AA387) : Color(hex: 0xA8BEA3) }
    static var sageBarDivider: Color { sageBarFg.opacity(0.22) }

    // MARK: - Harmonized Pastel Status Accents
    static var copySageBg: Color { isDark ? Color(hex: 0x182417) : Color(hex: 0xE4ECE0) }
    static var copySageFg: Color { isDark ? Color(hex: 0xA8C9A3) : Color(hex: 0x2E5638) }

    static var deleteRoseBg: Color { isDark ? Color(hex: 0x2A161A) : Color(hex: 0xF4DCE0) }
    static var deleteRoseFg: Color { isDark ? Color(hex: 0xE4A3AE) : Color(hex: 0x863B48) }

    static var accentWarm: Color { isDark ? Color(hex: 0x4A7E56) : Color(hex: 0x3A6845) }

    // MARK: - AppKit Window / Popover Surfaces
    static var canvasCreamNSColor: NSColor {
        isDark
            ? NSColor(srgbRed: 0.0, green: 0.0, blue: 0.0, alpha: 1.0)
            : NSColor(srgbRed: 0xF5 / 255.0, green: 0xF7 / 255.0, blue: 0xF3 / 255.0, alpha: 1.0)
    }

    // MARK: - Typography (Helvetica with SF Pro fallback)
    static let isHelveticaAvailable: Bool = {
        NSFont(name: "Helvetica", size: 13) != nil
    }()

    static func font(size: CGFloat, weight: Font.Weight = .regular) -> Font {
        if isHelveticaAvailable {
            switch weight {
            case .bold, .heavy, .black, .semibold:
                return .custom("Helvetica-Bold", size: size)
            default:
                return .custom("Helvetica", size: size)
            }
        }
        return .system(size: size, weight: weight, design: .default)
    }

    static func mono(size: CGFloat) -> Font {
        .system(size: size, weight: .regular, design: .monospaced)
    }
}

extension Color {
    init(hex: UInt, alpha: Double = 1.0) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255.0,
            green: Double((hex >> 8) & 0xFF) / 255.0,
            blue: Double(hex & 0xFF) / 255.0,
            opacity: alpha
        )
    }
}

struct KastorCheckbox: View {
    let label: String
    @Binding var isOn: Bool

    var body: some View {
        Button {
            isOn.toggle()
        } label: {
            HStack(spacing: 8) {
                ZStack {
                    Rectangle()
                        .fill(isOn ? KastorTheme.sageAccent : KastorTheme.cardIvory)
                        .frame(width: 16, height: 16)
                        .overlay(
                            Rectangle()
                                .stroke(isOn ? KastorTheme.sageAccent : KastorTheme.gridStrong, lineWidth: 1.2)
                        )
                    if isOn {
                        Image(systemName: "checkmark")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(KastorTheme.sageAccentFg)
                    }
                }
                Text(label)
                    .font(KastorTheme.font(size: 13))
                    .foregroundStyle(KastorTheme.textCharcoal)
                    .lineLimit(1)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

struct SettingsCard<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(KastorTheme.font(size: 13, weight: .bold))
                .foregroundStyle(KastorTheme.textCharcoal)
            content
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(KastorTheme.cardIvory)
        .overlay(
            RoundedRectangle(cornerRadius: 6)
                .stroke(KastorTheme.borderWarm, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 6))
    }
}

struct SwissActionButtonStyle: ButtonStyle {
    let bg: Color
    let fg: Color
    var border: Color? = nil
    var isDisabled: Bool = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(KastorTheme.font(size: 11, weight: .bold))
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(isDisabled ? bg.opacity(0.45) : bg.opacity(configuration.isPressed ? 0.7 : 1.0))
            .foregroundStyle(isDisabled ? fg.opacity(0.6) : fg)
            .overlay(
                RoundedRectangle(cornerRadius: 4)
                    .stroke(border ?? Color.clear, lineWidth: border == nil ? 0 : 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 4))
    }
}

struct KastorActionButtonStyle: ButtonStyle {
    var bg: Color = KastorTheme.sageAccent
    var fg: Color = KastorTheme.sageAccentFg
    var border: Color? = nil
    var isDisabled: Bool = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(KastorTheme.font(size: 12.5, weight: .bold))
            .foregroundStyle(isDisabled ? fg.opacity(0.6) : fg)
            .padding(.horizontal, 16)
            .frame(height: 34)
            .background(isDisabled ? bg.opacity(0.45) : (configuration.isPressed ? bg.opacity(0.82) : bg))
            .overlay(
                Rectangle()
                    .stroke(border ?? Color.clear, lineWidth: border == nil ? 0 : 1)
            )
    }
}
