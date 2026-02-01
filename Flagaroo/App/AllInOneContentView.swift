import SwiftUI
import CoreLocation
import Foundation
import Combine

// MARK: - Models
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

struct City: Identifiable, Codable {
    let id = UUID()
    let name: String
    let country: String
    let population: Int
    let continent: String
    let isCapital: Bool
    let hints: [String]
    
    var maskedName: String {
        let firstLetter = String(name.prefix(1))
        let underscores = String(repeating: "_", count: name.count - 1)
        return firstLetter + underscores
    }
    
    func getMaskedNameWithRevealedLetters(revealedCount: Int) -> String {
        let revealCount = min(revealedCount, name.count)
        let revealed = String(name.prefix(revealCount))
        let remaining = name.count - revealCount
        let underscores = String(repeating: "_", count: remaining)
        return revealed + underscores
    }
}

// MARK: - Game Models
enum GameType {
    case flaggle
    case capitalQuiz
    case cityGuesser
}

struct FlaggleGameState {
    let dailyCountry: Country
    var guesses: [FlaggleGuess]
    var isCompleted: Bool
    let maxGuesses: Int = 6
    
    var attemptsRemaining: Int {
        maxGuesses - guesses.count
    }
    
    var hasWon: Bool {
        guesses.contains { $0.isCorrect }
    }
}

struct FlaggleGuess {
    let country: Country
    let distance: Double
    let direction: String
    let isCorrect: Bool
}

// MARK: - Services
class DataManager: ObservableObject {
    @Published var countries: [Country] = []
    @Published var cities: [City] = []
    
    static let shared = DataManager()
    
    private init() {
        loadSampleData()
    }
    
    func loadSampleData() {
        countries = getSampleCountries()
        cities = getSampleCities()
    }
    
    func getRandomCountry(excluding: [String] = []) -> Country? {
        let availableCountries = countries.filter { !excluding.contains($0.code) }
        return availableCountries.randomElement()
    }
    
    func getDailyCountry(seed: Int) -> Country? {
        guard !countries.isEmpty else { return nil }
        
        var generator = SeededRandomNumberGenerator(seed: UInt64(seed))
        return countries.randomElement(using: &generator)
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
                name: "United States",
                code: "US",
                capital: "Washington D.C.",
                continent: "North America",
                population: 331000000,
                currency: "US Dollar",
                flagEmoji: "🇺🇸",
                coordinates: Country.Coordinates(latitude: 39.8283, longitude: -98.5795),
                neighboringCountries: ["Canada", "Mexico"]
            )
        ]
    }
    
    private func getSampleCities() -> [City] {
        [
            City(
                name: "Paris",
                country: "France",
                population: 2200000,
                continent: "Europe",
                isCapital: true,
                hints: [
                    "Known as the 'City of Light'",
                    "Home to the Eiffel Tower",
                    "Capital of France",
                    "Famous for its fashion and cuisine"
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
            )
        ]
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
        case "NNE", "NE", "ENE": return "↗"
        case "E": return "→"
        case "ESE", "SE", "SSE": return "↘"
        case "S": return "↓"
        case "SSW", "SW", "WSW": return "↙"
        case "W": return "←"
        case "WNW", "NW", "NNW": return "↖"
        default: return "?"
        }
    }
}

class GameEngine: ObservableObject {
    func generateDailySeed(for date: Date = Date()) -> Int {
        let calendar = Calendar.current
        let year = calendar.component(.year, from: date)
        let dayOfYear = calendar.ordinality(of: .day, in: .year, for: date) ?? 1
        return year * 1000 + dayOfYear
    }
    
    static let shared = GameEngine()
}

// MARK: - ViewModels
class FlaggleViewModel: ObservableObject {
    @Published var gameState: FlaggleGameState
    
    private let dataManager = DataManager.shared
    private let locationService = LocationService.shared
    private let gameEngine = GameEngine.shared
    
