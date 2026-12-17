import SwiftUI
import UniformTypeIdentifiers

struct Game: Identifiable, Codable {
    var id = UUID()
    var name: String
    var fileName: String
}

struct ContentView: View {
    @State private var games: [Game] = []
    @State private var showImporter = false
    @State private var showAlert = false
    @State private var alertMessage = ""
    @State private var showPlayAlert = false

    var body: some View {
        NavigationView {
            ZStack {
                Color.black.ignoresSafeArea()
                VStack(spacing: 20) {
                    Text("JOKS EXE")
                        .font(.system(size: 34, weight: .black))
                        .foregroundColor(.white)
                        .padding(.top, 20)

                    Text("شغل العاب ويندوز على الايفون")
                        .foregroundColor(.gray)

                    if games.isEmpty {
                        VStack(spacing: 12) {
                            Image(systemName: "gamecontroller.fill")
                                .font(.system(size: 60))
                                .foregroundColor(.gray)
                            Text("لسه مفيش العاب")
                                .foregroundColor(.white)
                            Text("دوس استيراد وضيف ملف .exe")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                        .padding(.top, 40)
                    } else {
                        List {
                            ForEach(games) { game in
                                HStack {
                                    Image(systemName: "gamecontroller.fill")
                                        .foregroundColor(.purple)
                                    Text(game.name)
                                        .foregroundColor(.white)
                                    Spacer()
                                    Button("PLAY") {
                                        showPlayAlert = true
                                    }
                                    .buttonStyle(.borderedProminent)
                                    .tint(.green)
                                }
                                .listRowBackground(Color(.darkGray))
                            }
                            .onDelete(perform: deleteGame)
                        }
                        .listStyle(.plain)
                        .background(Color.black)
                    }

                    Spacer()

                    Button {
                        showImporter = true
                    } label: {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                            Text("استيراد لعبة .EXE")
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.purple)
                        .foregroundColor(.white)
                        .cornerRadius(14)
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 20)
                }
            }
            .navigationBarHidden(true)
        }
        .fileImporter(
            isPresented: $showImporter,
            allowedContentTypes: [UTType(filenameExtension: "exe") ?? .data, .item],
            allowsMultipleSelection: false
        ) { result in
            switch result {
            case .success(let urls):
                guard let url = urls.first else { return }
                addGame(from: url)
            case .failure(let error):
                alertMessage = "مشكلة في اختيار الملف: \(error.localizedDescription)"
                showAlert = true
            }
        }
        .alert("تنبيه", isPresented: $showAlert) {
            Button("تمام", role: .cancel) { }
        } message: {
            Text(alertMessage)
        }
        .alert("لسه بنركب المحرك", isPresented: $showPlayAlert) {
            Button("تمام", role: .cancel) { }
        } message: {
            Text("اللعبة اتضافت بنجاح، تشغيل الـ EXE بـ Wine لسه الخطوة الجاية.")
        }
        .onAppear {
            loadGames()
        }
    }

    func getDocumentsDirectory() -> URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    func addGame(from url: URL) {
        let didStart = url.startAccessingSecurityScopedResource()
        defer {
            if didStart { url.stopAccessingSecurityScopedResource() }
        }

        let fileName = url.lastPathComponent
        let destURL = getDocumentsDirectory().appendingPathComponent(fileName)

        do {
            if FileManager.default.fileExists(atPath: destURL.path) {
                try FileManager.default.removeItem(at: destURL)
            }
            try FileManager.default.copyItem(at: url, to: destURL)

            let newGame = Game(name: fileName, fileName: fileName)
            games.append(newGame)
            saveGames()
            alertMessage = "اتضافت: \(fileName)"
            showAlert = true
        } catch {
            alertMessage = "معرفتش انسخ الملف: \(error.localizedDescription)"
            showAlert = true
        }
    }

    func deleteGame(at offsets: IndexSet) {
        for index in offsets {
            let game = games[index]
            let url = getDocumentsDirectory().appendingPathComponent(game.fileName)
            try? FileManager.default.removeItem(at: url)
        }
        games.remove(atOffsets: offsets)
        saveGames()
    }

    func saveGames() {
        if let data = try? JSONEncoder().encode(games) {
            UserDefaults.standard.set(data, forKey: "savedGames")
        }
    }

    func loadGames() {
        if let data = UserDefaults.standard.data(forKey: "savedGames"),
           let decoded = try? JSONDecoder().decode([Game].self, from: data) {
            games = decoded
        }
    }
}
