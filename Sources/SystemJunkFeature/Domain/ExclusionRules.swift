import RocketMacCore
import Foundation

/// Names of items that must never be offered for removal.
public struct ExclusionRules: Sendable {
    private let protectedNames: Set<String>

    public init(protectedNames: Set<String>) {
        self.protectedNames = protectedNames
    }

    public func excludes(_ url: URL) -> Bool {
        protectedNames.contains(url.lastPathComponent)
    }
}

public extension ExclusionRules {
    /// Caches that hold sync state or credentials, which are always kept (see
    /// `SyncStateCaches`), and RocketMac's own.
    static let standard = ExclusionRules(protectedNames: SyncStateCaches.names.union([AppIdentity.bundleIdentifier]))
}
