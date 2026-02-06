//
//  CountryService.swift
//  TravelMate
//
//  Created on 2026
//

import Foundation

// MARK: - Network Error Enum
enum NetworkError: Error, LocalizedError {
    case invalidURL
    case noData
    case decodingError(Error)
    case networkError(Error)
    case serverError(statusCode: Int)
    case unknown
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .noData:
            return "No data received"
        case .decodingError(let error):
            return "Data parsing error: \(error.localizedDescription)"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .serverError(let statusCode):
            return "Server error (code: \(statusCode))"
        case .unknown:
            return "Unknown error"
        }
    }
}

// MARK: - Country Service
class CountryService {
    static let shared = CountryService()
    
    // ИСПРАВЛЕНО: Используем правильный API endpoint
    private let baseURL = "https://restcountries.com/v3.1"
    private let session: URLSession
    
    // Cache для избежания повторных запросов
    private var cachedCountries: [Country]?
    private var lastFetchTime: Date?
    private let cacheExpiration: TimeInterval = 3600 // 1 час
    
    private init() {
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 30
        configuration.timeoutIntervalForResource = 60
        configuration.waitsForConnectivity = true
        self.session = URLSession(configuration: configuration)
    }
    
    // MARK: - Fetch All Countries (с кешированием)
    func fetchAllCountries() async throws -> [Country] {
        // Проверяем кеш
        if let cached = cachedCountries,
           let lastFetch = lastFetchTime,
           Date().timeIntervalSince(lastFetch) < cacheExpiration {
            return cached
        }
        
        // ИСПРАВЛЕНО: Добавляем специфические поля для минимизации нагрузки
        let fields = "name,capital,region,subregion,population,area,flags,languages,currencies,timezones,cca3"
        guard let url = URL(string: "\(baseURL)/all?fields=\(fields)") else {
            throw NetworkError.invalidURL
        }
        
        do {
            let (data, response) = try await session.data(from: url)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw NetworkError.unknown
            }
            
            // ИСПРАВЛЕНО: Более детальная обработка статус кодов
            switch httpResponse.statusCode {
            case 200...299:
                break
            case 400:
                throw NetworkError.serverError(statusCode: 400)
            case 404:
                throw NetworkError.serverError(statusCode: 404)
            case 500...599:
                throw NetworkError.serverError(statusCode: httpResponse.statusCode)
            default:
                throw NetworkError.serverError(statusCode: httpResponse.statusCode)
            }
            
            let decoder = JSONDecoder()
            let countries = try decoder.decode([Country].self, from: data)
            
            // Сохраняем в кеш
            self.cachedCountries = countries
            self.lastFetchTime = Date()
            
            return countries
            
        } catch let error as DecodingError {
            print("❌ Decoding error: \(error)")
            throw NetworkError.decodingError(error)
        } catch let error as NetworkError {
            print("❌ Network error: \(error)")
            throw error
        } catch {
            print("❌ Unknown error: \(error)")
            throw NetworkError.networkError(error)
        }
    }
    
    // MARK: - Fetch Country by Name
    func fetchCountry(byName name: String) async throws -> Country {
        let encodedName = name.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? name
        guard let url = URL(string: "\(baseURL)/name/\(encodedName)?fullText=false") else {
            throw NetworkError.invalidURL
        }
        
        do {
            let (data, response) = try await session.data(from: url)
            
            guard let httpResponse = response as? HTTPURLResponse,
                  (200...299).contains(httpResponse.statusCode) else {
                let statusCode = (response as? HTTPURLResponse)?.statusCode ?? 0
                throw NetworkError.serverError(statusCode: statusCode)
            }
            
            let decoder = JSONDecoder()
            let countries = try decoder.decode([Country].self, from: data)
            
            guard let country = countries.first else {
                throw NetworkError.noData
            }
            
            return country
            
        } catch let error as NetworkError {
            throw error
        } catch {
            throw NetworkError.networkError(error)
        }
    }
    
    // MARK: - Fetch Countries by Region
    func fetchCountries(byRegion region: String) async throws -> [Country] {
        let encodedRegion = region.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? region
        guard let url = URL(string: "\(baseURL)/region/\(encodedRegion)") else {
            throw NetworkError.invalidURL
        }
        
        do {
            let (data, response) = try await session.data(from: url)
            
            guard let httpResponse = response as? HTTPURLResponse,
                  (200...299).contains(httpResponse.statusCode) else {
                let statusCode = (response as? HTTPURLResponse)?.statusCode ?? 0
                throw NetworkError.serverError(statusCode: statusCode)
            }
            
            let decoder = JSONDecoder()
            let countries = try decoder.decode([Country].self, from: data)
            return countries
            
        } catch let error as NetworkError {
            throw error
        } catch {
            throw NetworkError.networkError(error)
        }
    }
    
    // MARK: - Search Countries (используя кеш)
    func searchCountries(query: String) async throws -> [Country] {
        let allCountries = try await fetchAllCountries()
        
        let filteredCountries = allCountries.filter { country in
            country.name.common.localizedCaseInsensitiveContains(query) ||
            country.name.official.localizedCaseInsensitiveContains(query) ||
            (country.capital?.contains(where: { $0.localizedCaseInsensitiveContains(query) }) ?? false)
        }
        
        return filteredCountries
    }
    
    // MARK: - Clear Cache
    func clearCache() {
        cachedCountries = nil
        lastFetchTime = nil
    }
}
