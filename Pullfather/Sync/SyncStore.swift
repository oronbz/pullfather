import Foundation
import Observation

@Observable
final class SyncStore {
    let account: Account
    let preferences: Preferences
    private(set) var isSyncing = false
    private var oldestFirst: [BusinessRow]?
    private var syncedFamily: [FamilyRow]?
    private(set) var lastSyncedAt: Date?
    private var failure: (reason: GitHubFailure, token: String)?
    private var requestedSelection: PanelRowID?
    private var removingIDs: Set<String> = []
    private var approvingIDs: Set<String> = []
    /// The Main Action in flight on each pull request, merges aside.
    private var performingActions: [String: MainAction] = [:]
    /// Pull requests merged from the app, or being merged. GitHub search can still list one for a while.
    private var mergedIDs: Set<String> = []
    private(set) var actionFailure: String?
    var approvalCandidate: String?
    var mergeCandidate: String?

    @ObservationIgnored private let now: () -> Date
    @ObservationIgnored private let sleep: (Duration) async throws -> Void
    @ObservationIgnored private var inFlight: Task<Void, Never>?
    @ObservationIgnored private var consecutiveFailures = 0
    @ObservationIgnored private var syncedViewer: String?
    @ObservationIgnored private var removedIDs: Set<String> = []
    /// Remembered for the session, not just the previous Sync, because GitHub search sometimes drops a pull request for a Sync.
    @ObservationIgnored private var knownReviewRequests: Set<KnownReviewRequest> = []
    /// A `nil` value is a pull request seen without a Review State; a missing key is one never seen.
    @ObservationIgnored private var knownReviewStates: [String: ReviewState?] = [:]
    @ObservationIgnored var onArrivals: ([BusinessRow]) -> Void = { _ in }
    @ObservationIgnored var onVerdicts: ([FamilyRow]) -> Void = { _ in }

    private static let firstRetry = Duration.seconds(15)

    private var businessOldestFirst: [BusinessRow]? {
        oldestFirst?.filter { row in
            guard !approvingIDs.contains(row.id), !mergedIDs.contains(row.id) else { return false }
            guard !removingIDs.contains(row.id) else { return keepsTeamFavor(row) }
            return row.isRequestedByName || !row.isRequestedThroughTeam || preferences.includesTeamFavors
        }
    }

    private func keepsTeamFavor(_ row: BusinessRow) -> Bool {
        row.isRequestedThroughTeam && preferences.includesTeamFavors
    }

    var business: [BusinessRow]? {
        switch preferences.businessOrder {
        case .oldestFirst: businessOldestFirst
        case .newestFirst: businessOldestFirst?.reversed()
        }
    }

    var family: [FamilyRow]? {
        syncedFamily?.filter { !mergedIDs.contains($0.id) }.map { row in
            guard let action = performingActions[row.id] else { return row }
            var performing = row.after(action)
            performing.canPerformMainAction = false
            return performing
        }
    }

    private func mainAction(of id: String?) -> MainAction? {
        syncedFamily?.first { $0.id == id }?.mainAction
    }

    private var rows: [(id: PanelRowID, url: URL)] {
        guard !needsSignInAgain else { return [] }
        return (business ?? []).map { (.business($0.id), $0.url) } + (family ?? []).map { (.family($0.id), $0.url) }
    }

    var selection: PanelRowID? {
        rows.contains { $0.id == requestedSelection } ? requestedSelection : nil
    }

    var selectedURL: URL? {
        rows.first { $0.id == selection }?.url
    }

    func select(_ row: PanelRowID?) {
        requestedSelection = row
    }

    func moveSelection(_ move: SelectionMove) {
        let ids = rows.map(\.id)
        guard let last = ids.indices.last else { return }
        let index = switch (ids.firstIndex { $0 == selection }, move) {
        case (nil, .down): 0
        case (nil, .up): last
        case (let index?, .down): min(index + 1, last)
        case (let index?, .up): max(index - 1, 0)
        }
        requestedSelection = ids[index]
    }

