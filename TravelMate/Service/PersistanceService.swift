//
//  PersistenceService.swift
//  TravelMate
//
//  Created on 2026
//

import Foundation

class PersistenceService {
    static let shared = PersistenceService()
    
    private let userDefaults = UserDefaults.standard
    private let tripsKey = "savedTrips"
    private let settingsKey = "appSettings"
    
    private init() {}
    
    // MARK: - Trip Persistence
    func saveTrips(_ trips: [Trip]) {
        do {
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            let data = try encoder.encode(trips)
            userDefaults.set(data, forKey: tripsKey)
            userDefaults.synchronize()
        } catch {
            print("Failed to save trips: \(error.localizedDescription)")
        }
    }
    
    func loadTrips() -> [Trip]? {
        guard let data = userDefaults.data(forKey: tripsKey) else {
            return nil
        }
        
        do {
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            let trips = try decoder.decode([Trip].self, from: data)
            return trips
        } catch {
            print("Failed to load trips: \(error.localizedDescription)")
            return nil
        }
    }
    
    func clearAllTrips() {
        userDefaults.removeObject(forKey: tripsKey)
        userDefaults.synchronize()
    }
    
    // MARK: - Settings Persistence
    struct AppSettings: Codable {
        var isDarkMode: Bool
        var currency: String
        var notifications: Bool
        var autoSync: Bool
        var userName: String
        
        static var `default`: AppSettings {
            AppSettings(
                isDarkMode: false,
                currency: "USD",
                notifications: true,
                autoSync: true,
                userName: "Traveler"
            )
        }
    }
    
    func saveSettings(_ settings: AppSettings) {
        do {
            let encoder = JSONEncoder()
            let data = try encoder.encode(settings)
            userDefaults.set(data, forKey: settingsKey)
            userDefaults.synchronize()
        } catch {
            print("Failed to save settings: \(error.localizedDescription)")
        }
    }
    
    func loadSettings() -> AppSettings {
        guard let data = userDefaults.data(forKey: settingsKey) else {
            return .default
        }
        
        do {
            let decoder = JSONDecoder()
            let settings = try decoder.decode(AppSettings.self, from: data)
            return settings
        } catch {
            print("Failed to load settings: \(error.localizedDescription)")
            return .default
        }
    }
    
    // MARK: - UserDefaults Simple Values
    func saveValue<T>(_ value: T, forKey key: String) {
        userDefaults.set(value, forKey: key)
        userDefaults.synchronize()
    }
    
    func loadValue<T>(forKey key: String) -> T? {
        return userDefaults.object(forKey: key) as? T
    }
    
    func removeValue(forKey key: String) {
        userDefaults.removeObject(forKey: key)
        userDefaults.synchronize()
    }
}
