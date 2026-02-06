//
//  TripListView.swift
//  TravelMate
//
//  Created on 2026
//

import SwiftUI

struct TripListView: View {
    @EnvironmentObject var viewModel: TripViewModel
    @State private var showingAddTrip = false
    @State private var showingFilters = false
    var filterUpcoming: Bool = false
    
    var displayTrips: [Trip] {
        if filterUpcoming {
            return viewModel.upcomingTrips
        }
        return viewModel.filteredTrips.isEmpty && viewModel.searchText.isEmpty ? viewModel.trips : viewModel.filteredTrips
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                if displayTrips.isEmpty {
                    emptyStateView
                } else {
                    tripListContent
                }
            }
            .navigationTitle(filterUpcoming ? "Upcoming Trips" : "My Trips")
            .searchable(
                text: $viewModel.searchText,
                placement: .navigationBarDrawer(displayMode: .always),
                prompt: "Search destinations, countries..."
            )
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { showingFilters.toggle() }) {
                        Image(systemName: hasActiveFilters ? "line.3.horizontal.decrease.circle.fill" : "line.3.horizontal.decrease.circle")
                            .foregroundColor(hasActiveFilters ? .blue : .primary)
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Picker("Sort By", selection: $viewModel.sortOption) {
                            ForEach(TripViewModel.SortOption.allCases) { option in
                                Text(option.rawValue).tag(option)
                            }
                        }
                    } label: {
                        Image(systemName: "arrow.up.arrow.down.circle")
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddTrip.toggle() }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                    }
                }
            }
            .sheet(isPresented: $showingAddTrip) {
                NavigationStack {
                    TripFormView(trip: nil)
                }
            }
            .sheet(isPresented: $showingFilters) {
                FilterView()
            }
        }
    }
    
    // MARK: - Trip List Content
    private var tripListContent: some View {
        List {
            // Section for active trips
            if !viewModel.activeTrips.isEmpty && !filterUpcoming {
                Section(header: Text("Active Trips")) {
                    ForEach(viewModel.activeTrips) { trip in
                        NavigationLink(destination: TripDetailView(trip: trip)) {
                            TripRowView(trip: trip)
                        }
                    }
                }
            }
            
            // Main trips section
            Section(header: sectionHeader) {
                ForEach(displayTrips) { trip in
                    NavigationLink(destination: TripDetailView(trip: trip)) {
                        TripRowView(trip: trip)
                    }
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        Button(role: .destructive) {
                            viewModel.deleteTrip(trip)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                        
                        Button {
                            viewModel.toggleBookmark(for: trip)
                        } label: {
                            Label(
                                trip.isBookmarked ? "Unbookmark" : "Bookmark",
                                systemImage: trip.isBookmarked ? "bookmark.fill" : "bookmark"
                            )
                        }
                        .tint(.blue)
                    }
                    .swipeActions(edge: .leading, allowsFullSwipe: true) {
                        NavigationLink(destination: TripFormView(trip: trip)) {
                            Label("Edit", systemImage: "pencil")
                        }
                        .tint(.orange)
                    }
                }
                .onDelete(perform: viewModel.deleteTrips)
            }
        }
        .listStyle(.insetGrouped)
        .animation(.default, value: displayTrips)
    }
    
    // MARK: - Section Header
    private var sectionHeader: some View {
        HStack {
            Text("\(displayTrips.count) Trip\(displayTrips.count == 1 ? "" : "s")")
            
            if hasActiveFilters {
                Spacer()
                Button("Clear Filters") {
                    viewModel.clearFilters()
                }
                .font(.caption)
                .foregroundColor(.blue)
            }
        }
    }
    
    // MARK: - Empty State
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: viewModel.searchText.isEmpty ? "airplane.departure" : "magnifyingglass")
                .font(.system(size: 70))
                .foregroundColor(.gray.opacity(0.5))
            
            Text(viewModel.searchText.isEmpty ? "No trips yet" : "No trips found")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text(viewModel.searchText.isEmpty ? "Start planning your adventure" : "Try a different search")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            if viewModel.searchText.isEmpty {
                Button(action: { showingAddTrip.toggle() }) {
                    Label("Add Your First Trip", systemImage: "plus.circle.fill")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .background(
                            LinearGradient(
                                colors: [.blue, .purple],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(12)
                }
                .padding(.top)
            }
        }
        .padding(40)
    }
    
    // MARK: - Helper
    private var hasActiveFilters: Bool {
        viewModel.selectedStatus != nil || viewModel.selectedCategory != nil
    }
}

// MARK: - Trip Row View
struct TripRowView: View {
    let trip: Trip
    
    var body: some View {
        HStack(spacing: 12) {
            // Status indicator
            Circle()
                .fill(statusColor)
                .frame(width: 10, height: 10)
            
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(trip.destination)
                        .font(.headline)
                    
                    if trip.isBookmarked {
                        Image(systemName: "bookmark.fill")
                            .font(.caption)
                            .foregroundColor(.blue)
                    }
                }
                
                Text(trip.country)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                HStack(spacing: 8) {
                    Label(trip.startDate.formatted(date: .abbreviated, time: .omitted), systemImage: "calendar")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text("•")
                        .foregroundColor(.secondary)
                    
                    Text(trip.category.rawValue)
                        .font(.caption)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(4)
                }
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text("$\(Int(trip.budget))")
                    .font(.headline)
                    .foregroundColor(.green)
                
                Image(systemName: trip.status.icon)
                    .font(.title3)
                    .foregroundColor(statusColor)
            }
        }
        .padding(.vertical, 4)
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

// MARK: - Filter View
struct FilterView: View {
    @EnvironmentObject var viewModel: TripViewModel
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Status") {
                    Picker("Filter by Status", selection: $viewModel.selectedStatus) {
                        Text("All").tag(nil as TripStatus?)
                        ForEach(TripStatus.allCases) { status in
                            Text(status.rawValue).tag(status as TripStatus?)
                        }
                    }
                    .pickerStyle(.menu)
                }
                
                Section("Category") {
                    Picker("Filter by Category", selection: $viewModel.selectedCategory) {
                        Text("All").tag(nil as TripCategory?)
                        ForEach(TripCategory.allCases) { category in
                            HStack {
                                Text(category.emoji)
                                Text(category.rawValue)
                            }
                            .tag(category as TripCategory?)
                        }
                    }
                    .pickerStyle(.menu)
                }
                
                Section {
                    Button("Clear All Filters") {
                        viewModel.clearFilters()
                        dismiss()
                    }
                    .foregroundColor(.red)
                }
            }
            .navigationTitle("Filters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        TripListView()
            .environmentObject(TripViewModel())
    }
}