    @discardableResult
    func removeMeFromReviewers(_ id: String) -> Task<Void, Never>? {
        guard let token = account.token, let viewer = syncedViewer,
              let row = oldestFirst?.first(where: { $0.id == id }), row.isRequestedByName, !removingIDs.contains(id), !approvingIDs.contains(id)
        else { return nil }
        let request = RESTRequest.removingRequestedReviewer(viewer, repository: row.repository, number: row.number)
        if !keepsTeamFavor(row) {
            selectNeighbour(of: .business(id))
        }
        removingIDs.insert(id)
        actionFailure = nil
        let transport = account.makeTransport(token)
        return Task {
            defer { removingIDs.remove(id) }
            do throws(GitHubFailure) {
                try await transport.send(request)
            } catch {
                actionFailure = "Couldn't remove you from #\(row.number). \(Self.reason(for: error))"
                return
            }
            oldestFirst = oldestFirst?.compactMap { row in
                guard row.id == id else { return row }
                guard row.isRequestedThroughTeam else {
                    removedIDs.insert(id)
                    return nil
                }
                var stillRequested = row
                stillRequested.isRequestedByName = false
                return stillRequested
            }
            do throws(GitHubFailure) {
                try await transport.send(.unsubscribing(from: id))
            } catch {
                actionFailure = "Removed you from #\(row.number), but couldn't mute its notifications. \(Self.reason(for: error))"
            }
        }
    }

    @discardableResult
    func approve(_ id: String) -> Task<Void, Never>? {
        guard let token = account.token,
              let row = oldestFirst?.first(where: { $0.id == id }), !approvingIDs.contains(id), !removingIDs.contains(id)
        else { return nil }
        approvalCandidate = nil
        selectNeighbour(of: .business(id))
        approvingIDs.insert(id)
        actionFailure = nil
        let transport = account.makeTransport(token)
        return Task {
            defer { approvingIDs.remove(id) }
            do throws(GitHubFailure) {
                try await transport.send(.approving(id))
            } catch {
                actionFailure = "Couldn't approve #\(row.number). \(Self.reason(for: error))"
                return
            }
            removedIDs.insert(id)
            oldestFirst = oldestFirst?.filter { $0.id != id }
        }
    }

    /// Does nothing unless `action` is still the row's Main Action, so a menu left open across a Sync can't do something else.
    @discardableResult
    func perform(_ action: MainAction, on id: String) -> Task<Void, Never>? {
        guard let token = account.token,
              let row = family?.first(where: { $0.id == id }), row.canPerformMainAction, row.mainAction == action
        else { return nil }
        if action.isMerge {
            mergeCandidate = nil
            selectNeighbour(of: .family(id))
            mergedIDs.insert(id)
        } else {
            performingActions[id] = action
        }
        actionFailure = nil
        let transport = account.makeTransport(token)
        return Task {
            defer { performingActions[id] = nil }
            do throws(GitHubFailure) {
                try await transport.send(.performing(action, on: id, method: row.mergeMethod))
            } catch {
                mergedIDs.remove(id)
                actionFailure = "Couldn't \(Self.attempt(action, on: row.number)). \(Self.reason(for: error))"
                return
            }
            guard !action.isMerge else { return }
            // A Sync already in flight may have read the pull request before the action.
            await inFlight?.value
            if let index = syncedFamily?.firstIndex(where: { $0.id == id }), let synced = syncedFamily?[index] {
                syncedFamily?[index] = synced.after(action)
            }
            if action == .markReadyForReview {
                await requestSync().value
            }
        }
    }

    private static func attempt(_ action: MainAction, on number: Int) -> String {
        switch action {
        case .markReadyForReview: "mark #\(number) ready for review"
        case .enableAutoMerge: "enable auto-merge on #\(number)"
        case .disableAutoMerge: "disable auto-merge on #\(number)"
        case .merge: "merge #\(number)"
        }
    }

    func dismissActionFailure() {
        actionFailure = nil
    }

    private func selectNeighbour(of row: PanelRowID) {
        let ids = rows.map(\.id)
        guard selection == row, let index = ids.firstIndex(of: row) else { return }
        requestedSelection = ids.indices.contains(index + 1) ? ids[index + 1] : ids.indices.contains(index - 1) ? ids[index - 1] : nil
    }

    private static func reason(for failure: GitHubFailure) -> String {
        switch failure {
        case .offline: "Can't reach GitHub."
        case .rateLimited: "GitHub is rate limiting this token."
        case .unauthorised: "GitHub didn't accept your token."
        case .missingScope(let scope): "Your token needs the \(scope) scope: run gh auth refresh -s \(scope), or create a new token, then sign in again in Settings."
        case .other(let reason): reason
        }
    }

    var countText: String? {
        let count = switch preferences.countMode {
        case .business: business?.count
        case .family: family?.count
        case .off: nil as Int?
        }
        guard let count, count > 0 else { return nil }
        return "\(count)"
    }

    var lastFailure: GitHubFailure? {
        guard let failure, failure.token == account.token else { return nil }
        return failure.reason
    }

