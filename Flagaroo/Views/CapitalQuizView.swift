import SwiftUI

struct CapitalQuizView: View {
    @StateObject private var viewModel = CapitalQuizViewModel()
    @State private var selectedAnswer: String?
    @State private var showingModeSelection = true
    
    var body: some View {
        VStack(spacing: 20) {
            if showingModeSelection {
                modeSelectionView
            } else {
                gameView
            }
        }
        .padding()
        .navigationTitle("Capital Quiz")
        .navigationBarTitleDisplayMode(.large)
    }
    
    private var modeSelectionView: some View {
        VStack(spacing: 30) {
            Text("Choose Game Mode")
                .font(.title)
                .fontWeight(.bold)
            
            VStack(spacing: 20) {
                Button(action: {
                    viewModel.startGame(mode: .timeAttack(duration: 60))
                    showingModeSelection = false
                }) {
                    VStack {
                        Image(systemName: "timer")
                            .font(.title)
                        Text("Time Attack")
                            .font(.headline)
                        Text("Get as many correct in 60 seconds")
                            .font(.caption)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(12)
                }
                
                Button(action: {
                    viewModel.startGame(mode: .fixedQuestions(count: 10))
                    showingModeSelection = false
                }) {
                    VStack {
                        Image(systemName: "list.number")
                            .font(.title)
                        Text("Quick Round")
                            .font(.headline)
                        Text("Answer 10 questions as fast as possible")
                            .font(.caption)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.green.opacity(0.1))
                    .cornerRadius(12)
                }
            }
            
            Spacer()
        }
    }
    
    private var gameView: some View {
        VStack(spacing: 20) {
            headerView
            
            if let question = viewModel.gameState.currentQuestion {
                questionView(question: question)
            }
            
            if viewModel.gameState.isGameComplete {
                gameCompleteView
            }
            
            Spacer()
        }
    }
    
    private var headerView: some View {
        HStack {
            VStack(alignment: .leading) {
                Text("Score: \(viewModel.gameState.score)")
                    .font(.headline)
                
                switch viewModel.gameState.gameMode {
                case .timeAttack:
                    Text("Time: \(viewModel.gameState.timeRemaining)s")
                        .font(.caption)
                        .foregroundColor(.secondary)
                case .fixedQuestions(let total):
                    Text("Question \(viewModel.gameState.questionsAnswered + 1)/\(total)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            Button("New Game") {
                showingModeSelection = true
                selectedAnswer = nil
            }
            .font(.caption)
            .buttonStyle(.bordered)
        }
    }
    
    private func questionView(question: CapitalQuestion) -> some View {
        VStack(spacing: 20) {
            VStack(spacing: 10) {
                Text("What is the capital of:")
                    .font(.headline)
                    .foregroundColor(.secondary)
                
                HStack {
                    Text(question.country.flagEmoji)
                        .font(.largeTitle)
                    Text(question.country.name)
                        .font(.title)
                        .fontWeight(.bold)
                }
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(12)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                ForEach(question.options, id: \.self) { option in
                    Button(action: {
                        selectedAnswer = option
                        viewModel.answerQuestion(answer: option)
                    }) {
                        Text(option)
                            .font(.body)
                            .fontWeight(.medium)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(buttonColor(for: option, correct: question.correctAnswer))
                            .foregroundColor(buttonTextColor(for: option, correct: question.correctAnswer))
                            .cornerRadius(8)
                    }
                    .disabled(selectedAnswer != nil)
                }
            }
            
            if selectedAnswer != nil {
                Button("Next Question") {
                    selectedAnswer = nil
                    viewModel.nextQuestion()
                }
                .buttonStyle(.borderedProminent)
            }
        }
    }
    
    private var gameCompleteView: some View {
        VStack(spacing: 20) {
            Text("Game Complete!")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text("Final Score: \(viewModel.gameState.score)")
                .font(.title2)
            
            switch viewModel.gameState.gameMode {
            case .timeAttack:
                Text("Questions Answered: \(viewModel.gameState.questionsAnswered)")
                    .font(.body)
            case .fixedQuestions(let total):
                Text("Accuracy: \(Int((Double(viewModel.gameState.score) / Double(total)) * 100))%")
                    .font(.body)
            }
            
            Button("Play Again") {
                showingModeSelection = true
                selectedAnswer = nil
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    private func buttonColor(for option: String, correct: String) -> Color {
        guard let selected = selectedAnswer else { return Color(.systemGray5) }
        
        if option == correct {
            return .green
        } else if option == selected {
            return .red
        } else {
            return Color(.systemGray5)
        }
    }
    
    private func buttonTextColor(for option: String, correct: String) -> Color {
        guard let selected = selectedAnswer else { return .primary }
        
        if option == correct || option == selected {
            return .white
        } else {
            return .primary
        }
    }
}

#Preview {
    NavigationView {
        CapitalQuizView()
    }
}