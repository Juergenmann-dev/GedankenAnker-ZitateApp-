import Foundation

struct UnsplashPhoto: Codable, Identifiable {
    let id: String
    let urls: PhotoURLs
    let width: Int
    let height: Int
    
    struct PhotoURLs: Codable {
        let small: String
        let regular: String
        let full: String
    }
}

struct UnsplashSearchResponse: Codable {
    let results: [UnsplashPhoto]
}

