import Foundation

@MainActor
final class SettingsViewModel: ObservableObject, ErrorHandleable {
    @Published var copyrightText: String = ""
    @Published var copyrightURL: URL?
    @Published var errorType: AppErrorType = .none
    @Published var isLoading = false

    private let apiClient: RaspAPIClient

    init(apiClient: RaspAPIClient) {
        self.apiClient = apiClient
    }

    func fetchCopyright() async {
        isLoading = true
        errorType = .none
        defer { isLoading = false }

        do {
            let text = try await apiClient.getCopyright(
                lang: "ru_RU",
                format: "json"
            )
            self.copyrightText = text
            print(text)
            self.copyrightURL = nil
        } catch {
            handle(error: error)
        }
    }
}
