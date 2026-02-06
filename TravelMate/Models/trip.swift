import Foundation

// MARK: - Trip Priority Enum
enum TripPriority: String, Codable, CaseIterable, Identifiable {
    case low = "Low"
    case medium = "Medium"
    case high = "High"
    case urgent = "Urgent"
    
    var id: String { self.rawValue }
    
    var color: String {
        switch self {
        case .low: return "green"
        case .medium: return "yellow"
        case .high: return "orange"
        case .urgent: return "red"
        }
    }
}

// MARK: - Trip Status Enum
enum TripStatus: String, Codable, CaseIterable, Identifiable {
    case planning = "Planning"
    case confirmed = "Confirmed"
    case ongoing = "Ongoing"
    case completed = "Completed"
    case cancelled = "Cancelled"
    
    var id: String { self.rawValue }
    
    var icon: String {
        switch self {
        case .planning: return "pencil.circle"
        case .confirmed: return "checkmark.circle"
        case .ongoing: return "airplane.circle"
        case .completed: return "flag.checkered"
        case .cancelled: return "xmark.circle"
        }
    }
}

// MARK: - Trip Category Enum
enum TripCategory: String, Codable, CaseIterable, Identifiable {
    case business = "Business"
    case leisure = "Leisure"
    case adventure = "Adventure"
    case family = "Family"
    case solo = "Solo"
    
    var id: String { self.rawValue }
    
    var emoji: String {
        switch self {
        case .business: return "💼"
        case .leisure: return "🏖️"
        case .adventure: return "🏔️"
        case .family: return "👨‍👩‍👧‍👦"
        case .solo: return "🎒"
        }
    }
}

// MARK: - Validatable Protocol
protocol Validatable {
    func isValid() -> Bool
    func validationErrors() -> [String]
}

// MARK: - Trip Model
struct Trip: Identifiable, Codable, Validatable, Equatable {
    var id: UUID
    var destination: String
    var country: String
    var startDate: Date
    var endDate: Date
    var budget: Double
    var spentAmount: Double
    var description: String
    var priority: TripPriority
    var status: TripStatus
    var category: TripCategory
    var imageURL: String?
    var isBookmarked: Bool
    var notes: String
    var createdAt: Date
    var updatedAt: Date
    
    // Computed properties
    var duration: Int {
        Calendar.current.dateComponents([.day], from: startDate, to: endDate).day ?? 0
    }
    
    var remainingBudget: Double {
        budget - spentAmount
    }
    
    var budgetProgress: Double {
        guard budget > 0 else { return 0 }
        return min(spentAmount / budget, 1.0)
    }
    
    var isUpcoming: Bool {
        startDate > Date()
    }
    
    var isActive: Bool {
        let now = Date()
        return startDate <= now && endDate >= now
    }
    
    var isPast: Bool {
        endDate < Date()
    }
    
    // Initializer
    init(
        id: UUID = UUID(),
        destination: String = "",
        country: String = "",
        startDate: Date = Date(),
        endDate: Date = Date().addingTimeInterval(86400 * 7),
        budget: Double = 0,
        spentAmount: Double = 0,
        description: String = "",
        priority: TripPriority = .medium,
        status: TripStatus = .planning,
        category: TripCategory = .leisure,
        imageURL: String? = nil,
        isBookmarked: Bool = false,
        notes: String = "",
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.destination = destination
        self.country = country
        self.startDate = startDate
        self.endDate = endDate
        self.budget = budget
        self.spentAmount = spentAmount
        self.description = description
        self.priority = priority
        self.status = status
        self.category = category
        self.imageURL = imageURL
        self.isBookmarked = isBookmarked
        self.notes = notes
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
    
    // MARK: - Validatable Implementation
    func isValid() -> Bool {
        return validationErrors().isEmpty
    }
    
    func validationErrors() -> [String] {
        var errors: [String] = []
        
        if destination.trimmingCharacters(in: .whitespaces).isEmpty {
            errors.append("Destination is required")
        }
        
        if country.trimmingCharacters(in: .whitespaces).isEmpty {
            errors.append("Country is required")
        }
        
        if endDate < startDate {
            errors.append("End date must be after start date")
        }
        
        if budget < 0 {
            errors.append("Budget cannot be negative")
        }
        
        if spentAmount < 0 {
            errors.append("Spent amount cannot be negative")
        }
        
        return errors
    }
    
    // MARK: - Equatable Implementation
    static func == (lhs: Trip, rhs: Trip) -> Bool {
        return lhs.id == rhs.id
    }
}

// MARK: - Sample Data
extension Trip {
    static var sampleTrips: [Trip] {
        [
            Trip(
                destination: "Paris",
                country: "France",
                startDate: Date().addingTimeInterval(86400 * 30),
                endDate: Date().addingTimeInterval(86400 * 37),
                budget: 2500,
                spentAmount: 500,
                description: "Romantic getaway to the City of Light",
                priority: .high,
                status: .confirmed,
                category: .leisure,
                isBookmarked: true,
                notes: "Book Eiffel Tower tickets in advance"
            ),
            Trip(
                destination: "Tokyo",
                country: "Japan",
                startDate: Date().addingTimeInterval(86400 * 60),
                endDate: Date().addingTimeInterval(86400 * 74),
                budget: 4000,
                spentAmount: 0,
                description: "Experience Japanese culture and cuisine",
                priority: .medium,
                status: .planning,
                category: .adventure,
                notes: "Learn basic Japanese phrases"
            ),
            Trip(
                destination: "New York",
                country: "USA",
                startDate: Date().addingTimeInterval(-86400 * 10),
                endDate: Date().addingTimeInterval(-86400 * 5),
                budget: 3000,
                spentAmount: 2800,
                description: "Business conference and sightseeing",
                priority: .high,
                status: .completed,
                category: .business
            )
        ]
    }
}

