import AppKit
import Carbon.HIToolbox
import SwiftUI

struct PopoverView: View {
    static let maximumHeight: CGFloat = 460
    private static let width: CGFloat = 352
    private static let bannerHeight: CGFloat = 48
    private static let searchHeight: CGFloat = 44
    private static let footerHeight: CGFloat = 36
    private static let dividerHeight: CGFloat = 1

    let model: AppModel
    let maximumHeight: CGFloat
    let onResize: (CGSize) -> Void

    @FocusState private var searchFocused: Bool
    @State private var isSearching = false
    @State private var query = ""
    @State private var selectedID: UUID?

    private var lang: AppLanguage { model.language }

    var body: some View {
        let items = model.search(query)
        let size = contentSize(for: items.count, isSearching: isSearching)
        let chromeHeight = Self.chromeHeight(isSearching: isSearching)

        ScrollViewReader { scroll in
            VStack(spacing: 0) {
                headerBanner
                    .frame(height: Self.bannerHeight)

                history(items)
                    .frame(height: max(0, size.height - chromeHeight))

                if isSearching {
                    Rectangle()
                        .fill(KastorTheme.borderWarm)
                        .frame(height: Self.dividerHeight)
                    searchField
                        .frame(height: Self.searchHeight)
                }

                Rectangle()
                    .fill(KastorTheme.borderWarm)
                    .frame(height: Self.dividerHeight)

                footer(scroll: scroll)
                    .frame(height: Self.footerHeight)
            }
            .frame(width: size.width, height: size.height)
            .background(KastorTheme.canvasCream)
            .foregroundStyle(KastorTheme.textCharcoal)
            .id(model.themeMode)
            .preferredColorScheme(model.themeMode == .oledDark ? .dark : .light)
            .environment(\.layoutDirection, lang.isRightToLeft ? .rightToLeft : .leftToRight)
            .background {
                PopoverKeyMonitor { handleKey($0, scroll: scroll) }
                    .frame(width: 0, height: 0)
            }
            .onChange(of: size, initial: true) { onResize(size) }
            .onChange(of: model.popoverOpenCount, initial: true) {
                isSearching = false
                query = ""
                searchFocused = false
                select(model.entries.first?.id, scroll: scroll)
            }
            .onChange(of: query) {
                select(items.first?.id, scroll: scroll)
            }
            .onChange(of: items.map(\.id)) { oldIDs, newIDs in
                if let selectedID, newIDs.contains(selectedID) { return }
                let oldIndex = selectedID.flatMap { oldIDs.firstIndex(of: $0) } ?? 0
                let nextID = newIDs.isEmpty ? nil : newIDs[min(oldIndex, newIDs.count - 1)]
                select(nextID, scroll: scroll)
            }
        }
    }

    func contentSize(for itemCount: Int, isSearching: Bool = false) -> CGSize {
        let chrome = Self.chromeHeight(isSearching: isSearching)
        let listHeight = itemCount == 0
            ? 64
            : CGFloat(itemCount) * ItemRow.height + CGFloat(max(0, itemCount - 1)) * Self.dividerHeight
        let height = min(chrome + listHeight, max(chrome, maximumHeight))
        return CGSize(width: Self.width, height: height)
    }

    private static func chromeHeight(isSearching: Bool) -> CGFloat {
        bannerHeight + footerHeight + dividerHeight + (isSearching ? searchHeight + dividerHeight : 0)
    }

    private var headerBanner: some View {
        HStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Kastor")
                    .font(KastorTheme.font(size: 14.5, weight: .bold))
                    .foregroundStyle(KastorTheme.sageBarFg)
                Text(
                    (model.securityMode == .sensitive
                        ? L10n.string(.securitySensitive, lang)
                        : L10n.string(.securityNormal, lang)
                    ).uppercased()
                )
                .font(KastorTheme.mono(size: 9.5))
                .foregroundStyle(KastorTheme.sageBarSubtle)
            }

            Spacer(minLength: 12)

            Rectangle()
                .fill(KastorTheme.sageBarDivider)
                .frame(width: 1, height: 26)
                .padding(.horizontal, 12)

