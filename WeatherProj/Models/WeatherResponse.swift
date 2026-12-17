import Foundation

struct WeatherResponse: Decodable {
    let currentCondition: [Condition]
    let weather: [Day]

    enum CodingKeys: String, CodingKey {
        case currentCondition = "current_condition"
        case weather
    }

    struct Condition: Decodable {
        let tempC: String
        let feelsLikeC: String
        let humidity: String
        let windspeedKmph: String
        let pressure: String
        let weatherDesc: [Value]

        enum CodingKeys: String, CodingKey {
            case tempC = "temp_C"
            case feelsLikeC = "FeelsLikeC"
            case humidity
            case windspeedKmph
            case pressure
            case weatherDesc
        }
    }

    struct Day: Decodable {
        let date: String
        let maxtempC: String
        let mintempC: String
        let hourly: [Hour]

        struct Hour: Decodable {
            let weatherDesc: [Value]
        }
    }

    struct Value: Decodable {
        let value: String
    }
}

extension WeatherResponse {
    func forecast() throws -> Forecast {
        guard
            let condition = currentCondition.first,
            let temp = Int(condition.tempC),
            let humidity = Int(condition.humidity),
            let wind = Int(condition.windspeedKmph),
            let pressure = Int(condition.pressure)
        else { throw APIError.decoding }

        let current = CurrentConditions(
            temperature: temp,
            feelsLike: Int(condition.feelsLikeC) ?? temp,
            description: condition.weatherDesc.first?.value.trimmed ?? "Unknown",
            humidity: humidity,
            windSpeed: wind,
            pressure: pressure
        )

        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.timeZone = TimeZone(identifier: "UTC")

        let days: [DayForecast] = try weather.map { day in
            guard
                let date = formatter.date(from: day.date),
                let max = Int(day.maxtempC),
                let min = Int(day.mintempC)
            else { throw APIError.decoding }

            return DayForecast(
                date: date,
                minTemperature: min,
                maxTemperature: max,
                description: day.hourly.first?.weatherDesc.first?.value.trimmed ?? "Unknown"
            )
        }

        return Forecast(current: current, days: days)
    }
}

private extension String {
    var trimmed: String { trimmingCharacters(in: .whitespacesAndNewlines) }
}
