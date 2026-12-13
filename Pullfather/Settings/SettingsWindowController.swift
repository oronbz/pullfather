import AppKit
import KeyboardShortcuts
import SwiftUI

final class SettingsWindowController: NSObject, NSWindowDelegate {
    private let account: Account
    private let preferences: Preferences
    private let notifications: NotificationAccess
    private let launchAtLogin: LaunchAtLogin
    private let activation: ActivationHandoff
    private let version: String
    private let updates: UpdateChecker
    private let upgrader: Upgrader

    init(account: Account, preferences: Preferences, notifications: NotificationAccess, launchAtLogin: LaunchAtLogin, activation: ActivationHandoff, version: String, updates: UpdateChecker, upgrader: Upgrader) {
        self.account = account
        self.preferences = preferences
        self.notifications = notifications
        self.launchAtLogin = launchAtLogin
        self.activation = activation
        self.version = version
        self.updates = updates
        self.upgrader = upgrader
    }

    private lazy var window: NSWindow = {
        let controller = NSHostingController(rootView: SettingsView(account: account, preferences: preferences, notifications: notifications, launchAtLogin: launchAtLogin, version: version, updates: updates, upgrader: upgrader))
        controller.sizingOptions = .preferredContentSize
        let window = NSWindow(contentViewController: controller)
        window.title = "Settings"
        window.styleMask = [.titled, .closable, .fullSizeContentView]
        window.titlebarAppearsTransparent = true
        window.titleVisibility = .hidden
        window.backgroundColor = Palette.windowBackground
        window.isReleasedWhenClosed = false
        window.delegate = self
        window.center()
        return window
    }()

    func show() {
        launchAtLogin.refresh()
        activation.activate()
        window.makeKeyAndOrderFront(nil)
    }

    func windowDidBecomeKey(_ notification: Notification) {
        Task { [notifications] in await notifications.refresh() }
    }

    func windowWillClose(_ notification: Notification) {
        activation.handBack(leaving: window)
    }
}

struct SettingsView: View {
    let account: Account
    let preferences: Preferences
    let notifications: NotificationAccess
    let launchAtLogin: LaunchAtLogin
    let version: String
    let updates: UpdateChecker
    let upgrader: Upgrader

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Settings")
                .font(Font(Typography.title))
                .foregroundStyle(Palette.textPrimary)
                .padding(.horizontal, 10)
            AccountPane(account: account)
            BusinessPane(preferences: preferences)
            FamilyPane(preferences: preferences)
            NotificationsPane(preferences: preferences, notifications: notifications)
            SyncPane(preferences: preferences)
            AppearancePane(preferences: preferences)
            MenuBarPane(preferences: preferences)
            GeneralPane(account: account, launchAtLogin: launchAtLogin, version: version, updates: updates, upgrader: upgrader)
        }
        .padding(.horizontal, 20)
        .padding(.top, 4)
        .padding(.bottom, 24)
        .frame(width: 480, alignment: .topLeading)
        .background(Palette.windowSurface)
    }
}

private struct AccountPane: View {
    let account: Account
    @State private var isChangingToken = false

    var body: some View {
        NoirSection(title: "Account") {
            switch account.state {
            case .signedOut:
                TokenForm(account: account)
                    .padding(10)
                    .background(Palette.rowHighlight, in: .rect(cornerRadius: Noir.rowRadius))
            case .signedIn(let login):
                NoirRow {
                    Text(SignedInLine.text(for: login))
                    Spacer()
                    Button(isChangingToken ? "Cancel" : "Change Token…") { isChangingToken.toggle() }
                        .buttonStyle(.noir)
                    Button("Sign Out") {
                        isChangingToken = false
                        account.signOut()
                    }
                    .buttonStyle(.noir)
                }
                if isChangingToken {
                    TokenForm(account: account) { isChangingToken = false }
                        .padding(10)
                        .background(Palette.rowHighlight, in: .rect(cornerRadius: Noir.rowRadius))
                }
            }
        }
    }
}

