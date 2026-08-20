import Foundation

struct Book: Identifiable, Codable, Equatable {
    let id: UUID
    var title: String
    var text: String
    var importedAt: Date
    var progress: Double

    init(id: UUID = UUID(), title: String, text: String, importedAt: Date = .now, progress: Double = 0) {
        self.id = id
        self.title = title
        self.text = text
        self.importedAt = importedAt
        self.progress = progress
    }
}


