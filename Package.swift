// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Nachasi",
    platforms: [.macOS(.v13)],
    targets: [
        .target(
            name: "NachasiCore",
            path: "Sources/NachasiCore"
        ),
        .executableTarget(
            name: "Nachasi",
            dependencies: ["NachasiCore"],
            path: "Sources/Nachasi",
            exclude: ["Info.plist"]
        ),
        .executableTarget(
            name: "NachasiTests",
            dependencies: ["NachasiCore"],
            path: "Tests/NachasiTests"
        ),
    ]
)
