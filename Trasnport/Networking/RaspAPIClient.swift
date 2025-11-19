import Foundation
import OpenAPIRuntime
import OpenAPIURLSession

/// Единая точка входа в API Яндекс.Расписаний.
/// Держит в себе сгенерированный OpenAPI-клиент и API-ключ.
/// Безопасен с точки зрения конкурентного доступа (actor).
actor RaspAPIClient {
    private let client: Client
    private let apikey: String

    init(
        apikey: String,
        baseURL: URL = URL(string: "https://api.rasp.yandex.net")!
    ) {
        self.apikey = apikey
        self.client = ApiClientFactory.makeClient(baseURL: baseURL)
    }

    // MARK: - 1. Ближайшие станции /v3.0/nearest_stations/

    func getNearestStations(
        lat: Double,
        lng: Double,
        distance: Int,
        lang: String? = nil,
        format: String? = nil,
        stationTypes: String? = nil,
        transportTypes: String? = nil,
        offset: Int? = nil,
        limit: Int? = nil
    ) async throws -> NearestStations {
        let response = try await client.getNearestStations(query: .init(
            apikey: apikey,
            lat: lat,
            lng: lng,
            distance: distance,
            lang: lang,
            format: format,
            station_types: stationTypes,
            transport_types: transportTypes,
            offset: offset,
            limit: limit
        ))
        return try response.ok.body.json
    }

    // MARK: - 2. Расписание между станциями /v3.0/search/

    func searchSegments(
        from: String,
        to: String,
        date: String?,
        lang: String? = nil,
        format: String? = nil,
        transportTypes: String? = nil,
        offset: Int? = nil,
        limit: Int? = nil,
        resultTimezone: String? = nil,
        transfers: Bool? = nil
    ) async throws -> SegmentsResponse {
        let response = try await client.getSchedualBetweenStations(query: .init(
            apikey: apikey,
            from: from,
            to: to,
            format: format,
            lang: lang,
            date: date,
            transport_types: transportTypes,
            offset: offset,
            limit: limit,
            result_timezone: resultTimezone,
            transfers: transfers
        ))
        return try response.ok.body.json
    }

    // MARK: - 3. Расписание по станции /v3.0/schedule/

    func getStationSchedule(
        station: String,
        date: String?,
        lang: String? = nil,
        format: String? = nil,
        transportTypes: String? = nil,
        event: String? = nil,
        direction: String? = nil,
        system: String? = nil,
        resultTimezone: String? = nil
    ) async throws -> StationScheduleResponse {
        let response = try await client.getStationSchedule(query: .init(
            apikey: apikey,
            station: station,
            lang: lang,
            format: format,
            date: date,
            transport_types: transportTypes,
            event: event,
            direction: direction,
            system: system,
            result_timezone: resultTimezone
        ))
        return try response.ok.body.json
    }

    // MARK: - 4. Нитка маршрута /v3.0/thread/

    func getThreadStations(
        uid: String,
        from: String? = nil,
        to: String? = nil,
        date: String? = nil,
        showSystems: String? = nil,
        lang: String? = nil,
        format: String? = nil
    ) async throws -> ThreadStationsResponse {
        let response = try await client.getRouteStations(query: .init(
            apikey: apikey,
            uid: uid,
            from: from,
            to: to,
            format: format,
            lang: lang,
            date: date,
            show_systems: showSystems
        ))
        return try response.ok.body.json
    }

    // MARK: - 5. Ближайший город /v3.0/nearest_settlement/

    func getNearestCity(
        lat: Double,
        lng: Double,
        distance: Int? = nil,
        lang: String? = nil,
        format: String? = nil
    ) async throws -> NearestCityResponse {
        let response = try await client.getNearestCity(query: .init(
            apikey: apikey,
            lat: lat,
            lng: lng,
            distance: distance,
            lang: lang,
            format: format
        ))
        return try response.ok.body.json
    }

    // MARK: - 6. Перевозчик /v3.0/carrier/

    func getCarrierInfo(
        code: String,
        system: String? = nil,
        lang: String? = nil,
        format: String? = nil
    ) async throws -> CarrierResponse {
        let response = try await client.getCarrierInfo(query: .init(
            apikey: apikey,
            code: code,
            system: system,
            lang: lang,
            format: format
        ))
        return try response.ok.body.json
    }

    // MARK: - 7. Все станции /v3.0/stations_list/

    func getAllStations(
        lang: String? = nil,
        format: String? = "json"
    ) async throws -> AllStationsResponse {
        // Здесь можем обойтись без сгенерённого клиента и оставить проверенный URLSession-хак,
        // если генератор всё ещё путается на text/html; charset=utf-8
        var components = URLComponents(string: "https://api.rasp.yandex.net/v3.0/stations_list/")!
        var items: [URLQueryItem] = [
            URLQueryItem(name: "apikey", value: apikey)
        ]
        if let lang, !lang.isEmpty { items.append(URLQueryItem(name: "lang", value: lang)) }
        let fmt = (format?.isEmpty == false) ? format! : "json"
        items.append(URLQueryItem(name: "format", value: fmt))
        components.queryItems = items

        guard let url = components.url else { throw URLError(.badURL) }

        let (data, response) = try await URLSession.shared.data(from: url)
        if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
            throw URLError(.badServerResponse)
        }

        let decoder = JSONDecoder()
        return try decoder.decode(AllStationsResponse.self, from: data)
    }

    // MARK: - 8. Копирайт /v3.0/copyright/

    func getCopyright(
        lang: String? = nil,
        format: String? = nil
    ) async throws -> String {
        var components = URLComponents(string: "https://api.rasp.yandex.net/v3.0/copyright/")!
        var items: [URLQueryItem] = [URLQueryItem(name: "apikey", value: apikey)]
        if let lang, !lang.isEmpty { items.append(URLQueryItem(name: "lang", value: lang)) }
        if let format, !format.isEmpty { items.append(URLQueryItem(name: "format", value: format)) }
        components.queryItems = items

        guard let url = components.url else { throw URLError(.badURL) }
        let (data, response) = try await URLSession.shared.data(from: url)
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }

        let contentType = http.value(forHTTPHeaderField: "Content-Type")?.lowercased() ?? ""
        if contentType.contains("application/json") {
            struct Payload: Decodable {
                struct Info: Decodable {
                    let text: String?
                }
                let copyright: Info
            }
            
            if let decoded = try? JSONDecoder().decode(Payload.self, from: data),
               let text = decoded.copyright.text {
                return text
            }
        }
        return String(data: data, encoding: .utf8) ?? ""
    }
}
