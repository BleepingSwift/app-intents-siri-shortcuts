import SwiftUI

struct ContentView: View {
    @StateObject private var store = NoteStore.shared

    @State private var newNoteText = ""
    @State private var showingCreateSheet = false

    var body: some View {
        NavigationStack {
            Group {
                if store.notes.isEmpty {
                    ContentUnavailableView(
                        "No Notes Yet",
                        systemImage: "note.text",
                        description: Text("Tap the + button to create a note, or say \"Create a note in \(Bundle.main.displayName)\" to Siri.")
                    )
                } else {
                    List {
                        ForEach(store.noteLists) { list in
                            Section(list.name) {
                                ForEach(store.notes(in: list)) { note in
                                    NoteRow(note: note)
                                }
                                .onDelete { offsets in
                                    deleteNotes(in: list, at: offsets)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Notes")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingCreateSheet = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingCreateSheet) {
                CreateNoteView()
            }
        }
    }

    private func deleteNotes(in list: NoteList, at offsets: IndexSet) {
        let listNotes = store.notes(in: list)
        for index in offsets {
            store.delete(listNotes[index])
        }
    }
}

struct NoteRow: View {
    let note: Note

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(note.text)
                .lineLimit(2)
            Text(note.createdAt, style: .relative)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 2)
    }
}

struct CreateNoteView: View {
    @StateObject private var store = NoteStore.shared
    @Environment(\.dismiss) private var dismiss

    @State private var text = ""
    @State private var selectedListID: UUID?

    var body: some View {
        NavigationStack {
            Form {
                Section("Note") {
                    TextField("What's on your mind?", text: $text, axis: .vertical)
                        .lineLimit(3...6)
                }

                Section("List") {
                    Picker("List", selection: $selectedListID) {
                        ForEach(store.noteLists) { list in
                            Text(list.name).tag(Optional(list.id))
                        }
                    }
                    .pickerStyle(.menu)
                }
            }
            .navigationTitle("New Note")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        Task {
                            try? await store.create(text: text, listID: selectedListID)
                            dismiss()
                        }
                    }
                    .disabled(text.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .onAppear {
                selectedListID = store.noteLists.first?.id
            }
        }
    }
}