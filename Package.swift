// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "AppIntentsSiriShortcuts",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "AppIntentsCore",
            targets: ["AppIntentsCore"]
        )
    ],
    targets: [
        .target(
            name: "AppIntentsCore",
            path: "AppIntentsSiriShortcuts/Sources",
            exclude: [
                "App.swift",
                "BundleExtensions.swift",
                "ContentView.swift",
                "MyAppShortcuts.swift"
            ],
            sources: [
                "CreateNoteIntent.swift",
                "ListNotesIntent.swift",
                "Note.swift",
                "NoteList.swift",
                "NoteStore.swift"
            ]
        ),
        .executableTarget(
            name: "AppIntentsCoreTestRunner",
            dependencies: ["AppIntentsCore"],
            path: "Tests/AppIntentsCoreTestRunner"
        )
    ]
)
