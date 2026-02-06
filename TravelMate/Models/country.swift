//
//  Country.swift
//  TravelMate
//
//  Created on 2026
//

import Foundation

// MARK: - Country Model for API Response
struct Country: Identifiable, Codable {
    var id: String { cca3 }
    
    let name: CountryName
    let cca3: String
    let capital: [String]?
    let region: String
    let subregion: String?
    let population: Int
    let area: Double?
    let flags: Flags
    let languages: [String: String]?
    let currencies: [String: Currency]?
    let timezones: [String]
    
    struct CountryName: Codable {
        let common: String
        let official: String
    }
    
    struct Flags: Codable {
        let png: String
        let svg: String
    }
    
    struct Currency: Codable {
        let name: String
        let symbol: String?
    }
    
    // Computed properties
    var displayName: String {
        name.common
    }
    
    var capitalCity: String {
        capital?.first ?? "N/A"
    }
    
    var languageList: String {
        languages?.values.joined(separator: ", ") ?? "N/A"
    }
    
    var currencyInfo: String {
        guard let currencies = currencies else { return "N/A" }
        return currencies.values.map { "\($0.name) (\($0.symbol ?? ""))" }.joined(separator: ", ")
    }
    
    var formattedPopulation: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        return formatter.string(from: NSNumber(value: population)) ?? "\(population)"
    }
    
    var formattedArea: String {
        guard let area = area else { return "N/A" }
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 0
        return "\(formatter.string(from: NSNumber(value: area)) ?? "\(area)") km²"
    }
}