private struct BusinessPane: View {
    @Bindable var preferences: Preferences

    var body: some View {
        NoirSection(title: "Business") {
            NoirRow {
                Text("Show first")
                Spacer()
                Picker("Show first", selection: $preferences.businessOrder) {
                    Text("Newest").tag(BusinessOrder.newestFirst)
                    Text("Longest waiting").tag(BusinessOrder.oldestFirst)
                }
                .labelsHidden()
                .pickerStyle(.segmented)
                .controlSize(.small)
                .tint(Palette.commitRed)
                .fixedSize()
            }
            NoirRow {
                Text("Show Checks")
                Spacer()
                Toggle("Show Checks", isOn: $preferences.showsBusinessChecks)
                    .labelsHidden()
                    .toggleStyle(.switch)
                    .controlSize(.small)
                    .tint(Palette.commitRed)
            }
            NoirRow {
                Text("Include team favors")
                Spacer()
                Toggle("Include team favors", isOn: $preferences.includesTeamFavors)
                    .labelsHidden()
                    .toggleStyle(.switch)
                    .controlSize(.small)
                    .tint(Palette.commitRed)
            }
        }
    }
}

private struct FamilyPane: View {
    @Bindable var preferences: Preferences

    var body: some View {
        NoirSection(title: "Family") {
            NoirRow {
                Text("Show Checks")
                Spacer()
                Toggle("Show Checks", isOn: $preferences.showsFamilyChecks)
                    .labelsHidden()
                    .toggleStyle(.switch)
                    .controlSize(.small)
                    .tint(Palette.commitRed)
            }
        }
    }
}

private struct NotificationsPane: View {
    @Bindable var preferences: Preferences
    let notifications: NotificationAccess

    var body: some View {
        NoirSection(title: "Notifications") {
            NotificationToggle(title: "Notify when a favor is asked", isOn: $preferences.notifiesArrivals)
            NotificationToggle(title: "Notify when an offer is answered", isOn: $preferences.notifiesVerdicts)
            if notifications.showsHint {
                NoirRow {
                    Text("macOS has notifications turned off.")
                        .foregroundStyle(Palette.textSecondary)
                    Spacer()
                    Button("Open Notifications") { notifications.openSystemSettings() }
                        .buttonStyle(.noir)
                }
            }
        }
    }
}

private struct NotificationToggle: View {
    let title: String
    @Binding var isOn: Bool

    var body: some View {
        NoirRow {
            Text(title)
            Spacer()
            Toggle(title, isOn: $isOn)
                .labelsHidden()
                .toggleStyle(.switch)
                .controlSize(.small)
                .tint(Palette.commitRed)
        }
    }
}

private struct SyncPane: View {
    @Bindable var preferences: Preferences

    var body: some View {
        NoirSection(title: "Sync") {
            NoirRow {
                Text("Refresh interval")
                Spacer()
                Picker("Refresh interval", selection: $preferences.refreshInterval) {
                    ForEach(RefreshInterval.allCases, id: \.self) { interval in
                        Text("\(interval.rawValue) min").tag(interval)
                    }
                }
                .labelsHidden()
                .pickerStyle(.segmented)
                .controlSize(.small)
                .tint(Palette.commitRed)
                .fixedSize()
            }
        }
    }
}

private struct AppearancePane: View {
    @Bindable var preferences: Preferences

    var body: some View {
        NoirSection(title: "Appearance") {
            NoirRow {
                Text("Theme")
                Spacer()
                Picker("Theme", selection: $preferences.theme) {
                    Text("Noir").tag(Theme.noir)
                    Text("Bone").tag(Theme.bone)
                    Text("System").tag(Theme.system)
                }
                .labelsHidden()
                .pickerStyle(.segmented)
                .controlSize(.small)
                .tint(Palette.commitRed)
                .fixedSize()
            }
        }
    }
}

private struct MenuBarPane: View {
    @Bindable var preferences: Preferences

