import SwiftUI

struct BusinessSection: View {
    let rows: [BusinessRow]?
    let showsChecks: Bool
    let syncedAt: Date?
    let avatars: AvatarCache
    @Binding var selection: PanelRowID?
    @Binding var approvalCandidate: String?
    let actions: PanelActions

    var body: some View {
        PanelSection(
            title: "Business",
            caption: rows.flatMap { $0.isEmpty ? nil : "\($0.count) awaiting your review" },
            emptyText: "No favors asked. Enjoy the cannoli.",
            emptyIllustration: .emptyBusiness,
            rows: rows
        ) { row in
            if approvalCandidate == row.id {
                ApprovalConfirmation(row: row, syncedAt: syncedAt, avatars: avatars, approve: { actions.approve(row.id) }, cancel: { approvalCandidate = nil })
            } else {
                PullRequestRow(id: .business(row.id), pullRequest: row, selection: $selection, actions: actions) {
                    AuthorAvatar(row: row, syncedAt: syncedAt, avatars: avatars)
                } content: {
                    VStack(alignment: .leading, spacing: 1) {
                        RowText(title: row.title) {
                            PullRequestMetadata(pullRequest: row, time: row.waitingTime)
                        }
                        if let answer = row.answer {
                            AnswerLine(answer: answer)
                        }
                    }
                    Spacer(minLength: 8)
                } trailing: {
                    if showsChecks, let checks = row.checks {
                        ChecksIcon(checks: checks)
                    }
                } menuItems: {
                    Divider()
                    Button("Approve…") { approvalCandidate = row.id }
                    Button("Remove me from reviewers") { actions.removeMeFromReviewers(row.id) }
                        .keyboardShortcut(.delete, modifiers: .command)
                        .disabled(!row.isRequestedByName)
                        .help(row.isRequestedByName ? "" : "You were requested through a team. GitHub can only remove the whole team.")
                }
            }
        }
    }
}

private struct AnswerLine: View {
    let answer: Answer

    var body: some View {
        Text("\(Text(answer.opinion.title).fontWeight(.semibold).foregroundStyle(color)) \(answer.attribution)")
            .font(.system(size: 11.5))
            .foregroundStyle(Palette.textMuted)
            .lineLimit(1)
    }

    private var color: Color {
        switch answer.opinion {
        case .approved: Palette.approved
        case .changesRequested: Palette.amber
        case .commented: Palette.checksRunning
        }
    }
}

private struct ApprovalConfirmation: View {
    let row: BusinessRow
    let syncedAt: Date?
    let avatars: AvatarCache
    let approve: () -> Void
    let cancel: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            AuthorAvatar(row: row, syncedAt: syncedAt, avatars: avatars)
            RowText(title: "Approve #\(row.number)?", metadata: row.title)
            Spacer(minLength: 8)
            Button("Cancel", action: cancel)
                .buttonStyle(NoirButtonStyle(height: 22))
            Button("Approve", action: approve)
                .buttonStyle(NoirButtonStyle(prominent: true, height: 22))
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Palette.rowHighlight, in: .rect(cornerRadius: Noir.rowRadius))
        .id(PanelRowID.business(row.id))
    }
}

struct AuthorAvatar: View {
    let row: BusinessRow
    let syncedAt: Date?
    let avatars: AvatarCache

    var body: some View {
        Group {
            if let image = row.avatarURL.flatMap(avatars.image(for:)) {
                Image(nsImage: image)
                    .resizable()
                    .interpolation(.high)
                    .scaledToFill()
                    .frame(width: InitialsAvatar.size, height: InitialsAvatar.size)
                    .clipShape(.circle)
            } else {
                InitialsAvatar(login: row.author)
            }
        }
        .help(row.authorDescription)
        .task(id: row.avatarURL) { load() }
        .onChange(of: syncedAt) { load() }
    }

    private func load() {
        if let url = row.avatarURL {
            avatars.load(url)
        }
    }
}

struct InitialsAvatar: View {
    static let size: CGFloat = 30

    private static let colors: [Color] = [
        Color(hex: 0x4A3B5E), Color(hex: 0x2F4A4A), Color(hex: 0x5C3A2C),
        Color(hex: 0x3B4A2F), Color(hex: 0x5A2F3A), Color(hex: 0x2F3B5A),
    ]

    let login: String

    var body: some View {
        Text(Self.initials(of: login))
            .font(.system(size: 11, weight: .semibold))
            .foregroundStyle(Palette.bone)
            .frame(width: Self.size, height: Self.size)
            .background(Self.color(for: login), in: .circle)
    }

    static func initials(of login: String) -> String {
        let parts = login.split(whereSeparator: { "-_.".contains($0) })
        let letters = parts.count > 1 ? parts.prefix(2).compactMap(\.first) : Array(login.prefix(2))
        return String(letters).uppercased()
    }

    private static func color(for login: String) -> Color {
        let hash = login.utf8.reduce(UInt32(2_166_136_261)) { ($0 ^ UInt32($1)) &* 16_777_619 }
        return colors[Int(hash % UInt32(colors.count))]
    }
}

#if DEBUG
#Preview("Business") {
    BothAppearances {
        BusinessSection(rows: BusinessRow.previews, showsChecks: true, syncedAt: nil, avatars: .preview, selection: .constant(.business("2")), approvalCandidate: .constant(nil), actions: .preview)
            .padding(6)
            .frame(width: PanelPlacement.width)
            .background(Palette.surface)
    }
}

#Preview("Confirming approval") {
    BothAppearances {
        BusinessSection(rows: BusinessRow.previews, showsChecks: true, syncedAt: nil, avatars: .preview, selection: .constant(nil), approvalCandidate: .constant("2"), actions: .preview)
            .padding(6)
            .frame(width: PanelPlacement.width)
            .background(Palette.surface)
    }
}

#Preview("Empty") {
    BothAppearances {
        BusinessSection(rows: [], showsChecks: true, syncedAt: nil, avatars: .preview, selection: .constant(nil), approvalCandidate: .constant(nil), actions: .preview)
            .padding(6)
            .frame(width: PanelPlacement.width)
            .background(Palette.surface)
    }
}
#endif
