/// Whether the user gave RocketMac a privacy permission.
public enum PermissionStatus: Equatable, Sendable {
    case granted
    case denied
    /// The user hasn't been asked yet.
    case notDetermined
}
