//
//  CountryDetailView.swift
//  TravelMate
//
//  Created on 2026
//

import SwiftUI

struct CountryDetailView: View {
    let country: Country
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Flag Header
                flagHeader
                
                // Basic Information
                basicInfoSection
                
                // Geographic Information
                geographicInfoSection
                
                // Languages and Currencies
                languageCurrencySection
                
                // Population and Area
                statsSection
                
                // Timezones
                if !country.timezones.isEmpty {
                    timezonesSection
                }
            }
            .padding()
        }
        .navigationTitle(country.displayName)
        .navigationBarTitleDisplayMode(.large)
    }
    
    // MARK: - Flag Header
    private var flagHeader: some View {
        VStack(spacing: 16) {
            AsyncImage(url: URL(string: country.flags.png)) { phase in
                switch phase {
                case .empty:
                    ProgressView()
                        .frame(height: 200)
                case .success(let image):
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(height: 200)
                        .cornerRadius(12)
                        .shadow(radius: 5)
                case .failure:
                    Image(systemName: "flag.fill")
                        .font(.system(size: 100))
                        .foregroundColor(.gray)
                        .frame(height: 200)
                @unknown default:
                    EmptyView()
                }
            }
            
            Text(country.name.official)
                .font(.title2)
                .fontWeight(.semibold)
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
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
        .cornerRadius(15)
    }
    
    // MARK: - Basic Info Section
    private var basicInfoSection: some View {
        VStack(spacing: 15) {
            SectionHeader(title: "Basic Information", icon: "info.circle")
            
            VStack(spacing: 12) {
                InfoRow(label: "Capital", value: country.capitalCity, icon: "building.2.fill")
                Divider()
                InfoRow(label: "Code", value: country.cca3, icon: "textformat.abc")
            }
            .padding()
            .background(Color.gray.opacity(0.05))
            .cornerRadius(12)
        }
    }
    
    // MARK: - Geographic Info Section
    private var geographicInfoSection: some View {
        VStack(spacing: 15) {
            SectionHeader(title: "Geographic Location", icon: "map")
            
            VStack(spacing: 12) {
                InfoRow(label: "Region", value: country.region, icon: "globe")
                
                if let subregion = country.subregion {
                    Divider()
                    InfoRow(label: "Subregion", value: subregion, icon: "location.fill")
                }
            }
            .padding()
            .background(Color.gray.opacity(0.05))
            .cornerRadius(12)
        }
    }
    
    // MARK: - Language and Currency Section
    private var languageCurrencySection: some View {
        VStack(spacing: 15) {
            SectionHeader(title: "Language & Currency", icon: "text.bubble")
            
            VStack(spacing: 12) {
                InfoRow(label: "Languages", value: country.languageList, icon: "character.bubble")
                Divider()
                InfoRow(label: "Currency", value: country.currencyInfo, icon: "dollarsign.circle")
            }
            .padding()
            .background(Color.gray.opacity(0.05))
            .cornerRadius(12)
        }
    }
    
    // MARK: - Stats Section
    private var statsSection: some View {
        VStack(spacing: 15) {
            SectionHeader(title: "Statistics", icon: "chart.bar")
            
            VStack(spacing: 12) {
                InfoRow(label: "Population", value: country.formattedPopulation, icon: "person.3.fill")
                Divider()
                InfoRow(label: "Area", value: country.formattedArea, icon: "map.fill")
            }
            .padding()
            .background(Color.gray.opacity(0.05))
            .cornerRadius(12)
        }
    }
    
    // MARK: - Timezones Section
    private var timezonesSection: some View {
        VStack(spacing: 15) {
            SectionHeader(title: "Timezones", icon: "clock")
            
            VStack(alignment: .leading, spacing: 8) {
                ForEach(country.timezones, id: \.self) { timezone in
                    HStack {
                        Image(systemName: "clock.fill")
                            .foregroundColor(.orange)
                        Text(timezone)
                            .font(.body)
                    }
                    .padding(.vertical, 4)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(Color.gray.opacity(0.05))
            .cornerRadius(12)
        }
    }
}

// MARK: - Info Row
struct InfoRow: View {
    let label: String
    let value: String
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
                Text(value)
                    .font(.body)
                    .fontWeight(.medium)
            }
            
            Spacer()
        }
    }
}

#Preview {
    NavigationStack {
        CountryDetailView(
            country: Country(
                name: Country.CountryName(common: "France", official: "French Republic"),
                cca3: "FRA",
                capital: ["Paris"],
                region: "Europe",
                subregion: "Western Europe",
                population: 67391582,
                area: 551695,
                flags: Country.Flags(png: "https://flagcdn.com/w320/fr.png", svg: ""),
                languages: ["fra": "French"],
                currencies: ["EUR": Country.Currency(name: "Euro", symbol: "€")],
                timezones: ["UTC+01:00"]
            )
        )
    }
}
