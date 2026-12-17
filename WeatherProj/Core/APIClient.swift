import Foundation

enum APIError: LocalizedError {
    case invalidURL
    case invalidResponse
    case serverError(Int)
    case decoding
    case transport

    var errorDescription: String? {
        switch self {
        case .invalidURL: "That request could not be built."
        case .invalidResponse: "The server sent an unexpected response."
        case .serverError(let status): "The server returned an error (\(status))."
        case .decoding: "The response could not be read."
        case .transport: "Could not reach the weather service."
        }
    }
}

protocol WeatherServiceProtocol: Sendable {
    func forecast(for city: City, days: Int) async throws -> Forecast
    func searchCities(matching query: String) async throws -> [City]
}

struct WeatherService: WeatherServiceProtocol {
    var session: URLSession = .shared

    private static let apiKey = "2c6bece185cb4101a6d161740261612"
    private static let weatherURL = URL(string: "https://api.worldweatheronline.com/premium/v1/weather.ashx")!
    private static let searchURL = URL(string: "https://api.worldweatheronline.com/premium/v1/search.ashx")!

    func forecast(for city: City, days: Int = 5) async throws -> Forecast {
        let url = try makeURL(Self.weatherURL, [
            URLQueryItem(name: "q", value: city.query),
            URLQueryItem(name: "num_of_days", value: String(days))
        ])

        let envelope: WeatherEnvelope = try await fetch(url)
        return try envelope.data.forecast()
    }

    func searchCities(matching query: String) async throws -> [City] {
        let url = try makeURL(Self.searchURL, [
            URLQueryItem(name: "q", value: query),
            URLQueryItem(name: "num_of_results", value: "8")
        ])

        let response: CitySearchResponse = try await fetch(url)
        return response.cities
    }

    private func fetch<T: Decodable>(_ url: URL) async throws -> T {
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(from: url)
        } catch {
            throw APIError.transport
        }

        guard let http = response as? HTTPURLResponse else { throw APIError.invalidResponse }
        guard (200...299).contains(http.statusCode) else { throw APIError.serverError(http.statusCode) }
        guard let value = try? JSONDecoder().decode(T.self, from: data) else { throw APIError.decoding }
        return value
    }

    private func makeURL(_ base: URL, _ query: [URLQueryItem]) throws -> URL {
        var components = URLComponents(url: base, resolvingAgainstBaseURL: false)
        components?.queryItems = [URLQueryItem(name: "key", value: Self.apiKey), URLQueryItem(name: "format", value: "json")] + query
        guard let url = components?.url else { throw APIError.invalidURL }
        return url
    }
}

struct WeatherEnvelope: Decodable {
    let data: WeatherResponse
}
