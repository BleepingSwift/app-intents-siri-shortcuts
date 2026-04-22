import AppIntents

struct CreateNoteIntent: AppIntent {
    static let title: LocalizedStringResource = "Create Note"
    static let description = IntentDescription("Creates a new note with the given text.")

    @Parameter(title: "Note Text")
    var text: String

    func perform() async throws -> some IntentResult & ProvidesDialog {
        let store = await MainActor.run { NoteStore.shared }
        try await store.create(text: text)
        return .result(dialog: "Saved your note.")
    }
}