import Foundation
import SwiftUI

@MainActor
final class LibraryStore: ObservableObject {
    @Published private(set) var books: [Book] = []

    private let fileURL: URL

    init() {
        let directory = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        fileURL = directory.appendingPathComponent("library.json")
        load()
    }

    func importBook(from url: URL) throws {
        let accessed = url.startAccessingSecurityScopedResource()
        defer { if accessed { url.stopAccessingSecurityScopedResource() } }

        let data = try Data(contentsOf: url)
        guard let text = Self.decode(data), !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw ImportError.unsupportedEncoding
        }
        let title = url.deletingPathExtension().lastPathComponent
        books.insert(Book(title: title, text: text), at: 0)
        save()
    }

    func updateProgress(for id: UUID, progress: Double) {
        guard let index = books.firstIndex(where: { $0.id == id }) else { return }
        books[index].progress = min(max(progress, 0), 1)
        save()
    }

    func delete(at offsets: IndexSet) {
        books.remove(atOffsets: offsets)
        save()
    }

    private func load() {
        guard let data = try? Data(contentsOf: fileURL),
              let saved = try? JSONDecoder().decode([Book].self, from: data) else { return }
        books = saved
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(books) else { return }
        try? data.write(to: fileURL, options: .atomic)
    }

    private static func decode(_ data: Data) -> String? {
        if let text = String(data: data, encoding: .utf8) { return text }
        if let text = String(data: data, encoding: .unicode) { return text }
        let gb18030 = String.Encoding(rawValue: 0x8000_0632)
        return String(data: data, encoding: gb18030)
    }
}

enum ImportError: LocalizedError {
    case unsupportedEncoding

    var errorDescription: String? {
        "无法读取这个文件。请确认它是 UTF-8、Unicode 或 GB18030 编码的 TXT。"
    }
}

