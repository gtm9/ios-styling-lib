// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "SakugaSwift",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(name: "SakugaSwift", targets: ["SakugaSwift"])
    ],
    targets: [
        .target(name: "SakugaSwift", resources: [.process("Resources")])
    ]
)
