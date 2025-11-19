import Foundation

struct CarrierInfoModel: Identifiable, Sendable {
    var id: Int { code }

    let code: Int
    let title: String
    let logo: String?
    let email: String?
    let phone: String?
}
