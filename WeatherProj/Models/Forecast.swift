import Foundation

struct Forecast: Sendable, Equatable {
    let current: CurrentConditions
    let days: [DayForecast]
}

struct CurrentConditions: Sendable, Equatable {
    let temperature: Int
    let feelsLike: Int
    let description: String
    let humidity: Int
    let windSpeed: Int
    let pressure: Int
}

struct DayForecast: Identifiable, Sendable, Equatable {
    let date: Date
    let minTemperature: Int
    let maxTemperature: Int
    let description: String

    var id: Date { date }
}
