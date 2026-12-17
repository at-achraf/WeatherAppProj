import Foundation
import Observation

@MainActor
@Observable
final class AddCityViewModel {
    var query: String = ""
    private(set) var results: [City] = []
    private(set) var isSearching = false
    private(set) var errorMessage: String?

    @ObservationIgnored private let service: WeatherServiceProtocol
    @ObservationIgnored private var task: Task<Void, Never>?

    init(service: WeatherServiceProtocol) {
        self.service = service
    }

    func search() {
        task?.cancel()
        let text = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard text.count >= 2 else {
            results = []
            errorMessage = nil
            isSearching = false
            return
        }

        task = Task { [service] in
            try? await Task.sleep(for: .milliseconds(350))
            guard !Task.isCancelled else { return }
            isSearching = true
            errorMessage = nil
            do {
                results = try await service.searchCities(matching: text)
                if results.isEmpty { errorMessage = "No matching cities." }
            } catch {
                results = []
                errorMessage = (error as? APIError)?.errorDescription ?? error.localizedDescription
            }
            isSearching = false
        }
    }
}
