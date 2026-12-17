import Foundation

protocol CityStoreProtocol: AnyObject {
    var cities: [City] { get }
    func add(_ city: City)
    func remove(_ city: City)
}

final class CityStore: CityStoreProtocol {
    private static let key = "saved.cities"
    private let defaults: UserDefaults
    private(set) var cities: [City]

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let data = defaults.data(forKey: Self.key),
           let saved = try? JSONDecoder().decode([City].self, from: data) {
            cities = saved
        } else {
            cities = City.defaults
        }
    }

    func add(_ city: City) {
        guard !cities.contains(where: { $0.name.caseInsensitiveCompare(city.name) == .orderedSame }) else { return }
        cities.append(city)
        save()
    }

    func remove(_ city: City) {
        cities.removeAll { $0.id == city.id }
        save()
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(cities) else { return }
        defaults.set(data, forKey: Self.key)
    }
}
