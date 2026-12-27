import Foundation

nonisolated struct ReviewRequest: Equatable, Sendable {
    enum Reviewer: Equatable, Sendable {
        case user(String)
        case team
        case other
    }

    let reviewer: Reviewer
    let requestedAt: Date
}

nonisolated enum Checks: Equatable, Sendable {
    case passing
    case running
    case failing

    init?(rollupState: String) {
        switch rollupState {
        case "SUCCESS": self = .passing
        case "PENDING", "EXPECTED": self = .running
        case "FAILURE", "ERROR": self = .failing
        default: return nil
        }
    }
}

nonisolated struct LineChanges: Equatable, Sendable {
    let additions: Int
    let deletions: Int

    var addedText: String { "+" + Self.abbreviated(additions) }
    var removedText: String { "\u{2212}" + Self.abbreviated(deletions) }

    private static func abbreviated(_ count: Int) -> String {
        switch count {
        case ..<1000: "\(count)"
        case ..<10_000 where count / 100 % 10 != 0: "\(count / 1000).\(count / 100 % 10)k"
        default: "\(count / 1000)k"
        }
    }
}

nonisolated struct PullRequest: Equatable, Sendable {
    let id: String
    let number: Int
    let title: String
    let url: URL
    let repository: String
    let branch: String
    let author: String
    let authorName: String?
    let authorAvatarURL: URL?
    let createdAt: Date
    let updatedAt: Date
    let isDraft: Bool
    let isAutoMergeEnabled: Bool
    let mainAction: MainAction
    let canPerformMainAction: Bool
    /// The one GitHub's own merge button would use: the viewer's last one, or the repository's default.
    let mergeMethod: MergeMethod
    let lineChanges: LineChanges
    let reviewDecision: ReviewActivity.Decision?
    let checks: Checks?
    let reviewRequests: [ReviewRequest]
    let pendingReviewers: [ReviewRequest.Reviewer]

    func waitingSince(viewer: String) -> Date {
        latestRequest(to: .user(viewer)) ?? latestRequest(to: .team) ?? createdAt
    }

    private func latestRequest(to reviewer: ReviewRequest.Reviewer) -> Date? {
        reviewRequests.filter { $0.reviewer == reviewer }.map(\.requestedAt).max()
    }
}

nonisolated struct SyncResult: Equatable, Sendable {
    let viewer: String
    let business: [PullRequest]
    let family: [PullRequest]
}

