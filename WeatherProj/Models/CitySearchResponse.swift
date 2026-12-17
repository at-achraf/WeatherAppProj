import Foundation

struct CitySearchResponse: Decodable {
    let searchApi: SearchAPI?

    enum CodingKeys: String, CodingKey {
        case searchApi = "search_api"
    }

    struct SearchAPI: Decodable {
        let result: [Result]?
    }

    struct Result: Decodable {
        let areaName: [Value]?
        let country: [Value]?
        let latitude: String
        let longitude: String
    }

    struct Value: Decodable {
        let value: String
    }
}

extension CitySearchResponse {
    var cities: [City] {
        (searchApi?.result ?? []).compactMap { result in
            guard
                let name = result.areaName?.first?.value,
                let latitude = Double(result.latitude),
                let longitude = Double(result.longitude)
            else { return nil }
            return City(name: name, country: result.country?.first?.value, latitude: latitude, longitude: longitude)
        }
    }
}
