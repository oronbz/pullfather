import Foundation

/// What GitHub's main merge button would do on a Family pull request.
nonisolated enum MainAction: Equatable, Sendable {
    case markReadyForReview
    case enableAutoMerge
    case disableAutoMerge
    /// `head` is the commit the merge is limited to, so GitHub refuses it after a newer push.
    case merge(head: String)

    var isMerge: Bool {
        if case .merge = self { true } else { false }
    }
}

/// GitHub's `PullRequestMergeMethod`.
nonisolated enum MergeMethod: String, Sendable {
    case merge = "MERGE"
    case squash = "SQUASH"
    case rebase = "REBASE"

    var title: String {
        switch self {
        case .merge: "Merge pull request"
        case .squash: "Squash and merge"
        case .rebase: "Rebase and merge"
        }
    }
}

extension GraphQLMutation {
    static func performing(_ action: MainAction, on id: String, method: MergeMethod) -> GraphQLMutation {
        switch action {
        case .markReadyForReview: .markingReadyForReview(id)
        case .enableAutoMerge: .enablingAutoMerge(on: id, method: method)
        case .disableAutoMerge: .disablingAutoMerge(on: id)
        case .merge(let head): .merging(id, head: head, method: method)
        }
    }
}
