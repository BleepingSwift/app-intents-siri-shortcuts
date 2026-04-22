import Foundation

struct Note: Identifiable, Codable {
    var id: UUID
    var text: String
    var listID: UUID
    var createdAt: Date

    init(id: UUID = UUID(), text: String, listID: UUID, createdAt: Date = Date()) {
        self.id = id
        self.text = text
        self.listID = listID
        self.createdAt = createdAt
    }
}