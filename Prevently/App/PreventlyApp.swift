//
//  PreventlyApp.swift
//  Prevently
//
//  Created on 2024-12-21.
//

import SwiftUI

@main
struct PreventlyApp: App {
    /// App configuration singleton
    private let configuration = AppConfiguration.shared
    
    /// Authentication service singleton
    @StateObject private var authService = AuthenticationService.shared
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authService)
        }
    }
}
