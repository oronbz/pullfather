import Foundation
import Testing
@testable import Pullfather

final class MainActionTests: SyncStoreTestCase {
    private func switchable(_ number: Int, isOn: Bool = false, method: String = "SQUASH") -> SyncFixture.PullRequest {
        var pullRequest = family(number)
        pullRequest.canSwitchAutoMerge = true
        pullRequest.isAutoMergeEnabled = isOn
        pullRequest.mergeMethod = method
        return pullRequest
    }

    @Test(arguments: [MergeMethod.merge, .squash, .rebase])
    func enablingAutoMergeUsesTheMergeMethodGitHubWouldUse(method: MergeMethod) async throws {
        let github = makeGitHub(SyncFixture(authored: [switchable(1, method: method.rawValue)]).data)
        let store = try makeStore(github)
        await store.requestSync().value

        await store.perform(.enableAutoMerge, on: "PR_1")?.value

        #expect(github.mutations == [.enablingAutoMerge(on: "PR_1", method: method)])
        #expect(store.family?.first?.isAutoMergeEnabled == true)
        #expect(store.actionFailure == nil)
    }

    @Test func theRowShowsAutoMergeBeforeGitHubAnswersAndCannotBeAskedTwice() async throws {
        let github = makeGitHub(SyncFixture(authored: [switchable(1)]).data)
        let store = try makeStore(github)
        await store.requestSync().value
        github.hold()

        let enabling = store.perform(.enableAutoMerge, on: "PR_1")

        #expect(store.family?.first?.isAutoMergeEnabled == true)
        #expect(store.family?.first?.canPerformMainAction == false)
        #expect(store.perform(.enableAutoMerge, on: "PR_1") == nil)
        #expect(store.perform(.disableAutoMerge, on: "PR_1") == nil)
        github.release()
        await enabling?.value
        #expect(github.mutations.count == 1)
    }

    @Test func aRejectedAutoMergeTurnsTheRowBackAndSaysWhy() async throws {
        let github = makeGitHub(SyncFixture(authored: [switchable(1)]).data)
        let store = try makeStore(github)
        await store.requestSync().value
        github.failMutations(with: .other("Pull request is in clean status"))

        await store.perform(.enableAutoMerge, on: "PR_1")?.value

        #expect(store.family?.first?.isAutoMergeEnabled == false)
        #expect(store.actionFailure == "Couldn't enable auto-merge on #1. Pull request is in clean status")
    }

    @Test func aPullRequestGitHubDoesNotOfferAutoMergeOnCannotHaveItEnabled() async throws {
        let github = makeGitHub(SyncFixture(authored: [family(1)]).data)
        let store = try makeStore(github)
        await store.requestSync().value

        #expect(store.perform(.enableAutoMerge, on: "PR_1") == nil)
        #expect(github.mutations.isEmpty)
    }

    @Test func disablingAutoMergeTurnsItOff() async throws {
        let github = makeGitHub(SyncFixture(authored: [switchable(1, isOn: true)]).data)
        let store = try makeStore(github)
        await store.requestSync().value
        github.hold()

        let disabling = store.perform(.disableAutoMerge, on: "PR_1")

        #expect(store.family?.first?.isAutoMergeEnabled == false)
        github.release()
        await disabling?.value
        #expect(github.mutations == [.disablingAutoMerge(on: "PR_1")])
        #expect(store.family?.first?.isAutoMergeEnabled == false)
    }

    @Test func autoMergeJustEnabledCanBeDisabledBeforeTheNextSync() async throws {
        let github = makeGitHub(SyncFixture(authored: [switchable(1)]).data)
        let store = try makeStore(github)
        await store.requestSync().value

        await store.perform(.enableAutoMerge, on: "PR_1")?.value
        await store.perform(.disableAutoMerge, on: "PR_1")?.value

        #expect(github.mutations == [.enablingAutoMerge(on: "PR_1", method: .squash), .disablingAutoMerge(on: "PR_1")])
        #expect(store.family?.first?.isAutoMergeEnabled == false)
    }

