import Foundation
import Combine

class GameEngine: ObservableObject {
    @Published var currentScore: Int = 0
    @Published var timeRemaining: Int = 0
    @Published var isTimerActive: Bool = false
    
    private var timer: Timer?
    private var cancellables = Set<AnyCancellable>()
    
    func startTimer(duration: Int, onTick: @escaping (Int) -> Void = { _ in }, onComplete: @escaping () -> Void) {
        timeRemaining = duration
        isTimerActive = true
        
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            
            if self.timeRemaining > 0 {
                self.timeRemaining -= 1
                onTick(self.timeRemaining)
            } else {
                self.stopTimer()
                onComplete()
            }
        }
    }
    
    func stopTimer() {
        timer?.invalidate()
        timer = nil
        isTimerActive = false
    }
    
    func resetScore() {
        currentScore = 0
    }
    
    func addPoints(_ points: Int) {
        currentScore += points
    }
    
    func calculateTimeBonus(timeUsed: TimeInterval, maxTime: TimeInterval) -> Int {
        let percentage = 1.0 - (timeUsed / maxTime)
        return max(0, Int(percentage * 100))
    }
    
    func generateDailySeed(for date: Date = Date()) -> Int {
        let calendar = Calendar.current
        let year = calendar.component(.year, from: date)
        let dayOfYear = calendar.ordinality(of: .day, in: .year, for: date) ?? 1
        return year * 1000 + dayOfYear
    }
    
    deinit {
        stopTimer()
    }
}

extension GameEngine {
    static let shared = GameEngine()
}