import Foundation

protocol ListedPullRequest {
    var number: Int { get }
    var title: String { get }
    var url: URL { get }
    var repository: String { get }
    var branch: String { get }
    var lineChanges: LineChanges { get }
}

extension ListedPullRequest {
    var reference: String {
        "\(repository) #\(number)"
    }

    var repositoryURL: URL {
        URL(string: "https://github.com")!.appending(path: repository)
    }
}

struct BusinessRow: Identifiable, Equatable, ListedPullRequest {
    let id: String
    let number: Int
    let title: String
    let url: URL
    let repository: String
    let branch: String
    let author: String
    let authorName: String?
    let avatarURL: URL?
    let waitingSince: Date
    let waitingTime: String
    let lineChanges: LineChanges
    let checks: Checks?
    let answer: Answer?
    var isRequestedByName: Bool
    let isRequestedThroughTeam: Bool

    var authorDescription: String {
        guard let authorName, !authorName.isEmpty else { return author }
        return "\(authorName) (\(author))"
    }
}

struct FamilyRow: Identifiable, Equatable, ListedPullRequest {
    let id: String
    let number: Int
    let title: String
    let url: URL
    let repository: String
    let branch: String
    let lastActivity: String
    let lineChanges: LineChanges
    var isDraft: Bool
    var isAutoMergeEnabled: Bool
    var mainAction: MainAction
    var canPerformMainAction: Bool
    let mergeMethod: MergeMethod
    let reviewState: ReviewState?
    /// The person whose Feedback most recently gave `reviewState`.
    let reviewer: String?
    let checks: Checks?

    var mainActionTitle: String {
        switch mainAction {
        case .markReadyForReview: "Ready for review"
        case .enableAutoMerge: "Enable auto-merge"
        case .disableAutoMerge: "Disable auto-merge"
        case .merge: "\(mergeMethod.title)…"
        }
    }

    /// The row as it stands once GitHub accepts `action`.
    func after(_ action: MainAction) -> FamilyRow {
        var row = self
        switch action {
        case .markReadyForReview:
            row.isDraft = false
            row.mainAction = .enableAutoMerge
            row.canPerformMainAction = false
        case .enableAutoMerge:
            row.isAutoMergeEnabled = true
            row.mainAction = .disableAutoMerge
            row.canPerformMainAction = true
        case .disableAutoMerge:
            row.isAutoMergeEnabled = false
            row.mainAction = .enableAutoMerge
            row.canPerformMainAction = true
        case .merge:
            break
        }
        return row
    }

    func isVerdict(since previous: ReviewState?) -> Bool {
        reviewState != nil && reviewState != .reRequested && reviewState != previous
    }
}

enum PanelRowID: Hashable {
    case business(String)
    case family(String)
}

enum SelectionMove {
    case up
    case down
}

#if DEBUG
extension BusinessRow {
    static let previews = [
        BusinessRow(id: "3", number: 412, title: "Fix race in token refresh", url: URL(string: "https://github.com/corleone/olive-oil/pull/412")!,
                    repository: "corleone/olive-oil", branch: "feature/GETT-171154-rider-in-app-voice-contact-with-the-driver", author: "mike-corleone", authorName: "Michael Corleone", avatarURL: URL(string: "https://avatars.githubusercontent.com/u/1001?s=60&v=4"), waitingSince: .now, waitingTime: "2h", lineChanges: LineChanges(additions: 48, deletions: 12), checks: .passing, answer: Answer(opinion: .approved, reviewers: ["tessio", "clemenza", "fredo", "connie"]), isRequestedByName: true, isRequestedThroughTeam: false),
        BusinessRow(id: "2", number: 1088, title: "Migrate settings screen to SwiftUI", url: URL(string: "https://github.com/corleone/casino/pull/1088")!,
                    repository: "corleone/casino", branch: "swiftui-settings", author: "sonny", authorName: "Santino Corleone", avatarURL: URL(string: "https://avatars.githubusercontent.com/u/1002?s=60&v=4"), waitingSince: .now, waitingTime: "5h", lineChanges: LineChanges(additions: 1240, deletions: 310), checks: .running, answer: Answer(opinion: .changesRequested, reviewers: ["tessio"]), isRequestedByName: false, isRequestedThroughTeam: true),
        BusinessRow(id: "1", number: 1091, title: "Bump fastlane to latest", url: URL(string: "https://github.com/corleone/casino/pull/1091")!,
                    repository: "corleone/casino", branch: "bump-fastlane", author: "luca-brasi", authorName: nil, avatarURL: nil, waitingSince: .now, waitingTime: "1d", lineChanges: LineChanges(additions: 2, deletions: 2), checks: .failing, answer: nil, isRequestedByName: true, isRequestedThroughTeam: false),
    ]
}

