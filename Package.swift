// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "AdomaticBanner",
    platforms: [
        .iOS(.v15)
    ],
    products: [
        .library(
            name: "AdomaticBanner",
            targets: ["AdomaticBanner"]
        )
    ],
    targets: [
        .target(
            name: "AdomaticBanner",
            path: "Sources/AdomaticBanner"
        )
    ]
)
