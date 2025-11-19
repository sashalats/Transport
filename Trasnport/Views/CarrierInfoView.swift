import SwiftUI


struct CarrierInfoView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject var viewModel: CarrierInfoViewModel
    let ticket: TicketModel
    
    init(viewModel: CarrierInfoViewModel, ticket: TicketModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
        self.ticket = ticket
    }
    
    var body: some View {
        ZStack {
            Color("nightOrDayColor").ignoresSafeArea()
            VStack(spacing: 16) {
                if let url = URL(string: ticket.operatorLogo),
                   ticket.operatorLogo.lowercased().hasPrefix("http") {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .success(let image):
                            image
                                .resizable()
                                .frame(width: 343, height: 104)
                                .padding(.top, 16)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        case .failure:
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color("grayUniversal"))
                                .frame(width: 38, height: 38)
                        case .empty:
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color("grayUniversal"))
                                .frame(width: 38, height: 38)
                        @unknown default:
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color("grayUniversal"))
                                .frame(width: 38, height: 38)
                        }
                    }
                } else {
                    Image(ticket.operatorLogo)
                        .resizable()
                        .frame(width: 38, height: 38)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }

                VStack(alignment: .leading, spacing: 16) {
                    Text(viewModel.carrier?.title ?? (ticket.operatorName == "РЖД" ? "ОАО «РЖД»" : ticket.operatorName))
                        .font(.custom("SFPro-Bold", size: 24))
                        .foregroundStyle(Color("dayOrNightColor"))
                    VStack(alignment: .leading, spacing: 0) {
                        Text("E-mail")
                            .font(.custom("SFPro-Regular", size: 16))
                            .foregroundStyle(Color("dayOrNightColor"))
                            .padding(.top, 12)
                        
                        if let email = viewModel.carrier?.email,
                           let mailURL = URL(string: "mailto:\(email)") {
                            Link(email, destination: mailURL)
                                .font(.custom("SFPro-Regular", size: 16))
                                .foregroundColor(.blue)
                                .padding(.bottom, 12)
                        } else {
                            Text("Нет данных")
                                .font(.custom("SFPro-Regular", size: 16))
                                .foregroundStyle(Color("dayOrNightColor"))
                                .padding(.bottom, 12)
                        }
                        
                        Text("Телефон")
                            .font(.custom("SFPro-Regular", size: 16))
                            .foregroundStyle(Color("dayOrNightColor"))
                            .padding(.top, 12)
                        
                        if let phone = viewModel.carrier?.phone,
                           let phoneURL = URL(string: "tel:\(phone)") {
                            Link(phone, destination: phoneURL)
                                .font(.custom("SFPro-Regular", size: 16))
                                .foregroundColor(.blue)
                                .padding(.bottom, 12)
                        } else {
                            Text("Нет данных")
                                .font(.custom("SFPro-Regular", size: 16))
                                .foregroundStyle(Color("dayOrNightColor"))
                                .padding(.bottom, 12)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.leading, 16)
                Spacer()
            }
            .padding()
            .task {
                await viewModel.fetchCarrier(code: ticket.operatorName)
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
                    Text("Информация о перевозчике")
                        .font(.custom("SFPro-Bold", size: 17))
                        .foregroundStyle(Color("dayOrNightColor"))
                }
            }
        }
    }
}
