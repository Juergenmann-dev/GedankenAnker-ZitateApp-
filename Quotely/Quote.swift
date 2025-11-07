import Foundation

struct Quote: Codable, Identifiable {
    let id: String
    let text: String
    let author: String
    let category: String?
    let language: String?
    
    enum CodingKeys: String, CodingKey {
        case id
        case text
        case author
        case category
        case language
    }
}

struct QuoteResponse: Codable {
    let quotes: [Quote]
}

