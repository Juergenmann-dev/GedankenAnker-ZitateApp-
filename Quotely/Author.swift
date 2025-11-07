import Foundation

struct Author: Codable, Identifiable {
    var id: String
    var name: String
    var slug: String
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case slug
    }
    
    // Initializer für manuelle Erstellung (z.B. aus Zitaten)
    init(id: String, name: String, slug: String) {
        self.id = id
        self.name = name
        self.slug = slug
    }
}

