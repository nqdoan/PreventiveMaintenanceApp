//
//  SubscriptionTier.swift
//  Prevently
//
//  Created on 2024-12-21.
//

import Foundation

/// Defines the subscription tiers available in the app
enum SubscriptionTier: String, Codable, CaseIterable {
    case free
    case premium
    
    /// Display name for the tier
    var displayName: String {
        switch self {
        case .free:
            return "Free"
        case .premium:
            return "Premium"
        }
    }
    
    /// Description of the tier
    var description: String {
        switch self {
        case .free:
            return "Access to basic daily readings and prayers"
        case .premium:
            return "Full access to all content, offline mode, and exclusive features"
        }
    }
    
    /// Features available in each tier
    var features: [String] {
        switch self {
        case .free:
            return [
                "Daily readings",
                "Basic prayers",
                "Liturgical calendar"
            ]
        case .premium:
            return [
                "All free features",
                "Offline access",
                "Audio readings",
                "Personal prayer journal",
                "Ad-free experience",
                "Historical readings archive"
            ]
        }
    }
    
    /// Check if a specific feature is available
    func hasAccess(to feature: PremiumFeature) -> Bool {
        switch self {
        case .free:
            return feature.isAvailableInFree
        case .premium:
            return true
        }
    }
}

/// Defines premium features for access control
enum PremiumFeature {
    case dailyReadings
    case basicPrayers
    case liturgicalCalendar
    case offlineAccess
    case audioReadings
    case prayerJournal
    case adFreeExperience
    case historicalArchive
    
    /// Whether the feature is available in the free tier
    var isAvailableInFree: Bool {
        switch self {
        case .dailyReadings, .basicPrayers, .liturgicalCalendar:
            return true
        case .offlineAccess, .audioReadings, .prayerJournal, .adFreeExperience, .historicalArchive:
            return false
        }
    }
}
