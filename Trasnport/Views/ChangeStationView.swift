import SwiftUI

struct ChangeStationView: View {
    @ObservedObject var coordinator: NavigationCoordinator
    @StateObject var viewModel: StationSelectionViewModel
    let city: String
    let fromField: Bool
    
    var filteredItems: [StationModel] {
        if searchText.isEmpty {
            return viewModel.allStations
        } else {
            return viewModel.allStations.filter {
                $0.title.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
    
    @State private var searchText = ""
    @Environment(\.dismiss) var dismiss
    
    init(
        coordinator: NavigationCoordinator,
        viewModel: StationSelectionViewModel,
        city: String,
        fromField: Bool
    ) {
        self.coordinator = coordinator
        self._viewModel = StateObject(wrappedValue: viewModel)
        self.city = city
        self.fromField = fromField
    }
    
    var body: some View {
        ZStack {
            Color("nightOrDayColor").ignoresSafeArea()
            VStack(spacing: 0) {
                CustomSearchBar(text: $searchText, placeholder: "Введите запрос")
                
                ScrollView(.vertical, showsIndicators: false) {
                    LazyVStack(alignment: .leading) {
                        if viewModel.isLoading {
                            VStack {
                                ProgressView()
                                    .progressViewStyle(.circular)
                                Text("Загружаем станции...")
                                    .font(.custom("SFPro-Bold", size: 24))
                                    .foregroundStyle(Color("dayOrNightColor"))
                                    .multilineTextAlignment(.center)
                                    .frame(maxWidth: .infinity)
                            }
                            .padding(.vertical, 176)
                        } else if filteredItems.isEmpty {
                            Text("Нет станций для этого города")
                                .font(.custom("SFPro-Bold", size: 24))
                                .foregroundStyle(Color("dayOrNightColor"))
                                .multilineTextAlignment(.center)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 176)
                        } else {
                            ForEach(filteredItems, id: \.id) { station in
                                Button(action: {
                                    if fromField {
                                        coordinator.selectedCityFrom = city
                                        coordinator.selectedStationFrom = station.title   // для UI
                                        coordinator.fromStationCode = station.id          // для API
                                    } else {
                                        coordinator.selectedCityTo = city
                                        coordinator.selectedStationTo = station.title     // для UI
                                        coordinator.toStationCode = station.id            // для API
                                    }
                                    coordinator.path = NavigationPath()
                                }) {
                                    HStack {
                                        Text(station.title)
                                            .font(.custom("SFPro-Regular", size: 17))
                                            .foregroundStyle(Color("dayOrNightColor"))
                                        
                                        Spacer()
                                        
                                        Image("rightChevron")
                                            .renderingMode(.template)
                                            .foregroundStyle(Color("dayOrNightColor"))
                                    }
                                    .padding(.vertical, 19)
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                }
            }
            .task {
                await viewModel.loadStations()
            }
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { dismiss() }) {
                        Image("leftChevron")
                            .renderingMode(.template)
                            .foregroundStyle(Color("dayOrNightColor"))
                    }
                }
                ToolbarItem(placement: .principal) {
                    Text("Выбор станции")
                        .font(.custom("SFPro-Bold", size: 17))
                        .foregroundStyle(Color("dayOrNightColor"))
                }
            }
        }
    }
}
