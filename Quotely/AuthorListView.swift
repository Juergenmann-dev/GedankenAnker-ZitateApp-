import SwiftUI

struct AuthorListView: View {
    @State private var authors: [Author] = []
    @State private var isLoading = true
    @State private var hasLoadedOnce = false
    @State private var errorMessage: String?
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.white.ignoresSafeArea()
                content
            }
            .navigationTitle("Autor:innen")
            .navigationBarTitleDisplayMode(.large)
            .onAppear {
                if !hasLoadedOnce {
                    fetchAuthors()
                }
            }
        }
    }
    
    @ViewBuilder
    private var content: some View {
        if isLoading && authors.isEmpty {
            loadingView
        } else if let errorMessage, authors.isEmpty {
            errorView(message: errorMessage, showRetry: true)
        } else {
            VStack(spacing: 12) {
                if let errorMessage {
                    errorView(message: errorMessage, showRetry: true)
                        .padding(.horizontal, 16)
                }
                List {
                    ForEach(authors) { author in
                        NavigationLink(destination: AuthorDetailView(author: author)) {
                            authorRow(author)
                        }
                    }
                }
                .listStyle(.plain)
            }
        }
    }
    
    private var loadingView: some View {
        VStack(spacing: 20) {
            ProgressView().scaleEffect(1.5)
            Text("Lade Autor:innen...")
                .font(.system(size: 18, weight: .regular, design: .rounded))
                .foregroundColor(.secondary)
        }
    }
    
    private func errorView(message: String, showRetry: Bool) -> some View {
        VStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 40, weight: .bold))
                .foregroundColor(.orange)
            Text("Autor:innen konnten nicht geladen werden")
                .font(.system(size: 18, weight: .semibold, design: .rounded))
            Text(message)
                .font(.system(size: 15, weight: .regular, design: .rounded))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 12)
            if showRetry {
                Button(action: {
                    errorMessage = nil
                    fetchAuthors()
                }) {
                    Text("Erneut versuchen")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                        .background(
                            Capsule().fill(Color(red: 1.0, green: 0.85, blue: 0.0))
                        )
                        .foregroundColor(.primary)
                }
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white)
                .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 4)
        )
    }
    
    private func authorRow(_ author: Author) -> some View {
        HStack {
            Image(systemName: "person.circle.fill")
                .foregroundColor(Color(red: 0.6, green: 0.4, blue: 0.9))
                .font(.system(size: 24))
            Text(author.name)
                .font(.system(size: 16, weight: .regular, design: .rounded))
                .foregroundColor(.primary)
        }
        .padding(.vertical, 4)
    }
    
    private func fetchAuthors() {
        Task {
            await MainActor.run {
                isLoading = true
                errorMessage = nil
            }
            do {
                let loadedAuthors = try await getAuthorsFromAPI()
                await MainActor.run {
                    self.authors = loadedAuthors
                    self.isLoading = false
                    self.hasLoadedOnce = true
                }
            } catch {
                let friendlyMessage = "Wir konnten derzeit keine Autor:innen laden. Bitte überprüfe deine Internetverbindung oder versuche es später erneut."
                await MainActor.run {
                    self.errorMessage = friendlyMessage
                    self.isLoading = false
                    self.hasLoadedOnce = true
                }
            }
        }
    }
    
    private func getAuthorsFromAPI() async throws -> [Author] {
        let endpoints = [
            "https://api.syntax-institut.de/authors",
            "https://api.syntax-institut.de/authors/list",
            "https://api.syntax-institut.de/authors/all"
        ]
        
        for endpoint in endpoints {
            guard let url = URL(string: endpoint) else { continue }
            
            do {
                let (data, response) = try await URLSession.shared.data(from: url)
                if let httpResponse = response as? HTTPURLResponse,
                   !(200...299).contains(httpResponse.statusCode) {
                    continue
                }
                if let jsonString = String(data: data, encoding: .utf8),
                   jsonString.contains("UNAUTHORIZED") {
                    continue
                }
                if let authors = try? JSONDecoder().decode([Author].self, from: data), !authors.isEmpty {
                    return authors
                }
                if let names = try? JSONDecoder().decode([String].self, from: data) {
                    return names.map { name in
                        Author(id: UUID().uuidString, name: name, slug: name.lowercased().replacingOccurrences(of: " ", with: "-"))
                    }
                }
            } catch {
                continue
            }
        }
        
        return try await getAuthorsFromQuotes()
    }
    
    private func getAuthorsFromQuotes() async throws -> [Author] {
        let allQuotes = try await Self.loadAllQuotes()
        let uniqueAuthors = Set(allQuotes.map { $0.author.trimmingCharacters(in: CharacterSet.whitespacesAndNewlines) })
        
        return uniqueAuthors.sorted().map { authorName in
            let slug = authorName.lowercased()
                .replacingOccurrences(of: " ", with: "-")
                .replacingOccurrences(of: ".", with: "")
                .replacingOccurrences(of: ",", with: "")
                .replacingOccurrences(of: "'", with: "")
            return Author(id: UUID().uuidString, name: authorName, slug: slug)
        }
    }
    
    static func loadAllQuotes() async throws -> [Quote] {
        var quotes: [Quote] = []
        var seenIds = Set<String>()
        let categories = ["motivation", "life", "love", "wisdom", "success", "happiness", "courage", "friendship", "education", "future", "inspiration", "hope", "dreams", "perseverance", "peace", "growth", "challenge", "change", "strength", "kindness"]
        
        func appendQuotes(from urlString: String) async {
            guard let url = URL(string: urlString) else { return }
            if let (data, _) = try? await URLSession.shared.data(from: url),
               let decoded = try? JSONDecoder().decode([Quote].self, from: data) {
                for quote in decoded where !seenIds.contains(quote.id) {
                    seenIds.insert(quote.id)
                    quotes.append(quote)
                }
            }
        }
        
        for category in categories {
            for _ in 0..<10 {
                await appendQuotes(from: "https://api.syntax-institut.de/quotes?category=\(category)")
            }
        }
        for url in ["https://api.syntax-institut.de/quotes", "https://api.syntax-institut.de/quotes?language=DE", "https://api.syntax-institut.de/quotes?language=EN"] {
            for _ in 0..<5 {
                await appendQuotes(from: url)
            }
        }
        
        return quotes
    }
}

