import SwiftUI

struct ChangeCityView: View {
    @State private var searchText = ""
    @Environment(\.dismiss) var dismiss
    @ObservedObject var coordinator: NavigationCoordinator
    @StateObject var viewModel: CitySelectionViewModel
    let fromField: Bool
    
    var filteredItems: [String] {
        let cities = viewModel.allCities
        if searchText.isEmpty {
            return cities
        } else {
            return cities.filter { $0.localizedCaseInsensitiveContains(searchText) }
        }
    }
    
    init(
        coordinator: NavigationCoordinator,
        viewModel: CitySelectionViewModel,
        fromField: Bool
    ) {
        self.coordinator = coordinator
        self._viewModel = StateObject(wrappedValue: viewModel)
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
                                Text("Загружаем города...")
                                    .font(.custom("SFPro-Bold", size: 24))
                                    .foregroundStyle(Color("dayOrNightColor"))
                                    .multilineTextAlignment(.center)
                                    .frame(maxWidth: .infinity)
                            }
                            .padding(.vertical, 176)
                        } else if filteredItems.isEmpty {
                            Text("Нет доступных городов")
                                .font(.custom("SFPro-Bold", size: 24))
                                .foregroundStyle(Color("dayOrNightColor"))
                                .multilineTextAlignment(.center)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 176)
                        } else {
                            ForEach(filteredItems, id: \.self) { item in
                                Button(action: {
                                    if fromField {
                                        coordinator.selectedCityFrom = item
                                        coordinator.selectedStationFrom = ""
                                    } else {
                                        coordinator.selectedCityTo = item
                                        coordinator.selectedStationTo = ""
                                    }
                                    coordinator.path.append(EnumAppRoute.stationPicker(city: item, fromField: fromField))
                                }) {
                                    HStack {
                                        Text("\(item)")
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
                }
                .padding(.horizontal, 16)
                .task {
                    await viewModel.loadCities()
                }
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
                    Text("Выбор города")
                        .font(.custom("SFPro-Bold", size: 17))
                        .foregroundStyle(Color("dayOrNightColor"))
                }
            }
        }
    }
}