    var body: some View {
        NoirSection(title: "Menu Bar") {
            NoirRow {
                Text("Counter")
                Spacer()
                Picker("Counter", selection: $preferences.countMode) {
                    Text("Business").tag(CountMode.business)
                    Text("Family").tag(CountMode.family)
                    Text("No counter").tag(CountMode.off)
                }
                .labelsHidden()
                .pickerStyle(.segmented)
                .controlSize(.small)
                .tint(Palette.commitRed)
                .fixedSize()
            }
        }
    }
}

private struct GeneralPane: View {
    let account: Account
    let launchAtLogin: LaunchAtLogin
    let version: String
    let updates: UpdateChecker
    let upgrader: Upgrader
    @State private var hasChecked = false

    var body: some View {
        NoirSection(title: "General") {
            NoirRow {
                Text("Launch at Login")
                Spacer()
                Toggle("Launch at Login", isOn: Binding(get: { launchAtLogin.isEnabled }, set: launchAtLogin.setEnabled))
                    .labelsHidden()
                    .toggleStyle(.switch)
                    .controlSize(.small)
                    .tint(Palette.commitRed)
            }
            NoirRow {
                Text("Global hotkey")
                Spacer()
                KeyboardShortcuts.Recorder(for: .togglePanel)
                    .controlSize(.small)
                    .fixedSize()
            }
            if launchAtLogin.needsApproval {
                NoirRow {
                    Text("Approve The Pullfather in Login Items to finish.")
                        .foregroundStyle(Palette.textSecondary)
                    Spacer()
                    Button("Open Login Items") { launchAtLogin.openSystemSettings() }
                        .buttonStyle(.noir)
                }
            }
            if let error = launchAtLogin.error {
                Text(error)
                    .font(.system(size: 11.5))
                    .foregroundStyle(Palette.checksFailing)
                    .padding(.horizontal, 10)
            }
            NoirRow {
                Text("Version")
                Spacer()
                Text(version)
                    .foregroundStyle(Palette.textSecondary)
                    .textSelection(.enabled)
                if let checkResult {
                    Text("· \(checkResult)")
                        .foregroundStyle(Palette.textSecondary)
                }
                updateButton
            }
            if let failure = upgrader.failure {
                Text(failure)
                    .font(.system(size: 11.5))
                    .foregroundStyle(Palette.checksFailing)
                    .padding(.horizontal, 10)
            }
        }
    }

    @ViewBuilder
    private var updateButton: some View {
        if let release = updates.newerRelease {
            Button(upgrader.isUpgrading ? "Updating…" : "Update to \(release.version)") { upgrader.upgrade() }
                .buttonStyle(.noir)
                .disabled(upgrader.isUpgrading)
                .help("Upgrade with Homebrew and relaunch")
        } else {
            Button(updates.isChecking ? "Checking…" : "Check for Updates") {
                hasChecked = true
                updates.check()
            }
            .buttonStyle(.noir)
            .disabled(updates.isChecking || account.token == nil)
            .help(account.token == nil ? "Sign in to check for updates" : "")
        }
    }

    private var checkResult: String? {
        guard hasChecked, !updates.isChecking, updates.newerRelease == nil else { return nil }
        return updates.lastCheckFailed ? "Couldn't check" : "Up to date"
    }
}

#if DEBUG
#Preview("Signed out") {
    BothAppearances {
        SettingsView(account: .preview(signedIn: false), preferences: .preview, notifications: .preview(isOff: false), launchAtLogin: LaunchAtLogin(), version: "0.4.0", updates: .preview(), upgrader: .preview())
            .frame(minHeight: 370, maxHeight: .infinity, alignment: .top)
            .background(Palette.windowSurface)
    }
}

#Preview("Signed in") {
    BothAppearances {
        SettingsView(account: .preview(signedIn: true), preferences: .preview, notifications: .preview(isOff: true), launchAtLogin: LaunchAtLogin(), version: "0.4.0", updates: .preview(), upgrader: .preview())
            .fixedSize()
    }
}
#endif
