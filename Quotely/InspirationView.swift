import SwiftUI

struct InspirationView: View {
    @State private var photos: [UnsplashPhoto] = []
    
    let columns = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10)
    ]
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.white
                    .ignoresSafeArea()
                
                if photos.isEmpty {
                    VStack(spacing: 20) {
                        ProgressView()
                            .scaleEffect(1.5)
                        Text("Lade inspirierende Bilder...")
                            .font(.system(size: 18, weight: .regular, design: .rounded))
                            .foregroundColor(.secondary)
                        Text("Für Unsplash wird ein kostenloser API-Key benötigt.\nErstelle ihn auf: unsplash.com/developers\nund trage ihn in UnsplashConfig.swift ein.")
                            .font(.system(size: 12, weight: .regular, design: .rounded))
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                    }
                } else {
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 10) {
                            ForEach(photos) { photo in
                                AsyncImage(url: URL(string: photo.urls.regular)) { phase in
                                    switch phase {
                                    case .empty:
                                        ProgressView()
                                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                                            .aspectRatio(calculateAspectRatio(photo: photo), contentMode: .fit)
                                            .background(Color.gray.opacity(0.2))
                                    case .success(let image):
                                        image
                                            .resizable()
                                            .aspectRatio(contentMode: .fill)
                                            .frame(width: UIScreen.main.bounds.width / 2 - 15, height: calculateHeight(photo: photo))
                                            .clipped()
                                            .cornerRadius(12)
                                    case .failure:
                                    VStack(spacing: 8) {
                                        Image(systemName: "wifi.exclamationmark")
                                            .font(.system(size: 28))
                                            .foregroundColor(.orange)
                                        Text("Bild konnte nicht geladen werden")
                                            .font(.system(size: 12, weight: .regular, design: .rounded))
                                            .foregroundColor(.secondary)
                                            .multilineTextAlignment(.center)
                                            .padding(.horizontal, 8)
                                    }
                                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                                    .aspectRatio(calculateAspectRatio(photo: photo), contentMode: .fit)
                                    .background(Color.gray.opacity(0.15))
                                    .cornerRadius(12)
                                    @unknown default:
                                        EmptyView()
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 10)
                    }
                }
            }
            .navigationTitle("Inspiration")
            .navigationBarTitleDisplayMode(.large)
            .onAppear {
                fetchPhotos()
            }
        }
    }
    
    // Berechnet die Höhe basierend auf dem Seitenverhältnis des Bildes
    private func calculateHeight(photo: UnsplashPhoto) -> CGFloat {
        let screenWidth = UIScreen.main.bounds.width / 2 - 15
        let aspectRatio = CGFloat(photo.height) / CGFloat(photo.width)
        return screenWidth * aspectRatio
    }
    
    // Berechnet das Seitenverhältnis für das AspectRatio
    private func calculateAspectRatio(photo: UnsplashPhoto) -> CGFloat {
        return CGFloat(photo.width) / CGFloat(photo.height)
    }
    
    private func fetchPhotos() {
        Task {
            do {
                let loadedPhotos = try await getPhotosFromUnsplash()
                await MainActor.run {
                    self.photos = loadedPhotos
                }
            } catch {
                print("Fehler beim Laden der Bilder: \(error)")
            }
        }
    }
    
    private func getPhotosFromUnsplash() async throws -> [UnsplashPhoto] {
        // Suchbegriff "Motivation" - laut Unsplash Dokumentation
        let query = "motivation"
        let clientId = UnsplashConfig.accessKey.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Debug: Prüfe API-Key
        print("🔑 Unsplash API-Key Länge: \(clientId.count)")
        print("🔑 API-Key (erste 10 Zeichen): \(String(clientId.prefix(10)))...")
        
        // Laut Unsplash Dokumentation: client_id ist erforderlich für öffentliche Authentifizierung
        guard !clientId.isEmpty && clientId != "DEIN_UNSPLASH_ACCESS_KEY_HIER" && clientId.count > 20 else {
            print("⚠️ Unsplash API-Key fehlt oder ist ungültig. Bitte trage deinen client_id in UnsplashConfig.swift ein.")
            print("📝 Erstelle einen kostenlosen API-Key auf: https://unsplash.com/developers")
            throw URLError(.badURL)
        }
        
        // URL nach Unsplash Dokumentation erstellen: GET /search/photos
        guard let encodedQuery = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let encodedClientId = clientId.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: "https://api.unsplash.com/search/photos?query=\(encodedQuery)&per_page=20&client_id=\(encodedClientId)") else {
            throw URLError(.badURL)
        }
        
        print("Lade Bilder von Unsplash: \(url.absoluteString)")
        
        // Laut Dokumentation: Accept-Version Header sollte auf v1 gesetzt werden
        var request = URLRequest(url: url)
        request.setValue("v1", forHTTPHeaderField: "Accept-Version")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        // HTTP Response Status überprüfen
        if let httpResponse = response as? HTTPURLResponse {
            print("Unsplash HTTP Status Code: \(httpResponse.statusCode)")
            guard (200...299).contains(httpResponse.statusCode) else {
                let errorMessage = String(data: data, encoding: .utf8) ?? "Unbekannter Fehler"
                print("Unsplash Fehler: \(errorMessage)")
                
                // Wenn 401, dann ist der API-Key ungültig oder fehlt
                if httpResponse.statusCode == 401 {
                    print("❌ API-Key ist ungültig oder fehlt. Bitte überprüfe deinen client_id in UnsplashConfig.swift")
                }
                
                throw URLError(.badServerResponse)
            }
        }
        
        // Debug: Raw JSON ausgeben
        if let jsonString = String(data: data, encoding: .utf8) {
            print("Unsplash Response (erste 500 Zeichen): \(String(jsonString.prefix(500)))")
        }
        
        // Laut Dokumentation: Response enthält ein "results" Array
        let decodedResponse = try JSONDecoder().decode(UnsplashSearchResponse.self, from: data)
        print("✅ Erfolgreich \(decodedResponse.results.count) Bilder von Unsplash dekodiert")
        
        return decodedResponse.results
    }
}

#Preview {
    InspirationView()
}