    init() {
        let seed = gameEngine.generateDailySeed()
        let dailyCountry = dataManager.getDailyCountry(seed: seed) ?? dataManager.getRandomCountry() ?? dataManager.countries.first!
        
        gameState = FlaggleGameState(
            dailyCountry: dailyCountry,
            guesses: [],
            isCompleted: false
        )
    }
    
    func startNewGame() {
        let seed = gameEngine.generateDailySeed()
        let dailyCountry = dataManager.getDailyCountry(seed: seed) ?? dataManager.getRandomCountry() ?? dataManager.countries.first!
        
        gameState = FlaggleGameState(
            dailyCountry: dailyCountry,
            guesses: [],
            isCompleted: false
        )
    }
    
    func makeGuess(countryName: String) {
        guard !gameState.isCompleted else { return }
        guard let guessedCountry = dataManager.getCountryByName(countryName) else { return }
        
        let isCorrect = guessedCountry.name == gameState.dailyCountry.name
        let distance = locationService.calculateDistance(from: guessedCountry, to: gameState.dailyCountry)
        let direction = locationService.calculateDirection(from: guessedCountry, to: gameState.dailyCountry)
        
        let guess = FlaggleGuess(
            country: guessedCountry,
            distance: distance,
            direction: direction,
            isCorrect: isCorrect
        )
        
        gameState.guesses.append(guess)
        
        if isCorrect || gameState.attemptsRemaining <= 0 {
            gameState.isCompleted = true
        }
    }
    
    func getSuggestions(for query: String) -> [Country] {
        guard !query.isEmpty else { return [] }
        return dataManager.searchCountries(query: query).prefix(5).map { $0 }
    }
}

// MARK: - Game Views
struct FlaggleGameView: View {
    @StateObject private var viewModel = FlaggleViewModel()
    @State private var searchText = ""
    @State private var showingResult = false
    
    var body: some View {
        VStack(spacing: 20) {
            headerView
            flagView
            guessesView
            inputSection
            Spacer()
        }
        .padding()
        .navigationTitle("Flaggle")
        .navigationBarTitleDisplayMode(.large)
        .onAppear {
            viewModel.startNewGame()
        }
        .sheet(isPresented: $showingResult) {
            resultView
        }
    }
    
