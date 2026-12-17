import Foundation
import Observation

@MainActor
@Observable
final class CityDetailViewModel {
    enum State: Equatable {
        case loading
        case loaded(Forecast)
        case failed(String)
    }

    private(set) var state: State = .loading

    @ObservationIgnored let city: City
    @ObservationIgnored private let service: WeatherServiceProtocol

    init(city: City, service: WeatherServiceProtocol) {
        self.city = city
        self.service = service
    }

    func load() async {
        if case .loaded = state { return }
        state = .loading
        do {
            let forecast = try await service.forecast(for: city, days: 5)
            state = .loaded(forecast)
        } catch {
            state = .failed((error as? APIError)?.errorDescription ?? error.localizedDescription)
        }
    }

    func refresh() async {
        state = .loading
        await load()
    }
}
