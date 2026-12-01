import MonitorFeature
@testable import RocketMacApp
import RocketMacCore
import Testing

@MainActor
struct LegacySettingsTests {
    /// The settings have kept the keys CleanMac used, so the values brought over take effect.
    @Test func bringsOverEverySettingOfTheSettingsWindow() {
        let settingKeys = [
            AppSettings.language.key,
            SoundEffectSettings.isEnabled.key,
            ScanSettings.excludedFolders.key,
            MonitorSettings.refreshInterval.key,
            MonitorSettings.showsMenuBarExtra.key,
            MonitorSettings.showsCPUInMenuBar.key
        ]

        #expect(Set(settingKeys).isSubset(of: LegacySettings.keys))
    }

    @Test func bringsOverTheChoicesOfCleanMac() {
        let cleanMac = InMemoryPreferenceStorage([
            "AppleLanguages": ["es"],
            "monitor.showsMenuBarExtra": false,
            "SUEnableAutomaticChecks": true
        ])
        let storage = InMemoryPreferenceStorage()

        LegacySettings.migration.run(from: cleanMac, into: storage)

        let preferences = Preferences(storage: storage)
        #expect(preferences.value(of: AppSettings.language) == .spanish)
        #expect(!preferences.value(of: MonitorSettings.showsMenuBarExtra))
        #expect(storage.value(forKey: "SUEnableAutomaticChecks") as? Bool == true)
    }

    /// RocketMac has to ask for the permissions again, so the onboarding shows once more.
    @Test func leavesTheOnboardingToShowAgain() {
        let cleanMac = InMemoryPreferenceStorage(["onboarding.completed": true, "onboarding.hadFullDiskAccess": true])
        let storage = InMemoryPreferenceStorage()

        LegacySettings.migration.run(from: cleanMac, into: storage)

        #expect(storage.value(forKey: "onboarding.completed") == nil)
        #expect(storage.value(forKey: "onboarding.hadFullDiskAccess") == nil)
    }
}
