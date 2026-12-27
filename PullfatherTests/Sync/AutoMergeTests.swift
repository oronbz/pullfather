import Foundation
import Testing
@testable import Pullfather

final class AutoMergeTests: SyncStoreTestCase {
    private func switchable(_ number: Int, isOn: Bool = false, method: String = "SQUASH") -> SyncFixture.PullRequest {
        var pullRequest = family(number)
        pullRequest.canSwitchAutoMerge = true
        pullRequest.isAutoMergeEnabled = isOn
        pullRequest.mergeMethod = method
        return pullRequest
    }

    @Test(arguments: ["MERGE", "SQUASH", "REBASE"])
    func enablingAutoMergeUsesTheMergeMethodGitHubWouldUse(method: String) async throws {
        let github = makeGitHub(SyncFixture(authored: [switchable(1, method: method)]).data)
        let store = try makeStore(github)
        await store.requestSync().value

        await store.enableAutoMerge("PR_1")?.value

        #expect(github.mutations == [.enablingAutoMerge(on: "PR_1", method: method)])
        #expect(store.family?.first?.isAutoMergeEnabled == true)
        #expect(store.actionFailure == nil)
    }

    @Test func theRowShowsAutoMergeBeforeGitHubAnswersAndCannotBeAskedTwice() async throws {
        let github = makeGitHub(SyncFixture(authored: [switchable(1)]).data)
        let store = try makeStore(github)
        await store.requestSync().value
        github.hold()

        let enabling = store.enableAutoMerge("PR_1")

        #expect(store.family?.first?.isAutoMergeEnabled == true)
        #expect(store.family?.first?.canSwitchAutoMerge == false)
        #expect(store.enableAutoMerge("PR_1") == nil)
        #expect(store.disableAutoMerge("PR_1") == nil)
        github.release()
        await enabling?.value
        #expect(github.mutations.count == 1)
    }

    @Test func aRejectedAutoMergeTurnsTheRowBackAndSaysWhy() async throws {
        let github = makeGitHub(SyncFixture(authored: [switchable(1)]).data)
        let store = try makeStore(github)
        await store.requestSync().value
        github.failMutations(with: .other("Pull request is in clean status"))

        await store.enableAutoMerge("PR_1")?.value

        #expect(store.family?.first?.isAutoMergeEnabled == false)
        #expect(store.actionFailure == "Couldn't enable auto-merge on #1. Pull request is in clean status")
    }

    @Test func aPullRequestGitHubDoesNotOfferAutoMergeOnCannotHaveItEnabled() async throws {
        let github = makeGitHub(SyncFixture(authored: [family(1)]).data)
        let store = try makeStore(github)
        await store.requestSync().value

        #expect(store.enableAutoMerge("PR_1") == nil)
        #expect(github.mutations.isEmpty)
    }

    @Test func disablingAutoMergeTurnsItOff() async throws {
        let github = makeGitHub(SyncFixture(authored: [switchable(1, isOn: true)]).data)
        let store = try makeStore(github)
        await store.requestSync().value
        github.hold()

        let disabling = store.disableAutoMerge("PR_1")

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

        await store.enableAutoMerge("PR_1")?.value
        await store.disableAutoMerge("PR_1")?.value

        #expect(github.mutations == [.enablingAutoMerge(on: "PR_1", method: "SQUASH"), .disablingAutoMerge(on: "PR_1")])
        #expect(store.family?.first?.isAutoMergeEnabled == false)
    }

    @Test func aRejectedDisableTurnsAutoMergeBackOnAndSaysWhy() async throws {
        let github = makeGitHub(SyncFixture(authored: [switchable(1, isOn: true)]).data)
        let store = try makeStore(github)
        await store.requestSync().value
        github.failMutations(with: .offline)

        await store.disableAutoMerge("PR_1")?.value

        #expect(store.family?.first?.isAutoMergeEnabled == true)
        #expect(store.actionFailure == "Couldn't disable auto-merge on #1. Can't reach GitHub.")
    }

    @Test func autoMergeGitHubDoesNotLetMeDisableStaysOn() async throws {
        var locked = family(1)
        locked.isAutoMergeEnabled = true
        let github = makeGitHub(SyncFixture(authored: [locked]).data)
        let store = try makeStore(github)
        await store.requestSync().value

        #expect(store.disableAutoMerge("PR_1") == nil)
        #expect(github.mutations.isEmpty)
    }

    @Test func aSyncAlreadyInFlightDoesNotTurnAutoMergeBackOff() async throws {
        let github = makeGitHub(SyncFixture(authored: [switchable(1)]).data)
        let store = try makeStore(github)
        await store.requestSync().value
        github.hold()

        let sync = store.requestSync()
        let enabling = store.enableAutoMerge("PR_1")
        github.release()
        await sync.value
        await enabling?.value

        #expect(store.family?.first?.isAutoMergeEnabled == true)
    }
}
