import RocketMacCore
import Testing

@MainActor
struct PreferenceMigrationTests {
    private let migration = PreferenceMigration(keys: ["interval", "languages"], markerKey: "migrated")

    @Test func copiesTheListedPreferences() {
        let source = InMemoryPreferenceStorage(["interval": 5, "languages": ["es"]])
        let storage = InMemoryPreferenceStorage()

        migration.run(from: source, into: storage)

        #expect(storage.value(forKey: "interval") as? Int == 5)
        #expect(storage.value(forKey: "languages") as? [String] == ["es"])
    }

    @Test func leavesOutWhatIsNotListed() {
        let source = InMemoryPreferenceStorage(["interval": 5, "window.frame": "0 0 800 600"])
        let storage = InMemoryPreferenceStorage()

        migration.run(from: source, into: storage)

        #expect(storage.value(forKey: "window.frame") == nil)
    }

    @Test func copiesNothingTheSourceNeverKept() {
        let storage = InMemoryPreferenceStorage()

        migration.run(from: InMemoryPreferenceStorage(["interval": 5]), into: storage)

        #expect(storage.value(forKey: "languages") == nil)
    }

    @Test func keepsWhatTheStorageAlreadyHas() {
        let storage = InMemoryPreferenceStorage(["interval": 1])

        migration.run(from: InMemoryPreferenceStorage(["interval": 5]), into: storage)

        #expect(storage.value(forKey: "interval") as? Int == 1)
    }

    @Test func leavesTheSourceAsItWas() {
        let source = InMemoryPreferenceStorage(["interval": 5])

        migration.run(from: source, into: InMemoryPreferenceStorage())

        #expect(source.value(forKey: "interval") as? Int == 5)
        #expect(source.value(forKey: "migrated") == nil)
    }

    @Test func runsOnlyOnce() {
        let storage = InMemoryPreferenceStorage()
        migration.run(from: InMemoryPreferenceStorage(), into: storage)

        migration.run(from: InMemoryPreferenceStorage(["interval": 5]), into: storage)

        #expect(storage.value(forKey: "interval") == nil)
    }

    /// The user may go back to a default afterwards, which keeps nothing under its key.
    @Test func doesNotBringBackAPreferenceTheUserResetAfterwards() {
        let source = InMemoryPreferenceStorage(["interval": 5])
        let storage = InMemoryPreferenceStorage()
        migration.run(from: source, into: storage)
        storage.removeValue(forKey: "interval")

        migration.run(from: source, into: storage)

        #expect(storage.value(forKey: "interval") == nil)
    }

    @Test func marksThatItRan() {
        let storage = InMemoryPreferenceStorage()

        migration.run(from: InMemoryPreferenceStorage(), into: storage)

        #expect(storage.value(forKey: "migrated") as? Bool == true)
    }
}
