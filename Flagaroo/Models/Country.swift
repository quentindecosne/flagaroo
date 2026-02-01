import Foundation
import CoreLocation

struct Country: Identifiable, Codable {
    let id = UUID()
    let name: String
    let code: String
    let capital: String
    let continent: String
    let population: Int
    let currency: String
    let flagEmoji: String
    let coordinates: Coordinates
    let neighboringCountries: [String]
    
    struct Coordinates: Codable {
        let latitude: Double
        let longitude: Double
        
        var location: CLLocation {
            CLLocation(latitude: latitude, longitude: longitude)
        }
    }
}

extension Country {
    static let sample = Country(
        name: "France",
        code: "FR",
        capital: "Paris",
        continent: "Europe",
        population: 67000000,
        currency: "Euro",
        flagEmoji: "🇫🇷",
        coordinates: Country.Coordinates(latitude: 46.2276, longitude: 2.2137),
        neighboringCountries: ["Spain", "Italy", "Germany", "Belgium", "Luxembourg", "Switzerland", "Monaco", "Andorra"]
    )
}