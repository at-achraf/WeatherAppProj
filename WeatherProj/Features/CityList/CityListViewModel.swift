import Foundation
import Observation

struct CityRow: Identifiable, Equatable {
    let city: City
    var temperature: Int?
    var state: String?
    var isLoading: Bool = false
    var failed: Bool = false

    var id: String { city.id }
}

@MainActor
@Observable
final class CityListViewModel {
    private(set) var rows: [CityRow] = []
    var searchText: String = ""

    @ObservationIgnored private let store: CityStoreProtocol
    @ObservationIgnored private let service: WeatherServiceProtocol

    init(store: CityStoreProtocol, service: WeatherServiceProtocol) {
        self.store = store
        self.service = service
        reload()
        Task { await refresh() }
    }

    var filteredRows: [CityRow] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return rows }
        return rows.filter { $0.city.name.localizedCaseInsensitiveContains(query) }
    }

    var isEmpty: Bool { filteredRows.isEmpty }

    func refresh() async {
        await withTaskGroup(of: (String, Result<Forecast, Error>).self) { group in
            for row in rows {
                group.addTask { [service] in
                    do {
                        return (row.id, Result<Forecast, Error>.success(try await service.forecast(for: row.city, days: 5)))
                    } catch {
                        return (row.id, Result<Forecast, Error>.failure(error))
                    }
                }
            }
            for await (id, result) in group {
                apply(result, to: id)
            }
        }
    }

    func add(_ city: City) {
        store.add(city)
        reload()
        Task { await refresh() }
    }

    func remove(at offsets: IndexSet) {
        offsets.map { filteredRows[$0].city }.forEach { store.remove($0) }
        reload()
        Task { await refresh() }
    }

    private func reload() {
        rows = store.cities.map { CityRow(city: $0) }
    }

    private func apply(_ result: Result<Forecast, Error>, to id: String) {
        guard let index = rows.firstIndex(where: { $0.id == id }) else { return }
        switch result {
        case .success(let forecast):
            rows[index].temperature = forecast.current.temperature
            rows[index].state = forecast.current.description
            rows[index].failed = false
        case .failure:
            rows[index].failed = true
        }
        rows[index].isLoading = false
    }
}
