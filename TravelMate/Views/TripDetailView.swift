//
//  TripDetailView.swift
//  TravelMate
//
//  Created on 2026
//

import SwiftUI

struct TripDetailView: View {
    @EnvironmentObject var viewModel: TripViewModel
    @State private var showingEditSheet = false
    @State private var showingDeleteAlert = false
    @Environment(\.dismiss) var dismiss
    
    let trip: Trip
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Header Card
                headerCard
                
                // Quick Stats
                quickStatsSection
                
                // Dates Section
                datesSection
                
                // Budget Section
                budgetSection
                
                // Description Section
                if !trip.description.isEmpty {
                    descriptionSection
                }
                
                // Notes Section
                if !trip.notes.isEmpty {
                    notesSection
                }
                
                // Actions Section
                actionsSection
            }
            .padding()
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Button(action: { showingEditSheet.toggle() }) {
                        Label("Edit Trip", systemImage: "pencil")
                    }
                    
                    Button(action: {
                        viewModel.toggleBookmark(for: trip)
                    }) {
                        Label(
                            trip.isBookmarked ? "Remove Bookmark" : "Bookmark",
                            systemImage: trip.isBookmarked ? "bookmark.fill" : "bookmark"
                        )
                    }
                    
                    Divider()
                    
                    Button(role: .destructive, action: { showingDeleteAlert.toggle() }) {
                        Label("Delete Trip", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .sheet(isPresented: $showingEditSheet) {
            NavigationStack {
                TripFormView(trip: trip)
            }
        }
        .alert("Delete Trip", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Delete", role: .destructive) {
                viewModel.deleteTrip(trip)
                dismiss()
            }
        } message: {
            Text("Are you sure you want to delete this trip? This action cannot be undone.")
        }
    }
    
    // MARK: - Header Card
    private var headerCard: some View {
        VStack(spacing: 12) {
            // Destination and Country
            VStack(spacing: 4) {
                Text(trip.destination)
                    .font(.system(size: 32, weight: .bold))
                    .multilineTextAlignment(.center)
                
                Text(trip.country)
                    .font(.title3)
                    .foregroundColor(.secondary)
            }
            
            // Category Badge
            HStack(spacing: 8) {
                Text(trip.category.emoji)
                    .font(.title3)
                Text(trip.category.rawValue)
                    .font(.headline)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(Color.blue.opacity(0.1))
            .cornerRadius(20)
            
            // Status Badge
            HStack(spacing: 8) {
                Image(systemName: trip.status.icon)
                Text(trip.status.rawValue)
                    .font(.subheadline)
                    .fontWeight(.medium)
            }
            .foregroundColor(statusColor)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(statusColor.opacity(0.15))
            .cornerRadius(12)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            LinearGradient(
                colors: [Color.blue.opacity(0.1), Color.purple.opacity(0.1)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(20)
    }
    
    // MARK: - Quick Stats
    private var quickStatsSection: some View {
        HStack(spacing: 12) {
            QuickStatCard(
                icon: "calendar",
                title: "Duration",
                value: "\(trip.duration) days",
                color: .blue
            )
            
            QuickStatCard(
                icon: priorityIcon,
                title: "Priority",
                value: trip.priority.rawValue,
                color: priorityColor
            )
        }
    }
    
    // MARK: - Dates Section
    private var datesSection: some View {
        VStack(spacing: 15) {
            SectionHeader(title: "Travel Dates", icon: "calendar")
            
            VStack(spacing: 12) {
                DateRow(
                    label: "Departure",
                    date: trip.startDate,
                    icon: "airplane.departure"
                )
                
                Divider()
                
                DateRow(
                    label: "Return",
                    date: trip.endDate,
                    icon: "airplane.arrival"
                )
            }
            .padding()
            .background(Color.gray.opacity(0.05))
            .cornerRadius(15)
        }
    }
    
    // MARK: - Budget Section
    private var budgetSection: some View {
        VStack(spacing: 15) {
            SectionHeader(title: "Budget Overview", icon: "dollarsign.circle")
            
            VStack(spacing: 16) {
                // Budget Progress
                VStack(spacing: 8) {
                    HStack {
                        Text("Budget Progress")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        Spacer()
                        Text("\(Int(trip.budgetProgress * 100))%")
                            .font(.headline)
                            .foregroundColor(trip.budgetProgress > 0.8 ? .red : .primary)
                    }
                    
                    ProgressView(value: trip.budgetProgress)
                        .tint(trip.budgetProgress > 1.0 ? .red : .blue)
                }
                
                Divider()
                
                // Budget Details
                HStack {
                    BudgetDetailItem(
                        title: "Total Budget",
                        amount: trip.budget,
                        color: .blue
                    )
                    
                    Divider()
                        .frame(height: 40)
                    
                    BudgetDetailItem(
                        title: "Spent",
                        amount: trip.spentAmount,
                        color: .orange
                    )
                    
                    Divider()
                        .frame(height: 40)
                    
                    BudgetDetailItem(
                        title: "Remaining",
                        amount: trip.remainingBudget,
                        color: trip.remainingBudget >= 0 ? .green : .red
                    )
                }
                
                // Average daily expense
                if trip.duration > 0 {
                    Divider()
                    
                    HStack {
                        Text("Avg. Daily Expense")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        Spacer()
                        Text("$\(Int(viewModel.calculateAverageDailyExpense(for: trip)))")
                            .font(.headline)
                            .foregroundColor(.purple)
                    }
                }
            }
            .padding()
            .background(Color.gray.opacity(0.05))
            .cornerRadius(15)
        }
    }
    
    // MARK: - Description Section
    private var descriptionSection: some View {
        VStack(spacing: 15) {
            SectionHeader(title: "Description", icon: "doc.text")
            
            Text(trip.description)
                .font(.body)
                .foregroundColor(.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(Color.gray.opacity(0.05))
                .cornerRadius(15)
        }
    }
    
    // MARK: - Notes Section
    private var notesSection: some View {
        VStack(spacing: 15) {
            SectionHeader(title: "Notes", icon: "note.text")
            
            Text(trip.notes)
                .font(.body)
                .foregroundColor(.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(Color.yellow.opacity(0.1))
                .cornerRadius(15)
        }
    }
    
    // MARK: - Actions Section
    private var actionsSection: some View {
        VStack(spacing: 12) {
            Button(action: { showingEditSheet.toggle() }) {
                HStack {
                    Image(systemName: "pencil")
                    Text("Edit Trip")
                        .fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(12)
            }
            
            HStack(spacing: 12) {
                Button(action: { viewModel.toggleBookmark(for: trip) }) {
                    HStack {
                        Image(systemName: trip.isBookmarked ? "bookmark.fill" : "bookmark")
                        Text(trip.isBookmarked ? "Bookmarked" : "Bookmark")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(trip.isBookmarked ? Color.orange.opacity(0.2) : Color.gray.opacity(0.2))
                    .foregroundColor(trip.isBookmarked ? .orange : .primary)
                    .cornerRadius(12)
                }
                
                Button(action: { /* Share action */ }) {
                    HStack {
                        Image(systemName: "square.and.arrow.up")
                        Text("Share")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.gray.opacity(0.2))
                    .foregroundColor(.primary)
                    .cornerRadius(12)
                }
            }
        }
    }
    
    // MARK: - Helpers
    private var statusColor: Color {
        switch trip.status {
        case .planning: return .orange
        case .confirmed: return .green
        case .ongoing: return .blue
        case .completed: return .purple
        case .cancelled: return .red
        }
    }
    
    private var priorityColor: Color {
        switch trip.priority {
        case .low: return .green
        case .medium: return .yellow
        case .high: return .orange
        case .urgent: return .red
        }
    }
    
    private var priorityIcon: String {
        switch trip.priority {
        case .low: return "arrow.down.circle"
        case .medium: return "equal.circle"
        case .high: return "arrow.up.circle"
        case .urgent: return "exclamationmark.circle"
        }
    }
}

// MARK: - Supporting Views
struct SectionHeader: View {
    let title: String
    let icon: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.blue)
            Text(title)
                .font(.headline)
            Spacer()
        }
    }
}

struct QuickStatCard: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text(value)
                .font(.headline)
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(color.opacity(0.1))
        .cornerRadius(12)
    }
}

struct DateRow: View {
    let label: String
    let date: Date
    let icon: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.blue)
                .frame(width: 30)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(label)
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(date.formatted(date: .long, time: .omitted))
                    .font(.headline)
            }
            
            Spacer()
        }
    }
}

struct BudgetDetailItem: View {
    let title: String
    let amount: Double
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            Text("$\(Int(amount))")
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    NavigationStack {
        TripDetailView(trip: Trip.sampleTrips[0])
            .environmentObject(TripViewModel())
    }
}
