import SwiftUI

struct AuthorsView: View {
    @State private var authors: [String] = []
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.white
                    .ignoresSafeArea()
                
                if authors.isEmpty {
                    VStack {
                        Text("Lade Autor:innen...")
                            .foregroundColor(.secondary)
                    }
                } else {
                    List {
                        ForEach(authors, id: \.self) { author in
                            NavigationLink(destination: AuthorQuotesView(authorName: author)) {
                                Text(author)
                                    .font(.system(size: 16, weight: .regular, design: .rounded))
                                    .foregroundColor(.primary)
                            }
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Autor:innen")
            .navigationBarTitleDisplayMode(.large)
            .onAppear {
                fetchAuthors()
            }
        }
    }
    
    func fetchAuthors() {
        Task {
            do {
                let loadedAuthors = try await getAuthorsFromAPI()
                print("Geladene Autor:innen: \(loadedAuthors)")
                await MainActor.run {
                    self.authors = loadedAuthors
                }
            } catch {
                print("Fehler beim Laden der Autor:innen: \(error)")
                print("Fehler-Details: \(error.localizedDescription)")
            }
        }
    }
    
    func getAuthorsFromAPI() async throws -> [String] {
        guard let url = URL(string: "https://api.syntax-institut.de/authors") else {
            throw URLError(.badURL)
        }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        let result = try JSONDecoder().decode([String].self, from: data)
        
        return result
    }
}

struct AuthorQuotesView: View {
    let authorName: String
    @State private var quotes: [Quote] = []
    
    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()
            
            if quotes.isEmpty {
                VStack {
                    Text("Lade Zitate...")
                        .foregroundColor(.secondary)
                }
            } else {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 20) {
                        ForEach(quotes) { quote in
                            VStack(alignment: .leading, spacing: 12) {
                                Text(quote.text)
                                    .font(.system(size: 16, weight: .regular, design: .rounded))
                                    .foregroundColor(.primary)
                                
                                Text("— \(authorName)")
                                    .font(.system(size: 14, weight: .regular, design: .rounded))
                                    .foregroundColor(.secondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.white)
                                    .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
                            )
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 20)
                }
            }
        }
        .navigationTitle(authorName)
        .navigationBarTitleDisplayMode(.large)
        .onAppear {
            fetchQuotesForAuthor()
        }
    }
    
    func fetchQuotesForAuthor() {
        Task {
            do {
                let loadedQuotes = try await getQuotesForAuthor()
                print("Geladene Zitate für \(authorName): \(loadedQuotes)")
                await MainActor.run {
                    self.quotes = loadedQuotes
                }
            } catch {
                print("Fehler beim Laden der Zitate: \(error)")
                print("Fehler-Details: \(error.localizedDescription)")
            }
        }
    }
    
    func getQuotesForAuthor() async throws -> [Quote] {
        guard let encodedAuthor = authorName.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: "https://api.syntax-institut.de/quotes?author=\(encodedAuthor)") else {
            throw URLError(.badURL)
        }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        let result = try JSONDecoder().decode([Quote].self, from: data)
        
        return result
    }
}

#Preview {
    AuthorsView()
}

