import SwiftUI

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
                Text("Currency: \(viewModel.gameState.dailyCountry.currency)")
            }
            .font(.body)
            
            if !viewModel.gameState.dailyCountry.neighboringCountries.isEmpty {
                Text("Neighboring countries:")
                    .font(.headline)
                    .padding(.top)
                
                Text(viewModel.gameState.dailyCountry.neighboringCountries.joined(separator: ", "))
                    .font(.caption)
                    .multilineTextAlignment(.center)
            }
            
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

#Preview {
    NavigationView {
        FlaggleGameView()
    }
}