struct AuthorDetailView: View {
    let author: Author
    @State private var quotes: [Quote] = []
    @State private var isLoading = true
    @State private var errorMessage: String?
    
    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            
            if isLoading {
                VStack(spacing: 20) {
                    ProgressView().scaleEffect(1.5)
                    Text("Lade Zitate...")
                        .font(.system(size: 18, weight: .regular, design: .rounded))
                        .foregroundColor(.secondary)
                }
            } else if let errorMessage {
                VStack(spacing: 20) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 40))
                        .foregroundColor(.orange)
                    Text(errorMessage)
                        .font(.system(size: 16, weight: .regular, design: .rounded))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                }
            } else if quotes.isEmpty {
                VStack(spacing: 20) {
                    Image(systemName: "quote.bubble")
                        .font(.system(size: 40))
                        .foregroundColor(.gray)
                    Text("Für \(author.name) wurden keine Zitate gefunden.")
                        .font(.system(size: 16, weight: .regular, design: .rounded))
                        .foregroundColor(.secondary)
                }
            } else {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 20) {
                        ForEach(quotes) { quote in
                            VStack(alignment: .leading, spacing: 12) {
                                Text(quote.text)
                                    .font(.system(size: 16, weight: .regular, design: .rounded))
                                Text("— \(author.name)")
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
        .navigationTitle(author.name)
        .navigationBarTitleDisplayMode(.large)
        .onAppear {
            fetchQuotesForAuthor()
        }
    }
    
    private func fetchQuotesForAuthor() {
        Task {
            await MainActor.run {
                isLoading = true
                errorMessage = nil
            }
            do {
                let loadedQuotes = try await AuthorListView.loadAllQuotes()
                let authorName = author.name.trimmingCharacters(in: CharacterSet.whitespacesAndNewlines).lowercased()
                let authorQuotes = loadedQuotes.filter { quote in
                    let quoteAuthor = quote.author.trimmingCharacters(in: CharacterSet.whitespacesAndNewlines).lowercased()
                    if quoteAuthor == authorName || quoteAuthor.contains(authorName) || authorName.contains(quoteAuthor) {
                        return true
                    }
                    let authorParts = authorName.split(separator: " ")
                    let quoteParts = quoteAuthor.split(separator: " ")
                    return authorParts.contains { part in
                        quoteParts.contains { $0 == part && part.count > 2 }
                    }
                }
                let germanQuotes = authorQuotes.filter { $0.language == "DE" || $0.language == nil }
                await MainActor.run {
                    self.quotes = germanQuotes
                    self.isLoading = false
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = "Die Zitate von \(author.name) konnten nicht geladen werden. Bitte versuche es später erneut."
                    self.isLoading = false
                }
            }
        }
    }
}

#Preview {
    AuthorListView()
}
