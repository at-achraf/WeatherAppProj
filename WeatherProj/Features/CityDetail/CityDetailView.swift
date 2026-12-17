import SwiftUI

struct CityDetailView: View {
    @State private var viewModel: CityDetailViewModel

    init(city: City, service: WeatherServiceProtocol) {
        _viewModel = State(initialValue: CityDetailViewModel(city: city, service: service))
    }

    var body: some View {
        Group {
            switch viewModel.state {
            case .loading:
                ProgressView()
            case .failed(let message):
                ContentUnavailableView {
                    Label("No forecast", systemImage: "wifi.exclamationmark")
                } description: {
                    Text(message)
                } actions: {
                    Button("Try Again") { Task { await viewModel.refresh() } }
                }
            case .loaded(let forecast):
                content(forecast)
            }
        }
        .navigationTitle(viewModel.city.name)
        .navigationBarTitleDisplayMode(.inline)
        .task { await viewModel.load() }
    }

    private func content(_ forecast: Forecast) -> some View {
        List {
            Section {
                VStack(spacing: 4) {
                    Text("\(forecast.current.temperature)°")
                        .font(.system(size: 64, weight: .thin))
                    Text(forecast.current.description)
                        .font(.headline)
                        .foregroundStyle(.secondary)
                    Text("Feels like \(forecast.current.feelsLike)°")
                        .font(.subheadline)
                        .foregroundStyle(.tertiary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
            }

            Section("Conditions") {
                MetricRow(title: "Humidity", value: "\(forecast.current.humidity)%", systemImage: "humidity")
                MetricRow(title: "Wind", value: "\(forecast.current.windSpeed) km/h", systemImage: "wind")
                MetricRow(title: "Pressure", value: "\(forecast.current.pressure) hPa", systemImage: "gauge")
            }

            Section("5 Day Forecast") {
                ForEach(forecast.days) { day in
                    HStack {
                        Text(day.date, format: .dateTime.weekday(.wide))
                            .frame(width: 100, alignment: .leading)
                        Text(day.description)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text("\(day.minTemperature)° / \(day.maxTemperature)°")
                            .monospacedDigit()
                    }
                }
            }
        }
        .refreshable { await viewModel.refresh() }
    }
}

private struct MetricRow: View {
    let title: String
    let value: String
    let systemImage: String

    var body: some View {
        HStack {
            Label(title, systemImage: systemImage)
            Spacer()
            Text(value)
                .foregroundStyle(.secondary)
                .monospacedDigit()
        }
    }
}
