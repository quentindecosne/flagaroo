import Foundation

class CityGuesserViewModel: ObservableObject {
    @Published var gameState: CityGuesserState
    
    private let dataManager = DataManager.shared
    
    init() {
        let city = dataManager.getRandomCity() ?? City.sample
        gameState = CityGuesserState(targetCity: city)
    }
    
    func startNewGame() {
        let city = dataManager.getRandomCity() ?? City.sample
        gameState = CityGuesserState(targetCity: city)
    }
    
    func makeGuess(_ guess: String) {
        let normalizedGuess = guess.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let targetName = gameState.targetCity.name.lowercased()
        
        if normalizedGuess == targetName {
            gameState.hasWon = true
            gameState.isCompleted = true
        }
    }
    
    func getNextHint() {
        guard gameState.currentHintIndex < gameState.targetCity.hints.count - 1 else { return }
        gameState.currentHintIndex += 1
    }
    
    func revealNextLetter() {
        guard gameState.revealedLetters < gameState.targetCity.name.count else { return }
        gameState.revealedLetters += 1
    }
    
    func giveUp() {
        gameState.isCompleted = true
        gameState.hasWon = false
        gameState.revealedLetters = gameState.targetCity.name.count
    }
}