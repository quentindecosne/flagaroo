import Foundation
import CoreLocation

class LocationService {
    
    static let shared = LocationService()
    
    private init() {}
    
    func calculateDistance(from country1: Country, to country2: Country) -> Double {
        let location1 = country1.coordinates.location
        let location2 = country2.coordinates.location
        
        return location1.distance(from: location2) / 1000.0
    }
    
    func calculateDirection(from country1: Country, to country2: Country) -> String {
        let lat1 = country1.coordinates.latitude * .pi / 180
        let lat2 = country2.coordinates.latitude * .pi / 180
        let deltaLon = (country2.coordinates.longitude - country1.coordinates.longitude) * .pi / 180
        
        let y = sin(deltaLon) * cos(lat2)
        let x = cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(deltaLon)
        
        let bearing = atan2(y, x) * 180 / .pi
        let normalizedBearing = (bearing + 360).truncatingRemainder(dividingBy: 360)
        
        return bearingToDirection(normalizedBearing)
    }
    
    private func bearingToDirection(_ bearing: Double) -> String {
        let directions = ["N", "NNE", "NE", "ENE", "E", "ESE", "SE", "SSE", "S", "SSW", "SW", "WSW", "W", "WNW", "NW", "NNW"]
        let index = Int((bearing + 11.25) / 22.5) % 16
        return directions[index]
    }
    
    func formatDistance(_ distance: Double) -> String {
        if distance < 1 {
            return String(format: "%.0f m", distance * 1000)
        } else if distance < 1000 {
            return String(format: "%.1f km", distance)
        } else {
            return String(format: "%.0f km", distance)
        }
    }
    
    func getDirectionArrow(for direction: String) -> String {
        switch direction {
        case "N": return "↑"
        case "NNE": return "↗"
        case "NE": return "↗"
        case "ENE": return "↗"
        case "E": return "→"
        case "ESE": return "↘"
        case "SE": return "↘"
        case "SSE": return "↘"
        case "S": return "↓"
        case "SSW": return "↙"
        case "SW": return "↙"
        case "WSW": return "↙"
        case "W": return "←"
        case "WNW": return "↖"
        case "NW": return "↖"
        case "NNW": return "↖"
        default: return "?"
        }
    }
}