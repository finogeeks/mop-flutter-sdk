// swift-tools-version: 5.9
import PackageDescription

let finClipVersion: Version = "2.54.11"

let package = Package(
    name: "mop",
    platforms: [.iOS(.v13)],
    products: [
        // Keep Objective-C API classes loaded for NSClassFromString dispatch.
        .library(name: "mop", type: .dynamic, targets: ["mop"]),
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework"),
        .package(url: "https://git.finogeeks.com/spm/FinApplet.git", exact: finClipVersion),
        .package(url: "https://git.finogeeks.com/spm/FinAppletExt.git", exact: finClipVersion),
    ],
    targets: [
        .target(
            name: "mop",
            dependencies: [
                .product(name: "FlutterFramework", package: "FlutterFramework"),
                .product(name: "FinApplet", package: "finapplet"),
                .product(name: "FinAppletExt", package: "finappletext"),
            ],
            cSettings: [
                .headerSearchPath("include/mop"),
                .headerSearchPath("Api"),
                .headerSearchPath("Model"),
                .headerSearchPath("Utils"),
            ],
            linkerSettings: [.linkedLibrary("c++")]
        ),
    ]
)
