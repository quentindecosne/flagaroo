import Foundation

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

extension City {
    static let sample = City(
        name: "Amsterdam",
        country: "Netherlands",
        population: 900000,
        continent: "Europe",
        isCapital: true,
        hints: [
            "Known for its canals and cycling culture",
            "Home to famous museums like the Van Gogh Museum",
            "The capital of the Netherlands",
            "Famous for its coffee shops and liberal attitudes"
        ]
    )
}