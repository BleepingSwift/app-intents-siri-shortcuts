import AppIntents

struct MyAppShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        [
            AppShortcut(
                intent: CreateNoteIntent(),
                phrases: [
                    "Create a note in \(.applicationName)",
                    "Add a note to \(.applicationName)"
                ],
                shortTitle: "Create Note",
                systemImageName: "square.and.pencil"
            ),
            AppShortcut(
                intent: ListNotesIntent(),
                phrases: [
                    "List notes in \(.applicationName)",
                    "Show my notes in \(.applicationName)"
                ],
                shortTitle: "List Notes",
                systemImageName: "list.bullet"
            )
        ]
    }
}