    var isStale: Bool {
        guard lastFailure == nil else { return true }
        guard let lastSyncedAt else { return false }
        return now().timeIntervalSince(lastSyncedAt) > preferences.refreshInterval.staleAfter
    }

    var needsSignInAgain: Bool {
        lastFailure == .unauthorised
    }

    var statusLine: String? {
        guard isStale, !needsSignInAgain else { return nil }
        let now = now()
        let reason: String? = switch lastFailure {
        case nil: nil
        case .offline: "Offline"
        case .rateLimited: "Rate limited"
        case .unauthorised, .missingScope, .other: "Sync failed"
        }
        let detail: String? = switch lastFailure {
        case .rateLimited(let resetsAt?) where resetsAt.timeIntervalSince(now) >= 60:
            "resets in \(RelativeTime.format(now, relativeTo: resetsAt))"
        default:
            lastSyncedAt.map { lastSyncedAt in
                let age = RelativeTime.format(lastSyncedAt, relativeTo: now)
                return age == "now" ? "synced just now" : "synced \(age) ago"
            }
        }
        let line = [reason, detail].compactMap(\.self).joined(separator: " · ")
        return line.prefix(1).uppercased() + line.dropFirst()
    }

    init(
        account: Account,
        preferences: Preferences,
        now: @escaping () -> Date = Date.init,
        sleep: @escaping (Duration) async throws -> Void = { try await Task.sleep(for: $0) }
    ) {
        self.account = account
        self.preferences = preferences
        self.now = now
        self.sleep = sleep
    }

    func syncOnSchedule() async {
        repeat {
            if !needsSignInAgain {
                await requestSync().value
            }
        } while (try? await sleep(delayBeforeScheduledSync)) != nil
    }

    private var delayBeforeScheduledSync: Duration {
        let interval = preferences.refreshInterval.duration
        let now = now()
        switch lastFailure {
        case nil, .unauthorised, .missingScope:
            return interval
        case .rateLimited(let resetsAt?) where resetsAt > now:
            return max(.seconds(resetsAt.timeIntervalSince(now).rounded(.up)), Self.firstRetry)
        case .rateLimited, .offline, .other:
            return min(Self.firstRetry * (1 << min(max(consecutiveFailures - 1, 0), 10)), interval)
        }
    }

    private static let unexpectedResponse = GitHubFailure.other("GitHub sent an unexpected response.")

    private static func reviews(of ids: [String], from transport: any GitHubTransport) async throws(GitHubFailure) -> [String: FetchedReviews] {
        var reviews: [String: FetchedReviews] = [:]
        for start in stride(from: 0, to: ids.count, by: ReviewQuery.batchSize) {
            let batch = Array(ids[start..<min(start + ReviewQuery.batchSize, ids.count)])
            let data = try await transport.send(ReviewQuery.text, variables: ReviewQuery.variables(ids: batch))
            guard let decoded = try? ReviewQuery.decode(data) else { throw unexpectedResponse }
            reviews.merge(decoded) { _, latest in latest }
        }
        return reviews
    }

    @discardableResult
    func requestSync() -> Task<Void, Never> {
        if let inFlight {
            return inFlight
        }
        let task = Task {
            var token: String?
            repeat {
                token = account.token
                await sync(token: token)
            } while account.token != token
            inFlight = nil
        }
        inFlight = task
        return task
    }

