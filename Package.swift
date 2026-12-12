// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "CommutePeekModel",
    products: [.library(name: "CommutePeekModel", targets: ["CommutePeekModel"])],
    targets: [
        .target(name: "CommutePeekModel"),
        .testTarget(name: "CommutePeekModelTests", dependencies: ["CommutePeekModel"])
    ]
)
