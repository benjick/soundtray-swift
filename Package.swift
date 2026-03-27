// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "SoundTray",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(
            name: "SoundTray",
            path: "SoundTray",
            exclude: ["Info.plist"],
            linkerSettings: [
                .linkedFramework("IOBluetooth")
            ]
        )
    ]
)
