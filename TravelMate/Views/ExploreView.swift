

import SwiftUI

struct ExploreView: View {
    @State private var countries: [Country] = []
    @State private var searchText = ""
    @State private var selectedRegion: String? = nil
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var showingError = false
    
    private let countryService = CountryService.shared
    private let regions = ["Africa", "Americas", "Asia", "Europe", "Oceania"]
    
    var filteredCountries: [Country] {
        if searchText.isEmpty {
            return countries
        }
        return countries.filter { country in
            country.displayName.localizedCaseInsensitiveContains(searchText) ||
            country.capitalCity.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                if isLoading {
                    loadingView
                } else if countries.isEmpty {
                    emptyStateView
                } else {
                    countryListView
                }
            }
            .navigationTitle("Explore Countries")
            .searchable(text: $searchText, prompt: "Search countries")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button("All Regions") {
                            selectedRegion = nil
                            Task {
                                await loadAllCountries()
                            }
                        }
                        
                        Divider()
                        
                        ForEach(regions, id: \.self) { region in
                            Button(region) {
                                selectedRegion = region
                                Task {
                                    await loadCountriesByRegion(region)
                                }
                            }
                        }
                    } label: {
                        Image(systemName: "line.3.horizontal.decrease.circle")
                    }
                }
            }
            .task {
                await loadAllCountries()
            }
            .alert("Error", isPresented: $showingError) {
                Button("OK", role: .cancel) {}
                Button("Retry") {
                    Task {
                        if let region = selectedRegion {
                            await loadCountriesByRegion(region)
                        } else {
                            await loadAllCountries()
                        }
                    }
                }
            } message: {
                Text(errorMessage ?? "Unknown error occurred")
            }
        }
    }
    
    // MARK: - Country List View
    private var countryListView: some View {
        List {
            if let region = selectedRegion {
                Section(header: Text("Region: \(region)")) {
                    ForEach(filteredCountries) { country in
                        NavigationLink(destination: CountryDetailView(country: country)) {
                            CountryRowView(country: country)
                        }
                    }
                }
            } else {
                Section(header: Text("\(filteredCountries.count) Countries")) {
                    ForEach(filteredCountries) { country in
                        NavigationLink(destination: CountryDetailView(country: country)) {
                            CountryRowView(country: country)
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .refreshable {
            await loadAllCountries()
        }
    }
    
    // MARK: - Loading View
    private var loadingView: some View {
        VStack(spacing: 20) {
            ProgressView()
                .scaleEffect(1.5)
            Text("Loading countries...")
                .font(.headline)
                .foregroundColor(.secondary)
        }
    }
    
    // MARK: - Empty State
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "globe")
                .font(.system(size: 70))
                .foregroundColor(.gray.opacity(0.5))
            
            Text("No countries loaded")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Pull to refresh or check your connection")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            Button("Try Again") {
                Task {
                    await loadAllCountries()
                }
            }
            .padding()
            .background(Color.blue)
            .foregroundColor(.white)
            .cornerRadius(10)
        }
        .padding(40)
    }
    
    // MARK: - Load Functions
    private func loadAllCountries() async {
        isLoading = true
        errorMessage = nil
        
        do {
            let fetchedCountries = try await countryService.fetchAllCountries()
            // Sort countries alphabetically
            countries = fetchedCountries.sorted { $0.displayName < $1.displayName }
            isLoading = false
        } catch {
            errorMessage = error.localizedDescription
            isLoading = false
            showingError = true
        }
    }
    
    private func loadCountriesByRegion(_ region: String) async {
        isLoading = true
        errorMessage = nil
        
        do {
            let fetchedCountries = try await countryService.fetchCountries(byRegion: region)
            countries = fetchedCountries.sorted { $0.displayName < $1.displayName }
            isLoading = false
        } catch {
            errorMessage = error.localizedDescription
            isLoading = false
            showingError = true
        }
    }
}

// MARK: - Country Row View
struct CountryRowView: View {
    let country: Country
    
    var body: some View {
        HStack(spacing: 12) {
            // Flag
            AsyncImage(url: URL(string: country.flags.png)) { phase in
                switch phase {
                case .empty:
                    ProgressView()
                        .frame(width: 60, height: 40)
                case .success(let image):
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 60, height: 40)
                        .cornerRadius(6)
                case .failure:
                    Image(systemName: "flag.fill")
                        .frame(width: 60, height: 40)
                        .foregroundColor(.gray)
                @unknown default:
                    EmptyView()
                }
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(country.displayName)
                    .font(.headline)
                
                HStack(spacing: 4) {
                    Image(systemName: "mappin.circle.fill")
                        .font(.caption)
                        .foregroundColor(.red)
                    Text(country.capitalCity)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(country.region)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(8)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    ExploreView()
}
