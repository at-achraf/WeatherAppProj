import Observation
import SwiftUI

enum AppRoute: Hashable {
    case detail(City)
    case addCity
}

@MainActor
@Observable
final class AppCoordinator {
    private(set) var path: [AppRoute] = []

    @ObservationIgnored private let service: WeatherServiceProtocol
    @ObservationIgnored private let listViewModel: CityListViewModel

    init(store: CityStoreProtocol = CityStore(), service: WeatherServiceProtocol = WeatherService()) {
        self.service = service
        self.listViewModel = CityListViewModel(store: store, service: service)
    }

    func start() -> some View {
        NavigationStack(path: pathBinding) {
            makeCityList()
                .navigationDestination(for: AppRoute.self) { route in
                    switch route {
                    case .detail(let city): self.makeDetail(city)
                    case .addCity: self.makeAddCity()
                    }
                }
        }
    }

    private var pathBinding: Binding<[AppRoute]> {
        Binding(get: { self.path }, set: { self.path = $0 })
    }

    private func makeCityList() -> some View {
        CityListView(
            viewModel: listViewModel,
            onSelect: { [weak self] city in self?.path.append(.detail(city)) },
            onAdd: { [weak self] in self?.path.append(.addCity) }
        )
    }

    private func makeDetail(_ city: City) -> some View {
        CityDetailView(city: city, service: service)
    }

    private func makeAddCity() -> some View {
        AddCityView(service: service) { [weak self] city in
            self?.listViewModel.add(city)
            self?.path.removeLast()
        }
    }
}
