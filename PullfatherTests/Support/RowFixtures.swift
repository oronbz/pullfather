import Foundation
@testable import Pullfather

extension BusinessRow {
    static func fixture(_ number: Int, author: String = "sonny", title: String = "Migrate settings screen to SwiftUI", answer: Answer? = nil) -> BusinessRow {
        BusinessRow(
            id: "PR_\(number)", number: number, title: title, url: URL(string: "https://github.com/corleone/casino/pull/\(number)")!,
            repository: "corleone/casino", branch: "swiftui-settings", author: author, authorName: nil, avatarURL: nil, waitingSince: .now, waitingTime: "now",
            lineChanges: LineChanges(additions: 2, deletions: 4), checks: nil, answer: answer, isRequestedByName: true, isRequestedThroughTeam: false
        )
    }
}

extension FamilyRow {
    static func fixture(_ number: Int, title: String = "Add offline banner", reviewState: ReviewState? = .approved, reviewer: String? = nil, isAutoMergeEnabled: Bool = false) -> FamilyRow {
        FamilyRow(
            id: "PR_\(number)", number: number, title: title, url: URL(string: "https://github.com/corleone/casino/pull/\(number)")!,
            repository: "corleone/casino", branch: "offline-banner", lastActivity: "now",
            lineChanges: LineChanges(additions: 2, deletions: 4), isDraft: false, isAutoMergeEnabled: isAutoMergeEnabled, mainAction: isAutoMergeEnabled ? .disableAutoMerge : .enableAutoMerge, canPerformMainAction: true, mergeMethod: .squash, reviewState: reviewState, reviewer: reviewer, checks: nil
        )
    }
}
