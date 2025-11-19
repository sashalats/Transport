import Foundation

@MainActor
final class CarrierInfoViewModel: ObservableObject, ErrorHandleable {
    @Published var carrier: CarrierInfoModel?
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var errorType: AppErrorType = .none
    
    private let apiClient: RaspAPIClient
    
    init(apiClient: RaspAPIClient) {
        self.apiClient = apiClient
    }
    
    func fetchCarrier(code: String) async {
        isLoading = true
        errorType = .none
        defer { isLoading = false }
        
        do {
            let response = try await apiClient.getCarrierInfo(code: code)
            
            guard let carrier = response.carriers?.first else {
                errorMessage = "Не найдено информации о перевозчике"
                return
            }
            
            self.carrier = CarrierInfoModel(
                code: carrier.code ?? 0,
                title: carrier.title ?? "—",
                logo: carrier.logo,
                email: carrier.email,
                phone: carrier.phone
            )
        } catch {
            self.handle(error: error)
        }
    }
}