    private func sync(token: String?) async {
        guard let token else {
            oldestFirst = nil
            syncedFamily = nil
            lastSyncedAt = nil
            failure = nil
            consecutiveFailures = 0
            syncedViewer = nil
            return
        }
        isSyncing = true
        defer { isSyncing = false }
        let result: SyncResult
        let fetchedReviews: [String: FetchedReviews]
        do throws(GitHubFailure) {
            let transport = account.makeTransport(token)
            let data = try await transport.send(SyncQuery.text, variables: SyncQuery.variables)
            guard let decoded = try? SyncQuery.decode(data) else { throw Self.unexpectedResponse }
            result = decoded
            var seen: Set<String> = []
            let reviewIDs = (decoded.business.filter { !$0.isDraft } + decoded.family).map(\.id).filter { seen.insert($0).inserted }
            fetchedReviews = try await Self.reviews(of: reviewIDs, from: transport)
        } catch {
            failure = (error, token)
            consecutiveFailures += 1
            return
        }
        guard account.token == token else { return }
        let now = now()
        lastSyncedAt = now
        failure = nil
        consecutiveFailures = 0
        let sameViewer = syncedViewer == result.viewer
        if !sameViewer {
            removedIDs = []
            knownReviewRequests = []
            knownReviewStates = [:]
        }
        syncedViewer = result.viewer
        let stillIndexed = Set(result.business.filter { removedIDs.contains($0.id) && !$0.pendingReviewers.contains(.user(result.viewer)) }.map(\.id))
        removedIDs = stillIndexed
        oldestFirst = result.business
            .filter { !$0.isDraft && !stillIndexed.contains($0.id) }
            .map { pullRequest in
                let waitingSince = pullRequest.waitingSince(viewer: result.viewer)
                return BusinessRow(
                    id: pullRequest.id,
                    number: pullRequest.number,
                    title: pullRequest.title,
                    url: pullRequest.url,
                    repository: pullRequest.repository,
                    branch: pullRequest.branch,
                    author: pullRequest.author,
                    authorName: pullRequest.authorName,
                    avatarURL: pullRequest.authorAvatarURL,
                    waitingSince: waitingSince,
                    waitingTime: RelativeTime.format(waitingSince, relativeTo: now),
                    lineChanges: pullRequest.lineChanges,
                    checks: pullRequest.checks,
                    answer: Answer(pullRequest, fetchedReviews[pullRequest.id] ?? FetchedReviews(), viewer: result.viewer),
                    isRequestedByName: pullRequest.pendingReviewers.contains(.user(result.viewer)),
                    isRequestedThroughTeam: pullRequest.pendingReviewers.contains(.team)
                )
            }
            .sorted { ($0.waitingSince, $0.number) < ($1.waitingSince, $1.number) }
        let confirmedAction = mainAction(of: mergeCandidate)
        syncedFamily = result.family
            .sorted { ($0.updatedAt, $0.number) > ($1.updatedAt, $1.number) }
            .map { pullRequest in
                let activity = ReviewActivity(pullRequest, fetchedReviews[pullRequest.id] ?? FetchedReviews(), viewer: result.viewer)
                return FamilyRow(
                    id: pullRequest.id,
                    number: pullRequest.number,
                    title: pullRequest.title,
                    url: pullRequest.url,
                    repository: pullRequest.repository,
                    branch: pullRequest.branch,
                    lastActivity: RelativeTime.format(pullRequest.updatedAt, relativeTo: now),
                    lineChanges: pullRequest.lineChanges,
                    isDraft: pullRequest.isDraft,
                    isAutoMergeEnabled: pullRequest.isAutoMergeEnabled,
                    mainAction: pullRequest.mainAction,
                    canPerformMainAction: pullRequest.canPerformMainAction,
                    mergeMethod: pullRequest.mergeMethod,
                    reviewState: activity.state,
                    reviewer: activity.reviewer,
                    checks: pullRequest.checks
                )
            }
        if mainAction(of: mergeCandidate) != confirmedAction {
            mergeCandidate = nil
        }
        let arrivals = (businessOldestFirst ?? []).filter { !knownReviewRequests.contains(KnownReviewRequest($0)) }
        let verdicts = (family ?? []).filter { row in knownReviewStates[row.id].map(row.isVerdict(since:)) ?? false }
        // Rows hidden by an approval, removal or merge in flight are remembered too, so one that comes back after the action fails isn't announced again.
        knownReviewRequests.formUnion((oldestFirst ?? []).map(KnownReviewRequest.init))
        knownReviewStates.merge((syncedFamily ?? []).map { ($0.id, $0.reviewState) }) { _, latest in latest }
        guard sameViewer else { return }
        if !arrivals.isEmpty {
            onArrivals(arrivals)
        }
        if !verdicts.isEmpty {
            onVerdicts(verdicts)
        }
    }
}

/// A re-request moves `waitingSince`, so it is a different Review Request from the one before it.
private struct KnownReviewRequest: Hashable {
    let id: String
    let waitingSince: Date

    init(_ row: BusinessRow) {
        id = row.id
        waitingSince = row.waitingSince
    }
}

#if DEBUG
extension SyncStore {
    static func preview(business: [BusinessRow]?, family: [FamilyRow]?, failure: GitHubFailure? = nil, actionFailure: String? = nil) -> SyncStore {
        let store = SyncStore(account: .preview(signedIn: true), preferences: .preview)
        store.oldestFirst = business?.reversed()
        store.syncedFamily = family
        store.lastSyncedAt = .now.addingTimeInterval(-4 * 60)
        store.failure = failure.map { ($0, "ghp_preview") }
        store.actionFailure = actionFailure
        return store
    }
}
#endif
