import SwiftUI

struct CityGuesserView: View {
    @StateObject private var viewModel = CityGuesserViewModel()
    @State private var userGuess = ""
    @State private var showingResult = false
    
    var body: some View {
        VStack(spacing: 20) {
            headerView
            cityNameView
            hintView
            inputSection
            
            if viewModel.gameState.isCompleted {
                resultView
            }
            
            Spacer()
        }
        .padding()
        .navigationTitle("City Guesser")
        .navigationBarTitleDisplayMode(.large)
        .onAppear {
            viewModel.startNewGame()
        }
    }
    
    private var headerView: some View {
        HStack {
            Text("Guess the city!")
                .font(.title2)
                .fontWeight(.semibold)
            
            Spacer()
            
            Button("New Game") {
                viewModel.startNewGame()
                userGuess = ""
            }
            .font(.caption)
            .buttonStyle(.bordered)
        }
    }
    
    private var cityNameView: some View {
        VStack(spacing: 10) {
            Text("City:")
                .font(.headline)
                .foregroundColor(.secondary)
            
            Text(viewModel.gameState.maskedCityName)
                .font(.system(size: 32, weight: .bold, design: .monospaced))
                .tracking(4)
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
        }
    }
    
    private var hintView: some View {
        VStack(spacing: 12) {
            Text("Hint:")
                .font(.headline)
                .foregroundColor(.secondary)
            
            if let hint = viewModel.gameState.currentHint {
                Text(hint)
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .padding()
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(12)
            }
        }
    }
    
    private var inputSection: some View {
        VStack(spacing: 16) {
            if !viewModel.gameState.isCompleted {
                HStack {
                    TextField("Enter city name...", text: $userGuess)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .textCase(.none)
                        .autocapitalization(.words)
                    
                    Button("Guess") {
                        viewModel.makeGuess(userGuess)
                        if !viewModel.gameState.isCompleted {
                            userGuess = ""
                        }
                    }
                    .disabled(userGuess.isEmpty)
                    .buttonStyle(.borderedProminent)
                }
                
                if !viewModel.gameState.hasWon && !viewModel.gameState.isCompleted {
                    HStack(spacing: 12) {
                        Button("Get Hint") {
                            viewModel.getNextHint()
                        }
                        .buttonStyle(.bordered)
                        .disabled(viewModel.gameState.currentHintIndex >= viewModel.gameState.targetCity.hints.count - 1)
                        
                        Button("Reveal Letter") {
                            viewModel.revealNextLetter()
                        }
                        .buttonStyle(.bordered)
                        .disabled(viewModel.gameState.revealedLetters >= viewModel.gameState.targetCity.name.count)
                    }
                }
                
                Button("Give Up") {
                    viewModel.giveUp()
                    showingResult = true
                }
                .font(.caption)
                .foregroundColor(.red)
            }
        }
    }
    
    private var resultView: some View {
        VStack(spacing: 16) {
            Text(viewModel.gameState.hasWon ? "Correct!" : "Better luck next time!")
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(viewModel.gameState.hasWon ? .green : .red)
            
            VStack(spacing: 8) {
                Text("City: \(viewModel.gameState.targetCity.name)")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Text("Country: \(viewModel.gameState.targetCity.country)")
                    .font(.body)
                
                Text("Population: \(formatPopulation(viewModel.gameState.targetCity.population))")
                    .font(.body)
                
                Text("Continent: \(viewModel.gameState.targetCity.continent)")
                    .font(.body)
                
                if viewModel.gameState.targetCity.isCapital {
                    Text("This is a capital city")
                        .font(.caption)
                        .foregroundColor(.blue)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 4)
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(8)
                }
            }
            
            Button("Play Again") {
                viewModel.startNewGame()
                userGuess = ""
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    private func formatPopulation(_ population: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        return formatter.string(from: NSNumber(value: population)) ?? "\(population)"
    }
}

#Preview {
    NavigationView {
        CityGuesserView()
    }
}