nonisolated enum SyncQuery {
    static let text = """
        query Sync($business: String!, $authored: String!, $assigned: String!) {
          viewer { login }
          business: search(query: $business, type: ISSUE, first: 100) {
            nodes {
              ...PullRequestFields
              ... on PullRequest {
                reviewRequests(first: 100) {
                  nodes {
                    requestedReviewer {
                      __typename
                      ... on User { login }
                    }
                  }
                }
              }
            }
          }
          authored: search(query: $authored, type: ISSUE, first: 100) {
            nodes {
              ...PullRequestFields
            }
          }
          assigned: search(query: $assigned, type: ISSUE, first: 100) {
            nodes {
              ...PullRequestFields
            }
          }
        }

        fragment PullRequestFields on PullRequest {
          id
          number
          title
          url
          createdAt
          updatedAt
          isDraft
          autoMergeRequest { enabledAt }
          viewerCanEnableAutoMerge
          viewerCanDisableAutoMerge
          viewerCanUpdate
          mergeStateStatus
          isMergeQueueEnabled
          headRefOid
          additions
          deletions
          reviewDecision
          headRefName
          repository { nameWithOwner viewerDefaultMergeMethod viewerPermission }
          author {
            login
            avatarUrl(size: 60)
            ... on User { name }
          }
          commits(last: 1) {
            nodes {
              commit {
                statusCheckRollup { state }
              }
            }
          }
          timelineItems(itemTypes: [REVIEW_REQUESTED_EVENT], last: 20) {
            nodes {
              ... on ReviewRequestedEvent {
                createdAt
                requestedReviewer {
                  __typename
                  ... on User { login }
                }
              }
            }
          }
        }
        """

    static let variables: [String: GraphQLVariable] = [
        "business": "is:open is:pr archived:false -is:draft review-requested:@me",
        "authored": "is:open is:pr archived:false author:@me",
        "assigned": "is:open is:pr archived:false assignee:@me",
    ]

    static func decode(_ data: Data) throws -> SyncResult {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let payload = try decoder.decode(Response.self, from: data).data
        var seenIDs = Set<String>()
        return SyncResult(
            viewer: payload.viewer.login,
            business: payload.business.nodes.compactMap(\.pullRequest),
            family: (payload.authored.nodes + payload.assigned.nodes)
                .compactMap(\.pullRequest)
                .filter { seenIDs.insert($0.id).inserted }
        )
    }

    private struct Response: Decodable {
        struct Payload: Decodable {
            let viewer: Viewer
            let business: Search
            let authored: Search
            let assigned: Search
        }

        struct Viewer: Decodable {
            let login: String
        }

        struct Search: Decodable {
            let nodes: [Node]
        }

        let data: Payload
    }

    private struct Node: Decodable {
        let pullRequest: PullRequest?

        init(from decoder: any Decoder) throws {
            pullRequest = try? PullRequestNode(from: decoder).pullRequest
        }
    }

    private struct PullRequestNode: Decodable {
        struct Repository: Decodable {
            let nameWithOwner: String
            let viewerDefaultMergeMethod: String
            let viewerPermission: String?

            var canMerge: Bool {
                ["WRITE", "MAINTAIN", "ADMIN"].contains(viewerPermission)
            }
        }

        struct Author: Decodable {
            let login: String
            let avatarUrl: URL?
            let name: String?
        }

        struct Commits: Decodable {
            struct Node: Decodable {
                let commit: Commit
            }

            struct Commit: Decodable {
                let statusCheckRollup: StatusCheckRollup?
            }

            struct StatusCheckRollup: Decodable {
                let state: String
            }

            let nodes: [Node]

            var checks: Checks? {
                nodes.last?.commit.statusCheckRollup.flatMap { Checks(rollupState: $0.state) }
            }
        }

        struct Timeline: Decodable {
            let nodes: [ReviewRequestedEvent]
        }

        struct ReviewRequestedEvent: Decodable {
            let createdAt: Date
            let requestedReviewer: RequestedReviewer?
        }

        struct PendingRequests: Decodable {
            struct Node: Decodable {
                let requestedReviewer: RequestedReviewer?
            }

            let nodes: [Node]
        }

        struct AutoMergeRequest: Decodable {}

        struct RequestedReviewer: Decodable {
            let __typename: String
            let login: String?

            var reviewer: ReviewRequest.Reviewer {
                switch (__typename, login) {
                case ("User", let login?): .user(login)
                case ("Team", _): .team
                default: .other
                }
            }
        }

        let id: String
        let number: Int
        let title: String
        let url: URL
        let createdAt: Date
        let updatedAt: Date
        let isDraft: Bool
        let autoMergeRequest: AutoMergeRequest?
        let viewerCanEnableAutoMerge: Bool
        let viewerCanDisableAutoMerge: Bool
        let viewerCanUpdate: Bool
        let mergeStateStatus: String
        let isMergeQueueEnabled: Bool
        let headRefOid: String
        let additions: Int
        let deletions: Int
        let reviewDecision: String?
        let headRefName: String
        let repository: Repository
        let author: Author?
        let commits: Commits
        let timelineItems: Timeline?
        let reviewRequests: PendingRequests?

        private var requests: [ReviewRequest] {
            (timelineItems?.nodes ?? []).map {
                ReviewRequest(reviewer: $0.requestedReviewer?.reviewer ?? .other, requestedAt: $0.createdAt)
            }
        }

        private var isReadyToMerge: Bool {
            ["CLEAN", "UNSTABLE", "HAS_HOOKS"].contains(mergeStateStatus) && repository.canMerge && !isMergeQueueEnabled
        }

        private var mainAction: (action: MainAction, isAllowed: Bool) {
            if isDraft {
                (.markReadyForReview, viewerCanUpdate)
            } else if autoMergeRequest != nil {
                (.disableAutoMerge, viewerCanDisableAutoMerge)
            } else if isReadyToMerge {
                (.merge(head: headRefOid), true)
            } else {
                (.enableAutoMerge, viewerCanEnableAutoMerge)
            }
        }

        var pullRequest: PullRequest {
            PullRequest(
                id: id,
                number: number,
                title: title,
                url: url,
                repository: repository.nameWithOwner,
                branch: headRefName,
                author: author?.login ?? "ghost",
                authorName: author?.name,
                authorAvatarURL: author?.avatarUrl,
                createdAt: createdAt,
                updatedAt: updatedAt,
                isDraft: isDraft,
                isAutoMergeEnabled: autoMergeRequest != nil,
                mainAction: mainAction.action,
                canPerformMainAction: mainAction.isAllowed,
                mergeMethod: MergeMethod(rawValue: repository.viewerDefaultMergeMethod) ?? .merge,
                lineChanges: LineChanges(additions: additions, deletions: deletions),
                reviewDecision: reviewDecision.flatMap(ReviewActivity.Decision.init),
                checks: commits.checks,
                reviewRequests: requests,
                pendingReviewers: (reviewRequests?.nodes ?? []).map { $0.requestedReviewer?.reviewer ?? .other }
            )
        }
    }
}
