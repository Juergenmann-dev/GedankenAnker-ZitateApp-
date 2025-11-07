import SwiftUI

struct CategoryView: View {
    @State private var categories: [Category] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    
    private let columns = [
        GridItem(.flexible(), spacing: 15),
        GridItem(.flexible(), spacing: 15)
    ]
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.white.ignoresSafeArea()
                content
            }
            .navigationTitle("Kategorien")
            .navigationBarTitleDisplayMode(.large)
            .onAppear {
                if categories.isEmpty {
                    fetchCategories()
                }
            }
        }
    }
    
    @ViewBuilder
    private var content: some View {
        if isLoading && categories.isEmpty {
            loadingView
        } else if let errorMessage, categories.isEmpty {
            errorView(message: errorMessage)
        } else {
            ScrollView {
                LazyVGrid(columns: columns, spacing: 15) {
                    ForEach(categories) { category in
                        NavigationLink(destination: CategoryDetailView(category: category)) {
                            categoryCard(category)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 20)
            }
            .overlay(alignment: .top) {
                if let errorMessage, !categories.isEmpty {
                    errorBanner(message: errorMessage)
                        .padding(.horizontal, 16)
                        .padding(.top, 8)
                }
            }
        }
    }
    
    private var loadingView: some View {
        VStack(spacing: 20) {
            ProgressView().scaleEffect(1.5)
            Text("Lade Kategorien...")
                .font(.system(size: 18, weight: .regular, design: .rounded))
                .foregroundColor(.secondary)
        }
    }
    
    private func categoryCard(_ category: Category) -> some View {
        VStack {
            Text(category.displayName)
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .foregroundColor(.primary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .frame(height: 100)
                .background(
                    RoundedRectangle(cornerRadius: 15)
                        .fill(Color(red: 1.0, green: 0.85, blue: 0.0))
                )
        }
    }
    
    private func errorView(message: String) -> some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 42, weight: .bold))
                .foregroundColor(.orange)
            Text("Kategorien konnten nicht geladen werden")
                .font(.system(size: 20, weight: .semibold, design: .rounded))
            Text(message)
                .font(.system(size: 16, weight: .regular, design: .rounded))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
            Button(action: {
                self.errorMessage = nil
                self.fetchCategories()
            }) {
                Text("Erneut versuchen")
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(
                        Capsule().fill(Color(red: 1.0, green: 0.85, blue: 0.0))
                    )
                    .foregroundColor(.primary)
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white)
                .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 4)
        )
        .padding(32)
    }
    
    private func errorBanner(message: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "info.circle")
                .foregroundColor(.orange)
            VStack(alignment: .leading, spacing: 4) {
                Text("Hinweis")
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                Text(message)
                    .font(.system(size: 13, weight: .regular, design: .rounded))
                    .foregroundColor(.secondary)
            }
            Spacer()
            Button("Neu laden") {
                self.errorMessage = nil
                self.fetchCategories()
            }
            .font(.system(size: 13, weight: .semibold, design: .rounded))
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white)
                .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
        )
    }
    
    // MARK: - Networking
    private func fetchCategories() {
        Task {
            await MainActor.run {
                isLoading = true
                errorMessage = nil
            }
            do {
                let loadedCategories = try await getCategoriesFromAPI()
                await MainActor.run {
                    categories = loadedCategories
                    isLoading = false
                }
            } catch {
                await MainActor.run {
                    errorMessage = "Die Kategorien konnten nicht geladen werden. Bitte überprüfe deine Internetverbindung oder versuche es später erneut."
                    isLoading = false
                }
                print("Fehler beim Laden der Kategorien: \(error)")
            }
        }
    }
    
    private func getCategoriesFromAPI() async throws -> [Category] {
        guard let url = URL(string: "https://api.syntax-institut.de/categories") else {
            throw URLError(.badURL)
        }
        let (data, response) = try await URLSession.shared.data(from: url)
        if let httpResponse = response as? HTTPURLResponse,
           !(200...299).contains(httpResponse.statusCode) {
            throw URLError(.badServerResponse)
        }
        let categoryStrings = try JSONDecoder().decode([String].self, from: data)
        return categoryStrings.map { Category(name: $0) }
    }
}

// MARK: - Category Detail
struct CategoryDetailView: View {
    let category: Category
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
                VStack(spacing: 16) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 40))
                        .foregroundColor(.orange)
                    Text(errorMessage)
                        .font(.system(size: 16, weight: .regular, design: .rounded))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                    Button("Erneut versuchen") {
                        self.errorMessage = nil
                        self.fetchQuotesForCategory()
                    }
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                        .background(Capsule().fill(Color(red: 1.0, green: 0.85, blue: 0.0)))
                        .foregroundColor(.primary)
                }
            } else if quotes.isEmpty {
                VStack(spacing: 20) {
                    Image(systemName: "quote.bubble")
                        .font(.system(size: 40))
                        .foregroundColor(.gray)
                    Text("Für diese Kategorie wurden keine Zitate gefunden.")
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
                                Text("— \(quote.author)")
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
        .navigationTitle(category.displayName)
        .navigationBarTitleDisplayMode(.large)
        .onAppear {
            fetchQuotesForCategory()
        }
    }
    
    private func fetchQuotesForCategory() {
        Task {
            await MainActor.run {
                isLoading = true
                errorMessage = nil
            }
            do {
                let loadedQuotes = try await getQuotesForCategory()
                await MainActor.run {
                    self.quotes = loadedQuotes
                    self.isLoading = false
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = "Die Zitate für \(category.displayName) konnten nicht geladen werden. Bitte versuche es später erneut."
                    self.isLoading = false
                }
            }
        }
    }
    
    private func getQuotesForCategory() async throws -> [Quote] {
        guard let encodedCategory = category.name.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: "https://api.syntax-institut.de/quotes?category=\(encodedCategory)&language=DE") else {
            throw URLError(.badURL)
        }
        let (data, response) = try await URLSession.shared.data(from: url)
        if let httpResponse = response as? HTTPURLResponse,
           !(200...299).contains(httpResponse.statusCode) {
            throw URLError(.badServerResponse)
        }
        let result = try JSONDecoder().decode([Quote].self, from: data)
        return result.filter { $0.language == "DE" || $0.language == nil }
    }
}

#Preview {
    CategoryView()
}
