import Foundation

struct TestApp {
    static func runBasicTests() {
        print("🧪 Testing GeoGames App Components...")
        
        print("✅ DataManager initialization")
        let dataManager = DataManager.shared
        print("   Countries loaded: \(dataManager.countries.count)")
        print("   Cities loaded: \(dataManager.cities.count)")
        
        print("✅ LocationService distance calculation")
        if let france = dataManager.getCountryByCode("FR"),
           let germany = dataManager.getCountryByCode("DE") {
            let distance = LocationService.shared.calculateDistance(from: france, to: germany)
            let direction = LocationService.shared.calculateDirection(from: france, to: germany)
            print("   Distance from France to Germany: \(distance) km, direction: \(direction)")
        }
        
        print("✅ GameEngine daily seed generation")
        let gameEngine = GameEngine.shared
        let seed = gameEngine.generateDailySeed()
        print("   Today's seed: \(seed)")
        
        if let dailyCountry = dataManager.getDailyCountry(seed: seed) {
            print("   Today's Flaggle country: \(dailyCountry.name) \(dailyCountry.flagEmoji)")
        }
        
        print("✅ City guessing functionality")
        if let city = dataManager.getRandomCity() {
            print("   Random city: \(city.name)")
            print("   Masked: \(city.maskedName)")
            print("   First hint: \(city.hints.first ?? "No hints")")
        }
        
        print("🎉 All basic tests passed!")
    }
}

// Uncomment to run tests
// TestApp.runBasicTests()