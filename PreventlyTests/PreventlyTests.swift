//
//  PreventlyTests.swift
//  PreventlyTests
//
//  Created on 2024-12-21.
//

import XCTest
@testable import Prevently

final class PreventlyTests: XCTestCase {
    
    // MARK: - User Tests
    
    func testUserInitialization() {
        let user = User(
            id: "test-id",
            email: "test@example.com",
            displayName: "Test User"
        )
        
        XCTAssertEqual(user.id, "test-id")
        XCTAssertEqual(user.email, "test@example.com")
        XCTAssertEqual(user.displayName, "Test User")
        XCTAssertEqual(user.subscriptionTier, .free)
        XCTAssertFalse(user.hasCompletedOnboarding)
    }
    
    func testUserPremiumStatus() {
        let freeUser = User.mock
        let premiumUser = User.mockPremium
        
        XCTAssertFalse(freeUser.isPremium)
        XCTAssertTrue(premiumUser.isPremium)
    }
    
    // MARK: - Subscription Tier Tests
    
    func testFreeUserFeatureAccess() {
        let tier = SubscriptionTier.free
        
        XCTAssertTrue(tier.hasAccess(to: .dailyReadings))
        XCTAssertTrue(tier.hasAccess(to: .basicPrayers))
        XCTAssertTrue(tier.hasAccess(to: .liturgicalCalendar))
        XCTAssertFalse(tier.hasAccess(to: .offlineAccess))
        XCTAssertFalse(tier.hasAccess(to: .audioReadings))
        XCTAssertFalse(tier.hasAccess(to: .prayerJournal))
    }
    
    func testPremiumUserFeatureAccess() {
        let tier = SubscriptionTier.premium
        
        XCTAssertTrue(tier.hasAccess(to: .dailyReadings))
        XCTAssertTrue(tier.hasAccess(to: .offlineAccess))
        XCTAssertTrue(tier.hasAccess(to: .audioReadings))
        XCTAssertTrue(tier.hasAccess(to: .prayerJournal))
        XCTAssertTrue(tier.hasAccess(to: .adFreeExperience))
        XCTAssertTrue(tier.hasAccess(to: .historicalArchive))
    }
    
    // MARK: - Environment Tests
    
    func testEnvironmentAPIURLs() {
        XCTAssertEqual(
            AppEnvironment.local.apiBaseURL.absoluteString,
            "http://localhost:8080"
        )
        XCTAssertEqual(
            AppEnvironment.production.apiBaseURL.absoluteString,
            "https://api.prevently.com"
        )
    }
    
    func testEnvironmentDebugLogging() {
        XCTAssertTrue(AppEnvironment.local.isDebugLoggingEnabled)
        XCTAssertFalse(AppEnvironment.production.isDebugLoggingEnabled)
    }
}
