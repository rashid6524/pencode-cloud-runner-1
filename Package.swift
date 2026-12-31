// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Createaioscalculatorapp",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .executable(name: "Createaioscalculatorapp", targets: ["Createaioscalculatorapp"])
    ],
    dependencies: [
        .package(url: "https://github.com/swiftwasm/JavaScriptKit.git", from: "0.21.0")
    ],
    targets: [
        .executableTarget(
            name: "Createaioscalculatorapp",
            dependencies: [
                .product(name: "JavaScriptKit", package: "JavaScriptKit", condition: .when(platforms: [.wasi]))
            ],
            path: "Sources/App"
        )
    ]
)