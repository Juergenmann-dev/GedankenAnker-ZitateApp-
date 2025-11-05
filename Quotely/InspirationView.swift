import SwiftUI

struct InspirationView: View {
    var body: some View {
        NavigationView {
            ZStack {
                Color.white
                    .ignoresSafeArea()
                
                VStack(spacing: 20) {
                    Image(systemName: "photo.on.rectangle.angled")
                        .font(.system(size: 60))
                        .foregroundColor(.secondary)
                        .padding(.top, 100)
                    
                    Text("Inspirierende Bilder")
                        .font(.system(size: 24, weight: .semibold, design: .rounded))
                        .foregroundColor(.primary)
                    
                    Text("Hier werden später inspirierende Bilder von der Unsplash-API angezeigt.")
                        .font(.system(size: 16, weight: .regular, design: .rounded))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                    
                    Spacer()
                }
            }
            .navigationTitle("Inspiration")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

#Preview {
    InspirationView()
}

