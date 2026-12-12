// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "CommutePeek",
    platforms: [.macOS(.v14)],
    products: [.library(name: "CommutePeekModel", targets: ["CommutePeekModel"]), .executable(name: "CommutePeek", targets: ["CommutePeekApp"])],
    targets: [
        .target(name: "CommutePeekModel"),
        .executableTarget(name: "CommutePeekApp", dependencies: ["CommutePeekModel"]),
        .testTarget(name: "CommutePeekAppTests", dependencies: ["CommutePeekApp"]),
        .testTarget(name: "CommutePeekModelTests", dependencies: ["CommutePeekModel"])
    ]
)
