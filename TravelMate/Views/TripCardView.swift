
import SwiftUI

struct TripCardView: View {
    let trip: Trip
    
    @State private var isPressed = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header with destination and bookmark
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(trip.destination)
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                    
                    HStack(spacing: 4) {
                        Image(systemName: "mappin.circle.fill")
                            .font(.caption)
                            .foregroundColor(.red)
                        Text(trip.country)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }
                
                Spacer()
                
                if trip.isBookmarked {
                    Image(systemName: "bookmark.fill")
                        .foregroundColor(.orange)
                        .font(.title3)
                }
            }
            
            // Category and Status
            HStack(spacing: 8) {
                // Category Badge
                HStack(spacing: 4) {
                    Text(trip.category.emoji)
                        .font(.caption)
                    Text(trip.category.rawValue)
                        .font(.caption)
                        .fontWeight(.medium)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.blue.opacity(0.15))
                .cornerRadius(8)
                
                // Status Badge
                HStack(spacing: 4) {
                    Image(systemName: trip.status.icon)
                        .font(.caption)
                    Text(trip.status.rawValue)
                        .font(.caption)
                        .fontWeight(.medium)
                }
                .foregroundColor(statusColor)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(statusColor.opacity(0.15))
                .cornerRadius(8)
            }
            
            Divider()
            
            // Trip Details
            HStack {
                // Dates
                VStack(alignment: .leading, spacing: 4) {
                    Label(
                        trip.startDate.formatted(date: .abbreviated, time: .omitted),
                        systemImage: "calendar"
                    )
                    .font(.caption)
                    .foregroundColor(.secondary)
                    
                    if trip.duration > 0 {
                        Text("\(trip.duration) days")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
                
                Spacer()
                
                // Budget
                VStack(alignment: .trailing, spacing: 4) {
                    Text("$\(Int(trip.budget))")
                        .font(.headline)
                        .foregroundColor(.green)
                    
                    if trip.spentAmount > 0 {
                        Text("$\(Int(trip.spentAmount)) spent")
                            .font(.caption2)
                            .foregroundColor(.orange)
                    }
                }
            }
            
            // Budget Progress Bar
            if trip.budget > 0 {
                VStack(spacing: 4) {
                    ProgressView(value: trip.budgetProgress)
                        .tint(trip.budgetProgress > 0.8 ? .red : .blue)
                    
                    HStack {
                        Text("\(Int(trip.budgetProgress * 100))% used")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                        Spacer()
                        Text("$\(Int(trip.remainingBudget)) left")
                            .font(.caption2)
                            .foregroundColor(trip.remainingBudget >= 0 ? .green : .red)
                    }
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 15)
                .fill(Color(UIColor.systemBackground))
                .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
        )
        .scaleEffect(isPressed ? 0.98 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isPressed)
        .onLongPressGesture(minimumDuration: 0.1, pressing: { pressing in
            isPressed = pressing
        }, perform: {})
    }
    
    private var statusColor: Color {
        switch trip.status {
        case .planning: return .orange
        case .confirmed: return .green
        case .ongoing: return .blue
        case .completed: return .purple
        case .cancelled: return .red
        }
    }
}

#Preview {
    VStack {
        TripCardView(trip: Trip.sampleTrips[0])
            .padding()
        TripCardView(trip: Trip.sampleTrips[1])
            .padding()
    }
}
