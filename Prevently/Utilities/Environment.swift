//
//  Environment.swift
//  Prevently
//
//  Created on 2024-12-21.
//

import Foundation

/// Defines the application environments
enum AppEnvironment: String {
    case local
    case production
    
    /// API base URL for each environment
    var apiBaseURL: URL {
        switch self {
        case .local:
            return URL(string: "http://localhost:8080")!
        case .production:
            return URL(string: "https://api.prevently.com")!
        }
    }
    
    /// Whether debug logging is enabled
    var isDebugLoggingEnabled: Bool {
        switch self {
        case .local:
            return true
        case .production:
            return false
        }
    }
    
    /// CloudKit container identifier
    var cloudKitContainerIdentifier: String {
        switch self {
        case .local:
            return "iCloud.com.prevently.dev"
        case .production:
            return "iCloud.com.prevently"
        }
    }
    
    /// Display name for the environment
    var displayName: String {
        switch self {
        case .local:
            return "Development"
        case .production:
            return "Production"
        }
    }
}
