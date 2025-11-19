import SwiftUI

struct TicketCell: View {
    let ticket: TicketModel

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                if let url = URL(string: ticket.operatorLogo),
                   ticket.operatorLogo.lowercased().hasPrefix("http") {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .success(let image):
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: 38, height: 38)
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
                VStack(alignment: .leading, spacing: 2) {
                    Text(ticket.operatorName)
                        .font(.custom("SFPro-Regular", size: 17))
                        .foregroundStyle(Color("blackUniversal"))
                    if let note = ticket.note {
                        Text(note)
                            .font(.custom("SFPro-Regular", size: 17))
                            .foregroundStyle(Color("redUniversal"))
                    }
                }
                Spacer()
                Text(ticket.date)
                    .font(.custom("SFPro-Regular", size: 12))
                    .foregroundStyle(Color("blackUniversal"))
            }
            .padding(.bottom, 5)
            HStack {
                Text(ticket.departure)
                    .font(.custom("SFPro-Regular", size: 17))
                    .foregroundStyle(Color("blackUniversal"))
                Rectangle()
                    .frame(height: 1)
                    .foregroundStyle(Color("grayUniversal"))
                Text(ticket.duration)
                    .font(.custom("SFPro-Regular", size: 12))
                    .foregroundStyle(Color("blackUniversal"))
                Rectangle()
                    .frame(height: 1)
                    .foregroundStyle(Color("grayUniversal"))
                Text(ticket.arrival)
                    .font(.custom("SFPro-Regular", size: 17))
                    .foregroundStyle(Color("blackUniversal"))
            }
        }
        .padding()
        .background(Color(.lightGrayUniversal))
        .clipShape(RoundedRectangle(cornerRadius: 24))
    }
}

