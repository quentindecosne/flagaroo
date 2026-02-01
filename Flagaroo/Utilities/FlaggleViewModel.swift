import Foundation

class FlaggleViewModel: ObservableObject {
    @Published var gameState: FlaggleGameState
    
    private let dataManager = DataManager.shared
    private let locationService = LocationService.shared
    private let gameEngine = GameEngine.shared
    
    init() {
        let seed = gameEngine.generateDailySeed()
        let dailyCountry = dataManager.getDailyCountry(seed: seed) ?? dataManager.getRandomCountry() ?? Country.sample
        
        gameState = FlaggleGameState(
            dailyCountry: dailyCountry,
            guesses: [],
            isCompleted: false
        )
    }
    
    func startNewGame() {
        let seed = gameEngine.generateDailySeed()
        let dailyCountry = dataManager.getDailyCountry(seed: seed) ?? dataManager.getRandomCountry() ?? Country.sample
        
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