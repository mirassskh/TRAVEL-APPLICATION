

import SwiftUI

struct HomeView: View {
    @EnvironmentObject var viewModel: TripViewModel
    @State private var showingAllUpcoming = false
    @State private var animateStats = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Welcome Header
                    welcomeHeader
                    
                    // Statistics Cards
                    statisticsSection
                    
                    // Upcoming Trips
                    upcomingTripsSection
                    
                    // Quick Actions
                    quickActionsSection
                }
                .padding()
            }
            .navigationTitle("TravelMate")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    NavigationLink(destination: TripFormView(trip: nil)) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                    }
                }
            }
            .onAppear {
                withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                    animateStats = true
                }
            }
        }
    }
    
    // MARK: - Welcome Header
    private var welcomeHeader: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Welcome back! 👋")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("Ready for your next adventure?")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(
            LinearGradient(
                colors: [Color.blue.opacity(0.1), Color.purple.opacity(0.1)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(15)
    }
    
    // MARK: - Statistics Section
    private var statisticsSection: some View {
        VStack(spacing: 15) {
            Text("Your Travel Stats")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            HStack(spacing: 15) {
                StatCardView(
                    title: "Total Trips",
                    value: "\(viewModel.tripsCount)",
                    icon: "airplane",
                    color: .blue,
                    animate: animateStats
                )
                
                StatCardView(
                    title: "Upcoming",
                    value: "\(viewModel.upcomingTrips.count)",
                    icon: "calendar",
                    color: .green,
                    animate: animateStats
                )
            }
            
            HStack(spacing: 15) {
                StatCardView(
                    title: "Total Budget",
                    value: "$\(Int(viewModel.totalBudget))",
                    icon: "dollarsign.circle",
                    color: .orange,
                    animate: animateStats
                )
                
                StatCardView(
                    title: "Total Spent",
                    value: "$\(Int(viewModel.totalSpent))",
                    icon: "creditcard",
                    color: .red,
                    animate: animateStats
                )
            }
        }
    }
    
    // MARK: - Upcoming Trips Section
    private var upcomingTripsSection: some View {
        VStack(spacing: 15) {
            HStack {
                Text("Upcoming Trips")
                    .font(.headline)
                
                Spacer()
                
                if !viewModel.upcomingTrips.isEmpty {
                    Button(action: { showingAllUpcoming.toggle() }) {
                        Text("See All")
                            .font(.subheadline)
                            .foregroundColor(.blue)
                    }
                }
            }
            
            if viewModel.upcomingTrips.isEmpty {
                emptyStateView
            } else {
                ForEach(viewModel.upcomingTrips.prefix(3)) { trip in
                    NavigationLink(destination: TripDetailView(trip: trip)) {
                        TripCardView(trip: trip)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
        }
        .sheet(isPresented: $showingAllUpcoming) {
            NavigationStack {
                TripListView(filterUpcoming: true)
            }
        }
    }
    
    // MARK: - Quick Actions
    private var quickActionsSection: some View {
        VStack(spacing: 15) {
            Text("Quick Actions")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            HStack(spacing: 15) {
                QuickActionButton(
                    title: "Plan Trip",
                    icon: "map",
                    color: .blue
                ) {
                    // Navigation handled by parent
                }
                
                QuickActionButton(
                    title: "Explore",
                    icon: "globe",
                    color: .green
                ) {
                    // Navigation handled by parent
                }
            }
        }
    }
    
    // MARK: - Empty State
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "airplane.departure")
                .font(.system(size: 60))
                .foregroundColor(.gray.opacity(0.5))
            
            Text("No upcoming trips")
                .font(.headline)
                .foregroundColor(.secondary)
            
            Text("Start planning your next adventure!")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            NavigationLink(destination: TripFormView(trip: nil)) {
                Text("Create Your First Trip")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(10)
            }
        }
        .padding(40)
        .frame(maxWidth: .infinity)
        .background(Color.gray.opacity(0.1))
        .cornerRadius(15)
    }
}

// MARK: - Stat Card View
struct StatCardView: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    let animate: Bool
    
    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)
                
                Spacer()
            }
            
            Text(value)
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(color)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(color.opacity(0.1))
        .cornerRadius(12)
        .scaleEffect(scale)
        .opacity(opacity)
        .onChange(of: animate) { newValue in
            if newValue {
                withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.1)) {
                    scale = 1.0
                    opacity = 1.0
                }
            }
        }
    }
}

// MARK: - Quick Action Button
struct QuickActionButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                    .font(.title3)
                
                Text(title)
                    .font(.headline)
                
                Spacer()
            }
            .padding()
            .frame(maxWidth: .infinity)
            .foregroundColor(.white)
            .background(
                LinearGradient(
                    colors: [color, color.opacity(0.8)],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(12)
        }
    }
}

#Preview {
    NavigationStack {
        HomeView()
            .environmentObject(TripViewModel())
    }
}
