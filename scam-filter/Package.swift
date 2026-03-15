// swift-tools-version: 5.9
// This Package.swift is provided for syntax checking and SPM compatibility.
// The actual project should be opened as an Xcode project with two targets:
//   1. ScamFilter (main app)
//   2. ScamFilterExtension (ILMessageFilterExtension)
//
// To set up in Xcode:
//   1. Create new iOS App project named "ScamFilter"
//   2. Add Message Filter Extension target named "ScamFilterExtension"
//   3. Add both targets to App Group "group.com.scamfilter.shared"
//   4. Add source files to their respective targets
//   5. Ensure Shared/ files are included in BOTH targets

import PackageDescription

let package = Package(
    name: "ScamFilter",
    platforms: [
        .iOS(.v16)
    ],
    targets: [
        .executableTarget(
            name: "ScamFilter",
            path: "ScamFilter",
            exclude: ["Info.plist", "Assets.xcassets"]
        )
    ]
)
