// swift-tools-version: 5.9

import PackageDescription

let package = Package(
  name: "cloudkit_sync",
  platforms: [
    // The app's own minimums; sync itself needs iOS 17 / macOS 14 and
    // reports itself unavailable below that.
    .iOS("13.0"),
    .macOS("10.15"),
  ],
  products: [
    .library(name: "cloudkit-sync", targets: ["cloudkit_sync"])
  ],
  dependencies: [
    .package(name: "FlutterFramework", path: "../FlutterFramework")
  ],
  targets: [
    .target(
      name: "cloudkit_sync",
      dependencies: [
        .product(name: "FlutterFramework", package: "FlutterFramework")
      ]
    )
  ]
)