    @Test func aRejectedDisableTurnsAutoMergeBackOnAndSaysWhy() async throws {
        let github = makeGitHub(SyncFixture(authored: [switchable(1, isOn: true)]).data)
        let store = try makeStore(github)
        await store.requestSync().value
        github.failMutations(with: .offline)

        await store.perform(.disableAutoMerge, on: "PR_1")?.value

        #expect(store.family?.first?.isAutoMergeEnabled == true)
        #expect(store.actionFailure == "Couldn't disable auto-merge on #1. Can't reach GitHub.")
    }

    @Test func autoMergeGitHubDoesNotLetMeDisableStaysOn() async throws {
        var locked = family(1)
        locked.isAutoMergeEnabled = true
        let github = makeGitHub(SyncFixture(authored: [locked]).data)
        let store = try makeStore(github)
        await store.requestSync().value

        #expect(store.perform(.disableAutoMerge, on: "PR_1") == nil)
        #expect(github.mutations.isEmpty)
    }

    @Test func aSyncAlreadyInFlightDoesNotTurnAutoMergeBackOff() async throws {
        let github = makeGitHub(SyncFixture(authored: [switchable(1)]).data)
        let store = try makeStore(github)
        await store.requestSync().value
        github.hold()

        let sync = store.requestSync()
        let enabling = store.perform(.enableAutoMerge, on: "PR_1")
        github.release()
        await sync.value
        await enabling?.value

        #expect(store.family?.first?.isAutoMergeEnabled == true)
    }

    private func ready(_ number: Int, state: String = "CLEAN", head: String = "c0ffee") -> SyncFixture.PullRequest {
        var pullRequest = family(number)
        pullRequest.mergeState = state
        pullRequest.headCommit = head
        pullRequest.mergeMethod = "REBASE"
        return pullRequest
    }

    private func draft(_ number: Int) -> SyncFixture.PullRequest {
        var pullRequest = family(number)
        pullRequest.isDraft = true
        return pullRequest
    }

    private func row(_ pullRequest: SyncFixture.PullRequest) async throws -> FamilyRow {
        try #require(try await sync(SyncFixture(authored: [pullRequest]).data).family?.first)
    }

    @Test(arguments: ["CLEAN", "UNSTABLE", "HAS_HOOKS"])
    func aPullRequestGitHubWouldMergeOffersTheMerge(state: String) async throws {
        let row = try await row(ready(1, state: state))

        #expect(row.mainAction == .merge(head: "c0ffee"))
        #expect(row.canPerformMainAction)
        #expect(row.mainActionTitle == "Rebase and merge…")
    }

    @Test(arguments: ["BLOCKED", "BEHIND", "DIRTY", "UNKNOWN"])
    func aPullRequestThatCannotMergeYetOffersAutoMerge(state: String) async throws {
        var pullRequest = switchable(1)
        pullRequest.mergeState = state

        let row = try await row(pullRequest)

        #expect(row.mainAction == .enableAutoMerge)
        #expect(row.canPerformMainAction)
        #expect(row.mainActionTitle == "Enable auto-merge")
    }

    @Test func autoMergeAlreadyOnOffersDisablingItEvenWhenReadyToMerge() async throws {
        var pullRequest = switchable(1, isOn: true)
        pullRequest.mergeState = "CLEAN"

        #expect(try await row(pullRequest).mainActionTitle == "Disable auto-merge")
    }

    @Test func aDraftOffersReadyForReviewOnlyToThoseWhoCanUpdateIt() async throws {
        var pullRequest = draft(1)
        #expect(try await row(pullRequest).mainActionTitle == "Ready for review")
        #expect(try await row(pullRequest).canPerformMainAction)

        pullRequest.canUpdate = false
        #expect(try await !row(pullRequest).canPerformMainAction)
    }

