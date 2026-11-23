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
                .frame(width: 192)

            Rectangle()
                .fill(KastorTheme.borderWarm)
                .frame(width: 1)

            mainPane
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(width: 680, height: 500)
        .background(KastorTheme.canvasCream)
        .foregroundStyle(KastorTheme.textCharcoal)
        .tint(KastorTheme.sageAccent)
        .id(model.themeMode)
        .preferredColorScheme(model.themeMode == .oledDark ? .dark : .light)
        .environment(\.layoutDirection, lang.isRightToLeft ? .rightToLeft : .leftToRight)
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            launchAtLogin = LoginItemService.isEnabled
            if launchAtLogin { loginMessageKey = nil }
        }
        .onChange(of: model.selectedSettingsTab) {
            deleteFeedback = nil
        }
    }

    // MARK: - Swiss Editorial Sidebar
    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 0) {
            Color.clear.frame(height: 38)

            Rectangle()
                .fill(KastorTheme.borderWarm)
                .frame(height: 1)
                .padding(.horizontal, 16)

            VStack(spacing: 0) {
                sidebarTabButton(
                    title: L10n.string(.tabGeneral, lang),
                    systemImage: "slider.horizontal.3",
                    tab: .general
                )

                Rectangle()
                    .fill(KastorTheme.borderWarm)
                    .frame(height: 1)
                    .padding(.horizontal, 16)

                sidebarTabButton(
                    title: L10n.string(.tabDelete, lang),
                    systemImage: "trash",
                    tab: .delete
                )

                Rectangle()
                    .fill(KastorTheme.borderWarm)
                    .frame(height: 1)
                    .padding(.horizontal, 16)
            }

            Spacer()

            VStack(alignment: .leading, spacing: 6) {
                Rectangle()
                    .fill(KastorTheme.borderWarm)
                    .frame(height: 1)
                    .padding(.bottom, 6)

                HStack(spacing: 7) {
                    Image(systemName: "doc.on.clipboard")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(KastorTheme.sageAccent)
                    Text("Kastor")
                        .font(KastorTheme.font(size: 14, weight: .bold))
                        .foregroundStyle(KastorTheme.textCharcoal)
                }

                Text(
                    model.securityMode == .sensitive
                        ? L10n.string(.securitySensitive, lang)
                        : L10n.string(.securityNormal, lang)
                )
                .font(KastorTheme.mono(size: 11))
                .foregroundStyle(KastorTheme.textMuted)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 18)
        }
        .background(KastorTheme.canvasCream)
    }

    private func sidebarTabButton(title: String, systemImage: String, tab: SettingsTab) -> some View {
        let isActive = model.selectedSettingsTab == tab
        return Button {
            model.selectedSettingsTab = tab
        } label: {
            HStack(spacing: 10) {
                Text(title)
                    .font(KastorTheme.font(size: 15.5, weight: .bold))
                    .foregroundStyle(isActive ? KastorTheme.sageAccentFg : KastorTheme.textCharcoal)
                Spacer()
                Image(systemName: systemImage)
                    .font(.system(size: 12.5))
                    .foregroundStyle(isActive ? KastorTheme.sageAccentFg : KastorTheme.textMuted)
            }
            .padding(.horizontal, 12)
            .frame(height: 40)
            .background(isActive ? KastorTheme.sageAccent : Color.clear)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 16)
        .padding(.vertical, 4)
    }

    // MARK: - Main Content Pane
    private var mainPane: some View {
        VStack(alignment: .leading, spacing: 0) {
            Color.clear.frame(height: 38)

            Rectangle()
                .fill(KastorTheme.borderWarm)
                .frame(height: 1)
                .padding(.horizontal, 24)

            HStack {
                Text(model.selectedSettingsTab == .general ? L10n.string(.tabGeneral, lang) : L10n.string(.tabDelete, lang))
                    .font(KastorTheme.font(size: 18, weight: .bold))
                    .foregroundStyle(KastorTheme.textCharcoal)
                Spacer()
            }
            .padding(.horizontal, 24)
            .padding(.top, 14)
            .padding(.bottom, 12)

            ScrollView {
                if model.selectedSettingsTab == .general {
                    generalTab
                } else {
                    deleteTab
                }
            }
        }
        .background(KastorTheme.canvasCream)
    }

    // MARK: - General Tab
    private var generalTab: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Sentor-style Sage Stats Strip
            HStack(spacing: 0) {
                statBlock(
                    value: "\(model.entries.count)",
                    label: L10n.itemCount(model.entries.count, lang).uppercased()
                )

                statsDivider

                statBlock(
                    value: "\(model.pinnedCount)",
                    label: L10n.string(.pinnedLabel, lang).uppercased()
                )

                statsDivider

                VStack(alignment: .leading, spacing: 3) {
                    Text(
                        model.securityMode == .sensitive
                            ? L10n.string(.securitySensitive, lang)
                            : L10n.string(.securityNormal, lang)
                    )
                    .font(KastorTheme.font(size: 14, weight: .bold))
                    .foregroundStyle(KastorTheme.sageBarFg)
                    .lineLimit(1)

                    Text(L10n.string(.settingsSecurity, lang).uppercased())
                        .font(KastorTheme.mono(size: 10))
                        .foregroundStyle(KastorTheme.sageBarSubtle)
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 18)
            }
            .frame(height: 76)
            .background(KastorTheme.sageBarBg)
            .padding(.bottom, 14)

            rowDivider

            // Appearance / Theme Mode Row (Sentor segmented picker)
            settingsRow(label: L10n.string(.settingsAppearance, lang)) {
                Picker(
                    "",
                    selection: Binding(
                        get: { model.themeMode },
                        set: { model.setThemeMode($0) }
                    )
                ) {
                    ForEach(AppThemeMode.allCases) { mode in
                        Text(L10n.themeName(mode, lang)).tag(mode)
                    }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .frame(width: 220)
            }

            rowDivider

            // Language Row
            settingsRow(label: L10n.string(.settingsLanguage, lang)) {
                borderedPicker(
                    selection: Binding(
                        get: { model.language },
                        set: { model.setLanguage($0) }
                    )
                ) {
                    ForEach(AppLanguage.allCases) { option in
                        Text(option.displayName).tag(option)
                    }
                }
            }

            rowDivider

            // Security Switch Row (Normal left — Sensitive right)
            HStack(spacing: 12) {
                HStack(spacing: 6) {
                    Text(L10n.string(.settingsSecurity, lang))
                        .font(KastorTheme.font(size: 13.5, weight: .bold))
                        .foregroundStyle(KastorTheme.textCharcoal)
                    InfoTipButton(text: L10n.string(.securityInfo, lang), themeMode: model.themeMode)
                }

                Spacer()

                HStack(spacing: 8) {
                    Text(L10n.string(.securityNormal, lang))
                        .font(KastorTheme.font(size: 12.5, weight: model.securityMode == .normal ? .bold : .regular))
                        .foregroundStyle(model.securityMode == .normal ? KastorTheme.textCharcoal : KastorTheme.textMuted)

                    Toggle("", isOn: Binding(
                        get: { model.securityMode == .sensitive },
                        set: { model.setSecurityMode($0 ? .sensitive : .normal) }
                    ))
                    .toggleStyle(.switch)
                    .labelsHidden()
                    .tint(KastorTheme.sageAccent)

                    Text(L10n.string(.securitySensitive, lang))
                        .font(KastorTheme.font(size: 12.5, weight: model.securityMode == .sensitive ? .bold : .regular))
                        .foregroundStyle(model.securityMode == .sensitive ? KastorTheme.textCharcoal : KastorTheme.textMuted)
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
                    )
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
                        .font(KastorTheme.font(size: 11.5))
                        .foregroundStyle(KastorTheme.textMuted)
                        .padding(.leading, 24)
                }
            }
            .padding(.vertical, 14)
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 20)
    }

    // MARK: - Delete Tab
    private var deleteTab: some View {
        let matchingCount = model.countForDelete(selectedRange)

        return VStack(alignment: .leading, spacing: 0) {
            // Sentor-style Sage Stats Strip for Deletion Preview
            HStack(spacing: 0) {
                statBlock(
                    value: "\(matchingCount)",
                    label: L10n.itemCount(matchingCount, lang).uppercased()
                )

                statsDivider

                statBlock(
                    value: "\(model.pinnedCount)",
                    label: L10n.string(.pinnedLabel, lang).uppercased()
                )

                statsDivider

                VStack(alignment: .leading, spacing: 3) {
                    Text(rangeLabel(selectedRange))
                        .font(KastorTheme.font(size: 14, weight: .bold))
                        .foregroundStyle(KastorTheme.sageBarFg)
                        .lineLimit(1)
                    Text(L10n.string(.deleteRangeHeader, lang).uppercased())
                        .font(KastorTheme.mono(size: 10))
                        .foregroundStyle(KastorTheme.sageBarSubtle)
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 18)
            }
            .frame(height: 76)
            .background(KastorTheme.sageBarBg)
            .padding(.bottom, 14)

            rowDivider

            // 24h Auto Delete Row
            HStack(spacing: 8) {
                KastorCheckbox(
                    label: L10n.string(.settingsAutoDelete24h, lang),
                    isOn: Binding(
                        get: { model.autoDelete24Hours },
                        set: { model.setAutoDelete24Hours($0) }
                    )
                )
                InfoTipButton(text: L10n.string(.autoDelete24hInfo, lang), themeMode: model.themeMode)
                Spacer()
            }
            .padding(.vertical, 12)

            rowDivider

            // Range Header
            Text(L10n.string(.deleteRangeHeader, lang).uppercased())
                .font(KastorTheme.mono(size: 11))
                .foregroundStyle(KastorTheme.textMuted)
                .padding(.top, 14)
                .padding(.bottom, 8)

            // Range Options List (sharp Swiss bordered table)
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
                                Rectangle()
                                    .fill(isSelected ? KastorTheme.sageAccent : KastorTheme.cardIvory)
                                    .frame(width: 16, height: 16)
                                    .overlay(
                                        Rectangle()
                                            .stroke(isSelected ? KastorTheme.sageAccent : KastorTheme.gridStrong, lineWidth: 1.2)
                                    )
                                if isSelected {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 10, weight: .bold))
                                        .foregroundStyle(KastorTheme.sageAccentFg)
                                }
                            }

                            Text(rangeLabel(range))
                                .font(KastorTheme.font(size: 13.5, weight: isSelected ? .bold : .regular))
                                .foregroundStyle(KastorTheme.textCharcoal)

                            Spacer()

                            Text(L10n.itemCount(count, lang))
                                .font(KastorTheme.mono(size: 11.5))
                                .foregroundStyle(KastorTheme.textMuted)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                        .background(isSelected ? KastorTheme.surfaceLinen : KastorTheme.cardIvory)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .overlay(
                Rectangle()
                    .stroke(KastorTheme.borderWarm, lineWidth: 1)
            )

            Text(L10n.string(.deletePinnedNote, lang))
                .font(KastorTheme.font(size: 11.5))
                .foregroundStyle(KastorTheme.textMuted)
                .padding(.top, 8)

            rowDivider
                .padding(.top, 14)

            // Bottom Action Bar
            HStack(spacing: 12) {
                if let deleteFeedback {
                    Text(deleteFeedback)
                        .font(KastorTheme.font(size: 12, weight: .bold))
                        .foregroundStyle(KastorTheme.sageAccent)
                } else if matchingCount == 0 {
                    Text(L10n.string(.deleteEmptyHint, lang))
                        .font(KastorTheme.font(size: 12))
                        .foregroundStyle(KastorTheme.textMuted)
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
                .buttonStyle(
                    KastorActionButtonStyle(
                        bg: KastorTheme.deleteRoseBg,
                        fg: KastorTheme.deleteRoseFg,
                        border: KastorTheme.deleteRoseFg.opacity(0.35),
                        isDisabled: matchingCount == 0
                    )
                )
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

    // MARK: - Helpers
    private func statBlock(value: String, label: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(value)
                .font(KastorTheme.font(size: 24, weight: .bold))
                .monospacedDigit()
                .foregroundStyle(KastorTheme.sageBarFg)
                .lineLimit(1)
            Text(label)
                .font(KastorTheme.mono(size: 10))
                .foregroundStyle(KastorTheme.sageBarSubtle)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 18)
    }

    private var statsDivider: some View {
        Rectangle()
            .fill(KastorTheme.sageBarDivider)
            .frame(width: 1, height: 42)
    }

    private func settingsRow<Content: View>(label: String, @ViewBuilder content: () -> Content) -> some View {
        HStack(spacing: 12) {
            Text(label)
                .font(KastorTheme.font(size: 13.5, weight: .bold))
                .foregroundStyle(KastorTheme.textCharcoal)
            Spacer()
            content()
        }
        .padding(.vertical, 12)
    }

    private func borderedPicker<SelectionValue: Hashable, Content: View>(
        selection: Binding<SelectionValue>,
        @ViewBuilder content: () -> Content
    ) -> some View {
        Picker("", selection: selection) {
            content()
        }
        .pickerStyle(.menu)
        .labelsHidden()
        .font(KastorTheme.font(size: 12.5, weight: .semibold))
        .frame(minWidth: 160, alignment: .leading)
        .padding(.horizontal, 10)
        .frame(height: 32)
        .background(KastorTheme.cardIvory)
        .overlay(
            Rectangle()
                .stroke(KastorTheme.gridStrong, lineWidth: 1)
        )
    }

    private var rowDivider: some View {
        Rectangle()
            .fill(KastorTheme.borderWarm)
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
    let themeMode: AppThemeMode

    @State private var isPresented = false
    @State private var isHovered = false

    var body: some View {
        Button {
            isPresented.toggle()
        } label: {
            Image(systemName: "info.circle")
                .font(.system(size: 12.5))
                .foregroundStyle(isHovered || isPresented ? KastorTheme.sageAccent : KastorTheme.textMuted)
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
                .font(KastorTheme.font(size: 12))
                .foregroundStyle(KastorTheme.textCharcoal)
                .fixedSize(horizontal: false, vertical: true)
                .frame(width: 280, alignment: .leading)
                .padding(12)
                .background(KastorTheme.canvasCream)
                .preferredColorScheme(themeMode == .oledDark ? .dark : .light)
        }
    }
}
