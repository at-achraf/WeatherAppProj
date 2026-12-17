import SwiftUI

struct CityListView: View {
    @Bindable var viewModel: CityListViewModel
    let onSelect: (City) -> Void
    let onAdd: () -> Void

    var body: some View {
        List {
            ForEach(viewModel.filteredRows) { row in
                Button {
                    onSelect(row.city)
                } label: {
                    CityRowView(row: row)
                }
                .buttonStyle(.plain)
            }
            .onDelete(perform: viewModel.remove)
        }
        .listStyle(.plain)
        .overlay {
            if viewModel.isEmpty {
                ContentUnavailableView("No cities", systemImage: "magnifyingglass", description: Text("Add a city or change your search."))
            }
        }
        .searchable(text: $viewModel.searchText, prompt: "Search cities")
        .refreshable { await viewModel.refresh() }
        .navigationTitle("Weather")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(action: onAdd) {
                    Image(systemName: "plus")
                }
                .accessibilityIdentifier("AddCityButton")
            }
        }
    }
}

private struct CityRowView: View {
    let row: CityRow

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: symbol)
                .font(.title2)
                .frame(width: 36)
                .foregroundStyle(.tint)

            VStack(alignment: .leading, spacing: 2) {
                Text(row.city.name)
                    .font(.headline)
                Text(row.state ?? "Loading…")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            if row.failed {
                Image(systemName: "exclamationmark.triangle")
                    .foregroundStyle(.orange)
            } else if let temperature = row.temperature {
                Text("\(temperature)°")
                    .font(.title2.monospacedDigit())
            } else {
                ProgressView()
            }
        }
        .padding(.vertical, 6)
        .contentShape(Rectangle())
    }

    private var symbol: String {
        let state = row.state?.lowercased() ?? ""
        if state.contains("rain") { return "cloud.rain" }
        if state.contains("snow") { return "cloud.snow" }
        if state.contains("thunder") { return "cloud.bolt" }
        if state.contains("sunny") || state.contains("clear") { return "sun.max" }
        if state.contains("cloud") || state.contains("overcast") { return "cloud" }
        return "cloud.sun"
    }
}
