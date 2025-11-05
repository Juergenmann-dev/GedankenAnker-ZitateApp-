import Foundation

struct Category: Codable, Identifiable {
    let id: Int
    let name: String
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
    }
}

struct CategoryResponse: Codable {
    let categories: [Category]
}

