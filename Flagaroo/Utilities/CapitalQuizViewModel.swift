import Foundation

class CapitalQuizViewModel: ObservableObject {
    @Published var gameState: CapitalQuizState
    
    private let dataManager = DataManager.shared
    private let gameEngine = GameEngine.shared
    
    init() {
        gameState = CapitalQuizState(
            timeRemaining: 60,
            gameMode: .timeAttack(duration: 60)
        )
    }
    
    func startGame(mode: CapitalQuizMode) {
        let initialTime = switch mode {
        case .timeAttack(let duration): duration
        case .fixedQuestions: 0
        }
        
        gameState = CapitalQuizState(
            timeRemaining: initialTime,
            gameMode: mode
        )
        
        generateNewQuestion()
        
        if case .timeAttack(let duration) = mode {
            startTimer(duration: duration)
        }
    }
    
    private func startTimer(duration: Int) {
        gameEngine.startTimer(
            duration: duration,
            onTick: { [weak self] remaining in
                DispatchQueue.main.async {
                    self?.gameState.timeRemaining = remaining
                }
            },
            onComplete: { [weak self] in
                DispatchQueue.main.async {
                    self?.gameState.currentQuestion = nil
                }
            }
        )
    }
    
    func generateNewQuestion() {
        guard !gameState.isGameComplete else { return }
        
        guard let country = dataManager.getRandomCountry() else { return }
        let options = dataManager.getCapitalOptions(for: country, count: 4)
        
        gameState.currentQuestion = CapitalQuestion(
            country: country,
            options: options,
            correctAnswer: country.capital
        )
    }
    
    func answerQuestion(answer: String) {
        guard let question = gameState.currentQuestion else { return }
        
        if answer == question.correctAnswer {
            gameState.score += 1
        }
        
        gameState.questionsAnswered += 1
    }
    
    func nextQuestion() {
        if gameState.isGameComplete {
            gameEngine.stopTimer()
            gameState.currentQuestion = nil
        } else {
            generateNewQuestion()
        }
    }
    
    deinit {
        gameEngine.stopTimer()
    }
}