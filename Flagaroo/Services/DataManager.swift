import Foundation

class DataManager: ObservableObject {
    @Published var countries: [Country] = []
    @Published var cities: [City] = []
    
    static let shared = DataManager()
    
    private init() {
        loadSampleData()
    }
    
    func loadSampleData() {
        countries = loadCountriesFromJSON() ?? getSampleCountries()
        cities = loadCitiesFromJSON() ?? getSampleCities()
    }
    
    private func loadCountriesFromJSON() -> [Country]? {
        guard let url = Bundle.main.url(forResource: "countries", withExtension: "json"),
              let data = try? Data(contentsOf: url) else {
            return nil
        }
        
        return try? JSONDecoder().decode([Country].self, from: data)
    }
    
    private func loadCitiesFromJSON() -> [City]? {
        guard let url = Bundle.main.url(forResource: "cities", withExtension: "json"),
              let data = try? Data(contentsOf: url) else {
            return nil
        }
        
        return try? JSONDecoder().decode([City].self, from: data)
    }
    
    func getRandomCountry(excluding: [String] = []) -> Country? {
        let availableCountries = countries.filter { !excluding.contains($0.code) }
        return availableCountries.randomElement()
    }
    
    func getRandomCity(excluding: [String] = []) -> City? {
        let availableCities = cities.filter { !excluding.contains($0.name) }
        return availableCities.randomElement()
    }
    
    func getDailyCountry(seed: Int) -> Country? {
        guard !countries.isEmpty else { return nil }
        
        var generator = SeededRandomNumberGenerator(seed: UInt64(seed))
        return countries.randomElement(using: &generator)
    }
    
    func getCountryByCode(_ code: String) -> Country? {
        countries.first { $0.code == code }
    }
    
    func getCountryByName(_ name: String) -> Country? {
        countries.first { $0.name.lowercased() == name.lowercased() }
    }
    
    func searchCountries(query: String) -> [Country] {
        guard !query.isEmpty else { return countries }
        return countries.filter { country in
            country.name.lowercased().contains(query.lowercased()) ||
            country.capital.lowercased().contains(query.lowercased())
        }
    }
    
    func getCapitalOptions(for country: Country, count: Int = 4) -> [String] {
        let correctAnswer = country.capital
        var options = [correctAnswer]
        
        let otherCapitals = countries
            .filter { $0.capital != correctAnswer }
            .map { $0.capital }
            .shuffled()
            .prefix(count - 1)
        
        options.append(contentsOf: otherCapitals)
        return options.shuffled()
    }
}

struct SeededRandomNumberGenerator: RandomNumberGenerator {
    private var seed: UInt64
    
    init(seed: UInt64) {
        self.seed = seed
    }
    
    mutating func next() -> UInt64 {
        seed = seed &* 1103515245 &+ 12345
        return seed
    }
}