extension FamilyRow {
    static let previews = [
        FamilyRow(id: "6", number: 97, title: "Sketch the olive oil import pipeline", url: URL(string: "https://github.com/corleone/olive-oil/pull/97")!,
                  repository: "corleone/olive-oil", branch: "olive-oil-import", lastActivity: "30m", lineChanges: LineChanges(additions: 530, deletions: 0), isDraft: true, isAutoMergeEnabled: false, mainAction: .markReadyForReview, canPerformMainAction: true, mergeMethod: .rebase, reviewState: nil, reviewer: nil, checks: nil),
        FamilyRow(id: "5", number: 1084, title: "Refactor push routing", url: URL(string: "https://github.com/corleone/casino/pull/1084")!,
                  repository: "corleone/casino", branch: "push-routing", lastActivity: "1d", lineChanges: LineChanges(additions: 214, deletions: 377), isDraft: false, isAutoMergeEnabled: false, mainAction: .enableAutoMerge, canPerformMainAction: true, mergeMethod: .rebase, reviewState: .changesRequested, reviewer: "tessio", checks: .failing),
        FamilyRow(id: "4", number: 1079, title: "Add offline banner", url: URL(string: "https://github.com/corleone/casino/pull/1079")!,
                  repository: "corleone/casino", branch: "offline-banner", lastActivity: "3d", lineChanges: LineChanges(additions: 86, deletions: 9), isDraft: false, isAutoMergeEnabled: true, mainAction: .disableAutoMerge, canPerformMainAction: true, mergeMethod: .rebase, reviewState: .approved, reviewer: "clemenza", checks: .passing),
        FamilyRow(id: "7", number: 1102, title: "Tidy up the casino ledger", url: URL(string: "https://github.com/corleone/casino/pull/1102")!,
                  repository: "corleone/casino", branch: "casino-ledger", lastActivity: "1w", lineChanges: LineChanges(additions: 31, deletions: 58), isDraft: false, isAutoMergeEnabled: false, mainAction: .enableAutoMerge, canPerformMainAction: true, mergeMethod: .rebase, reviewState: .commented, reviewer: "fredo", checks: .running),
        FamilyRow(id: "8", number: 1110, title: "Move the olive oil invoices to the new ledger", url: URL(string: "https://github.com/corleone/olive-oil/pull/1110")!,
                  repository: "corleone/olive-oil", branch: "olive-oil-invoices", lastActivity: "2w", lineChanges: LineChanges(additions: 12, deletions: 3), isDraft: false, isAutoMergeEnabled: false, mainAction: .enableAutoMerge, canPerformMainAction: true, mergeMethod: .rebase, reviewState: .reRequested, reviewer: nil, checks: .passing),
        FamilyRow(id: "9", number: 1113, title: "Retire the old switchboard", url: URL(string: "https://github.com/corleone/casino/pull/1113")!,
                  repository: "corleone/casino", branch: "retire-switchboard", lastActivity: "3w", lineChanges: LineChanges(additions: 0, deletions: 412), isDraft: false, isAutoMergeEnabled: false, mainAction: .merge(head: "c0ffee"), canPerformMainAction: true, mergeMethod: .rebase, reviewState: nil, reviewer: nil, checks: .passing),
    ]
}
#endif
