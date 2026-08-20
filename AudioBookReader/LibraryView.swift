import SwiftUI
import UniformTypeIdentifiers

struct LibraryView: View {
    @EnvironmentObject private var library: LibraryStore
    @State private var importing = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            Group {
                if library.books.isEmpty {
                    ContentUnavailableView {
                        Label("书架还是空的", systemImage: "books.vertical")
                    } description: {
                        Text("导入一本 TXT 电子书开始阅读或听书")
                    } actions: {
                        Button("导入 TXT") { importing = true }
                            .buttonStyle(.borderedProminent)
                    }
                } else {
                    List {
                        ForEach(library.books) { book in
                            NavigationLink {
                                ReaderView(book: book)
                            } label: {
                                BookRow(book: book)
                            }
                        }
                        .onDelete(perform: library.delete)
                    }
                }
            }
            .navigationTitle("我的书架")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { importing = true } label: {
                        Label("导入 TXT", systemImage: "plus")
                    }
                }
            }
            .fileImporter(isPresented: $importing, allowedContentTypes: [.plainText]) { result in
                do { try library.importBook(from: result.get()) }
                catch { errorMessage = error.localizedDescription }
            }
            .alert("导入失败", isPresented: Binding(
                get: { errorMessage != nil },
                set: { if !$0 { errorMessage = nil } }
            )) { Button("好", role: .cancel) {} } message: {
                Text(errorMessage ?? "未知错误")
            }
        }
    }
}

private struct BookRow: View {
    let book: Book

    var body: some View {
        HStack(spacing: 14) {
            RoundedRectangle(cornerRadius: 8)
                .fill(.orange.gradient)
                .frame(width: 48, height: 66)
                .overlay(Image(systemName: "book.closed.fill").foregroundStyle(.white))
            VStack(alignment: .leading, spacing: 8) {
                Text(book.title).font(.headline).lineLimit(2)
                ProgressView(value: book.progress)
                Text("已读 \(Int(book.progress * 100))%")
                    .font(.caption).foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}


