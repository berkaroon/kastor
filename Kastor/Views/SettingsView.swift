import AppKit
import KeyboardShortcuts
import SwiftUI

struct SettingsView: View {
    @Environment(AppModel.self) private var model

    @State private var launchAtLogin = LoginItemService.isEnabled
    @State private var loginMessageKey: L10nKey?
    @State private var selectedRange: DeleteRange = .today
    @State private var confirmingDelete = false
    @State private var deleteFeedback: String?

    private var lang: AppLanguage { model.language }

    var body: some View {
        HStack(spacing: 0) {
            sidebar
                .frame(width: 184)

            Rectangle()
                .fill(KastorTheme.divider)
                .frame(width: 1)

            mainPane
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(width: 660, height: 470)
        .background(KastorTheme.surface)
        .foregroundStyle(KastorTheme.ink)
        .tint(KastorTheme.accent)
        .preferredColorScheme(.light)
        .environment(\.layoutDirection, lang.isRightToLeft ? .rightToLeft : .leftToRight)
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            launchAtLogin = LoginItemService.isEnabled
            if launchAtLogin { loginMessageKey = nil }
        }
        .onChange(of: model.selectedSettingsTab) {
            deleteFeedback = nil
        }
    }

    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(spacing: 0) {
                sidebarTabButton(
                    title: L10n.string(.tabGeneral, lang),
                    systemImage: "slider.horizontal.3",
                    tab: .general
                )

                Rectangle()
                    .fill(KastorTheme.divider)
                    .frame(height: 1)
                    .padding(.vertical, 4)

                sidebarTabButton(
                    title: L10n.string(.tabDelete, lang),
                    systemImage: "trash",
                    tab: .delete
                )

                Rectangle()
                    .fill(KastorTheme.divider)
                    .frame(height: 1)
                    .padding(.top, 4)
            }
            .padding(.horizontal, 12)
            .padding(.top, 36)

            Spacer()

