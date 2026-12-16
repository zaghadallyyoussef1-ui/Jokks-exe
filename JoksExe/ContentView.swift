import SwiftUI
import UniformTypeIdentifiers

struct Game: Identifiable {
    let id = UUID()
    let name: String
    let url: URL
    let size: String
}

struct ContentView: View {
    @State private var games: [Game] = []
    @State private var showPicker = false
    @State private var selectedGame: Game?
    @State private var status = "مفيش العاب لسه، ضيف اول لعبة"

    var body: some View {
        NavigationView {
            VStack(spacing: 16) {
                Text("JOKS EXE").font(.largeTitle).bold().foregroundColor(.red)
                Text("مشغل العاب الكمبيوتر للايفون").font(.subheadline).foregroundColor(.gray)
                
                Text(status).padding().multilineTextAlignment(.center)
                
                Button("➕ استيراد لعبة .exe") {
                    showPicker = true
                }.buttonStyle(.borderedProminent).tint(.red)
                
                List(games) { game in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(game.name).bold().lineLimit(1)
                            Text(game.size).font(.caption).foregroundColor(.gray)
                        }
                        Spacer()
                        Button("PLAY ▶") {
                            selectedGame = game
                            status = "جاري تجهيز محرك Wine لـ \(game.name)..."
                        }.buttonStyle(.bordered).tint(.green)
                    }
                }
            }
            .padding()
            .fileImporter(isPresented: $showPicker, allowedContentTypes: [.init(filenameExtension: "exe")!], allowsMultipleSelection: false) { result in
                if let urls = try? result.get(), let url = urls.first {
                    let name = url.lastPathComponent
                    games.append(Game(name: name, url: url, size: "EXE - جاهز للتشغيل"))
                    status = "تم اضافة \(name) بنجاح ✅"
                }
            }
            .alert("تشغيل اللعبة", isPresented: .constant(selectedGame != nil)) {
                Button("OK") { selectedGame = nil }
            } message: {
                Text("الخطوة الجاية هنركب محرك Wine هنا عشان يشغل \(selectedGame?.name ?? "")")
            }
        }
    }
}

@main
struct JoksExeApp: App {
    var body: some Scene { WindowGroup { ContentView() } }
}
