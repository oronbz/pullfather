import SwiftUI

struct PanelSection<Row: Identifiable, RowView: View>: View {
    let title: String
    let caption: String?
    let emptyText: String
    var emptyIllustration: ImageResource?
    let rows: [Row]?
    @ViewBuilder let row: (Row) -> RowView

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                SectionLabel(title: title)
                Spacer()
                if let caption {
                    Text(caption)
                        .font(.system(size: 11.5))
                        .foregroundStyle(Palette.textMuted)
                }
            }
            .padding(.horizontal, 10)
            if let rows {
                if rows.isEmpty {
                    if let emptyIllustration {
                        VStack(spacing: 10) {
                            Image(emptyIllustration)
                                .resizable()
                                .frame(width: 80, height: 80)
                                .accessibilityHidden(true)
                            emptyLabel
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                    } else {
                        emptyLabel
                            .padding(.vertical, 6)
                    }
                } else {
                    VStack(spacing: 2) {
                        ForEach(rows, content: row)
                    }
                }
            }
        }
    }

    private var emptyLabel: some View {
        Text(emptyText)
            .font(.system(size: 13))
            .foregroundStyle(Palette.textSecondary)
            .padding(.horizontal, 10)
    }
}

/// A clickable panel row. `leading` and `trailing` sit outside the row's button, so their own `.help` shows: a `.help` inside a button's label never wins over the button's.
struct PanelRow<Leading: View, Content: View, Trailing: View>: View {
    let help: String
    let isHighlighted: Bool
    let onHover: (Bool) -> Void
    let action: () -> Void
    @ViewBuilder let leading: Leading
    @ViewBuilder let content: Content
    @ViewBuilder let trailing: Trailing

    var body: some View {
        HStack(spacing: 10) {
            leading
            Button(action: action) {
                HStack(spacing: 10) {
                    content
                }
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .help(help)
            trailing
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .contentShape(.rect)
        .onTapGesture(perform: action)
        .background(isHighlighted ? Palette.rowHighlight : .clear, in: .rect(cornerRadius: Noir.rowRadius))
        .onHover(perform: onHover)
    }
}

extension PanelRow where Leading == EmptyView, Trailing == EmptyView {
    init(help: String, isHighlighted: Bool, onHover: @escaping (Bool) -> Void, action: @escaping () -> Void, @ViewBuilder content: () -> Content) {
        self.init(help: help, isHighlighted: isHighlighted, onHover: onHover, action: action, leading: { EmptyView() }, content: content, trailing: { EmptyView() })
    }
}

struct PullRequestRow<Leading: View, Content: View, Trailing: View, MenuItems: View>: View {
    let id: PanelRowID
    let pullRequest: any ListedPullRequest
    @Binding var selection: PanelRowID?
    let actions: PanelActions
    @ViewBuilder let leading: Leading
    @ViewBuilder let content: Content
    @ViewBuilder let trailing: Trailing
    @ViewBuilder let menuItems: MenuItems

    var body: some View {
        PanelRow(help: pullRequest.title, isHighlighted: selection == id, onHover: pointerMoved, action: { actions.openPullRequest(pullRequest.url) }) {
            leading
        } content: {
            content
        } trailing: {
            trailing
        }
        .id(id)
        .contextMenu {
            Button("Copy branch name") { actions.copyBranchName(pullRequest.branch) }
            Button("Copy link") { actions.copyLink(pullRequest.url) }
            Button("Open repository") { actions.openRepository(pullRequest.repositoryURL) }
            menuItems
        }
    }

    private func pointerMoved(isInside: Bool) {
        let pointerEvents: [NSEvent.EventType] = [.mouseMoved, .mouseEntered, .mouseExited, .scrollWheel]
        guard let type = NSApp.currentEvent?.type, pointerEvents.contains(type) else { return }
        if isInside {
            selection = id
        } else if selection == id {
            selection = nil
        }
    }
}

extension PullRequestRow where Leading == EmptyView, MenuItems == EmptyView {
    init(id: PanelRowID, pullRequest: any ListedPullRequest, selection: Binding<PanelRowID?>, actions: PanelActions, @ViewBuilder content: () -> Content, @ViewBuilder trailing: () -> Trailing) {
        self.init(id: id, pullRequest: pullRequest, selection: selection, actions: actions, leading: { EmptyView() }, content: content, trailing: trailing, menuItems: { EmptyView() })
    }
}

struct RowText: View {
    let title: String
    let metadata: String
    var lineChanges: LineChanges?
    var time: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(title)
                .font(.system(size: 13))
                .foregroundStyle(Palette.textPrimary)
            ViewThatFits(in: .horizontal) {
                if let lineChanges {
                    metadataText(lineChanges: lineChanges)
                        .accessibilityLabel([metadata, "\(lineChanges.additions) lines added, \(lineChanges.deletions) removed", time].compactMap(\.self).joined(separator: ", "))
                }
                metadataText(lineChanges: nil)
            }
            .font(.system(size: 11.5))
            .monospacedDigit()
            .foregroundStyle(Palette.textSecondary)
        }
        .lineLimit(1)
    }

    private func metadataText(lineChanges: LineChanges?) -> Text {
        var text = Text(metadata)
        if let lineChanges {
            text = Text("\(text) · \(Text(lineChanges.addedText).foregroundStyle(Palette.additions)) \(Text(lineChanges.removedText).foregroundStyle(Palette.deletions))")
        }
        if let time {
            text = Text("\(text) · \(Text(time).foregroundStyle(Palette.textMuted))")
        }
        return text
    }
}
