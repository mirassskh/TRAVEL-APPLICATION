//
//  ContentView.swift
//  TravelMate
//
//  Created on 2026
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var tripViewModel: TripViewModel
    @EnvironmentObject var authService: AuthenticationService
    
    var body: some View {
        TabView {
            // Home Tab
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
            
            // Trips Tab
            TripListView()
                .tabItem {
                    Label("Trips", systemImage: "airplane")
                }
            
            // Explore Tab
            ExploreView()
                .tabItem {
                    Label("Explore", systemImage: "globe")
                }
            
            // Settings Tab
            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
        }
        .accentColor(.blue)
    }
}

#Preview {
    ContentView()
        .environmentObject(TripViewModel())
        .environmentObject(AuthenticationService.shared)
}
