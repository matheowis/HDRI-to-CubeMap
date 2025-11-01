// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "HDRIBrazilPhoto",
    platforms: [
        .iOS(.v16)
    ],
    products: [
        .library(
            name: "HDRIBrazilPhoto",
            targets: ["HDRIBrazilPhoto"]
        ),
    ],
    dependencies: [],
    targets: [
        .target(
            name: "HDRIBrazilPhoto",
            dependencies: []
        ),
        .testTarget(
            name: "HDRIBrazilPhotoTests",
            dependencies: ["HDRIBrazilPhoto"]
        ),
    ]
)
