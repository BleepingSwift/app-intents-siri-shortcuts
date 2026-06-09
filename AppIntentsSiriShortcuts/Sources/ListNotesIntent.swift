import AppIntents

struct ListNotesIntent: AppIntent {
    static let title: LocalizedStringResource = "List Notes"
    static let description = IntentDescription("Reads your most recent notes.")

    func perform() async throws -> some IntentResult & ProvidesDialog {
        let summary = await MainActor.run { () -> String in
            let store = NoteStore.shared
            let latestNotes = Array(store.notes.prefix(3))

            guard !latestNotes.isEmpty else {
                return "You have no notes yet."
            }

            let lines = latestNotes.enumerated().map { index, note -> String in
                let text = note.text.trimmingCharacters(in: .whitespacesAndNewlines)
                return "\(index + 1). \(text)"
            }
            return "Your latest notes are: \(lines.joined(separator: "; "))"
        }

        return .result(dialog: IntentDialog(stringLiteral: summary))
    }
}
