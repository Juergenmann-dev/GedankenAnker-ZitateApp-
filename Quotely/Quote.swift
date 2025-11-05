import Foundation

struct Quote: Codable, Identifiable {
    let id: Int
    let text: String
    let author: String
    let category: String?
    
    enum CodingKeys: String, CodingKey {
        case id
        case text
        case author
        case category
    }
}

struct QuoteResponse: Codable {
    let quotes: [Quote]
}

