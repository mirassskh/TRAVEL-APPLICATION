

import SwiftUI
//
//  TravelMateApp.swift
//  TravelMate
//
//  Created on 2026
//

import SwiftUI

@main
struct TravelMateApp: App {
    @StateObject private var tripViewModel = TripViewModel()
    @StateObject private var authService = AuthenticationService.shared
    
    var body: some Scene {
        WindowGroup {
            if authService.isAuthenticated {
                ContentView()
                    .environmentObject(tripViewModel)
                    .environmentObject(authService)
            } else {
                SignInView()
                    .environmentObject(authService)
            }
        }
    }
}
