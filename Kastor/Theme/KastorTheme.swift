import AppKit
import SwiftUI

enum KastorTheme {
    // Botanical Swiss-Editorial Palette
    static let paperHex = "#F7F9F5"
    static let forestBannerHex = "#243E21"
    static let sageAccentHex = "#497A57"

    static let surface = Color(red: 247.0 / 255.0, green: 249.0 / 255.0, blue: 245.0 / 255.0)
    static let cardSurface = Color(red: 253.0 / 255.0, green: 253.0 / 255.0, blue: 252.0 / 255.0)
    static let subtleSurface = Color(red: 241.0 / 255.0, green: 244.0 / 255.0, blue: 239.0 / 255.0)

    // Signature Dark Forest Banner (#243E21)
    static let forestBanner = Color(red: 36.0 / 255.0, green: 62.0 / 255.0, blue: 33.0 / 255.0)
    static let forestBannerInk = Color(red: 248.0 / 255.0, green: 249.0 / 255.0, blue: 245.0 / 255.0)
    static let forestBannerMuted = Color(red: 149.0 / 255.0, green: 160.0 / 255.0, blue: 147.0 / 255.0)
    static let forestBannerDivider = Color(red: 248.0 / 255.0, green: 249.0 / 255.0, blue: 245.0 / 255.0).opacity(0.18)

    // Botanical Forest Accent (#497A57)
    static let accent = Color(red: 73.0 / 255.0, green: 122.0 / 255.0, blue: 87.0 / 255.0)
    static let accentPressed = Color(red: 57.0 / 255.0, green: 98.0 / 255.0, blue: 69.0 / 255.0)
    static let accentInk = Color(red: 253.0 / 255.0, green: 253.0 / 255.0, blue: 252.0 / 255.0)

    // Ink & Hairlines
    static let ink = Color(red: 29.0 / 255.0, green: 43.0 / 255.0, blue: 27.0 / 255.0)
    static let secondaryInk = Color(red: 107.0 / 255.0, green: 121.0 / 255.0, blue: 105.0 / 255.0)
    static let divider = Color(red: 218.0 / 255.0, green: 226.0 / 255.0, blue: 215.0 / 255.0)
    static let strongBorder = Color(red: 46.0 / 255.0, green: 66.0 / 255.0, blue: 43.0 / 255.0).opacity(0.62)

    // Row States
    static let selectedFill = Color(red: 230.0 / 255.0, green: 238.0 / 255.0, blue: 228.0 / 255.0)
    static let hoverFill = Color(red: 239.0 / 255.0, green: 244.0 / 255.0, blue: 237.0 / 255.0)
    static let pinnedFill = Color(red: 242.0 / 255.0, green: 246.0 / 255.0, blue: 240.0 / 255.0)

    // Semantic
    static let destructive = Color(red: 164.0 / 255.0, green: 56.0 / 255.0, blue: 48.0 / 255.0)
    static let cornerRadius: CGFloat = 3

    static let surfaceNSColor = NSColor(srgbRed: 247.0 / 255.0, green: 249.0 / 255.0, blue: 245.0 / 255.0, alpha: 1.0)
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
                    RoundedRectangle(cornerRadius: 2)
                        .fill(isOn ? KastorTheme.accent : KastorTheme.cardSurface)
                        .frame(width: 15, height: 15)
                        .overlay(
                            RoundedRectangle(cornerRadius: 2)
                                .stroke(isOn ? KastorTheme.accent : KastorTheme.strongBorder, lineWidth: 1)
                        )
                    if isOn {
                        Image(systemName: "checkmark")
                            .font(.system(size: 9.5, weight: .bold))
                            .foregroundStyle(KastorTheme.accentInk)
                    }
                }
                Text(label)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(KastorTheme.ink)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

struct KastorPrimaryButtonStyle: ButtonStyle {
    var color: Color = KastorTheme.accent
    var isDisabled: Bool = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(KastorTheme.accentInk)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: KastorTheme.cornerRadius)
                    .fill(isDisabled ? color.opacity(0.42) : (configuration.isPressed ? color.opacity(0.84) : color))
            )
    }
}
