import Foundation
@testable import AppIntentsCore

@main
struct AppIntentsCoreTestRunner {
    static func main() async {
        var failures = 0

        do {
            try await testCreateNoteIntentAddsNoteWithProvidedText()
            print("PASS testCreateNoteIntentAddsNoteWithProvidedText")
        } catch {
            failures += 1
            print("FAIL testCreateNoteIntentAddsNoteWithProvidedText: \(error)")
        }

        do {
            try await testNoteListQuerySuggestedEntitiesMatchesStoreLists()
            print("PASS testNoteListQuerySuggestedEntitiesMatchesStoreLists")
        } catch {
            failures += 1
            print("FAIL testNoteListQuerySuggestedEntitiesMatchesStoreLists: \(error)")
        }

        do {
            try await testNoteListQueryFiltersByIdentifiers()
            print("PASS testNoteListQueryFiltersByIdentifiers")
        } catch {
            failures += 1
            print("FAIL testNoteListQueryFiltersByIdentifiers: \(error)")
        }

        do {
            try await testListNotesIntentPerformsWithExistingNotes()
            print("PASS testListNotesIntentPerformsWithExistingNotes")
        } catch {
            failures += 1
            print("FAIL testListNotesIntentPerformsWithExistingNotes: \(error)")
        }

        if failures == 0 {
            print("All AppIntentsCore tests passed.")
            exit(EXIT_SUCCESS)
        } else {
            print("\(failures) test(s) failed.")
            exit(EXIT_FAILURE)
        }
    }

    private static func testCreateNoteIntentAddsNoteWithProvidedText() async throws {
        let uniqueText = "Intent Test \(UUID().uuidString)"
        let baselineCount = await MainActor.run { NoteStore.shared.notes.count }

        var intent = CreateNoteIntent()
        intent.text = uniqueText
        _ = try await intent.perform()

        let result = await MainActor.run { () -> (Int, String?) in
            (NoteStore.shared.notes.count, NoteStore.shared.notes.first?.text)
        }

        guard result.0 == baselineCount + 1 else {
            throw TestError("Expected note count \(baselineCount + 1), got \(result.0)")
        }
        guard result.1 == uniqueText else {
            throw TestError("Expected newest note text \(uniqueText), got \(result.1 ?? "nil")")
        }

        await MainActor.run {
            if let created = NoteStore.shared.notes.first(where: { $0.text == uniqueText }) {
                NoteStore.shared.delete(created)
            }
        }
    }

    private static func testNoteListQuerySuggestedEntitiesMatchesStoreLists() async throws {
        let query = NoteListQuery()
        let expectedIDs = await MainActor.run { Set(NoteStore.shared.noteLists.map(\.id)) }
        let suggested = try await query.suggestedEntities()
        let suggestedIDs = Set(suggested.map(\.id))

        guard suggestedIDs == expectedIDs else {
            throw TestError("Suggested IDs did not match store IDs")
        }
    }

    private static func testNoteListQueryFiltersByIdentifiers() async throws {
        let query = NoteListQuery()
        let allLists = await MainActor.run { NoteStore.shared.noteLists }
        guard !allLists.isEmpty else {
            throw TestError("Expected at least one note list")
        }

        let selectedIDs = Array(allLists.prefix(2).map(\.id))
        let filtered = try await query.entities(for: selectedIDs)
        let filteredIDs = Set(filtered.map(\.id))

        guard filteredIDs == Set(selectedIDs) else {
            throw TestError("Filtered IDs did not match requested IDs")
        }
    }

    private static func testListNotesIntentPerformsWithExistingNotes() async throws {
        let uniqueText = "List Intent Test \(UUID().uuidString)"

        var createIntent = CreateNoteIntent()
        createIntent.text = uniqueText
        _ = try await createIntent.perform()

        let listIntent = ListNotesIntent()
        _ = try await listIntent.perform()

        await MainActor.run {
            if let created = NoteStore.shared.notes.first(where: { $0.text == uniqueText }) {
                NoteStore.shared.delete(created)
            }
        }
    }
}

private struct TestError: Error, CustomStringConvertible {
    let description: String
    init(_ description: String) { self.description = description }
}