            VStack(alignment: .leading, spacing: 6) {
                Rectangle()
                    .fill(KastorTheme.divider)
                    .frame(height: 1)
                    .padding(.bottom, 6)

                HStack(spacing: 6) {
                    Image(systemName: "doc.on.clipboard")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(KastorTheme.accent)
                    Text("Kastor")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(KastorTheme.ink)
                }

                Text(
                    model.securityMode == .sensitive
                        ? L10n.string(.securitySensitive, lang)
                        : L10n.string(.securityNormal, lang)
                )
                .font(.system(size: 11, weight: .medium, design: .monospaced))
                .foregroundStyle(KastorTheme.secondaryInk)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 18)
        }
        .background(KastorTheme.surface)
    }

    private func sidebarTabButton(title: String, systemImage: String, tab: SettingsTab) -> some View {
        let isActive = model.selectedSettingsTab == tab
        return Button {
            model.selectedSettingsTab = tab
        } label: {
            HStack {
                Text(title)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(isActive ? KastorTheme.accentInk : KastorTheme.ink)
                Spacer()
                Image(systemName: systemImage)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(isActive ? KastorTheme.accentInk : KastorTheme.secondaryInk)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: KastorTheme.cornerRadius)
                    .fill(isActive ? KastorTheme.accent : Color.clear)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var mainPane: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(model.selectedSettingsTab == .general ? L10n.string(.tabGeneral, lang) : L10n.string(.tabDelete, lang))
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(KastorTheme.ink)
                Spacer()
            }
            .padding(.horizontal, 24)
            .padding(.top, 38)
            .padding(.bottom, 12)

            Rectangle()
                .fill(KastorTheme.divider)
                .frame(height: 1)
                .padding(.horizontal, 24)

            ScrollView {
                if model.selectedSettingsTab == .general {
                    generalTab
                } else {
                    deleteTab
                }
            }
        }
        .background(KastorTheme.surface)
    }

    private var generalTab: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Signature Dark Forest Summary Banner
            HStack(spacing: 0) {
                statBlock(
                    value: "\(model.entries.count)",
                    label: L10n.itemCount(model.entries.count, lang).uppercased()
                )

                Rectangle()
                    .fill(KastorTheme.forestBannerDivider)
                    .frame(width: 1, height: 32)
                    .padding(.horizontal, 18)

                statBlock(
                    value: "\(model.pinnedCount)",
                    label: L10n.string(.pinnedLabel, lang).uppercased()
                )

                Rectangle()
                    .fill(KastorTheme.forestBannerDivider)
                    .frame(width: 1, height: 32)
                    .padding(.horizontal, 18)

                VStack(alignment: .leading, spacing: 3) {
                    Text(
                        model.securityMode == .sensitive
                            ? L10n.string(.securitySensitive, lang)
                            : L10n.string(.securityNormal, lang)
                    )
                    .font(.system(size: 13.5, weight: .bold))
                    .foregroundStyle(KastorTheme.forestBannerInk)
                    Text(L10n.string(.settingsSecurity, lang).uppercased())
                        .font(.system(size: 9.5, weight: .semibold))
                        .tracking(0.6)
                        .foregroundStyle(KastorTheme.forestBannerMuted)
                }

                Spacer()
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
            .background(KastorTheme.forestBanner, in: RoundedRectangle(cornerRadius: 2))
            .padding(.top, 16)
            .padding(.bottom, 12)

            // Language Row
            settingsRow(label: L10n.string(.settingsLanguage, lang)) {
                borderedPicker(
                    selection: Binding(
                        get: { model.language },
                        set: { model.setLanguage($0) }
                    ),
                    displayText: model.language.displayName
                ) {
                    ForEach(AppLanguage.allCases) { option in
                        Text(option.displayName).tag(option)
                    }
                }
            }

            rowDivider

            // Security Switch Row (Normal left — Sensitive right)
            HStack(spacing: 12) {
                HStack(spacing: 5) {
                    Text(L10n.string(.settingsSecurity, lang))
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(KastorTheme.ink)
                    InfoTipButton(text: L10n.string(.securityInfo, lang))
                }

                Spacer()

                HStack(spacing: 8) {
                    Text(L10n.string(.securityNormal, lang))
                        .font(.system(size: 12.5, weight: model.securityMode == .normal ? .bold : .regular))
                        .foregroundStyle(model.securityMode == .normal ? KastorTheme.ink : KastorTheme.secondaryInk)

                    Toggle("", isOn: Binding(
                        get: { model.securityMode == .sensitive },
                        set: { model.setSecurityMode($0 ? .sensitive : .normal) }
                    ))
                    .toggleStyle(.switch)
                    .labelsHidden()
                    .tint(KastorTheme.accent)

                    Text(L10n.string(.securitySensitive, lang))
                        .font(.system(size: 12.5, weight: model.securityMode == .sensitive ? .bold : .regular))
                        .foregroundStyle(model.securityMode == .sensitive ? KastorTheme.ink : KastorTheme.secondaryInk)
                }
            }
            .padding(.vertical, 12)

            rowDivider

            // History Size Row
            settingsRow(label: L10n.string(.settingsLimit, lang)) {
                borderedPicker(
                    selection: Binding(
                        get: { model.historySize },
                        set: { model.setHistorySize($0) }
                    ),
                    displayText: model.historySize.formatted()
                ) {
                    ForEach(AppModel.historySizes, id: \.self) { size in
                        Text(size.formatted()).tag(size)
                    }
                }
            }

            rowDivider

            // Shortcut Row
            settingsRow(label: L10n.string(.settingsShortcut, lang)) {
                KeyboardShortcuts.Recorder(for: .togglePopover)
            }

            rowDivider

            // Launch at Login Checkbox Row
            VStack(alignment: .leading, spacing: 6) {
                KastorCheckbox(
                    label: L10n.string(.settingsLogin, lang),
                    isOn: Binding(
                        get: { launchAtLogin },
                        set: { updateLaunchAtLogin($0) }
                    )
                )
                if let loginMessageKey {
                    Text(L10n.string(loginMessageKey, lang))
                        .font(.system(size: 11.5))
                        .foregroundStyle(KastorTheme.secondaryInk)
                        .padding(.leading, 23)
                }
            }
            .padding(.vertical, 14)
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 20)
    }

    private var deleteTab: some View {
        let matchingCount = model.countForDelete(selectedRange)

        return VStack(alignment: .leading, spacing: 0) {
            // Signature Dark Forest Banner for Deletion Preview
            HStack(spacing: 0) {
                statBlock(
                    value: "\(matchingCount)",
                    label: L10n.itemCount(matchingCount, lang).uppercased()
                )

                Rectangle()
                    .fill(KastorTheme.forestBannerDivider)
                    .frame(width: 1, height: 32)
                    .padding(.horizontal, 18)

                statBlock(
                    value: "\(model.pinnedCount)",
                    label: L10n.string(.pinnedLabel, lang).uppercased()
                )

                Rectangle()
                    .fill(KastorTheme.forestBannerDivider)
                    .frame(width: 1, height: 32)
                    .padding(.horizontal, 18)

                VStack(alignment: .leading, spacing: 3) {
                    Text(rangeLabel(selectedRange))
                        .font(.system(size: 13.5, weight: .bold))
                        .foregroundStyle(KastorTheme.forestBannerInk)
                    Text(L10n.string(.deleteRangeHeader, lang).uppercased())
                        .font(.system(size: 9.5, weight: .semibold))
                        .tracking(0.6)
                        .foregroundStyle(KastorTheme.forestBannerMuted)
                }

                Spacer()
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
            .background(KastorTheme.forestBanner, in: RoundedRectangle(cornerRadius: 2))
            .padding(.top, 16)
            .padding(.bottom, 12)

            // 24h Auto Delete Row
            HStack(spacing: 8) {
                KastorCheckbox(
                    label: L10n.string(.settingsAutoDelete24h, lang),
                    isOn: Binding(
                        get: { model.autoDelete24Hours },
                        set: { model.setAutoDelete24Hours($0) }
                    )
                )
                InfoTipButton(text: L10n.string(.autoDelete24hInfo, lang))
                Spacer()
            }
            .padding(.vertical, 12)

            rowDivider

            // Range Header
            Text(L10n.string(.deleteRangeHeader, lang).uppercased())
                .font(.system(size: 10.5, weight: .semibold))
                .tracking(0.7)
                .foregroundStyle(KastorTheme.secondaryInk)
                .padding(.top, 14)
                .padding(.bottom, 8)

            // Range Options List
            VStack(spacing: 0) {
                ForEach(Array(DeleteRange.allCases.enumerated()), id: \.element.id) { index, range in
                    let count = model.countForDelete(range)
                    let isSelected = selectedRange == range

                    if index > 0 {
                        rowDivider
                    }

                    Button {
                        selectedRange = range
                        deleteFeedback = nil
                    } label: {
                        HStack(spacing: 10) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 2)
                                    .fill(isSelected ? KastorTheme.accent : KastorTheme.cardSurface)
                                    .frame(width: 15, height: 15)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 2)
                                            .stroke(isSelected ? KastorTheme.accent : KastorTheme.strongBorder, lineWidth: 1)
                                    )
                                if isSelected {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 9.5, weight: .bold))
                                        .foregroundStyle(KastorTheme.accentInk)
                                }
                            }

                            Text(rangeLabel(range))
                                .font(.system(size: 13, weight: isSelected ? .bold : .medium))
                                .foregroundStyle(KastorTheme.ink)

                            Spacer()

                            Text(L10n.itemCount(count, lang))
                                .font(.system(size: 11.5, weight: .medium, design: .monospaced))
                                .foregroundStyle(KastorTheme.secondaryInk)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 10)
                        .background(isSelected ? KastorTheme.selectedFill : Color.clear)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .overlay(
                RoundedRectangle(cornerRadius: 2)
                    .stroke(KastorTheme.divider, lineWidth: 1)
            )

            Text(L10n.string(.deletePinnedNote, lang))
                .font(.system(size: 11.5))
                .foregroundStyle(KastorTheme.secondaryInk)
                .padding(.top, 8)

            rowDivider
                .padding(.top, 14)

            // Bottom Action Bar
            HStack(spacing: 12) {
                if let deleteFeedback {
                    Text(deleteFeedback)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(KastorTheme.accent)
                } else if matchingCount == 0 {
                    Text(L10n.string(.deleteEmptyHint, lang))
                        .font(.system(size: 12))
                        .foregroundStyle(KastorTheme.secondaryInk)
                }

                Spacer()

                Button {
                    confirmingDelete = true
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "arrow.right")
                            .font(.system(size: 11.5, weight: .bold))
                        Text(L10n.string(.deleteButton, lang))
                    }
                }
                .buttonStyle(KastorPrimaryButtonStyle(color: KastorTheme.destructive, isDisabled: matchingCount == 0))
                .disabled(matchingCount == 0)
            }
            .padding(.top, 14)
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 20)
        .alert(L10n.string(.deleteConfirmTitle, lang), isPresented: $confirmingDelete) {
            Button(L10n.string(.deleteAction, lang), role: .destructive) {
                let removed = model.deleteHistory(range: selectedRange)
                deleteFeedback = L10n.deleteDoneFeedback(removed, lang)
            }
            Button(L10n.string(.cancel, lang), role: .cancel) {}
        } message: {
            Text(L10n.deleteConfirmMessage(matchingCount, lang))
        }
    }

    private func statBlock(value: String, label: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value)
                .font(.system(size: 20, weight: .bold).monospacedDigit())
                .foregroundStyle(KastorTheme.forestBannerInk)
            Text(label)
                .font(.system(size: 9.5, weight: .semibold))
                .tracking(0.6)
                .foregroundStyle(KastorTheme.forestBannerMuted)
        }
    }

    private func settingsRow<Content: View>(label: String, @ViewBuilder content: () -> Content) -> some View {
        HStack(spacing: 12) {
            Text(label)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(KastorTheme.ink)
            Spacer()
            content()
        }
        .padding(.vertical, 12)
    }

    private func borderedPicker<SelectionValue: Hashable, Content: View>(
        selection: Binding<SelectionValue>,
        displayText: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        Picker("", selection: selection) {
            content()
        }
        .pickerStyle(.menu)
        .labelsHidden()
        .frame(minWidth: 148, alignment: .leading)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(KastorTheme.cardSurface, in: RoundedRectangle(cornerRadius: 2))
        .overlay(
            RoundedRectangle(cornerRadius: 2)
                .stroke(KastorTheme.strongBorder, lineWidth: 1)
        )
    }

    private var rowDivider: some View {
        Rectangle()
            .fill(KastorTheme.divider)
            .frame(height: 1)
    }

    private func rangeLabel(_ range: DeleteRange) -> String {
        switch range {
        case .today: return L10n.string(.rangeToday, lang)
        case .yesterday: return L10n.string(.rangeYesterday, lang)
        case .lastWeek: return L10n.string(.rangeLastWeek, lang)
        case .allTime: return L10n.string(.rangeAllTime, lang)
        }
    }

    private func updateLaunchAtLogin(_ enabled: Bool) {
        do {
            try LoginItemService.set(enabled)
            launchAtLogin = LoginItemService.isEnabled
            loginMessageKey = enabled && !launchAtLogin ? .settingsLoginApproval : nil
        } catch {
            launchAtLogin = LoginItemService.isEnabled
            loginMessageKey = .settingsLoginError
        }
    }
}

private struct InfoTipButton: View {
    let text: String

    @State private var isPresented = false
    @State private var isHovered = false

    var body: some View {
        Button {
            isPresented.toggle()
        } label: {
            Image(systemName: "info.circle")
                .font(.system(size: 12.5))
                .foregroundStyle(isHovered || isPresented ? KastorTheme.accent : KastorTheme.secondaryInk)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .help(text)
        .onHover { hovering in
            isHovered = hovering
            isPresented = hovering
        }
        .popover(isPresented: $isPresented, arrowEdge: .trailing) {
            Text(text)
                .font(.system(size: 12))
                .foregroundStyle(KastorTheme.ink)
                .fixedSize(horizontal: false, vertical: true)
                .frame(width: 280, alignment: .leading)
                .padding(12)
                .background(KastorTheme.surface)
                .preferredColorScheme(.light)
        }
    }
}
