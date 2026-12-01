import RocketMacCore
import DiskMapFeature
import Foundation
import Testing

struct DiskMapScannerTests {
    private let root = URL(filePath: "/Users/test")

    private func events(of scanner: DiskMapScanner) async -> [DiskMapScanEvent] {
        var events: [DiskMapScanEvent] = []
        for await event in scanner.scan() {
            events.append(event)
        }
        return events
    }

    private func map(of scanner: DiskMapScanner) async throws -> DiskNode {
        let maps = await events(of: scanner).compactMap { event in
            if case .finished(let map) = event { map } else { nil }
        }
        #expect(maps.count == 1)
        return try #require(maps.first)
    }

    /// Scans a folder on disk with the walker the disk map uses: hidden items included and
    /// packages measured whole.
    private func map(of folder: TemporaryFolder, grouping: SmallItemGrouping = .off) async throws -> DiskNode {
        let scanner = DiskMapScanner(root: folder.root, walker: DiskMapScanner.walker(), grouping: grouping)
        return try await map(of: scanner)
    }

    private func child(_ name: String, of node: DiskNode) throws -> DiskNode {
        try #require(node.children.first { $0.name == name })
    }

    // MARK: Folders on disk

    @Test func addsUpTheSpaceOfEveryFolderOnDisk() async throws {
        let folder = try TemporaryFolder()
        try folder.makeFile("Movies/Trips/beach.mov", size: 400_000)
        try folder.makeFile("Movies/clip.mov", size: 100_000)
        try folder.makeFile("Documents/report.pdf", size: 50_000)

        let map = try await map(of: folder)
        let movies = try child("Movies", of: map)

        #expect(map.url == folder.root)
        #expect(map.size == (try folder.allocatedSize(of: "Movies/Trips/beach.mov", "Movies/clip.mov", "Documents/report.pdf")))
        #expect(map.fileCount == 3)
        #expect(movies.size == (try folder.allocatedSize(of: "Movies/Trips/beach.mov", "Movies/clip.mov")))
        #expect(movies.fileCount == 2)
    }

    @Test func listsTheLargestItemsFirst() async throws {
        let folder = try TemporaryFolder()
        try folder.makeFile("Documents/report.pdf", size: 50_000)
        try folder.makeFile("Movies/clip.mov", size: 100_000)
        try folder.makeFile("Movies/Trips/beach.mov", size: 400_000)
        try folder.makeFile("notes.txt", size: 70_000)

        let map = try await map(of: folder)

        #expect(map.children.map(\.name) == ["Movies", "notes.txt", "Documents"])
        #expect(try child("Movies", of: map).children.map(\.name) == ["Trips", "clip.mov"])
    }

    @Test func countsSmallItemsOnDiskTogether() async throws {
        let folder = try TemporaryFolder()
        try folder.makeFile("big.bin", size: 2_000_000)
        try folder.makeFile("a.txt")
        try folder.makeFile("b.txt")
        try folder.makeFile("Notes/c.txt")

        let map = try await map(of: folder, grouping: SmallItemGrouping())

        #expect(map.children.map(\.name) == ["big.bin"])
        #expect(map.otherItems?.itemCount == 3)
        #expect(map.otherItems?.fileCount == 3)
        #expect(map.otherItems?.size == (try folder.allocatedSize(of: "a.txt", "b.txt", "Notes/c.txt")))
    }