    @Test func noMergeIsOfferedWithoutWriteAccessOrBehindAMergeQueue() async throws {
        var readOnly = ready(1)
        readOnly.permission = "READ"
        var queued = ready(1)
        queued.isMergeQueueEnabled = true

        for pullRequest in [readOnly, queued] {
            let row = try await row(pullRequest)
            #expect(row.mainAction == .enableAutoMerge)
            #expect(!row.canPerformMainAction)
        }
    }

    @Test func mergingDropsTheRowAtOnceAndKeepsItOutOfLaterSyncs() async throws {
        let github = makeGitHub(SyncFixture(business: [ready(1)], authored: [ready(1), switchable(2)]).data)
        let store = try makeStore(github)
        await store.requestSync().value
        store.mergeCandidate = "PR_1"
        store.select(.family("PR_1"))
        github.hold()

        let merge = store.perform(.merge(head: "c0ffee"), on: "PR_1")

        #expect(store.family?.map(\.id) == ["PR_2"])
        #expect(store.business?.isEmpty == true)
        #expect(store.selection == .family("PR_2"))
        #expect(store.mergeCandidate == nil)
        github.release()
        await merge?.value
        #expect(github.mutations == [.merging("PR_1", head: "c0ffee", method: .rebase)])
        await store.requestSync().value
        #expect(store.family?.map(\.id) == ["PR_2"])
    }

    @Test func aRejectedMergeBringsTheRowBackAndSaysWhy() async throws {
        let github = makeGitHub(SyncFixture(authored: [ready(1)]).data)
        let store = try makeStore(github)
        await store.requestSync().value
        github.failMutations(with: .other("Head branch was modified."))

        await store.perform(.merge(head: "c0ffee"), on: "PR_1")?.value

        #expect(store.family?.map(\.id) == ["PR_1"])
        #expect(store.actionFailure == "Couldn't merge #1. Head branch was modified.")
    }

    @Test func aNewPushFoundByASyncCancelsTheConfirmationAndTheOldMerge() async throws {
        let github = makeGitHub(SyncFixture(authored: [ready(1)]).data)
        let store = try makeStore(github)
        await store.requestSync().value
        store.mergeCandidate = "PR_1"

        await store.requestSync().value
        #expect(store.mergeCandidate == "PR_1")

        github.respond(with: SyncFixture(authored: [ready(1, head: "decaf")]).data)
        await store.requestSync().value

        #expect(store.mergeCandidate == nil)
        #expect(store.perform(.merge(head: "c0ffee"), on: "PR_1") == nil)
        #expect(github.mutations.isEmpty)
    }

    @Test func markingADraftReadySyncsToFindItsNextMainAction() async throws {
        let github = makeGitHub(SyncFixture(authored: [draft(1)]).data)
        let store = try makeStore(github)
        await store.requestSync().value
        github.respond(with: SyncFixture(authored: [ready(1)]).data)
        github.hold()

        let marking = store.perform(.markReadyForReview, on: "PR_1")

        #expect(store.family?.first?.isDraft == false)
        #expect(store.family?.first?.canPerformMainAction == false)
        github.release()
        await marking?.value
        #expect(github.mutations == [.markingReadyForReview("PR_1")])
        #expect(store.family?.first?.mainAction == .merge(head: "c0ffee"))
        #expect(store.family?.first?.canPerformMainAction == true)
    }

    @Test func aDraftGitHubRefusesToMarkReadyStaysADraft() async throws {
        let github = makeGitHub(SyncFixture(authored: [draft(1)]).data)
        let store = try makeStore(github)
        await store.requestSync().value
        github.failMutations(with: .offline)

        await store.perform(.markReadyForReview, on: "PR_1")?.value

        #expect(store.family?.first?.isDraft == true)
        #expect(store.actionFailure == "Couldn't mark #1 ready for review. Can't reach GitHub.")
    }
}
