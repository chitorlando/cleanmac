import Foundation
import RocketMacCore

/// Every junk category RocketMac knows about and where to find it.
public enum JunkCatalog {
    /// - Parameter fullDiskAccess: Tells whether the scan may look at the Trash of other volumes.
    public static func scanners(
        home: URL,
        reader: any DirectoryReading,
        sizer: any SizeCalculating,
        fullDiskAccess: any FullDiskAccessChecking
    ) -> [any JunkScanner] {
        let folders: [any JunkScanner] = entries(home: home).map { category, locations in
            DirectoryJunkScanner(
                category: category,
                locations: locations,
                reader: reader,
                sizer: sizer
            )
        }
        let trash = TrashJunkScanner(reader: TrashSizeReader(home: home, sizer: sizer, fullDiskAccess: fullDiskAccess))
        let backups = DeviceBackupScanner(folder: deviceBackups(home: home), sizer: sizer)
        return folders + [trash, backups]
    }

    /// Every folder whose items are offered as junk, for the home folder `home`.
    public static func locations(home: URL) -> [URL] {
        entries(home: home).flatMap { $0.1 } + [deviceBackups(home: home)]
    }

    /// The folder where Finder keeps a folder per iPhone or iPad backup.
    private static func deviceBackups(home: URL) -> URL {
        home.appending(path: "Library/Application Support/MobileSync/Backup")
    }

    private static func entries(home: URL) -> [(JunkCategory, [URL])] {
        let library = home.appending(path: "Library")
        let developer = library.appending(path: "Developer")
        return [
            (.userCaches, [library.appending(path: "Caches")]),
            (.userLogs, [library.appending(path: "Logs")]),
            (.xcodeDerivedData, [developer.appending(path: "Xcode/DerivedData")]),
            (.deviceSupport, [
                developer.appending(path: "Xcode/iOS DeviceSupport"),
                developer.appending(path: "Xcode/watchOS DeviceSupport"),
                developer.appending(path: "Xcode/tvOS DeviceSupport")
            ]),
            (.simulatorCaches, [developer.appending(path: "CoreSimulator/Caches")])
        ]
    }
}

public extension JunkCategory {
    static let userCaches = JunkCategory(
        id: "user-caches",
        title: String(localized: "User Caches", bundle: .module, comment: "Junk category title."),
        summary: String(
            localized: "Temporary files apps recreate when they need them.",
            bundle: .module,
            comment: "Description of the user caches junk category."
        ),
        symbolName: "archivebox.fill"
    )

    static let userLogs = JunkCategory(
        id: "user-logs",
        title: String(localized: "User Logs", bundle: .module, comment: "Junk category title."),
        summary: String(
            localized: "Activity and diagnostic history kept by apps.",
            bundle: .module,
            comment: "Description of the user logs junk category."
        ),
        symbolName: "doc.text.fill"
    )

    static let xcodeDerivedData = JunkCategory(
        id: "xcode-derived-data",
        title: String(localized: "Xcode Derived Data", bundle: .module, comment: "Junk category title."),
        summary: String(
            localized: "Intermediate build files. Xcode recreates them on the next build.",
            bundle: .module,
            comment: "Description of the Xcode derived data junk category."
        ),
        symbolName: "hammer.fill"
    )

    static let deviceSupport = JunkCategory(
        id: "device-support",
        title: String(localized: "Device Support", bundle: .module, comment: "Junk category title."),
        summary: String(
            localized: "Debug symbols for older iOS, watchOS and tvOS versions.",
            bundle: .module,
            comment: "Description of the device support junk category."
        ),
        symbolName: "iphone.gen3"
    )

    static let simulatorCaches = JunkCategory(
        id: "simulator-caches",
        title: String(localized: "Simulator Caches", bundle: .module, comment: "Junk category title."),
        summary: String(
            localized: "Temporary data from the Xcode simulators.",
            bundle: .module,
            comment: "Description of the simulator caches junk category."
        ),
        symbolName: "macbook.and.iphone"
    )

    /// Emptying the Trash erases what it holds for good, so its bins wait for the user to pick them.
    static let trashBins = JunkCategory(
        id: "trash-bins",
        title: String(localized: "Trash", bundle: .module, comment: "Junk category title."),
        summary: String(
            localized: "Emptying it erases what you deleted for good.",
            bundle: .module,
            comment: "Description of the Trash junk category."
        ),
        symbolName: "trash",
        removal: .emptyTrash,
        preselectsItems: false
    )

    /// A backup may be the only copy of a device's data, so backups wait for the user to pick them.
    static let deviceBackups = JunkCategory(
        id: "device-backups",
        title: String(localized: "iPhone and iPad Backups", bundle: .module, comment: "Junk category title."),
        summary: String(
            localized: "Copies Finder made of your devices. Keep the latest one of each.",
            bundle: .module,
            comment: "Description of the iPhone and iPad backups junk category."
        ),
        symbolName: "ipad.and.iphone",
        preselectsItems: false
    )
}