    private var headerView: some View {
        HStack {
            Text("Guess the country!")
                .font(.title2)
                .fontWeight(.semibold)
            
            Spacer()
            
            Text("\(viewModel.gameState.attemptsRemaining) attempts left")
                .font(.caption)
                .foregroundColor(.secondary)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color(.systemGray5))
                .cornerRadius(12)
        }
    }
    
    private var flagView: some View {
        VStack {
            Text(viewModel.gameState.dailyCountry.flagEmoji)
                .font(.system(size: 120))
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(20)
        }
    }
    
    private var guessesView: some View {
        VStack(alignment: .leading, spacing: 12) {
            if !viewModel.gameState.guesses.isEmpty {
                Text("Your guesses:")
                    .font(.headline)
                
                ForEach(Array(viewModel.gameState.guesses.enumerated()), id: \.offset) { index, guess in
                    GuessRowView(guess: guess, isCorrect: guess.isCorrect)
                }
            }
        }
    }
    
    private var inputSection: some View {
        VStack(spacing: 16) {
            if !viewModel.gameState.isCompleted {
                HStack {
                    TextField("Enter country name...", text: $searchText)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                    
                    Button("Guess") {
                        viewModel.makeGuess(countryName: searchText)
                        searchText = ""
                        
                        if viewModel.gameState.isCompleted {
                            showingResult = true
                        }
                    }
                    .disabled(searchText.isEmpty)
                    .buttonStyle(.borderedProminent)
                }
                
                if !searchText.isEmpty {
                    suggestionsList
                }
            }
        }
    }
    
    private var suggestionsList: some View {
        ScrollView {
            LazyVStack(alignment: .leading) {
                ForEach(viewModel.getSuggestions(for: searchText), id: \.code) { country in
                    Button(action: {
                        searchText = country.name
                    }) {
                        HStack {
                            Text(country.flagEmoji)
                            Text(country.name)
                                .foregroundColor(.primary)
                            Spacer()
                        }
                        .padding(.horizontal)
                        .padding(.vertical, 8)
                    }
                }
            }
        }
        .frame(maxHeight: 200)
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
    
    private var resultView: some View {
        VStack(spacing: 20) {
            Text(viewModel.gameState.hasWon ? "Congratulations!" : "Game Over")
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(viewModel.gameState.hasWon ? .green : .red)
            
            Text(viewModel.gameState.dailyCountry.flagEmoji)
                .font(.system(size: 80))
            
            VStack(spacing: 8) {
                Text("Country: \(viewModel.gameState.dailyCountry.name)")
                    .font(.title2)
                Text("Capital: \(viewModel.gameState.dailyCountry.capital)")
                Text("Population: \(formatPopulation(viewModel.gameState.dailyCountry.population))")
                Text("Continent: \(viewModel.gameState.dailyCountry.continent)")
            }
            .font(.body)
            
            Button("Close") {
                showingResult = false
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }
    
    private func formatPopulation(_ population: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        return formatter.string(from: NSNumber(value: population)) ?? "\(population)"
    }
}

struct GuessRowView: View {
    let guess: FlaggleGuess
    let isCorrect: Bool
    
    var body: some View {
        HStack {
            Text(guess.country.flagEmoji)
                .font(.title2)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(guess.country.name)
                    .font(.headline)
                    .foregroundColor(isCorrect ? .green : .primary)
                
                if !isCorrect {
                    HStack {
                        Text(LocationService.shared.formatDistance(guess.distance))
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Text(LocationService.shared.getDirectionArrow(for: guess.direction))
                            .font(.caption)
                        
                        Text(guess.direction)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            Spacer()
            
            if isCorrect {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.green)
            }
        }
        .padding()
        .background(isCorrect ? Color.green.opacity(0.1) : Color(.systemGray6))
        .cornerRadius(12)
    }
}

// Placeholder views for other games
struct CapitalQuizView: View {
    var body: some View {
        VStack {
            Text("Capital Quiz")
                .font(.largeTitle)
                .padding()
            Text("Coming soon!")
                .font(.title2)
                .foregroundColor(.secondary)
        }
        .navigationTitle("Capital Quiz")
    }
}

struct CityGuesserView: View {
    var body: some View {
        VStack {
            Text("City Guesser")
                .font(.largeTitle)
                .padding()
            Text("Coming soon!")
                .font(.title2)
                .foregroundColor(.secondary)
        }
        .navigationTitle("City Guesser")
    }
}

// MARK: - Main Content View
struct ContentView: View {
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                Text("Flagaroo")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                VStack(spacing: 20) {
                    GameButton(
                        title: "Flaggle",
                        subtitle: "Guess the country from its flag",
                        icon: "flag.fill",
                        destination: FlaggleGameView()
                    )
                    
                    GameButton(
                        title: "Capital Quiz",
                        subtitle: "Test your capital city knowledge",
                        icon: "building.2.fill",
                        destination: CapitalQuizView()
                    )
                    
                    GameButton(
                        title: "City Guesser",
                        subtitle: "Guess the city with hints",
                        icon: "map.fill",
                        destination: CityGuesserView()
                    )
                }
                
                Spacer()
            }
            .padding()
            .navigationBarHidden(true)
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

struct GameButton<Destination: View>: View {
    let title: String
    let subtitle: String
    let icon: String
    let destination: Destination
    
    var body: some View {
        NavigationLink(destination: destination) {
            HStack {
                Image(systemName: icon)
                    .font(.title)
                    .foregroundColor(.blue)
                    .frame(width: 40)
                
                VStack(alignment: .leading) {
                    Text(title)
                        .font(.headline)
                        .foregroundColor(.primary)
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundColor(.gray)
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    ContentView()
}