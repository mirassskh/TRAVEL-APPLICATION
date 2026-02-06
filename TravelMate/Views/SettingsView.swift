//
//  SettingsView.swift
//  TravelMate
//
//  Created on 2026
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var authService: AuthenticationService
    @EnvironmentObject var viewModel: TripViewModel
    
    @State private var settings: PersistenceService.AppSettings = PersistenceService.shared.loadSettings()
    @State private var showingResetAlert = false
    @State private var showingSignOutAlert = false
    @State private var showingEditProfile = false
    
    // User profile editing
    @State private var editName: String = ""
    @State private var editBio: String = ""
    @State private var editCountry: String = ""
    
    private let currencies = ["USD", "EUR", "GBP", "JPY", "CNY", "CAD", "AUD"]
    
    var body: some View {
        NavigationStack {
            Form {
                // User Profile Section - ИСПРАВЛЕНО: Берем данные из authService
                userProfileSection
                
                // Preferences
                preferencesSection
                
                // App Settings
                appSettingsSection
                
                // Data Management
                dataManagementSection
                
                // Account Management
                accountManagementSection
                
                // About
                aboutSection
            }
            .navigationTitle("Settings")
            .alert("Reset All Data", isPresented: $showingResetAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Reset", role: .destructive) {
                    resetAllData()
                }
            } message: {
                Text("This will delete all your trips and reset settings to default. This action cannot be undone.")
            }
            .alert("Sign Out", isPresented: $showingSignOutAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Sign Out", role: .destructive) {
                    authService.signOut()
                }
            } message: {
                Text("Are you sure you want to sign out?")
            }
            .sheet(isPresented: $showingEditProfile) {
                EditProfileView(
                    name: $editName,
                    bio: $editBio,
                    country: $editCountry,
                    onSave: {
                        authService.updateProfile(name: editName, bio: editBio, country: editCountry)
                        showingEditProfile = false
                    }
                )
            }
            .onAppear {
                loadUserData()
            }
        }
    }
    
    // MARK: - User Profile Section (ИСПРАВЛЕНО)
    private var userProfileSection: some View {
        Section("PROFILE") {
            HStack(spacing: 15) {
                // Profile Image
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color(hex: "065A82"), Color(hex: "1C7293")],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 70, height: 70)
                    
                    Text(authService.currentUser?.name.prefix(1).uppercased() ?? "T")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.white)
                }
                
                VStack(alignment: .leading, spacing: 6) {
                    // ИСПРАВЛЕНО: Показываем настоящее имя пользователя
                    Text(authService.currentUser?.name ?? "Traveler")
                        .font(.title3)
                        .fontWeight(.semibold)
                    
                    if let bio = authService.currentUser?.bio, !bio.isEmpty {
                        Text(bio)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    } else {
                        Text("Travel Enthusiast")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    // Email
                    if let email = authService.currentUser?.email {
                        Label(email, systemImage: "envelope.fill")
                            .font(.caption)
                            .foregroundColor(.blue)
                    }
                }
                
                Spacer()
                
                // Edit button
                Button(action: {
                    loadUserData()
                    showingEditProfile = true
                }) {
                    Image(systemName: "pencil.circle.fill")
                        .font(.title2)
                        .foregroundColor(.blue)
                }
            }
            .padding(.vertical, 8)
        }
    }
    
    // MARK: - Preferences Section
    private var preferencesSection: some View {
        Section("PREFERENCES") {
            Picker("Currency", selection: $settings.currency) {
                ForEach(currencies, id: \.self) { currency in
                    Text(currency).tag(currency)
                }
            }
            .onChange(of: settings.currency) { _ in
                saveSettings()
            }
            
            Toggle("Dark Mode", isOn: $settings.isDarkMode)
                .onChange(of: settings.isDarkMode) { _ in
                    saveSettings()
                }
            
            Toggle("Notifications", isOn: $settings.notifications)
                .onChange(of: settings.notifications) { _ in
                    saveSettings()
                }
            
            Toggle("Auto Sync", isOn: $settings.autoSync)
                .onChange(of: settings.autoSync) { _ in
                    saveSettings()
                }
        }
    }
    
    // MARK: - App Settings Section
    private var appSettingsSection: some View {
        Section("APP SETTINGS") {
            HStack {
                Text("Default Sort")
                Spacer()
                Text(viewModel.sortOption.rawValue)
                    .foregroundColor(.secondary)
                    .font(.subheadline)
            }
            
            NavigationLink(destination: Text("Language: English")) {
                HStack {
                    Text("Language")
                    Spacer()
                    Text("English")
                        .foregroundColor(.secondary)
                }
            }
            
            NavigationLink(destination: Text("Date Format Settings")) {
                Text("Date Format")
            }
        }
    }
    
    // MARK: - Data Management Section
    private var dataManagementSection: some View {
        Section("DATA MANAGEMENT") {
            HStack {
                Label("Total Trips", systemImage: "airplane")
                Spacer()
                Text("\(viewModel.tripsCount)")
                    .foregroundColor(.secondary)
                    .fontWeight(.semibold)
            }
            
            HStack {
                Label("Total Budget", systemImage: "dollarsign.circle")
                Spacer()
                Text("$\(Int(viewModel.totalBudget))")
                    .foregroundColor(.green)
                    .fontWeight(.semibold)
            }
            
            Button(action: { saveSettings() }) {
                Label("Save Settings", systemImage: "arrow.clockwise")
            }
            
            Button(role: .destructive, action: { showingResetAlert = true }) {
                Label("Reset All Data", systemImage: "trash")
            }
        }
    }
    
    // MARK: - Account Management Section
    private var accountManagementSection: some View {
        Section("ACCOUNT") {
            Button(action: { showingSignOutAlert = true }) {
                HStack {
                    Label("Sign Out", systemImage: "rectangle.portrait.and.arrow.right")
                        .foregroundColor(.red)
                    Spacer()
                }
            }
        }
    }
    
    // MARK: - About Section
    private var aboutSection: some View {
        Section("ABOUT") {
            HStack {
                Text("Version")
                Spacer()
                Text("2.0.0")
                    .foregroundColor(.secondary)
            }
            
            Link(destination: URL(string: "https://github.com")!) {
                HStack {
                    Text("GitHub Repository")
                    Spacer()
                    Image(systemName: "arrow.up.right")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            HStack {
                Text("Made with")
                Spacer()
                HStack(spacing: 4) {
                    Text("❤️")
                    Text("in Swift")
                        .foregroundColor(.secondary)
                }
            }
        }
    }
    
    // MARK: - Helper Functions
    private func loadUserData() {
        if let user = authService.currentUser {
            editName = user.name
            editBio = user.bio
            editCountry = user.country
        }
    }
    
    private func saveSettings() {
        PersistenceService.shared.saveSettings(settings)
    }
    
    private func resetAllData() {
        PersistenceService.shared.clearAllTrips()
        viewModel.trips = []
        settings = .default
        PersistenceService.shared.saveSettings(settings)
    }
}

// MARK: - Edit Profile View
struct EditProfileView: View {
    @Environment(\.dismiss) var dismiss
    @Binding var name: String
    @Binding var bio: String
    @Binding var country: String
    let onSave: () -> Void
    
    var body: some View {
        NavigationStack {
            Form {
                Section("PERSONAL INFO") {
                    HStack {
                        Image(systemName: "person.fill")
                            .foregroundColor(.blue)
                            .frame(width: 30)
                        TextField("Full Name", text: $name)
                    }
                    
                    HStack {
                        Image(systemName: "flag.fill")
                            .foregroundColor(.blue)
                            .frame(width: 30)
                        TextField("Country", text: $country)
                    }
                }
                
                Section("BIO") {
                    TextEditor(text: $bio)
                        .frame(minHeight: 100)
                }
                
                Section {
                    Button(action: onSave) {
                        HStack {
                            Spacer()
                            Text("Save Changes")
                                .fontWeight(.semibold)
                            Spacer()
                        }
                    }
                }
            }
            .navigationTitle("Edit Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        SettingsView()
            .environmentObject(TripViewModel())
            .environmentObject(AuthenticationService.shared)
    }
}
