// swift-tools-version: 6.0
import Foundation
import PackageDescription

/// Info.plist embedded in the executable, so launches from Xcode or `swift run`
/// get the same identity and languages as the bundled app.
let infoPlistPath = URL(filePath: #filePath)
    .deletingLastPathComponent()
    .appending(path: "Support/Info.plist")
    .path

let package = Package(
    name: "RocketMac",
    defaultLocalization: "en",
    platforms: [.macOS(.v13)],
    products: [
        .executable(name: "RocketMac", targets: ["RocketMacApp"])
    ],
    targets: [
        // Same binary target and checksum as Sparkle's official 2.10.1 manifest.
        // Fetch the release directly instead of cloning its entire Git history.
        .binaryTarget(
            name: "Sparkle",
            url: "https://github.com/sparkle-project/Sparkle/releases/download/2.10.1/Sparkle-for-Swift-Package-Manager.zip",
            checksum: "4c2e48a3e50ebcc2c88a58a4c7264a1a99c3c31857ce754357afb9cdb323022a"
        ),
        .target(name: "RocketMacCore"),
        .target(
            name: "RocketMacUI",
            dependencies: ["RocketMacCore"],
            resources: [.process("Resources")]
        ),
        .target(
            name: "SystemJunkFeature",
            dependencies: ["RocketMacCore", "RocketMacUI"],
            resources: [.process("Resources")]
        ),
        .target(
            name: "LargeFilesFeature",
            dependencies: ["RocketMacCore", "RocketMacUI"],
            resources: [.process("Resources")]
        ),
        .target(
            name: "MaintenanceFeature",
            dependencies: ["RocketMacCore", "RocketMacUI"],
            resources: [.process("Resources")]
        ),
        .target(
            name: "UninstallerFeature",
            dependencies: ["RocketMacCore", "RocketMacUI"],
            resources: [.process("Resources")]
        ),
        .target(
            name: "DuplicatesFeature",
            dependencies: ["RocketMacCore", "RocketMacUI"],
            resources: [.process("Resources")]
        ),
        .target(
            name: "DiskMapFeature",
            dependencies: ["RocketMacCore", "RocketMacUI"],
            resources: [.process("Resources")]
        ),
        .target(
            name: "PrivacyFeature",
            dependencies: ["RocketMacCore", "RocketMacUI"],
            resources: [.process("Resources")]
        ),
        .target(
            name: "LoginItemsFeature",
            dependencies: ["RocketMacCore", "RocketMacUI"],
            resources: [.process("Resources")]
        ),
        .target(
            name: "MonitorFeature",
            dependencies: ["RocketMacCore", "RocketMacUI"],
            resources: [.process("Resources")]
        ),
        .target(
            name: "SecurityFeature",
            dependencies: ["RocketMacCore", "RocketMacUI"],
            resources: [.process("Resources")]
        ),
        .target(
            name: "MalwareFeature",
            dependencies: ["RocketMacCore", "RocketMacUI"],
            resources: [.process("Resources")]
        ),
        .target(
            name: "OnboardingFeature",
            dependencies: ["RocketMacCore", "RocketMacUI"],
            resources: [.process("Resources")]
        ),
        .executableTarget(
            name: "RocketMacApp",
            dependencies: [
                "RocketMacCore", "RocketMacUI", "SystemJunkFeature", "UninstallerFeature",
                "LargeFilesFeature", "DiskMapFeature", "DuplicatesFeature", "MaintenanceFeature",
                "LoginItemsFeature", "PrivacyFeature", "MonitorFeature", "SecurityFeature", "MalwareFeature",
                "OnboardingFeature", "Sparkle"
            ],
            resources: [.process("Resources")],
            linkerSettings: [
                .unsafeFlags([
                    "-Xlinker", "-rpath",
                    "-Xlinker", "@executable_path/../Frameworks",
                    "-Xlinker", "-sectcreate",
                    "-Xlinker", "__TEXT",
                    "-Xlinker", "__info_plist",
                    "-Xlinker", infoPlistPath
                ])
            ]
        ),
        .testTarget(name: "RocketMacCoreTests", dependencies: ["RocketMacCore"]),
        .testTarget(
            name: "SystemJunkFeatureTests",
            dependencies: ["SystemJunkFeature", "RocketMacCore"]
        ),
        .testTarget(
            name: "LargeFilesFeatureTests",
            dependencies: ["LargeFilesFeature", "RocketMacCore"]
        ),
        .testTarget(
            name: "MaintenanceFeatureTests",
            dependencies: ["MaintenanceFeature", "RocketMacCore"]
        ),
        .testTarget(
            name: "UninstallerFeatureTests",
            dependencies: ["UninstallerFeature", "RocketMacCore"]
        ),
        .testTarget(
            name: "DuplicatesFeatureTests",
            dependencies: ["DuplicatesFeature", "RocketMacCore"]
        ),
        .testTarget(
            name: "DiskMapFeatureTests",
            dependencies: ["DiskMapFeature", "RocketMacCore"]
        ),
        .testTarget(
            name: "PrivacyFeatureTests",
            dependencies: ["PrivacyFeature", "RocketMacCore"]
        ),
        .testTarget(
            name: "LoginItemsFeatureTests",
            dependencies: ["LoginItemsFeature", "RocketMacCore"]
        ),
        .testTarget(
            name: "MonitorFeatureTests",
            dependencies: ["MonitorFeature", "RocketMacCore"]
        ),
        .testTarget(
            name: "SecurityFeatureTests",
            dependencies: ["SecurityFeature", "RocketMacCore"]
        ),
        .testTarget(
            name: "MalwareFeatureTests",
            dependencies: ["MalwareFeature", "RocketMacCore", "RocketMacUI"]
        ),
        .testTarget(
            name: "OnboardingFeatureTests",
            dependencies: ["OnboardingFeature", "RocketMacCore"]
        ),
        .testTarget(name: "RocketMacAppTests", dependencies: ["RocketMacApp", "RocketMacCore", "RocketMacUI", "MonitorFeature"]),
        .testTarget(name: "RocketMacUITests", dependencies: ["RocketMacUI", "RocketMacCore"]),
        .testTarget(name: "LocalizationTests")
    ]
)
