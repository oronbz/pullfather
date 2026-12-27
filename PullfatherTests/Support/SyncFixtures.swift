import Foundation

nonisolated enum SyncFixtures {
    static let recordedAt = ISO8601DateFormatter().date(from: "2026-09-24T09:41:00Z")!

    static let recorded = Data(#"""
    {
      "data": {
        "viewer": { "login": "tomhagen" },
        "business": {
          "nodes": [
            {
              "id": "PR_kwDOAAAAAc5aaaaa",
              "number": 412,
              "title": "Fix race in token refresh",
              "url": "https://github.com/corleone/olive-oil/pull/412",
              "createdAt": "2026-09-21T09:41:00Z",
              "updatedAt": "2026-09-24T07:41:00Z",
              "additions": 48,
              "deletions": 12,
              "isDraft": false,
              "viewerCanEnableAutoMerge": false,
              "viewerCanDisableAutoMerge": false,
              "viewerCanUpdate": true,
              "mergeStateStatus": "BLOCKED",
              "isMergeQueueEnabled": false,
              "headRefOid": "c0ffee",
              "headRefName": "fix/token-refresh-race",
              "reviewDecision": "REVIEW_REQUIRED",
              "repository": { "nameWithOwner": "corleone/olive-oil", "viewerDefaultMergeMethod": "SQUASH", "viewerPermission": "WRITE" },
              "author": { "login": "mike-corleone", "name": "Michael Corleone", "avatarUrl": "https://avatars.githubusercontent.com/u/1001?s=60&v=4" },
              "commits": { "nodes": [{ "commit": { "statusCheckRollup": { "state": "SUCCESS" } } }] },
              "timelineItems": {
                "nodes": [
                  {
                    "createdAt": "2026-09-21T09:41:01Z",
                    "requestedReviewer": { "__typename": "User", "login": "fredo" }
                  },
                  {
                    "createdAt": "2026-09-24T07:41:00Z",
                    "requestedReviewer": { "__typename": "User", "login": "tomhagen" }
                  }
                ]
              }
            },
            {
              "id": "PR_kwDOAAAAAc5bbbbb",
              "number": 1088,
              "title": "Migrate settings screen to SwiftUI",
              "url": "https://github.com/corleone/casino/pull/1088",
              "createdAt": "2026-09-19T09:41:00Z",
              "updatedAt": "2026-09-24T04:41:00Z",
              "additions": 1240,
              "deletions": 310,
              "isDraft": false,
              "viewerCanEnableAutoMerge": false,
              "viewerCanDisableAutoMerge": false,
              "viewerCanUpdate": true,
              "mergeStateStatus": "BLOCKED",
              "isMergeQueueEnabled": false,
              "headRefOid": "c0ffee",
              "headRefName": "swiftui-settings",
              "reviewDecision": null,
              "repository": { "nameWithOwner": "corleone/casino", "viewerDefaultMergeMethod": "SQUASH", "viewerPermission": "WRITE" },
              "author": { "login": "sonny", "name": "Santino Corleone", "avatarUrl": "https://avatars.githubusercontent.com/u/1002?s=60&v=4" },
              "commits": { "nodes": [{ "commit": { "statusCheckRollup": { "state": "PENDING" } } }] },
              "timelineItems": {
                "nodes": [
                  {
                    "createdAt": "2026-09-24T04:41:00Z",
                    "requestedReviewer": { "__typename": "Team", "slug": "consiglieri" }
                  }
                ]
              }
            },
            {
              "id": "PR_kwDOAAAAAc5ccccc",
              "number": 1091,
              "title": "Bump fastlane to latest",
              "url": "https://github.com/corleone/casino/pull/1091",
              "createdAt": "2026-09-23T09:41:00Z",
              "updatedAt": "2026-09-23T09:41:00Z",
              "additions": 2,
              "deletions": 2,
              "isDraft": false,
              "viewerCanEnableAutoMerge": false,
              "viewerCanDisableAutoMerge": false,
              "viewerCanUpdate": true,
              "mergeStateStatus": "BLOCKED",
              "isMergeQueueEnabled": false,
              "headRefOid": "c0ffee",
              "headRefName": "bump-fastlane",
              "reviewDecision": "REVIEW_REQUIRED",
              "repository": { "nameWithOwner": "corleone/casino", "viewerDefaultMergeMethod": "SQUASH", "viewerPermission": "WRITE" },
              "author": { "login": "luca-brasi", "avatarUrl": "https://avatars.githubusercontent.com/u/1003?s=60&v=4" },
              "commits": { "nodes": [{ "commit": { "statusCheckRollup": { "state": "FAILURE" } } }] },
              "timelineItems": { "nodes": [] }
            }
          ]
        },
        "authored": {
          "nodes": [
            {
              "id": "PR_kwDOAAAAAc5ddddd",
              "number": 1079,
              "title": "Add offline banner",
              "url": "https://github.com/corleone/casino/pull/1079",
              "createdAt": "2026-09-14T09:41:00Z",
              "updatedAt": "2026-09-21T09:41:00Z",
              "additions": 86,
              "deletions": 9,
              "isDraft": false,
              "viewerCanEnableAutoMerge": false,
              "viewerCanDisableAutoMerge": false,
              "viewerCanUpdate": true,
              "mergeStateStatus": "BLOCKED",
              "isMergeQueueEnabled": false,
              "headRefOid": "c0ffee",
              "headRefName": "offline-banner",
              "reviewDecision": "APPROVED",
              "autoMergeRequest": { "enabledAt": "2026-09-21T09:41:00Z" },
              "repository": { "nameWithOwner": "corleone/casino", "viewerDefaultMergeMethod": "SQUASH", "viewerPermission": "WRITE" },
              "author": { "login": "tomhagen" },
              "commits": { "nodes": [{ "commit": { "statusCheckRollup": { "state": "SUCCESS" } } }] }
            },
            {
              "id": "PR_kwDOAAAAAc5eeeee",
              "number": 1084,
              "title": "Refactor push routing",
              "url": "https://github.com/corleone/casino/pull/1084",
              "createdAt": "2026-09-18T09:41:00Z",
              "updatedAt": "2026-09-23T09:41:00Z",
              "additions": 214,
              "deletions": 377,
              "isDraft": false,
              "viewerCanEnableAutoMerge": false,
              "viewerCanDisableAutoMerge": false,
              "viewerCanUpdate": true,
              "mergeStateStatus": "BLOCKED",
              "isMergeQueueEnabled": false,
              "headRefOid": "c0ffee",
              "headRefName": "push-routing",
              "reviewDecision": "CHANGES_REQUESTED",
              "repository": { "nameWithOwner": "corleone/casino", "viewerDefaultMergeMethod": "SQUASH", "viewerPermission": "WRITE" },
              "author": { "login": "tomhagen" },
              "commits": { "nodes": [{ "commit": { "statusCheckRollup": { "state": "FAILURE" } } }] }
            },
            {
              "id": "PR_kwDOAAAAAc5fffff",
              "number": 97,
              "title": "Sketch the olive oil import pipeline",
              "url": "https://github.com/corleone/olive-oil/pull/97",
              "createdAt": "2026-09-24T08:41:00Z",
              "updatedAt": "2026-09-24T09:11:00Z",
              "additions": 530,
              "deletions": 0,
              "isDraft": true,
              "viewerCanEnableAutoMerge": false,
              "viewerCanDisableAutoMerge": false,
              "viewerCanUpdate": true,
              "mergeStateStatus": "BLOCKED",
              "isMergeQueueEnabled": false,
              "headRefOid": "c0ffee",
              "headRefName": "olive-oil-import",
              "reviewDecision": null,
              "repository": { "nameWithOwner": "corleone/olive-oil", "viewerDefaultMergeMethod": "SQUASH", "viewerPermission": "WRITE" },
              "author": { "login": "tomhagen" },
              "commits": { "nodes": [{ "commit": { "statusCheckRollup": null } }] }
            }
          ]
        },
        "assigned": { "nodes": [] },
        "reviews": {
          "PR_kwDOAAAAAc5bbbbb": {
            "id": "PR_kwDOAAAAAc5bbbbb",
            "latestOpinionatedReviews": { "nodes": [{ "state": "APPROVED", "submittedAt": "2026-09-24T08:41:00Z", "author": { "__typename": "User", "login": "tessio" } }] },
            "dismissedReviews": { "nodes": [] },
            "reviewThreads": { "nodes": [] }
          },
          "PR_kwDOAAAAAc5ddddd": {
            "id": "PR_kwDOAAAAAc5ddddd",
            "latestOpinionatedReviews": { "nodes": [{ "state": "APPROVED", "submittedAt": "2026-09-21T09:41:00Z", "author": { "__typename": "User", "login": "fredo" } }] },
            "dismissedReviews": { "nodes": [] },
            "reviewThreads": { "nodes": [] }
          },
          "PR_kwDOAAAAAc5eeeee": {
            "id": "PR_kwDOAAAAAc5eeeee",
            "latestOpinionatedReviews": { "nodes": [{ "state": "CHANGES_REQUESTED", "submittedAt": "2026-09-23T09:41:00Z", "author": { "__typename": "User", "login": "fredo" } }] },
            "dismissedReviews": { "nodes": [] },
            "reviewThreads": { "nodes": [{ "isResolved": false, "comments": { "nodes": [{ "createdAt": "2026-09-23T09:41:00Z", "publishedAt": "2026-09-23T09:41:00Z", "author": { "__typename": "User", "login": "fredo" } }] } }] }
          }
        }
      }
    }
    """#.utf8)
}

nonisolated struct SyncFixture {
    enum Request {
        case user(String, at: Date)
        case team(String, at: Date)
        case bot(String, at: Date)
    }

    struct Review {
        var state: String
        var at: Date
        var author = "fredo"
        var isBot = false
    }

    struct Comment {
        var author: String
        var at: Date
        /// When it was drafted, if earlier than `at`, its publishing as part of a review.
        var drafted: Date?
        var isBot = false
    }

    struct Thread {
        var isResolved = false
        var comments: [Comment]
    }

    enum Reviewer {
        case user(String)
        case team(String)
    }

    struct PullRequest {
        var number: Int
        var title = "Fix race in token refresh"
        var repository = "corleone/olive-oil"
        var branch = "fix/token-refresh-race"
        var author: String? = "sonny"
        var authorName: String?
        var createdAt: Date
        var updatedAt: Date?
        var isDraft = false
        var isAutoMergeEnabled = false
        var canSwitchAutoMerge = false
        var mergeMethod = "SQUASH"
        var mergeState = "BLOCKED"
        var isMergeQueueEnabled = false
        var headCommit = "c0ffee"
        var permission = "WRITE"
        var canUpdate = true
        var additions = 0
        var deletions = 0
        var reviewDecision: String?
        var rollupState: String?
        var requests: [Request] = []
        var pending: [Reviewer] = []
        var reviews: [Review] = []
        var threads: [Thread] = []
    }

    var viewer = "tomhagen"
    var business: [PullRequest] = []
    var authored: [PullRequest] = []
    var assigned: [PullRequest] = []

    var data: Data {
        let response: [String: Any] = ["data": [
            "viewer": ["login": viewer],
            "business": ["nodes": Self.nodes(business)],
            "authored": ["nodes": Self.nodes(authored)],
            "assigned": ["nodes": Self.nodes(assigned)],
            "reviews": Self.reviews(business + authored + assigned),
        ]]
        return try! JSONSerialization.data(withJSONObject: response)
    }

    private static func nodes(_ pullRequests: [PullRequest]) -> [[String: Any]] {
        let formatter = ISO8601DateFormatter()
        return pullRequests.map { pullRequest -> [String: Any] in
            let statusCheckRollup: Any = pullRequest.rollupState.map { ["state": $0] as [String: String] } ?? NSNull()
            return [
                "id": "PR_\(pullRequest.number)",
                "number": pullRequest.number,
                "title": pullRequest.title,
                "url": "https://github.com/\(pullRequest.repository)/pull/\(pullRequest.number)",
                "createdAt": formatter.string(from: pullRequest.createdAt),
                "updatedAt": formatter.string(from: pullRequest.updatedAt ?? pullRequest.createdAt),
                "isDraft": pullRequest.isDraft,
                "autoMergeRequest": pullRequest.isAutoMergeEnabled ? ["enabledAt": formatter.string(from: pullRequest.createdAt)] : NSNull(),
                "viewerCanEnableAutoMerge": pullRequest.canSwitchAutoMerge && !pullRequest.isAutoMergeEnabled,
                "viewerCanDisableAutoMerge": pullRequest.canSwitchAutoMerge && pullRequest.isAutoMergeEnabled,
                "viewerCanUpdate": pullRequest.canUpdate,
                "mergeStateStatus": pullRequest.mergeState,
                "isMergeQueueEnabled": pullRequest.isMergeQueueEnabled,
                "headRefOid": pullRequest.headCommit,
                "additions": pullRequest.additions,
                "deletions": pullRequest.deletions,
                "reviewDecision": pullRequest.reviewDecision ?? NSNull(),
                "headRefName": pullRequest.branch,
                "repository": ["nameWithOwner": pullRequest.repository, "viewerDefaultMergeMethod": pullRequest.mergeMethod, "viewerPermission": pullRequest.permission],
                "author": pullRequest.author.map { login -> [String: Any] in
                    var author: [String: Any] = ["login": login, "avatarUrl": "https://avatars.githubusercontent.com/\(login)?s=60"]
                    author["name"] = pullRequest.authorName
                    return author
                } ?? NSNull(),
                "commits": ["nodes": [["commit": ["statusCheckRollup": statusCheckRollup]]]],
                "timelineItems": ["nodes": pullRequest.requests.map { request -> [String: Any] in
                    switch request {
                    case .user(let login, let date):
                        ["createdAt": formatter.string(from: date), "requestedReviewer": ["__typename": "User", "login": login]]
                    case .team(let slug, let date):
                        ["createdAt": formatter.string(from: date), "requestedReviewer": ["__typename": "Team", "slug": slug]]
                    case .bot(_, let date):
                        ["createdAt": formatter.string(from: date), "requestedReviewer": ["__typename": "Bot"]]
                    }
                }],
                "reviewRequests": ["nodes": pullRequest.pending.map { reviewer -> [String: Any] in
                    switch reviewer {
                    case .user(let login): ["requestedReviewer": ["__typename": "User", "login": login]]
                    case .team(let slug): ["requestedReviewer": ["__typename": "Team", "slug": slug]]
                    }
                }],
            ]
        }
    }

    private static func author(_ login: String, isBot: Bool) -> [String: String] {
        ["__typename": isBot ? "Bot" : "User", "login": login]
    }

    /// Answers `ReviewQuery`, keyed by pull request ID; FakeGitHub picks out the IDs each batch asks for.
    private static func reviews(_ pullRequests: [PullRequest]) -> [String: Any] {
        let formatter = ISO8601DateFormatter()
        return Dictionary(pullRequests.map { pullRequest -> (String, Any) in
            let node: [String: Any] = [
                "id": "PR_\(pullRequest.number)",
                "latestOpinionatedReviews": ["nodes": pullRequest.reviews.filter { $0.state != "DISMISSED" }.map { review -> [String: Any] in
                    ["state": review.state, "submittedAt": formatter.string(from: review.at), "author": author(review.author, isBot: review.isBot)]
                }],
                "dismissedReviews": ["nodes": pullRequest.reviews.filter { $0.state == "DISMISSED" }.map { review -> [String: Any] in
                    ["submittedAt": formatter.string(from: review.at)]
                }],
                "reviewThreads": ["nodes": pullRequest.threads.map { thread -> [String: Any] in
                    ["isResolved": thread.isResolved, "comments": ["nodes": thread.comments.map { comment -> [String: Any] in
                        [
                            "createdAt": formatter.string(from: comment.drafted ?? comment.at),
                            "publishedAt": formatter.string(from: comment.at),
                            "author": author(comment.author, isBot: comment.isBot),
                        ]
                    }]]
                }],
            ]
            return ("PR_\(pullRequest.number)", node)
        }) { _, latest in latest }
    }
}
