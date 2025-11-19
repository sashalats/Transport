import SwiftUI

struct TicketListView: View {
    @ObservedObject var coordinator: NavigationCoordinator
    @StateObject var viewModel: TicketListViewModel
    @Environment(\.dismiss) var dismiss

    init(
        coordinator: NavigationCoordinator,
        viewModel: TicketListViewModel
    ) {
        self.coordinator = coordinator
        self._viewModel = StateObject(wrappedValue: viewModel)
    }

    var filteredTickets: [TicketModel] {
        viewModel.tickets.filter { ticket in
            if let show = coordinator.showTransfers, show != ticket.withTransfer { return false }

            if !coordinator.timeFilters.isEmpty {
                let depHour = Int(ticket.departure.prefix(2)) ?? 0
                let period: TimePeriod = {
                    switch depHour {
                    case 6..<12: return .morning
                    case 12..<18: return .day
                    case 18..<24: return .evening
                    default: return .night
                    }
                }()
                if !coordinator.timeFilters.contains(period) { return false }
            }
            return true
        }
    }
    
    var body: some View {
        ZStack {
            Color("nightOrDayColor").ignoresSafeArea()
            VStack(spacing: 16) {

                HStack {
                    Text("\(coordinator.selectedCityFrom) (\(coordinator.selectedStationFrom)) → \(coordinator.selectedCityTo) (\(coordinator.selectedStationTo))")
                        .font(.custom("SFPro-Bold", size: 24))
                        .foregroundStyle(Color("dayOrNightColor"))
                        .multilineTextAlignment(.leading)
                    Spacer()
                }

                ZStack(alignment: .bottom) {
                    ScrollView {
                        LazyVStack(spacing: 8) {
                            if filteredTickets.isEmpty {
                                VStack {
                                    Text("Вариантов нет")
                                        .font(.custom("SFPro-Bold", size: 24))
                                        .foregroundStyle(Color("dayOrNightColor"))
                                        .multilineTextAlignment(.center)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 231)
                                }
                            } else {
                                ForEach(filteredTickets) { ticket in
                                    Button(action: {
                                        coordinator.path.append(EnumAppRoute.carrierInfo(ticket))
                                    }) {
                                        TicketCell(ticket: ticket)
                                    }
                                }
                            }
                        }.padding(.bottom, 126)
                    }.scrollIndicators(.hidden)
                    
                    Button(action: {coordinator.path.append(EnumAppRoute.filters)}) {
                        HStack(spacing: 4) {
                            Text("Уточнить время")
                                .font(.custom("SFPro-Bold", size: 17))
                                .foregroundStyle(Color(.white))
                            
                            if coordinator.isFiltersValid {
                                Circle()
                                    .foregroundStyle(Color("redUniversal"))
                                    .frame(width: 8, height: 8)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 20)
                    }
                    .background(Color("blueUniversal"))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .padding(.bottom, 24)
                }
            }
            .padding(.horizontal, 16)
            .navigationBarBackButtonHidden(true)
            .task {
                await viewModel.loadTickets()
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { dismiss() }) {
                        Image("leftChevron")
                            .renderingMode(.template)
                            .foregroundStyle(Color("dayOrNightColor"))
                    }
                }
            }
        }
    }
}
