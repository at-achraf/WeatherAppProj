import SwiftUI

struct AddCityView: View {
    @State private var viewModel: AddCityViewModel

    let onAdd: (City) -> Void

    init(service: WeatherServiceProtocol = WeatherService(), onAdd: @escaping (City) -> Void) {
        _viewModel = State(initialValue: AddCityViewModel(service: service))
        self.onAdd = onAdd
    }

    var body: some View {
        List {
            if viewModel.isSearching {
                ProgressView()
            }

            ForEach(viewModel.results) { city in
                Button {
                    onAdd(city)
                } label: {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(city.name)
                        Text(city.country ?? String(format: "%.2f, %.2f", city.latitude, city.longitude))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            if let message = viewModel.errorMessage {
                Text(message)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Add City")
        .navigationBarTitleDisplayMode(.inline)
        .searchable(text: $viewModel.query, prompt: "City name")
        .onChange(of: viewModel.query) {
            viewModel.search()
        }
    }
}
