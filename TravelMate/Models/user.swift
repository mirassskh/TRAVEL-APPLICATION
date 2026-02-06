
import Foundation

// MARK: - User Model
struct User: Identifiable, Codable {
    var id: UUID
    var email: String
    var name: String
    var password: String // В реальном приложении использовать хеширование!
    var profileImageURL: String?
    var createdAt: Date
    var bio: String
    var country: String
    
    init(
        id: UUID = UUID(),
        email: String,
        name: String,
        password: String,
        profileImageURL: String? = nil,
        createdAt: Date = Date(),
        bio: String = "",
        country: String = ""
    ) {
        self.id = id
        self.email = email
        self.name = name
        self.password = password
        self.profileImageURL = profileImageURL
        self.createdAt = createdAt
        self.bio = bio
        self.country = country
    }
}

// MARK: - Sample User
extension User {
    static var sample: User {
        User(
            email: "traveler@example.com",
            name: "Travel Enthusiast",
            password: "password123",
            bio: "Love exploring the world! 🌍",
            country: "USA"
        )
    }
}
