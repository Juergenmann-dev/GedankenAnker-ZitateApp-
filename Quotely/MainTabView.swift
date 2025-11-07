import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            QuoteView()
                .tabItem {
                    Label("Zitat", systemImage: "quote.opening")
                }
            
            AuthorListView()
                .tabItem {
                    Label("Autor:innen", systemImage: "person.2")
                }
            
            CategoryView()
                .tabItem {
                    Label("Kategorien", systemImage: "square.grid.2x2")
                }
            
            InspirationView()
                .tabItem {
                    Label("Inspiration", systemImage: "photo.on.rectangle.angled")
                }
        }
        .accentColor(Color(red: 0.0, green: 0.4, blue: 1.0))
    }
}

#Preview {
    MainTabView()
}

