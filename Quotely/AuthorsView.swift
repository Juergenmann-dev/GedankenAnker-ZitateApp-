import SwiftUI

struct AuthorsView: View {
    @State private var authors: [String] = [
        "Albert Einstein",
        "Mark Twain",
        "Johann Wolfgang von Goethe",
        "Friedrich Nietzsche",
        "Helen Keller",
        "Mahatma Gandhi",
        "Maya Angelou",
        "Oscar Wilde",
        "Confucius",
        "Ralph Waldo Emerson",
        "Rumi",
        "William Shakespeare",
        "Mother Teresa",
        "Nelson Mandela"
    ]
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.white
                    .ignoresSafeArea()
                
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
            .navigationTitle("Autor:innen")
            .navigationBarTitleDisplayMode(.large)
        }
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
                    Text("Noch keine Zitate geladen")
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
                                
                                Text(authorName)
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
    }
}

#Preview {
    AuthorsView()
}

