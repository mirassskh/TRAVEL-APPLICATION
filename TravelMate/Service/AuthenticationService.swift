

import Foundation

class AuthenticationService: ObservableObject {
    static let shared = AuthenticationService()
    
    @Published var currentUser: User?
    @Published var isAuthenticated: Bool = false
    
    private let userDefaults = UserDefaults.standard
    private let currentUserKey = "currentUser"
    private let usersKey = "registeredUsers"
    
    private init() {
        loadCurrentUser()
    }
    
    // MARK: - Sign Up
    func signUp(email: String, name: String, password: String) -> Result<User, AuthError> {
        // Валидация
        guard !email.isEmpty, !name.isEmpty, !password.isEmpty else {
            return .failure(.emptyFields)
        }
        
        guard isValidEmail(email) else {
            return .failure(.invalidEmail)
        }
        
        guard password.count >= 6 else {
            return .failure(.weakPassword)
        }
        
        // Проверка существующего пользователя
        if userExists(email: email) {
            return .failure(.userAlreadyExists)
        }
        
        // Создание пользователя
        let newUser = User(
            email: email,
            name: name,
            password: password
        )
        
        // Сохранение
        saveUser(newUser)
        
        // Вход
        login(user: newUser)
        
        return .success(newUser)
    }
    
    // MARK: - Sign In
    func signIn(email: String, password: String) -> Result<User, AuthError> {
        guard !email.isEmpty, !password.isEmpty else {
            return .failure(.emptyFields)
        }
        
        guard let users = loadAllUsers() else {
            return .failure(.userNotFound)
        }
        
        guard let user = users.first(where: { $0.email == email }) else {
            return .failure(.userNotFound)
        }
        
        guard user.password == password else {
            return .failure(.incorrectPassword)
        }
        
        login(user: user)
        
        return .success(user)
    }
    
    // MARK: - Sign Out
    func signOut() {
        currentUser = nil
        isAuthenticated = false
        userDefaults.removeObject(forKey: currentUserKey)
        userDefaults.synchronize()
    }
    
    // MARK: - Update Profile
    func updateProfile(name: String, bio: String, country: String) {
        guard var user = currentUser else { return }
        
        user.name = name
        user.bio = bio
        user.country = country
        
        currentUser = user
        saveCurrentUser(user)
        updateUserInStorage(user)
    }
    
    // MARK: - Private Methods
    private func login(user: User) {
        currentUser = user
        isAuthenticated = true
        saveCurrentUser(user)
    }
    
    private func saveUser(_ user: User) {
        var users = loadAllUsers() ?? []
        users.append(user)
        
        do {
            let encoder = JSONEncoder()
            let data = try encoder.encode(users)
            userDefaults.set(data, forKey: usersKey)
            userDefaults.synchronize()
        } catch {
            print("Failed to save user: \(error)")
        }
    }
    
    private func updateUserInStorage(_ user: User) {
        guard var users = loadAllUsers() else { return }
        
        if let index = users.firstIndex(where: { $0.id == user.id }) {
            users[index] = user
            
            do {
                let encoder = JSONEncoder()
                let data = try encoder.encode(users)
                userDefaults.set(data, forKey: usersKey)
                userDefaults.synchronize()
            } catch {
                print("Failed to update user: \(error)")
            }
        }
    }
    
    private func loadAllUsers() -> [User]? {
        guard let data = userDefaults.data(forKey: usersKey) else {
            return nil
        }
        
        do {
            let decoder = JSONDecoder()
            let users = try decoder.decode([User].self, from: data)
            return users
        } catch {
            print("Failed to load users: \(error)")
            return nil
        }
    }
    
    private func saveCurrentUser(_ user: User) {
        do {
            let encoder = JSONEncoder()
            let data = try encoder.encode(user)
            userDefaults.set(data, forKey: currentUserKey)
            userDefaults.synchronize()
        } catch {
            print("Failed to save current user: \(error)")
        }
    }
    
    private func loadCurrentUser() {
        guard let data = userDefaults.data(forKey: currentUserKey) else {
            return
        }
        
        do {
            let decoder = JSONDecoder()
            let user = try decoder.decode(User.self, from: data)
            currentUser = user
            isAuthenticated = true
        } catch {
            print("Failed to load current user: \(error)")
        }
    }
    
    private func userExists(email: String) -> Bool {
        guard let users = loadAllUsers() else { return false }
        return users.contains(where: { $0.email == email })
    }
    
    private func isValidEmail(_ email: String) -> Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: email)
    }
}

// MARK: - Auth Error
enum AuthError: Error, LocalizedError {
    case emptyFields
    case invalidEmail
    case weakPassword
    case userAlreadyExists
    case userNotFound
    case incorrectPassword
    
    var errorDescription: String? {
        switch self {
        case .emptyFields:
            return "Please fill in all fields"
        case .invalidEmail:
            return "Please enter a valid email"
        case .weakPassword:
            return "Password must be at least 6 characters"
        case .userAlreadyExists:
            return "User with this email already exists"
        case .userNotFound:
            return "User not found"
        case .incorrectPassword:
            return "Incorrect password"
        }
    }
}
