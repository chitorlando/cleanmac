/// Brings preferences kept somewhere else into the app's storage, once: those of an earlier
/// version of the app that kept them under another name.
///
/// Copies only `keys`, and never over a value the storage already has. What it copies from
/// is only read, so it stays as it was. When done, it keeps a marker under `markerKey`, so it
/// never runs again, not even after the user changes those preferences.
public struct PreferenceMigration: Sendable {
    /// Keys of the preferences to bring.
    public let keys: [String]
    /// Key of the marker that tells the migration already ran.
    public let markerKey: String

    public init(keys: [String], markerKey: String) {
        self.keys = keys
        self.markerKey = markerKey
    }

    /// Copies into `storage` what `source` kept under `keys`, unless it already did.
    @MainActor
    public func run(from source: any PreferenceReading, into storage: any PreferenceStorage) {
        guard storage.value(forKey: markerKey) == nil else { return }
        for key in keys where storage.value(forKey: key) == nil {
            if let value = source.value(forKey: key) {
                storage.set(value, forKey: key)
            }
        }
        storage.set(true, forKey: markerKey)
    }
}
