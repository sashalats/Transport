import Foundation
import Combine

@MainActor
final class StationSelectionViewModel: ObservableObject, ErrorHandleable {
    @Published private(set) var allStations: [StationModel] = []
    @Published private(set) var filteredStations: [StationModel] = []
    @Published var isLoading: Bool = false
    @Published var searchText: String = "" {
        didSet { filterStations() }
    }
    @Published var errorType: AppErrorType = .none
    
    private let apiClient: RaspAPIClient
    private let city: String

    init(apiClient: RaspAPIClient, city: String) {
        self.apiClient = apiClient
        self.city = city
    }

    func loadStations() async {
        isLoading = true
        errorType = .none
        do {
            let stationsList = try await apiClient.getAllStations()
            let settlements = stationsList.countries?
                .flatMap { $0.regions ?? [] }
                .flatMap { $0.settlements ?? [] }
                ?? []
            let settlement = settlements.first { $0.title == city }
            let stations = settlement?.stations ?? []

            let stationModels = stations
                .compactMap { station in
                    guard let title = station.title,
                          let code = station.codes?.yandex_code
                    else { return nil }
                    return StationModel(id: code, title: title)
                }
                .removingDuplicates()
            self.allStations = stationModels
            self.filterStations()
        } catch {
            handle(error: error)
        }
        self.isLoading = false
    }

    private func filterStations() {
        let text = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if text.isEmpty {
            filteredStations = allStations
        } else {
            filteredStations = allStations.filter { $0.title.localizedCaseInsensitiveContains(text) }
        }
    }
}

private extension Array where Element == StationModel {
    func removingDuplicates() -> [StationModel] {
        var set = Set<String>()
        return filter { set.insert($0.id).inserted }
    }
}
