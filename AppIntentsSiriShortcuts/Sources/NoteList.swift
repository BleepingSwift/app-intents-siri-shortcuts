import AppIntents
import Foundation

struct NoteList: AppEntity {
    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Note List"
    static let defaultQuery = NoteListQuery()

    var id: UUID
    var name: String

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(name)")
    }
}

struct NoteListQuery: EntityQuery {
    func entities(for identifiers: [UUID]) async throws -> [NoteList] {
        let store = await MainActor.run { NoteStore.shared }
        return await MainActor.run {
            store.noteLists.filter { identifiers.contains($0.id) }
        }
    }

    func suggestedEntities() async throws -> [NoteList] {
        let store = await MainActor.run { NoteStore.shared }
        return await MainActor.run { store.noteLists }
    }
}