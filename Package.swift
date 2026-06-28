// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Yingzhan",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "YingzhanCore", targets: ["YingzhanCore"]),
        .executable(name: "YingzhanApp", targets: ["YingzhanApp"]),
        .executable(name: "YingzhanCoreTestRunner", targets: ["YingzhanCoreTestRunner"])
    ],
    targets: [
        .target(name: "YingzhanCore"),
        .executableTarget(
            name: "YingzhanApp",
            dependencies: ["YingzhanCore"]
        ),
        .executableTarget(
            name: "YingzhanCoreTestRunner",
            dependencies: ["YingzhanCore"],
            path: "Tests/YingzhanCoreTests"
        )
    ]
)
