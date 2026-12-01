import RocketMacCore

/// The settings of CleanMac, as the app was called until 1.0.0.
///
/// Its bundle identifier, and so the domain macOS keeps its defaults in, changed with the
/// name, so RocketMac brings them over on its first launch. The old domain is only read: it
/// stays for the old app, which the user removes like any other.
enum LegacySettings {
    /// Defaults domain of CleanMac, its bundle identifier.
    static let domainName = "io.github.cleanmac"

    /// What the user chose in CleanMac 1.0.0, under the keys it used.
    ///
    /// The settings of the Settings window, and Sparkle's choice of checking for updates.
    /// The onboarding isn't brought over: macOS grants permissions to an app by its bundle
    /// identifier, so RocketMac has to ask for them again, and the onboarding explains how.
    static let keys = [
        "AppleLanguages",
        "soundEffects.isEnabled",
        "scans.excludedFolders",
        "monitor.refreshInterval",
        "monitor.showsMenuBarExtra",
        "monitor.showsCPUInMenuBar",
        "SUEnableAutomaticChecks",
        "SUAutomaticallyUpdate"
    ]

    static let migration = PreferenceMigration(keys: keys, markerKey: "legacySettings.imported")
}
