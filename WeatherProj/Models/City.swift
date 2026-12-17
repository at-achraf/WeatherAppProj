import Foundation

struct City: Identifiable, Codable, Hashable, Sendable {
    var name: String
    var country: String?
    var latitude: Double
    var longitude: Double

    var id: String { "\(name)|\(latitude)|\(longitude)" }

    var query: String { "\(latitude),\(longitude)" }
}

extension City {
    static let casablanca = City(name: "Casablanca", country: "Morocco", latitude: 33.573, longitude: -7.590)
    static let rabat = City(name: "Rabat", country: "Morocco", latitude: 34.021, longitude: -6.836)
    static let marrakech = City(name: "Marrakech", country: "Morocco", latitude: 31.633, longitude: -8.000)
    static let tangier = City(name: "Tangier", country: "Morocco", latitude: 35.759, longitude: -5.834)
    static let fes = City(name: "Fes", country: "Morocco", latitude: 34.034, longitude: -5.000)

    static let defaults: [City] = [.casablanca, .rabat, .marrakech, .tangier, .fes]
}
