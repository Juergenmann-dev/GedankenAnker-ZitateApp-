import SwiftUI

struct QuoteView: View {
    @State private var quote: Quote?
    @State private var isLoading = false
    @State private var errorMessage: String?
    
    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            
            VStack(spacing: 30) {
                Spacer()
                
                contentView
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, 20)
                
                Button(action: {
                    self.errorMessage = nil
                    self.fetchQuote()
                }) {
                    HStack(spacing: 12) {
                        if isLoading {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .primary))
                                .scaleEffect(0.8)
                        } else {
                            Image(systemName: "arrow.clockwise")
                                .font(.system(size: 18, weight: .semibold))
                        }
                        Text(isLoading ? "Lade..." : "Neues Zitat")
                            .font(.system(size: 18, weight: .semibold, design: .rounded))
                    }
                    .foregroundColor(.primary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(red: 1.0, green: 0.85, blue: 0.0))
                    )
                }
                .disabled(isLoading)
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
                
                Spacer()
            }
        }
        .onAppear {
            if quote == nil {
                fetchQuote()
            }
        }
    }
    
    @ViewBuilder
    private var contentView: some View {
        if isLoading {
            VStack(spacing: 20) {
                ProgressView().scaleEffect(1.5)
                Text("Lade neues Zitat...")
                    .font(.system(size: 18, weight: .regular, design: .rounded))
                    .foregroundColor(.secondary)
            }
        } else if let errorMessage {
            VStack(spacing: 16) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 42, weight: .bold))
                    .foregroundColor(.orange)
                Text("Ups, das Zitat konnte nicht geladen werden")
                    .font(.system(size: 20, weight: .semibold, design: .rounded))
                Text(errorMessage)
                    .font(.system(size: 16, weight: .regular, design: .rounded))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                Button(action: {
                    self.errorMessage = nil
                    self.fetchQuote()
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
            .padding(.vertical, 30)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.white)
                    .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 4)
            )
        } else if let quote {
            VStack(alignment: .leading, spacing: 20) {
                HStack {
                    Image(systemName: "quote.opening")
                        .font(.system(size: 50))
                        .foregroundColor(Color(red: 0.6, green: 0.4, blue: 0.9))
                        .padding(.leading, 20)
                        .padding(.top, 20)
                    Spacer()
                }
                Text(quote.text)
                    .font(.system(size: 24, weight: .medium, design: .rounded))
                    .multilineTextAlignment(.leading)
                    .lineSpacing(6)
                    .padding(.horizontal, 30)
                    .padding(.top, -10)
                Text("— \(quote.author)")
                    .font(.system(size: 18, weight: .regular, design: .rounded))
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 30)
                    .padding(.bottom, 30)
            }
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.white)
                    .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 5)
            )
        } else {
            VStack(spacing: 20) {
                Image(systemName: "sparkles")
                    .font(.system(size: 36))
                    .foregroundColor(.secondary)
                Text("Neues Zitat gefällig?")
                    .font(.system(size: 18, weight: .regular, design: .rounded))
                    .foregroundColor(.secondary)
            }
        }
    }
    
    private func getQuoteFromAPI() async throws -> Quote? {
        guard let url = URL(string: "https://api.syntax-institut.de/quotes?language=DE") else {
            throw URLError(.badURL)
        }
        let (data, response) = try await URLSession.shared.data(from: url)
        if let httpResponse = response as? HTTPURLResponse,
           !(200...299).contains(httpResponse.statusCode) {
            throw URLError(.badServerResponse)
        }
        let decodedQuotes = try JSONDecoder().decode([Quote].self, from: data)
        let germanQuotes = decodedQuotes.filter { $0.language == "DE" || $0.language == nil }
        return germanQuotes.first ?? decodedQuotes.first
    }
    
    private func fetchQuote() {
        Task {
            await MainActor.run {
                isLoading = true
                errorMessage = nil
            }
            do {
                let newQuote = try await getQuoteFromAPI()
                await MainActor.run {
                    self.quote = newQuote
                    self.isLoading = false
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = "Das Zitat konnte nicht geladen werden. Bitte überprüfe deine Verbindung und versuche es in Kürze erneut."
                    self.isLoading = false
                    self.quote = nil
                }
            }
        }
    }
}

#Preview {
    QuoteView()
}
