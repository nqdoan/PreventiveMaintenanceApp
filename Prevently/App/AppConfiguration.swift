//
//  AppConfiguration.swift
//  Prevently
//
//  Created on 2024-12-21.
//

import Foundation

/// Manages application configuration based on the current environment
final class AppConfiguration: ObservableObject {
    
    /// Shared singleton instance
    static let shared = AppConfiguration()
    
    /// Current application environment
    @Published private(set) var environment: AppEnvironment
    
    /// Initialize with environment from Info.plist or default to local
    private init() {
        if let environmentString = Bundle.main.infoDictionary?["APP_ENVIRONMENT"] as? String,
           let env = AppEnvironment(rawValue: environmentString.lowercased()) {
            self.environment = env
        } else {
            #if DEBUG
            self.environment = .local
            #else
            self.environment = .production
            #endif
        }
        
        logConfiguration()
    }
    
    /// API base URL for current environment
    var apiBaseURL: URL {
        environment.apiBaseURL
    }
    
    /// CloudKit container identifier for current environment
    var cloudKitContainerIdentifier: String {
        environment.cloudKitContainerIdentifier
    }
    
    /// Whether debug features are enabled
    var isDebugEnabled: Bool {
        environment.isDebugLoggingEnabled
    }
    
    /// Log current configuration (only in debug builds)
    private func logConfiguration() {
        guard environment.isDebugLoggingEnabled else { return }
        
        print("""
        ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
        📱 Prevently Configuration
        ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
        Environment: \(environment.displayName)
        API Base URL: \(apiBaseURL)
        CloudKit Container: \(cloudKitContainerIdentifier)
        Debug Logging: \(isDebugEnabled ? "Enabled" : "Disabled")
        ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
        """)
    }
}
