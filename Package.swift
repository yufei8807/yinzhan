// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Yingzhan",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "YingzhanCore", targets: ["YingzhanCore"]),
        .executable(name: "YingzhanApp", targets: ["YingzhanApp"])
    ],
    targets: [
        .target(name: "YingzhanCore"),
        .executableTarget(
            name: "YingzhanApp",
            dependencies: ["YingzhanCore"]
        ),
        .testTarget(
            name: "YingzhanCoreTests",
            dependencies: ["YingzhanCore"]
        )
    ]
)
