import SwiftUI

struct FamilySection: View {
    let rows: [FamilyRow]?
    let showsChecks: Bool
    @Binding var selection: PanelRowID?
    let actions: PanelActions

    var body: some View {
        PanelSection(
            title: "Family",
            caption: "Your pull requests",
            emptyText: "No family business today.",
            rows: rows
        ) { row in
            PullRequestRow(id: .family(row.id), pullRequest: row, selection: $selection, actions: actions) {
                RowText(title: row.title) {
                    PullRequestMetadata(pullRequest: row, time: row.lastActivity)
                }
                Spacer(minLength: 8)
                if row.isDraft {
                    ReviewBadge(title: "Draft", color: Palette.textMuted)
                } else if let reviewState = row.reviewState {
                    ReviewBadge(reviewState: reviewState)
                }
            } trailing: {
                if row.isAutoMergeEnabled {
                    AutoMergeIcon()
                }
                if showsChecks, let checks = row.checks {
                    ChecksIcon(checks: checks)
                }
            } menuItems: {
                Divider()
                Group {
                    if row.isAutoMergeEnabled {
                        Button("Disable auto-merge") { actions.disableAutoMerge(row.id) }
                            .help(row.canSwitchAutoMerge ? "" : "GitHub doesn't let you disable auto-merge on this pull request right now.")
                    } else {
                        Button("Enable auto-merge") { actions.enableAutoMerge(row.id) }
                            .help(row.canSwitchAutoMerge ? "" : "GitHub doesn't offer auto-merge on this pull request right now.")
                    }
                }
                .disabled(!row.canSwitchAutoMerge)
            }
        }
    }
}

private struct ReviewBadge: View {
    let title: String
    let color: Color

    var body: some View {
        Text(title)
            .font(.system(size: 11.5, weight: .semibold))
            .foregroundStyle(color)
            .padding(.horizontal, 8)
            .padding(.vertical, 2)
            .background(color.opacity(0.16), in: .capsule)
            .fixedSize()
    }

}

extension ReviewBadge {
    init(reviewState: ReviewState) {
        switch reviewState {
        case .approved: self.init(title: "Approved", color: Palette.approved)
        case .changesRequested: self.init(title: "Changes requested", color: Palette.amber)
        case .commented: self.init(title: "Commented", color: Palette.checksRunning)
        case .reRequested: self.init(title: "Re-requested", color: Palette.textSecondary)
        }
    }
}

#if DEBUG
#Preview("Family") {
    BothAppearances {
        FamilySection(rows: FamilyRow.previews, showsChecks: true, selection: .constant(.family("5")), actions: .preview)
            .padding(6)
            .frame(width: PanelPlacement.width)
            .background(Palette.surface)
    }
}

#Preview("Empty") {
    BothAppearances {
        FamilySection(rows: [], showsChecks: true, selection: .constant(nil), actions: .preview)
            .padding(6)
            .frame(width: PanelPlacement.width)
            .background(Palette.surface)
    }
}
#endif
