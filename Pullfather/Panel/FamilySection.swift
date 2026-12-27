import SwiftUI

struct FamilySection: View {
    let rows: [FamilyRow]?
    let showsChecks: Bool
    @Binding var selection: PanelRowID?
    @Binding var mergeCandidate: String?
    let actions: PanelActions

    var body: some View {
        PanelSection(
            title: "Family",
            caption: "Your pull requests",
            emptyText: "No family business today.",
            rows: rows
        ) { row in
            if mergeCandidate == row.id {
                ConfirmationRow(id: .family(row.id), confirmTitle: "Merge", confirm: { actions.performMainAction(row.mainAction, row.id) }, cancel: { mergeCandidate = nil }) {
                    RowText(title: "\(row.mergeMethod.title) #\(row.number)?") {
                        MergeCaution(row: row)
                    }
                }
            } else {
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
                    Button(row.mainActionTitle) {
                        if row.mainAction.isMerge {
                            mergeCandidate = row.id
                        } else {
                            actions.performMainAction(row.mainAction, row.id)
                        }
                    }
                    .disabled(!row.canPerformMainAction)
                    .help(row.canPerformMainAction ? "" : "GitHub doesn't offer this on this pull request right now.")
                }
            }
        }
    }
}

/// The pull request's title, after a warning when its Checks haven't passed.
private struct MergeCaution: View {
    let row: FamilyRow

    var body: some View {
        switch row.checks {
        case .failing: warning("Checks are failing")
        case .running: warning("Checks are still running")
        case .passing, nil: Text(row.title)
        }
    }

    private func warning(_ text: String) -> Text {
        Text("\(Text(text).foregroundStyle(Palette.amber)) · \(row.title)")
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
        FamilySection(rows: FamilyRow.previews, showsChecks: true, selection: .constant(.family("5")), mergeCandidate: .constant(nil), actions: .preview)
            .padding(6)
            .frame(width: PanelPlacement.width)
            .background(Palette.surface)
    }
}

#Preview("Confirming merge") {
    BothAppearances {
        VStack(spacing: 16) {
            FamilySection(rows: FamilyRow.previews, showsChecks: true, selection: .constant(nil), mergeCandidate: .constant("9"), actions: .preview)
            FamilySection(rows: FamilyRow.previews, showsChecks: true, selection: .constant(nil), mergeCandidate: .constant("5"), actions: .preview)
        }
        .padding(6)
        .frame(width: PanelPlacement.width)
        .background(Palette.surface)
    }
}

#Preview("Empty") {
    BothAppearances {
        FamilySection(rows: [], showsChecks: true, selection: .constant(nil), mergeCandidate: .constant(nil), actions: .preview)
            .padding(6)
            .frame(width: PanelPlacement.width)
            .background(Palette.surface)
    }
}
#endif