extension DataManager {
    private func getSampleCountries() -> [Country] {
        [
            Country(
                name: "France",
                code: "FR",
                capital: "Paris",
                continent: "Europe",
                population: 67000000,
                currency: "Euro",
                flagEmoji: "🇫🇷",
                coordinates: Country.Coordinates(latitude: 46.2276, longitude: 2.2137),
                neighboringCountries: ["Spain", "Italy", "Germany", "Belgium", "Luxembourg", "Switzerland", "Monaco", "Andorra"]
            ),
            Country(
                name: "Germany",
                code: "DE",
                capital: "Berlin",
                continent: "Europe",
                population: 83000000,
                currency: "Euro",
                flagEmoji: "🇩🇪",
                coordinates: Country.Coordinates(latitude: 51.1657, longitude: 10.4515),
                neighboringCountries: ["France", "Poland", "Czech Republic", "Austria", "Switzerland", "Belgium", "Luxembourg", "Netherlands", "Denmark"]
            ),
            Country(
                name: "Japan",
                code: "JP",
                capital: "Tokyo",
                continent: "Asia",
                population: 125000000,
                currency: "Yen",
                flagEmoji: "🇯🇵",
                coordinates: Country.Coordinates(latitude: 36.2048, longitude: 138.2529),
                neighboringCountries: []
            ),
            Country(
                name: "Brazil",
                code: "BR",
                capital: "Brasília",
                continent: "South America",
                population: 215000000,
                currency: "Real",
                flagEmoji: "🇧🇷",
                coordinates: Country.Coordinates(latitude: -14.2350, longitude: -51.9253),
                neighboringCountries: ["Argentina", "Bolivia", "Colombia", "French Guiana", "Guyana", "Paraguay", "Peru", "Suriname", "Uruguay", "Venezuela"]
            ),
            Country(
                name: "Australia",
                code: "AU",
                capital: "Canberra",
                continent: "Oceania",
                population: 25000000,
                currency: "Australian Dollar",
                flagEmoji: "🇦🇺",
                coordinates: Country.Coordinates(latitude: -25.2744, longitude: 133.7751),
                neighboringCountries: []
            ),
            Country(
                name: "Canada",
                code: "CA",
                capital: "Ottawa",
                continent: "North America",
                population: 38000000,
                currency: "Canadian Dollar",
                flagEmoji: "🇨🇦",
                coordinates: Country.Coordinates(latitude: 56.1304, longitude: -106.3468),
                neighboringCountries: ["United States"]
            ),
            Country(
                name: "India",
                code: "IN",
                capital: "New Delhi",
                continent: "Asia",
                population: 1400000000,
                currency: "Rupee",
                flagEmoji: "🇮🇳",
                coordinates: Country.Coordinates(latitude: 20.5937, longitude: 78.9629),
                neighboringCountries: ["Pakistan", "China", "Nepal", "Bhutan", "Bangladesh", "Myanmar"]
            ),
            Country(
                name: "United Kingdom",
                code: "GB",
                capital: "London",
                continent: "Europe",
                population: 67000000,
                currency: "Pound Sterling",
                flagEmoji: "🇬🇧",
                coordinates: Country.Coordinates(latitude: 55.3781, longitude: -3.4360),
                neighboringCountries: ["Ireland"]
            )
        ]
    }
    
    private func getSampleCities() -> [City] {
        [
            City(
                name: "Amsterdam",
                country: "Netherlands",
                population: 900000,
                continent: "Europe",
                isCapital: true,
                hints: [
                    "Known for its canals and cycling culture",
                    "Home to famous museums like the Van Gogh Museum",
                    "The capital of the Netherlands",
                    "Famous for its coffee shops and liberal attitudes"
                ]
            ),
            City(
                name: "Barcelona",
                country: "Spain",
                population: 1600000,
                continent: "Europe",
                isCapital: false,
                hints: [
                    "Famous for Gaudí's architecture including Sagrada Familia",
                    "Located on the Mediterranean coast",
                    "Home to FC Barcelona football club",
                    "Second largest city in Spain"
                ]
            ),
            City(
                name: "Sydney",
                country: "Australia",
                population: 5300000,
                continent: "Oceania",
                isCapital: false,
                hints: [
                    "Famous for its Opera House and Harbour Bridge",
                    "Largest city in Australia",
                    "Located in New South Wales",
                    "Hosted the 2000 Summer Olympics"
                ]
            ),
            City(
                name: "Tokyo",
                country: "Japan",
                population: 14000000,
                continent: "Asia",
                isCapital: true,
                hints: [
                    "Most populous metropolitan area in the world",
                    "Capital of Japan",
                    "Famous for its neon lights and technology",
                    "Hosted the 2020 Olympics (held in 2021)"
                ]
            ),
            City(
                name: "New York",
                country: "United States",
                population: 8400000,
                continent: "North America",
                isCapital: false,
                hints: [
                    "Known as 'The Big Apple'",
                    "Home to the Statue of Liberty",
                    "Most populous city in the United States",
                    "Financial center with Wall Street"
                ]
            )
        ]
    }
}