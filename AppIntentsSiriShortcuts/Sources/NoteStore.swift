import Combine
import Foundation

@MainActor
class NoteStore: ObservableObject {
    static let shared = NoteStore()

    @Published private(set) var notes: [Note] = []
    @Published private(set) var noteLists: [NoteList] = []

    private let notesKey = "saved_notes"
    private let listsKey = "saved_lists"

    private init() {
        loadLists()
        loadNotes()

        if noteLists.isEmpty {
            let general = NoteList(id: UUID(), name: "General")
            let personal = NoteList(id: UUID(), name: "Personal")
            let work = NoteList(id: UUID(), name: "Work")
            noteLists = [general, personal, work]
            saveLists()
        }
    }

    @discardableResult
    func create(text: String, listID: UUID? = nil) async throws -> Note {
        let targetListID = listID ?? noteLists.first!.id
        let note = Note(text: text, listID: targetListID)
        notes.insert(note, at: 0)
        saveNotes()
        return note
    }

    func notes(in list: NoteList) -> [Note] {
        notes.filter { $0.listID == list.id }
    }

    func delete(_ note: Note) {
        notes.removeAll { $0.id == note.id }
        saveNotes()
    }

    func noteList(for id: UUID) -> NoteList? {
        noteLists.first { $0.id == id }
    }

    func noteList(named name: String) -> NoteList? {
        noteLists.first { $0.name.localizedCaseInsensitiveCompare(name) == .orderedSame }
    }

    private func saveNotes() {
        if let data = try? JSONEncoder().encode(notes) {
            UserDefaults.standard.set(data, forKey: notesKey)
        }
    }

    private func loadNotes() {
        guard let data = UserDefaults.standard.data(forKey: notesKey),
              let decoded = try? JSONDecoder().decode([Note].self, from: data) else { return }
        notes = decoded
    }

    private func saveLists() {
        if let data = try? JSONEncoder().encode(noteLists.map { CodableNoteList(id: $0.id, name: $0.name) }) {
            UserDefaults.standard.set(data, forKey: listsKey)
        }
    }

    private func loadLists() {
        guard let data = UserDefaults.standard.data(forKey: listsKey),
              let decoded = try? JSONDecoder().decode([CodableNoteList].self, from: data) else { return }
        noteLists = decoded.map { NoteList(id: $0.id, name: $0.name) }
    }
}

private struct CodableNoteList: Codable {
    var id: UUID
    var name: String
}