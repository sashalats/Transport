import SwiftUI

struct BaseView: View {
    private let apiClient: RaspAPIClient
    @StateObject private var coordinator = NavigationCoordinator()
    @StateObject private var viewModel = MockReelsModel()
    
    init() {
        self.apiClient = RaspAPIClient(apikey: Constants.API.keyApi)
    }
    
    var body: some View {
        ZStack {
            Color.nightOrDay.ignoresSafeArea()
            NavigationStack(path: $coordinator.path) {
                TabView {
                    MainView(coordinator: coordinator, viewModel: viewModel)
                        .tabItem {
                            Image(.scheduleTabItem)
                                .renderingMode(.template)
                        }
                    
                    SettingsView(
                        viewModel: SettingsViewModel(apiClient: apiClient)
                    )
                        .tabItem {
                            Image(.gearTabItem)
                                .renderingMode(.template)
                        }
                }
                .tint(.dayOrNight)
                .navigationDestination(for: EnumAppRoute.self) { route in
                    switch route {
                    case .cityPicker(let fromField):
                        ChangeCityView(
                            coordinator: coordinator,
                            viewModel: CitySelectionViewModel(apiClient: apiClient),
                            fromField: fromField
                        )
                    case .stationPicker(let city, let fromField):
                        ChangeStationView(
                            coordinator: coordinator,
                            viewModel: StationSelectionViewModel(apiClient: apiClient, city: city),
                            city: city,
                            fromField: fromField
                        )
                    case .tickets:
                        TicketListView(
                            coordinator: coordinator,
                            viewModel: TicketListViewModel(
                                apiClient: apiClient,
                                fromStation: coordinator.fromStationCode,
                                toStation: coordinator.toStationCode,
                                showTransfers: coordinator.showTransfers,
                                timeFilters: coordinator.timeFilters
                            )
                        )
                    case .filters:
                        FiltersView(coordinator: coordinator)
                    case .carrierInfo(let ticket):
                        CarrierInfoView(
                            viewModel: CarrierInfoViewModel(apiClient: apiClient),
                            ticket: ticket
                        )
                    }
                }
            }
            .onChange(of: coordinator.path) {
                if coordinator.path.isEmpty {
                    coordinator.timeFilters.removeAll()
                    coordinator.showTransfers = nil
                }
            }
        }
    }
}

#Preview {
    BaseView()
}
