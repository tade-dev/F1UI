// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "F1UI",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .library(
            name: "F1UI",
            targets: ["F1UI"]
        )
    ],
    dependencies: [
        .package(path: "../F1Core")
    ],
    targets: [
        .target(
            name: "F1UI",
            dependencies: ["F1Core"],
            path: "Sources/F1UI"
        ),
        .testTarget(
            name: "F1UITests",
            dependencies: ["F1UI", "F1Core"],
            path: "Tests/F1UITests"
        )
    ]
)
