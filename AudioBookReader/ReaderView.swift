import SwiftUI

struct ReaderView: View {
    @EnvironmentObject private var library: LibraryStore
    @Environment(\.dismiss) private var dismiss
    let book: Book

    @StateObject private var speech = SpeechService()
    @AppStorage("readerFontSize") private var fontSize = 20.0
    @AppStorage("readerLineSpacing") private var lineSpacing = 8.0
    @AppStorage("readerDarkMode") private var darkMode = false
    @State private var settingsShown = false
    @State private var page = 0

    private var pages: [String] { book.text.chunked(maxCharacters: 1600) }

    var body: some View {
        TabView(selection: $page) {
            ForEach(Array(pages.enumerated()), id: \.offset) { index, content in
                ScrollView {
                    Text(content)
                        .font(.system(size: fontSize))
                        .lineSpacing(lineSpacing)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(20)
                }
                .tag(index)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .background(darkMode ? Color(red: 0.08, green: 0.08, blue: 0.07) : Color(red: 0.98, green: 0.96, blue: 0.90))
        .foregroundStyle(darkMode ? .white : .black)
        .navigationTitle(book.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button { settingsShown = true } label: { Image(systemName: "textformat.size") }
                Button { speech.isSpeaking && !speech.isPaused ? speech.pause() : speech.play(text: pages[page]) } label: {
                    Image(systemName: speech.isSpeaking && !speech.isPaused ? "pause.fill" : "play.fill")
                }
            }
        }
        .safeAreaInset(edge: .bottom) {
            if speech.isSpeaking || speech.isPaused {
                HStack(spacing: 22) {
                    Button { speech.isPaused ? speech.play(text: book.text) : speech.pause() } label: {
                        Image(systemName: speech.isPaused ? "play.fill" : "pause.fill")
                    }
                    Slider(value: $speech.rate, in: 0.35...0.6)
                    Button { speech.stop() } label: { Image(systemName: "stop.fill") }
                }
                .padding(.horizontal, 24).padding(.vertical, 12)
                .background(.ultraThinMaterial)
            }
        }
        .sheet(isPresented: $settingsShown) {
            NavigationStack {
                Form {
                    Section("文字") {
                        HStack { Text("字号"); Slider(value: $fontSize, in: 14...34, step: 1); Text("\(Int(fontSize))") }
                        HStack { Text("行距"); Slider(value: $lineSpacing, in: 2...16, step: 1) }
                    }
                    Section("外观") { Toggle("夜间模式", isOn: $darkMode) }
                    Section("听书") {
                        HStack { Text("语速"); Slider(value: $speech.rate, in: 0.35...0.6) }
                    }
                }
                .navigationTitle("阅读设置")
                .toolbar { Button("完成") { settingsShown = false } }
            }
            .presentationDetents([.medium])
        }
        .onDisappear {
            speech.stop()
        }
        .onAppear {
            page = min(Int(book.progress * Double(max(pages.count - 1, 0))), max(pages.count - 1, 0))
        }
        .onChange(of: page) { _, newPage in
            speech.stop()
            let progress = pages.count <= 1 ? 1 : Double(newPage) / Double(pages.count - 1)
            library.updateProgress(for: book.id, progress: progress)
        }
    }
}

private extension String {
    func chunked(maxCharacters: Int) -> [String] {
        guard !isEmpty else { return [""] }
        var result: [String] = []
        var start = startIndex
        while start < endIndex {
            var end = index(start, offsetBy: maxCharacters, limitedBy: endIndex) ?? endIndex
            if end < endIndex,
               let breakIndex = self[start..<end].lastIndex(where: { $0 == "\n" || $0 == "。" }) {
                end = index(after: breakIndex)
            }
            result.append(String(self[start..<end]))
            start = end
        }
        return result
    }
}

