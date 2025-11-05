import SwiftUI

struct CategoryView: View {
    @State private var categories: [Category] = [
        Category(id: 1, name: "Motivation"),
        Category(id: 2, name: "Leben"),
        Category(id: 3, name: "Liebe"),
        Category(id: 4, name: "Weisheit"),
        Category(id: 5, name: "Erfolg"),
        Category(id: 6, name: "Glück"),
        Category(id: 7, name: "Mut"),
        Category(id: 8, name: "Freundschaft"),
        Category(id: 9, name: "Bildung"),
        Category(id: 10, name: "Zukunft")
    ]
    
    let columns = [
        GridItem(.flexible(), spacing: 15),
        GridItem(.flexible(), spacing: 15)
    ]
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.white
                    .ignoresSafeArea()
                
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 15) {
                        ForEach(categories) { category in
                            NavigationLink(destination: CategoryQuotesView(categoryName: category.name)) {
                                VStack {
                                    Text(category.name)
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
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 20)
                }
            }
            .navigationTitle("Kategorien")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

struct CategoryQuotesView: View {
    let categoryName: String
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
                                
                                Text(quote.author)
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
        .navigationTitle(categoryName)
        .navigationBarTitleDisplayMode(.large)
    }
}

#Preview {
    CategoryView()
}

