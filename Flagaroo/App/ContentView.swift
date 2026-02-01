import SwiftUI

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