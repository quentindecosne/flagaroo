import Foundation

enum GameType {
    case flaggle
    case capitalQuiz
    case cityGuesser
}

struct GameResult {
    let gameType: GameType
    let score: Int
    let isWin: Bool
    let date: Date
    let timeSpent: TimeInterval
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

struct CapitalQuizState {
    var currentQuestion: CapitalQuestion?
    var score: Int = 0
    var timeRemaining: Int
    var questionsAnswered: Int = 0
    let gameMode: CapitalQuizMode
    
    var isGameComplete: Bool {
        switch gameMode {
        case .timeAttack(let duration):
            return timeRemaining <= 0
        case .fixedQuestions(let count):
            return questionsAnswered >= count
        }
    }
}

enum CapitalQuizMode {
    case timeAttack(duration: Int)
    case fixedQuestions(count: Int)
}

struct CapitalQuestion {
    let country: Country
    let options: [String]
    let correctAnswer: String
}

struct CityGuesserState {
    let targetCity: City
    var currentHintIndex: Int = 0
    var revealedLetters: Int = 1
    var isCompleted: Bool = false
    var hasWon: Bool = false
    
    var currentHint: String? {
        guard currentHintIndex < targetCity.hints.count else { return nil }
        return targetCity.hints[currentHintIndex]
    }
    
    var maskedCityName: String {
        targetCity.getMaskedNameWithRevealedLetters(revealedCount: revealedLetters)
    }
}