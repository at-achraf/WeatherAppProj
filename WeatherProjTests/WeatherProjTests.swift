import XCTest
@testable import WeatherProj

final class WeatherProjTests: XCTestCase {

    func testDecodesForecastFromAPIResponse() throws {
        let response = try JSONDecoder().decode(WeatherEnvelope.self, from: Self.forecastJSON)
        let forecast = try response.data.forecast()

        XCTAssertEqual(forecast.current.temperature, 17)
        XCTAssertEqual(forecast.current.humidity, 59)
        XCTAssertEqual(forecast.current.windSpeed, 8)
        XCTAssertEqual(forecast.current.pressure, 1026)
        XCTAssertEqual(forecast.current.description, "Overcast")
        XCTAssertEqual(forecast.days.count, 2)
        XCTAssertEqual(forecast.days.first?.maxTemperature, 21)
        XCTAssertEqual(forecast.days.first?.minTemperature, 10)
        XCTAssertEqual(forecast.days.first?.description, "Sunny")
    }

    func testInvalidConditionPayloadThrows() throws {
        let json = Data(#"{"data":{"current_condition":[],"weather":[]}}"#.utf8)
        let envelope = try JSONDecoder().decode(WeatherEnvelope.self, from: json)

        XCTAssertThrowsError(try envelope.data.forecast())
    }

    @MainActor
    func testCityListFiltersBySearchText() {
        let store = CityStore(defaults: Self.emptyDefaults())
        let viewModel = CityListViewModel(store: store, service: StubWeatherService())

        XCTAssertEqual(viewModel.filteredRows.count, 5)

        viewModel.searchText = "mar"
        XCTAssertEqual(viewModel.filteredRows.map(\.city.name), ["Marrakech"])

        viewModel.searchText = ""
        XCTAssertEqual(viewModel.filteredRows.count, 5)
    }

    func testCityStoreAddsAndRemovesCities() {
        let defaults = Self.emptyDefaults()
        let store = CityStore(defaults: defaults)

        store.add(City(name: "Agadir", latitude: 30.42, longitude: -9.60))
        XCTAssertTrue(store.cities.contains { $0.name == "Agadir" })

        store.add(City(name: "agadir", latitude: 30.42, longitude: -9.60))
        XCTAssertEqual(store.cities.filter { $0.name.caseInsensitiveCompare("Agadir") == .orderedSame }.count, 1)

        store.remove(City.casablanca)
        XCTAssertFalse(store.cities.contains(.casablanca))

        let reloaded = CityStore(defaults: defaults)
        XCTAssertEqual(reloaded.cities, store.cities)
    }

    func testCityStoreSeedsDefaultCities() {
        let store = CityStore(defaults: Self.emptyDefaults())
        XCTAssertEqual(store.cities.map(\.name), ["Casablanca", "Rabat", "Marrakech", "Tangier", "Fes"])
    }

    func testCitySearchParsesResults() throws {
        let json = Data(#"""
        {"search_api":{"result":[
        {"areaName":[{"value":"Marrakech"}],"country":[{"value":"Morocco"}],"latitude":"31.633","longitude":"-8.000"},
        {"areaName":[{"value":"Nowhere"}],"latitude":"x","longitude":"y"}
        ]}}
        """#.utf8)
        let response = try JSONDecoder().decode(CitySearchResponse.self, from: json)

        let cities = response.cities
        XCTAssertEqual(cities.count, 1)
        XCTAssertEqual(cities.first?.name, "Marrakech")
        XCTAssertEqual(cities.first?.latitude, 31.633)
    }

    func testCitySearchWithoutResultsIsEmpty() throws {
        let json = Data(#"{"data":{"error":[{"msg":"Unable to find any matching weather location to the query submitted!"}]}}"#.utf8)
        let response = try JSONDecoder().decode(CitySearchResponse.self, from: json)

        XCTAssertEqual(response.cities, [])
    }

    @MainActor
    func testListLoadsTemperatureAndState() async {
        let store = CityStore(defaults: Self.emptyDefaults())
        let viewModel = CityListViewModel(store: store, service: StubWeatherService())
        await viewModel.refresh()

        XCTAssertEqual(viewModel.rows.count, 5)
        XCTAssertEqual(viewModel.rows.first?.temperature, 20)
        XCTAssertEqual(viewModel.rows.first?.state, "Sunny")
        XCTAssertFalse(viewModel.rows.contains { $0.failed })
    }

    func testLiveSearchReturnsCities() async throws {
        let cities = try await WeatherService().searchCities(matching: "Agadir")
        XCTAssertFalse(cities.isEmpty, "Live search returned no cities")
        XCTAssertEqual(cities.first?.name, "Agadir")
        XCTAssertEqual(cities.first?.country, "Morocco")
    }

    func testLiveForecastReturnsFiveDays() async throws {
        let forecast = try await WeatherService().forecast(for: .casablanca, days: 5)
        XCTAssertEqual(forecast.days.count, 5)
        XCTAssertFalse(forecast.current.description.isEmpty)
    }

    private static func emptyDefaults() -> UserDefaults {
        let suite = "tests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        return defaults
    }

    private static let forecastJSON = Data(#"""
    {"data":{"current_condition":[{
      "temp_C":"17","FeelsLikeC":"15","humidity":"59","windspeedKmph":"8","pressure":"1026",
      "weatherDesc":[{"value":"Overcast "}]
    }],"weather":[
      {"date":"2026-12-16","maxtempC":"21","mintempC":"10","hourly":[{"weatherDesc":[{"value":"Sunny"}]}]},
      {"date":"2026-12-17","maxtempC":"18","mintempC":"13","hourly":[{"weatherDesc":[{"value":"Cloudy"}]}]}
    ]}}
    """#.utf8)
}

private struct StubWeatherService: WeatherServiceProtocol {
    func forecast(for city: City, days: Int) async throws -> Forecast {
        Forecast(
            current: CurrentConditions(
                temperature: 20,
                feelsLike: 19,
                description: "Sunny",
                humidity: 50,
                windSpeed: 10,
                pressure: 1015
            ),
            days: [
                DayForecast(
                    date: Date(timeIntervalSince1970: 0),
                    minTemperature: 12,
                    maxTemperature: 24,
                    description: "Sunny"
                )
            ]
        )
    }

    func searchCities(matching query: String) async throws -> [City] { [] }
}
