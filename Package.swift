// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Newton",
    platforms: [
        .iOS(.v26)
    ],
    products: [
        .library(
            name: "Newton",
            targets: ["Newton"]
        )
    ],
    targets: [
        .target(
            name: "Newton",
            path: "Newton",
            resources: [
                .process("Data/BundledCards"),
                .process("Data/Curriculum"),
                .process("Assets.xcassets")
            ]
        ),
        .testTarget(
            name: "NewtonTests",
            dependencies: ["Newton"],
            path: "NewtonTests"
        )
    ]
)
