# AppIntentsSiriShortcuts

Sample code demonstrating Expose your app's features to Siri, Shortcuts, and Spotlight with App Intents, the Swift-native replacement for SiriKit in iOS 16 and later..

> This project accompanies the article: [Getting Started with App Intents and Siri Shortcuts](https://bleepingswift.com/blog/app-intents-siri-shortcuts)

## Requirements

- Xcode 26.2+
- iOS 26.0+
- Swift 6.0

## Getting Started

1. Clone this repository
2. Run `xcodegen generate` (requires [XcodeGen](https://github.com/yonaskolb/XcodeGen))
3. Open `AppIntentsSiriShortcuts.xcodeproj`
4. Build and run
## Testing App Intents Logic Without Xcode

You can verify core App Intents behavior from the command line using the Swift Package test runner executable:

1. Ensure Swift 6+ command line tools are installed
2. Run:

   `swift run --package-path /Users/kennyg/afc2d-arm64/app-intents-siri-shortcuts AppIntentsCoreTestRunner`

This runs checks for:
- `CreateNoteIntent.perform()` creating a note with expected text
- `NoteListQuery.suggestedEntities()` returning all store lists
- `NoteListQuery.entities(for:)` filtering lists by identifier

## What's Included

- **App.swift**: Source file
- **ContentView.swift**: Source file
- **Note.swift**: Source file
- **NoteStore.swift**: Source file
- **NoteList.swift**: Source file
- **CreateNoteIntent.swift**: Source file
- **MyAppShortcuts.swift**: Source file
- **BundleExtensions.swift**: Source file

## Learn More

Read the full article at [BleepingSwift](https://bleepingswift.com/blog/app-intents-siri-shortcuts) for detailed explanations and additional examples.

## License

MIT License - see [LICENSE](LICENSE) for details.
