//
//  TripViewModel.swift
//  TravelMate
//
//  Created on 2026
//

import Foundation
import Combine

class TripViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var trips: [Trip] = []
    @Published var filteredTrips: [Trip] = []
    @Published var searchText: String = ""
    @Published var selectedStatus: TripStatus?
    @Published var selectedCategory: TripCategory?
    @Published var sortOption: SortOption = .dateAscending
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    // MARK: - Persistence Service
    private let persistenceService = PersistenceService.shared
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Sort Options
    enum SortOption: String, CaseIterable, Identifiable {
        case dateAscending = "Date (Oldest First)"
        case dateDescending = "Date (Newest First)"
        case budgetAscending = "Budget (Low to High)"
        case budgetDescending = "Budget (High to Low)"
        case nameAscending = "Name (A-Z)"
        case nameDescending = "Name (Z-A)"
        
        var id: String { self.rawValue }
    }
    
    // MARK: - Computed Properties
    var upcomingTrips: [Trip] {
        trips.filter { $0.isUpcoming }
    }
    
    var activeTrips: [Trip] {
        trips.filter { $0.isActive }
    }
    
    var pastTrips: [Trip] {
        trips.filter { $0.isPast }
    }
    
    var bookmarkedTrips: [Trip] {
        trips.filter { $0.isBookmarked }
    }
    
    var totalBudget: Double {
        trips.reduce(0) { $0 + $1.budget }
    }
    
    var totalSpent: Double {
        trips.reduce(0) { $0 + $1.spentAmount }
    }
    
    var tripsCount: Int {
        trips.count
    }
    
    // MARK: - Initialization
    init() {
        loadTrips()
        setupSearchAndFilter()
    }
    
    // MARK: - Setup Search and Filter
    private func setupSearchAndFilter() {
        // Reactive filtering using Combine
        Publishers.CombineLatest4(
            $trips,
            $searchText,
            $selectedStatus,
            $selectedCategory
        )
        .debounce(for: 0.3, scheduler: DispatchQueue.main)
        .map { [weak self] trips, searchText, status, category in
            self?.filterAndSortTrips(
                trips: trips,
                searchText: searchText,
                status: status,
                category: category
            ) ?? []
        }
        .assign(to: &$filteredTrips)
        
        $sortOption
            .sink { [weak self] _ in
                self?.applySort()
            }
            .store(in: &cancellables)
    }
    
    // MARK: - CRUD Operations
    
    // Create
    func addTrip(_ trip: Trip) {
        var newTrip = trip
        newTrip.createdAt = Date()
        newTrip.updatedAt = Date()
        
        // Validation
        guard newTrip.isValid() else {
            errorMessage = newTrip.validationErrors().joined(separator: "\n")
            return
        }
        
        trips.append(newTrip)
        saveTrips()
        errorMessage = nil
    }
    
    // Read
    func loadTrips() {
        isLoading = true
        
        if let loadedTrips = persistenceService.loadTrips() {
            trips = loadedTrips
        } else {
            // Load sample data on first launch
            trips = Trip.sampleTrips
            saveTrips()
        }
        
        applySort()
        isLoading = false
    }
    
    // Update
    func updateTrip(_ trip: Trip) {
        guard let index = trips.firstIndex(where: { $0.id == trip.id }) else {
            errorMessage = "Trip not found"
            return
        }
        
        var updatedTrip = trip
        updatedTrip.updatedAt = Date()
        
        // Validation
        guard updatedTrip.isValid() else {
            errorMessage = updatedTrip.validationErrors().joined(separator: "\n")
            return
        }
        
        trips[index] = updatedTrip
        saveTrips()
        errorMessage = nil
    }
    
    // Delete
    func deleteTrip(_ trip: Trip) {
        trips.removeAll { $0.id == trip.id }
        saveTrips()
    }
    
    func deleteTrips(at offsets: IndexSet) {
        let tripsToDelete = offsets.map { filteredTrips[$0] }
        for trip in tripsToDelete {
            deleteTrip(trip)
        }
    }
    
    // MARK: - Bookmark
    func toggleBookmark(for trip: Trip) {
        guard let index = trips.firstIndex(where: { $0.id == trip.id }) else { return }
        trips[index].isBookmarked.toggle()
        saveTrips()
    }
    
    // MARK: - Save to Persistence
    private func saveTrips() {
        persistenceService.saveTrips(trips)
    }
    
    // MARK: - Filter and Sort
    private func filterAndSortTrips(
        trips: [Trip],
        searchText: String,
        status: TripStatus?,
        category: TripCategory?
    ) -> [Trip] {
        var result = trips
        
        // Filter by search text
        if !searchText.isEmpty {
            result = result.filter { trip in
                trip.destination.localizedCaseInsensitiveContains(searchText) ||
                trip.country.localizedCaseInsensitiveContains(searchText) ||
                trip.description.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        // Filter by status
        if let status = status {
            result = result.filter { $0.status == status }
        }
        
        // Filter by category
        if let category = category {
            result = result.filter { $0.category == category }
        }
        
        return sortTrips(result)
    }
    
    private func applySort() {
        filteredTrips = sortTrips(filteredTrips)
    }
    
    // Custom sorting function using closures
    private func sortTrips(_ trips: [Trip]) -> [Trip] {
        switch sortOption {
        case .dateAscending:
            return trips.sorted { $0.startDate < $1.startDate }
        case .dateDescending:
            return trips.sorted { $0.startDate > $1.startDate }
        case .budgetAscending:
            return trips.sorted { $0.budget < $1.budget }
        case .budgetDescending:
            return trips.sorted { $0.budget > $1.budget }
        case .nameAscending:
            return trips.sorted { $0.destination.lowercased() < $1.destination.lowercased() }
        case .nameDescending:
            return trips.sorted { $0.destination.lowercased() > $1.destination.lowercased() }
        }
    }
    
    // MARK: - Statistics
    func getTripsCountByStatus(_ status: TripStatus) -> Int {
        trips.filter { $0.status == status }.count
    }
    
    func getTripsCountByCategory(_ category: TripCategory) -> Int {
        trips.filter { $0.category == category }.count
    }
    
    func getBudgetByCategory(_ category: TripCategory) -> Double {
        trips
            .filter { $0.category == category }
            .reduce(0) { $0 + $1.budget }
    }
    
    // Custom function for expense calculation
    func calculateAverageDailyExpense(for trip: Trip) -> Double {
        guard trip.duration > 0 else { return 0 }
        return trip.spentAmount / Double(trip.duration)
    }
    
    // Custom function with closure parameter
    func filterTrips(predicate: (Trip) -> Bool) -> [Trip] {
        return trips.filter(predicate)
    }
    
    // Map function usage - getting all destinations
    func getAllDestinations() -> [String] {
        return trips.map { $0.destination }
    }
    
    // Clear filters
    func clearFilters() {
        searchText = ""
        selectedStatus = nil
        selectedCategory = nil
    }
}