            VStack(alignment: .leading, spacing: 1) {
                Text("\(model.entries.count)")
                    .font(KastorTheme.font(size: 14.5, weight: .bold))
                    .monospacedDigit()
                    .foregroundStyle(KastorTheme.sageBarFg)
                Text(L10n.itemCount(model.entries.count, lang).uppercased())
                    .font(KastorTheme.mono(size: 9))
                    .foregroundStyle(KastorTheme.sageBarSubtle)
                    .lineLimit(1)
            }

            if model.pinnedCount > 0 {
                Rectangle()
                    .fill(KastorTheme.sageBarDivider)
                    .frame(width: 1, height: 26)
                    .padding(.horizontal, 12)

                VStack(alignment: .leading, spacing: 1) {
                    Text("\(model.pinnedCount)")
                        .font(KastorTheme.font(size: 14.5, weight: .bold))
                        .monospacedDigit()
                        .foregroundStyle(KastorTheme.sageBarFg)
                    Text(L10n.string(.pinnedLabel, lang).uppercased())
                        .font(KastorTheme.mono(size: 9))
                        .foregroundStyle(KastorTheme.sageBarSubtle)
                        .lineLimit(1)
                }
            }
        }
        .padding(.horizontal, 14)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(KastorTheme.sageBarBg)
    }

    private var searchField: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 11.5, weight: .medium))
                .foregroundStyle(KastorTheme.textMuted)
                .accessibilityHidden(true)

            TextField(L10n.string(.searchPlaceholder, lang), text: $query)
                .textFieldStyle(.plain)
                .font(KastorTheme.font(size: 12.5))
                .foregroundStyle(KastorTheme.textCharcoal)
                .focused($searchFocused)
                .onAppear { searchFocused = true }

            if !query.isEmpty {
                Button {
                    query = ""
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(KastorTheme.textMuted)
                        .frame(width: 18, height: 18)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 10)
        .frame(height: 30)
        .background(KastorTheme.cardIvory)
        .overlay(
            Rectangle()
                .stroke(KastorTheme.gridStrong, lineWidth: 1)
        )
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .background(KastorTheme.canvasCream)
    }

    @ViewBuilder
    private func history(_ items: [ClipboardItem]) -> some View {
        if items.isEmpty {
            Text(model.entries.isEmpty ? L10n.string(.historyEmpty, lang) : L10n.string(.searchEmpty, lang))
                .font(KastorTheme.font(size: 12.5))
                .foregroundStyle(KastorTheme.textMuted)
                .lineLimit(1)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(KastorTheme.canvasCream)
        } else {
            let firstUnpinnedID = items.first { !$0.isPinned }?.id
            let hasPinned = items.contains(where: \.isPinned)
            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                        if index > 0 {
                            Rectangle()
                                .fill(
                                    hasPinned && item.id == firstUnpinnedID
                                        ? KastorTheme.sageAccent.opacity(0.45)
                                        : KastorTheme.borderWarm
                                )
                                .frame(height: Self.dividerHeight)
                        }
                        ItemRow(
                            item: item,
                            isSelected: item.id == selectedID,
                            language: lang,
                            sessionID: model.popoverSessionID,
                            loadImageData: { model.loadImageData(for: item.id) },
                            copy: { model.copy(item) },
                            togglePin: { model.togglePin(item.id) },
                            remove: { model.remove(item.id) }
                        )
                        .id(item.id)
                    }
                }
            }
            .background(KastorTheme.canvasCream)
        }
    }

    private func footer(scroll: ScrollViewProxy) -> some View {
        HStack(spacing: 6) {
            Text(L10n.itemCount(model.entries.count, lang))
                .font(KastorTheme.mono(size: 11))
                .foregroundStyle(KastorTheme.textMuted)

            Spacer()

            HStack(spacing: 4) {
                Button {
                    toggleSearch(scroll: scroll)
                } label: {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(isSearching ? KastorTheme.sageAccentFg : KastorTheme.textCharcoal)
                        .frame(width: 24, height: 24)
                        .background(isSearching ? KastorTheme.sageAccent : Color.clear)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .help(L10n.string(.searchButton, lang))
                .accessibilityLabel(L10n.string(.searchButton, lang))

                Menu {
                    Button {
                        model.openSettings?(.general)
                    } label: {
                        Text(L10n.string(.settingsOpen, lang))
                    }
                    Button {
                        model.openSettings?(.delete)
                    } label: {
                        Text(L10n.string(.deleteHistoryMenu, lang))
                    }
                    Divider()
                    Button {
                        NSApp.terminate(nil)
                    } label: {
                        Text(L10n.string(.appQuit, lang))
                    }
                } label: {
                    Image(systemName: "slider.horizontal.3")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(KastorTheme.textCharcoal)
                        .frame(width: 24, height: 24)
                        .contentShape(Rectangle())
                        .accessibilityLabel(L10n.string(.historyOptions, lang))
                }
                .menuStyle(.borderlessButton)
                .menuIndicator(.hidden)
                .fixedSize()
            }
        }
        .padding(.horizontal, 14)
        .background(KastorTheme.canvasCream)
    }

    private func toggleSearch(scroll: ScrollViewProxy) {
        if isSearching {
            query = ""
            isSearching = false
            searchFocused = false
            select(model.entries.first?.id, scroll: scroll)
        } else {
            isSearching = true
            searchFocused = true
        }
    }

    private func select(_ id: UUID?, scroll: ScrollViewProxy) {
        selectedID = id
        if let id { scroll.scrollTo(id) }
    }

    private func moveSelection(by offset: Int, scroll: ScrollViewProxy) {
        let items = model.search(query)
        guard !items.isEmpty else { return }
        let index = items.firstIndex { $0.id == selectedID }
        let nextIndex = index.map { min(max($0 + offset, 0), items.count - 1) } ?? 0
        select(items[nextIndex].id, scroll: scroll)
    }

    private var selectedItem: ClipboardItem? {
        model.search(query).first { $0.id == selectedID }
    }

    private func handleKey(_ event: NSEvent, scroll: ScrollViewProxy) -> Bool {
        let modifiers = event.modifierFlags.intersection([.command, .control, .option, .shift])

        switch (Int(event.keyCode), modifiers) {
        case (kVK_ANSI_F, .command):
            if !event.isARepeat { toggleSearch(scroll: scroll) }
        case (kVK_ANSI_P, .command):
            if !event.isARepeat, let selectedItem { model.togglePin(selectedItem.id) }
        case (kVK_UpArrow, []):
            moveSelection(by: -1, scroll: scroll)
        case (kVK_DownArrow, []):
            moveSelection(by: 1, scroll: scroll)
        case (kVK_Return, []), (kVK_ANSI_KeypadEnter, []):
            if !event.isARepeat, let selectedItem { model.copy(selectedItem) }
        case (kVK_Escape, []):
            if !event.isARepeat {
                if isSearching {
                    query = ""
                    isSearching = false
                    searchFocused = false
                } else {
                    model.closePopover?()
                }
            }
        case (kVK_Delete, .command):
            if !event.isARepeat, let selectedItem { model.remove(selectedItem.id) }
        default:
            return false
        }
        return true
    }
}

private struct PopoverKeyMonitor: NSViewRepresentable {
    let handleKey: (NSEvent) -> Bool

    func makeNSView(context: Context) -> MonitorView { MonitorView() }

    func updateNSView(_ view: MonitorView, context: Context) {
        view.handleKey = handleKey
    }

    static func dismantleNSView(_ view: MonitorView, coordinator: ()) {
        view.stopMonitoring()
        view.handleKey = nil
    }

    final class MonitorView: NSView {
        var handleKey: ((NSEvent) -> Bool)?
        private var monitor: Any?

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            stopMonitoring()
            guard window != nil else { return }

            monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
                guard let self, let window, window.isKeyWindow, event.window === window else { return event }
                if let editor = window.firstResponder as? NSTextView, editor.hasMarkedText() { return event }
                return handleKey?(event) == true ? nil : event
            }
        }

        func stopMonitoring() {
            guard let monitor else { return }
            NSEvent.removeMonitor(monitor)
            self.monitor = nil
        }
    }
}
