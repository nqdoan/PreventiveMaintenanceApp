//
//  User.swift
//  Prevently
//
//  Created on 2024-12-21.
//

import Foundation
import CloudKit

/// Represents a user in the application
struct User: Identifiable, Codable, Equatable {
    /// Unique identifier for the user (maps to CloudKit record ID)
    let id: String
    
    /// User's email address
    var email: String?
    
    /// User's display name
    var displayName: String?
    
    /// Current subscription tier
    var subscriptionTier: SubscriptionTier
    
    /// Date when the user account was created
    let createdAt: Date
    
    /// Date of last login
    var lastLoginAt: Date?
    
    /// Whether the user has completed onboarding
    var hasCompletedOnboarding: Bool
    
    /// Initialize a new user
    init(
        id: String,
        email: String? = nil,
        displayName: String? = nil,
        subscriptionTier: SubscriptionTier = .free,
        createdAt: Date = Date(),
        lastLoginAt: Date? = nil,
        hasCompletedOnboarding: Bool = false
    ) {
        self.id = id
        self.email = email
        self.displayName = displayName
        self.subscriptionTier = subscriptionTier
        self.createdAt = createdAt
        self.lastLoginAt = lastLoginAt
        self.hasCompletedOnboarding = hasCompletedOnboarding
    }
    
    /// Check if user has access to a premium feature
    func hasAccess(to feature: PremiumFeature) -> Bool {
        subscriptionTier.hasAccess(to: feature)
    }
    
    /// Whether user is a premium subscriber
    var isPremium: Bool {
        subscriptionTier == .premium
    }
}

// MARK: - CloudKit Integration

extension User {
    /// CloudKit record type name
    static let recordType = "User"
    
    /// CloudKit record field keys
    enum RecordKey: String {
        case email
        case displayName
        case subscriptionTier
        case createdAt
        case lastLoginAt
        case hasCompletedOnboarding
    }
    
    /// Initialize from a CloudKit record
    init?(from record: CKRecord) {
        guard record.recordType == User.recordType else { return nil }
        
        self.id = record.recordID.recordName
        self.email = record[RecordKey.email.rawValue] as? String
        self.displayName = record[RecordKey.displayName.rawValue] as? String
        
        if let tierString = record[RecordKey.subscriptionTier.rawValue] as? String,
           let tier = SubscriptionTier(rawValue: tierString) {
            self.subscriptionTier = tier
        } else {
            self.subscriptionTier = .free
        }
        
        self.createdAt = record[RecordKey.createdAt.rawValue] as? Date ?? record.creationDate ?? Date()
        self.lastLoginAt = record[RecordKey.lastLoginAt.rawValue] as? Date
        self.hasCompletedOnboarding = record[RecordKey.hasCompletedOnboarding.rawValue] as? Bool ?? false
    }
    
    /// Convert to a CloudKit record
    func toRecord() -> CKRecord {
        let recordID = CKRecord.ID(recordName: id)
        let record = CKRecord(recordType: User.recordType, recordID: recordID)
        
        record[RecordKey.email.rawValue] = email
        record[RecordKey.displayName.rawValue] = displayName
        record[RecordKey.subscriptionTier.rawValue] = subscriptionTier.rawValue
        record[RecordKey.createdAt.rawValue] = createdAt
        record[RecordKey.lastLoginAt.rawValue] = lastLoginAt
        record[RecordKey.hasCompletedOnboarding.rawValue] = hasCompletedOnboarding
        
        return record
    }
}

// MARK: - Mock Data

extension User {
    /// Mock user for SwiftUI previews and testing
    static let mock = User(
        id: "mock-user-id",
        email: "user@example.com",
        displayName: "John Doe",
        subscriptionTier: .free,
        createdAt: Date(),
        lastLoginAt: Date(),
        hasCompletedOnboarding: true
    )
    
    /// Mock premium user for SwiftUI previews and testing
    static let mockPremium = User(
        id: "mock-premium-user-id",
        email: "premium@example.com",
        displayName: "Jane Premium",
        subscriptionTier: .premium,
        createdAt: Date(),
        lastLoginAt: Date(),
        hasCompletedOnboarding: true
    )
}
