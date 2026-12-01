import RocketMacCore
import Foundation
import LargeFilesFeature

/// Emits the events a test sends it, when it sends them, so the test can look at the view
/// model in the middle of a scan. Good for a single scan, wherever it looks.
final class ManualLargeFileScanner: LargeFileScanning {
    private let stream: AsyncStream<LargeFileScanEvent>
    private let continuation: AsyncStream<LargeFileScanEvent>.Continuation

    init() {
        var continuation: AsyncStream<LargeFileScanEvent>.Continuation!
        stream = AsyncStream { continuation = $0 }
        self.continuation = continuation
    }

    func scope(limitedTo url: URL, excluding excludedFolders: [URL]) -> ScanScope? { .folder(url) }

    func scan(
        _ scope: ScanScope,
        excluding excludedFolders: [URL],
        criteria: LargeFileCriteria
    ) -> AsyncStream<LargeFileScanEvent> { stream }

    func send(_ event: LargeFileScanEvent) {
        continuation.yield(event)
    }

    func finish() {
        continuation.finish()
    }
}
