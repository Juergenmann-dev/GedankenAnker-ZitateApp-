import Foundation

struct Category: Identifiable {
    let id: String
    let name: String // Originaler englischer Name (für API-Calls)
    let displayName: String // Deutscher Name (für UI-Anzeige)
    
    // Initializer für API-Daten (Array von Strings)
    init(name: String) {
        self.id = UUID().uuidString // Generiere eine UUID für die ID
        self.name = name
        self.displayName = Category.translateToGerman(englishName: name)
    }
    
    // Initializer für manuelle Erstellung
    init(id: String, name: String, displayName: String) {
        self.id = id
        self.name = name
        self.displayName = displayName
    }
    
    // Mapping-Funktion: Englische Namen auf Deutsch übersetzen
    static func translateToGerman(englishName: String) -> String {
        let lowercased = englishName.lowercased()
        let translationMap: [String: String] = [
            "motivation": "Motivation",
            "life": "Leben",
            "love": "Liebe",
            "wisdom": "Weisheit",
            "success": "Erfolg",
            "happiness": "Glück",
            "courage": "Mut",
            "friendship": "Freundschaft",
            "education": "Bildung",
            "future": "Zukunft",
            "inspiration": "Inspiration",
            "hope": "Hoffnung",
            "dreams": "Träume",
            "perseverance": "Ausdauer",
            "peace": "Frieden",
            "growth": "Wachstum",
            "challenge": "Herausforderung",
            "change": "Veränderung",
            "strength": "Stärke",
            "kindness": "Freundlichkeit"
        ]
        
        // Suche nach exakter Übereinstimmung (lowercase)
        if let translation = translationMap[lowercased] {
            return translation
        }
        
        // Falls keine Übersetzung gefunden, ersten Buchstaben groß schreiben
        return englishName.capitalized
    }
}