    @Test func measuresPackagesWholeWithoutEnteringThem() async throws {
        let folder = try TemporaryFolder()
        try folder.makeFile("Applications/Tool.app/Contents/MacOS/Tool", size: 200_000)
        try folder.makeFile("Applications/Tool.app/Contents/Resources/big.bin", size: 300_000)
        try folder.makeFile("notes.txt")

        let map = try await map(of: folder)
        let tool = try child("Tool.app", of: child("Applications", of: map))

        #expect(tool.kind == .package)
        #expect(tool.children.isEmpty)
        #expect(tool.fileCount == 1)
        #expect(tool.size == (try folder.allocatedSize(
            of: "Applications/Tool.app/Contents/MacOS/Tool",
            "Applications/Tool.app/Contents/Resources/big.bin"
        )))
        #expect(map.fileCount == 2)
    }

    /// Like `~/Library`, which Finder hides, and the folders of tools, such as `~/.npm`.
    @Test func measuresHiddenItemsToo() async throws {
        let folder = try TemporaryFolder()
        try folder.makeFile("Library/Caches/cache.bin", size: 300_000)
        try folder.hide("Library")
        try folder.makeFile(".cache/tool/big.bin", size: 200_000)
        try folder.makeFile(".zshrc", size: 1_000)
        try folder.makeFile("visible.txt", size: 50_000)

        let map = try await map(of: folder)

        #expect(map.children.map(\.name) == ["Library", ".cache", "visible.txt", ".zshrc"])
        #expect(try child("Library", of: map).size == (try folder.allocatedSize(of: "Library/Caches/cache.bin")))
        #expect(try child(".cache", of: map).size == (try folder.allocatedSize(of: ".cache/tool/big.bin")))
        #expect(map.size == (try folder.allocatedSize(of: "Library/Caches/cache.bin", ".cache/tool/big.bin", ".zshrc", "visible.txt")))
        #expect(map.fileCount == 4)
    }

    @Test func neverFollowsSymbolicLinks() async throws {
        let folder = try TemporaryFolder()
        let elsewhere = try TemporaryFolder()
        try elsewhere.makeFile("big.bin", size: 500_000)
        try folder.makeFile("notes.txt")
        try FileManager.default.createSymbolicLink(at: folder.root.appending(path: "Link"), withDestinationURL: elsewhere.root)

        let map = try await map(of: folder)

        #expect(map.children.map(\.name) == ["notes.txt"])
        #expect(map.fileCount == 1)
    }

    // MARK: Folders that couldn't be read

    /// Its permissions keep everyone out of the folder but root, as macOS keeps apps without
    /// Full Disk Access out of private folders such as Mail.
    @Test(.enabled(if: getuid() != 0, "Root reads every folder."))
    func marksTheFoldersItCannotRead() async throws {
        let folder = try TemporaryFolder()
        try folder.makeFile("Documents/report.pdf", size: 50_000)
        try folder.makeFile("Private/secret.bin", size: 500_000)
        try folder.setPermissions("Private", to: 0)
        defer { _ = try? folder.setPermissions("Private", to: 0o755) }

        let map = try await map(of: folder, grouping: SmallItemGrouping())
        let locked = try child("Private", of: map)

        #expect(locked.isUnreadable)
        #expect(locked.size == 0)
        #expect(map.unreadableFolderCount == 1)
        #expect(map.size == (try folder.allocatedSize(of: "Documents/report.pdf")))
        #expect(map.fileCount == 1)
    }

    // MARK: Protected folders

    /// Scans `home` as the map scans the home folder, with Full Disk Access as `fullDiskAccess` says.
    private func mapOfHome(_ home: TemporaryFolder, fullDiskAccess: FakeFullDiskAccess) async throws -> DiskNode {
        let scanner = DiskMapScanner(
            root: home.root,
            protectedFolders: .appContainers(in: home.root, fullDiskAccess: fullDiskAccess),
            makeWalker: { DiskMapScanner.walker(leavingOut: $0) },
            grouping: .off
        )
        return try await map(of: scanner)
    }

    /// Looking inside them would make macOS ask the user about data from other apps.
    @Test func leavesAppContainersOutWithoutFullDiskAccess() async throws {
        let home = try TemporaryFolder()
        try home.makeFile("Library/Caches/cache.bin", size: 50_000)
        try home.makeFile("Library/Containers/com.example.app/Data/big.bin", size: 500_000)
        try home.makeFile("Library/Group Containers/group.com.example/shared.bin", size: 300_000)

        let map = try await mapOfHome(home, fullDiskAccess: FakeFullDiskAccess(granted: false))
        let library = try child("Library", of: map)

        #expect(library.children.map(\.name) == ["Caches", "Containers", "Group Containers"])
        #expect(try child("Containers", of: library).isUnreadable)
        #expect(try child("Group Containers", of: library).isUnreadable)
        #expect(map.unreadableFolderCount == 2)
        #expect(map.size == (try home.allocatedSize(of: "Library/Caches/cache.bin")))
        #expect(map.fileCount == 1)
    }

    @Test func measuresAppContainersWithFullDiskAccess() async throws {
        let home = try TemporaryFolder()
        try home.makeFile("Library/Containers/com.example.app/Data/big.bin", size: 500_000)
        try home.makeFile("Library/Group Containers/group.com.example/shared.bin", size: 300_000)

        let map = try await mapOfHome(home, fullDiskAccess: FakeFullDiskAccess(granted: true))
        let containers = try child("Containers", of: child("Library", of: map))

        #expect(!containers.isUnreadable)
        #expect(containers.size == (try home.allocatedSize(of: "Library/Containers/com.example.app/Data/big.bin")))
        #expect(map.unreadableFolderCount == 0)
        #expect(map.fileCount == 2)
    }

    @Test func leavesOutOnlyTheAppContainersThatExist() async throws {
        let home = try TemporaryFolder()
        try home.makeFile("Library/Containers/com.example.app/Data/big.bin", size: 500_000)

        let map = try await mapOfHome(home, fullDiskAccess: FakeFullDiskAccess(granted: false))

        #expect(try child("Library", of: map).children.map(\.name) == ["Containers"])
        #expect(map.unreadableFolderCount == 1)
    }

    /// Access can be granted while the app runs, so it's checked again on each scan.
    @Test func checksFullDiskAccessWhenEachScanStarts() async throws {
        let home = try TemporaryFolder()
        try home.makeFile("Library/Containers/com.example.app/Data/big.bin", size: 500_000)
        let fullDiskAccess = FakeFullDiskAccess(granted: false)
        let scanner = DiskMapScanner(
            root: home.root,
            protectedFolders: .appContainers(in: home.root, fullDiskAccess: fullDiskAccess),
            makeWalker: { DiskMapScanner.walker(leavingOut: $0) }
        )

        let before = try await map(of: scanner)
        fullDiskAccess.grant()
        let after = try await map(of: scanner)

        #expect(before.unreadableFolderCount == 1)
        #expect(after.unreadableFolderCount == 0)
        #expect(fullDiskAccess.checks == 2)
    }

    @Test func neverAsksForFullDiskAccessWithoutProtectedFolders() async throws {
        let fullDiskAccess = FakeFullDiskAccess(granted: false)
        let walker = StubWalker(root: root, sizes: [10])
        let scanner = DiskMapScanner(
            root: root,
            protectedFolders: ProtectedFolders([], fullDiskAccess: fullDiskAccess),
            makeWalker: { _ in walker }
        )

        _ = try await map(of: scanner)

        #expect(fullDiskAccess.checks == 0)
    }

    // MARK: Progress

    @Test func reportsFilesAndBytesEveryIntervalAndAtTheEnd() async {
        let scanner = DiskMapScanner(
            root: root,
            walker: StubWalker(root: root, sizes: [10, 20, 30, 40, 50, 60, 70]),
            progressInterval: 3
        )

        let progress = await events(of: scanner).compactMap { event in
            if case .progress(let progress) = event { progress } else { nil }
        }

        #expect(progress == [
            DiskMapProgress(fileCount: 3, byteCount: 60),
            DiskMapProgress(fileCount: 6, byteCount: 210),
            DiskMapProgress(fileCount: 7, byteCount: 280)
        ])
    }

    @Test func endsWithTheMapAfterTheLastProgress() async throws {
        let scanner = DiskMapScanner(root: root, walker: StubWalker(root: root, sizes: [10, 20, 30]), progressInterval: 3)

        let events = await events(of: scanner)

        #expect(events.count == 2)
        #expect(events.first == .progress(DiskMapProgress(fileCount: 3, byteCount: 60)))
        let map = try await map(of: scanner)
        #expect(events.last == .finished(map))
        #expect(map.size == 60)
    }

    @Test func mapsAnEmptyFolder() async {
        let scanner = DiskMapScanner(root: root, walker: StubWalker(root: root, sizes: []))

        #expect(await events(of: scanner) == [
            .progress(DiskMapProgress()),
            .finished(DiskNode(url: root, kind: .folder, size: 0, fileCount: 0))
        ])
    }

    @Test func startsFromTheHomeFolderByDefault() {
        let scanner = DiskMapScanner(walker: StubWalker(root: root, sizes: []))

        #expect(scanner.root == FileManager.default.homeDirectoryForCurrentUser)
    }

    @Test func mapsTheHomeFolderOfTheCurrentUser() {
        #expect(DiskMapScanner.home().root == FileManager.default.homeDirectoryForCurrentUser)
    }

    // MARK: Cancellation

    @Test(.timeLimit(.minutes(1)))
    func stopsWalkingWhenTheConsumerStopsListening() async {
        let walker = EndlessWalker()
        let scanner = DiskMapScanner(root: root, walker: walker, progressInterval: 10)

        for await _ in scanner.scan() {
            break
        }

        for await _ in walker.finished {}
    }
}
