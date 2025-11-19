import Foundation
import Combine

@MainActor
final class TicketListViewModel: ObservableObject, ErrorHandleable {
    @Published var tickets: [TicketModel] = []
    @Published var isLoading = false
    @Published var errorType: AppErrorType = .none
    @Published var showTransfers: Bool?
    @Published var timeFilters: Set<TimePeriod> = []

    private let apiClient: RaspAPIClient
    let fromStation: String
    let toStation: String

    init(
        apiClient: RaspAPIClient,
        fromStation: String,
        toStation: String,
        showTransfers: Bool?,
        timeFilters: Set<TimePeriod> = []
    ) {
        self.apiClient = apiClient
        self.fromStation = fromStation
        self.toStation = toStation
        self.showTransfers = showTransfers
        self.timeFilters = timeFilters
    }

    func loadTickets() async {
        isLoading = true
        errorType = .none
        print("loadTickets START, FROM = \(fromStation), TO = \(toStation)")
        do {
            let search = try await apiClient.searchSegments(
                from: fromStation,
                to: toStation,
                date: "2025-11-19"
            )
            self.tickets = TicketListViewModel.parseTickets(from: search)
            print("FROM =", fromStation, "TO =", toStation)
        } catch {
            self.handle(error: error)
            self.tickets = []
            print("searchSegments FAILED:", error)
        }
        isLoading = false
    }

    var filteredTickets: [TicketModel] {
        tickets.filter { ticket in
            if let show = showTransfers, show != ticket.withTransfer { return false }
            if !timeFilters.isEmpty {
                let depHour = Int(ticket.departure.prefix(2)) ?? 0
                let period: TimePeriod = {
                    switch depHour {
                    case 6..<12: return .morning
                    case 12..<18: return .day
                    case 18..<24: return .evening
                    default: return .night
                    }
                }()
                if !timeFilters.contains(period) { return false }
            }
            return true
        }
    }

    static func parseTickets(from search: SegmentsResponse) -> [TicketModel] {
        guard let segments = search.segments else { return [] }
        return segments.compactMap { seg in
            let thread = seg.thread
            let carrier = thread?.carrier
            
            let departureTime = parseDateOrTime(seg.departure, asTime: true)
            let arrivalTime = parseDateOrTime(seg.arrival, asTime: true)
            let date = parseDateOrTime(seg.departure, asTime: false)

            let durationSeconds = Int(seg.duration ?? 0)
            let hours = durationSeconds / 3600
            let minutes = (durationSeconds % 3600) / 60

            let durationString: String
            if hours > 0 {
                durationString = "\(hours) ч \(minutes) мин"
            } else if minutes > 0 {
                durationString = "\(minutes) мин"
            } else {
                durationString = "—"
            }

            return TicketModel(
                operatorName: carrier?.title ?? "—",
                date: date,
                departure: departureTime,
                arrival: arrivalTime,
                duration: durationString,
                withTransfer: false,
                operatorLogo: carrier?.logo ?? "",
                note: nil
            )
        }
    }

    static func parseDateOrTime(_ date: Date?, asTime: Bool = false) -> String {
        guard let date = date else { return "—" }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        formatter.timeZone = .current
        formatter.dateFormat = asTime ? "HH:mm" : "d MMMM"
        return formatter.string(from: date)
    }

}
