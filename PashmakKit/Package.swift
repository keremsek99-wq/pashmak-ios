// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "PashmakKit",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "PashmakKit", targets: ["PashmakKit"])
    ],
    targets: [
        .target(name: "PashmakKit", resources: [.copy("Resources/i18n")]),
        .testTarget(name: "PashmakKitTests", dependencies: ["PashmakKit"])
    ]
)
