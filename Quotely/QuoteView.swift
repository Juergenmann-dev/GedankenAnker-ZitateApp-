import SwiftUI

struct QuoteView: View {
    @State private var currentQuote: Quote = Quote(
        id: 1,
        text: "Believe in miracles, love, and happiness.",
        author: "Helen Keller",
        category: nil
    )
    
    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()
            
            VStack(spacing: 30) {
                Spacer()
                
                // Quote Card
                VStack(alignment: .leading, spacing: 20) {
                    HStack {
                        Image(systemName: "quote.opening")
                            .font(.system(size: 50))
                            .foregroundColor(Color(red: 0.6, green: 0.4, blue: 0.9))
                            .padding(.leading, 20)
                            .padding(.top, 20)
                        Spacer()
                    }
                    
                    Text(currentQuote.text)
                        .font(.system(size: 24, weight: .medium, design: .rounded))
                        .foregroundColor(.primary)
                        .multilineTextAlignment(.leading)
                        .lineSpacing(6)
                        .padding(.horizontal, 30)
                        .padding(.top, -10)
                    
                    Text("— \(currentQuote.author)")
                        .font(.system(size: 18, weight: .regular, design: .rounded))
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 30)
                        .padding(.bottom, 30)
                }
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color.white)
                        .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 5)
                )
                .padding(.horizontal, 20)
                
                // New Quote Button
                Button(action: {
                    // TODO: Load new quote from API
                }) {
                    HStack(spacing: 12) {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 18, weight: .semibold))
                        Text("Neues Zitat")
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
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
                
                Spacer()
            }
        }
    }
}

#Preview {
    QuoteView()
}

