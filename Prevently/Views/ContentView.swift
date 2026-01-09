//
//  ContentView.swift
//  Prevently
//
//  Created on 2024-12-21.
//

import SwiftUI

/// Main content view that handles navigation based on authentication state
struct ContentView: View {
    @StateObject private var authService = AuthenticationService.shared
    @State private var isCheckingAuth = true
    
    var body: some View {
        Group {
            if isCheckingAuth {
                LoadingView()
            } else if authService.isAuthenticated {
                MainTabView()
                    .environmentObject(authService)
            } else {
                LoginView()
                    .environmentObject(authService)
            }
        }
        .task {
            await checkAuthentication()
        }
    }
    
    /// Check authentication status on app launch
    private func checkAuthentication() async {
        let isAvailable = await authService.checkAuthenticationStatus()
        
        if isAvailable {
            // Try to refresh existing user data
            _ = try? await authService.refreshUserData()
        }
        
        await MainActor.run {
            isCheckingAuth = false
        }
    }
}

/// Loading view shown during authentication check
struct LoadingView: View {
    var body: some View {
        VStack(spacing: 20) {
            ProgressView()
                .scaleEffect(1.5)
            
            Text("Loading...")
                .font(.headline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
    }
}

/// Main tab view for authenticated users
struct MainTabView: View {
    @EnvironmentObject var authService: AuthenticationService
    
    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
            
            ReadingsView()
                .tabItem {
                    Label("Readings", systemImage: "book.fill")
                }
            
            PrayersView()
                .tabItem {
                    Label("Prayers", systemImage: "hands.sparkles.fill")
                }
            
            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
        }
    }
}

/// Home view placeholder
struct HomeView: View {
    @EnvironmentObject var authService: AuthenticationService
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                if let user = authService.currentUser {
                    welcomeSection(for: user)
                }
                
                Spacer()
                
                Text("Prevently")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text("Your daily companion for prayer and reflection")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                
                Spacer()
            }
            .padding()
            .navigationTitle("Home")
        }
    }
    
    @ViewBuilder
    private func welcomeSection(for user: User) -> some View {
        VStack(spacing: 8) {
            Text("Welcome, \(user.displayName ?? "Friend")!")
                .font(.headline)
            
            HStack {
                Image(systemName: user.isPremium ? "crown.fill" : "person.fill")
                    .foregroundStyle(user.isPremium ? .yellow : .blue)
                
                Text(user.subscriptionTier.displayName)
                    .font(.caption)
                    .fontWeight(.medium)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(
                Capsule()
                    .fill(user.isPremium ? Color.yellow.opacity(0.2) : Color.blue.opacity(0.2))
            )
        }
    }
}

/// Readings view placeholder
struct ReadingsView: View {
    var body: some View {
        NavigationStack {
            Text("Daily Readings")
                .navigationTitle("Readings")
        }
    }
}

/// Prayers view placeholder
struct PrayersView: View {
    var body: some View {
        NavigationStack {
            Text("Prayers")
                .navigationTitle("Prayers")
        }
    }
}

/// Settings view placeholder
struct SettingsView: View {
    @EnvironmentObject var authService: AuthenticationService
    
    var body: some View {
        NavigationStack {
            List {
                Section("Account") {
                    if let user = authService.currentUser {
                        LabeledContent("Email", value: user.email ?? "Not set")
                        LabeledContent("Subscription", value: user.subscriptionTier.displayName)
                    }
                }
                
                Section("App") {
                    LabeledContent("Environment", value: AppConfiguration.shared.environment.displayName)
                    LabeledContent("Version", value: "1.0.0")
                }
                
                Section {
                    Button("Sign Out", role: .destructive) {
                        Task {
                            try? await authService.signOut()
                        }
                    }
                }
            }
            .navigationTitle("Settings")
        }
    }
}

// MARK: - Previews

#Preview("Content View - Loading") {
    ContentView()
}

#Preview("Main Tab View") {
    MainTabView()
        .environmentObject(MockAuthenticationService(user: .mock) as AuthenticationService)
}

#Preview("Home - Free User") {
    let mockService = MockAuthenticationService(user: .mock)
    return HomeView()
        .environmentObject(mockService as AuthenticationService)
}

#Preview("Home - Premium User") {
    let mockService = MockAuthenticationService(user: .mockPremium)
    return HomeView()
        .environmentObject(mockService as AuthenticationService)
}
