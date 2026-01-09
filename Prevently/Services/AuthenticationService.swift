//
//  AuthenticationService.swift
//  Prevently
//
//  Created on 2024-12-21.
//

import Foundation
import AuthenticationServices
import CloudKit

/// Protocol defining authentication operations
protocol AuthenticationServiceProtocol {
    /// Current authenticated user
    var currentUser: User? { get }
    
    /// Whether a user is currently authenticated
    var isAuthenticated: Bool { get }
    
    /// Sign in with Apple
    func signInWithApple(credential: ASAuthorizationAppleIDCredential) async throws -> User
    
    /// Sign out the current user
    func signOut() async throws
    
    /// Check current authentication status
    func checkAuthenticationStatus() async -> Bool
    
    /// Refresh user data from CloudKit
    func refreshUserData() async throws -> User?
}

/// Authentication errors
enum AuthenticationError: LocalizedError {
    case notAuthenticated
    case signInFailed(String)
    case signOutFailed(String)
    case userNotFound
    case cloudKitError(Error)
    
    var errorDescription: String? {
        switch self {
        case .notAuthenticated:
            return "User is not authenticated"
        case .signInFailed(let message):
            return "Sign in failed: \(message)"
        case .signOutFailed(let message):
            return "Sign out failed: \(message)"
        case .userNotFound:
            return "User not found"
        case .cloudKitError(let error):
            return "CloudKit error: \(error.localizedDescription)"
        }
    }
}

/// CloudKit-based authentication service
final class AuthenticationService: ObservableObject, AuthenticationServiceProtocol {
    
    /// Shared singleton instance
    static let shared = AuthenticationService()
    
    /// Published current user for SwiftUI bindings
    @Published private(set) var currentUser: User?
    
    /// App configuration for CloudKit container
    private let config: AppConfiguration
    
    /// CloudKit container
    private lazy var container: CKContainer = {
        CKContainer(identifier: config.cloudKitContainerIdentifier)
    }()
    
    /// Private database for user data
    private var privateDatabase: CKDatabase {
        container.privateCloudDatabase
    }
    
    /// Whether a user is currently authenticated
    var isAuthenticated: Bool {
        currentUser != nil
    }
    
    /// Initialize with app configuration
    init(config: AppConfiguration = .shared) {
        self.config = config
    }
    
    /// Sign in with Apple credential
    func signInWithApple(credential: ASAuthorizationAppleIDCredential) async throws -> User {
        guard let userIdentifier = credential.user as String? else {
            throw AuthenticationError.signInFailed("Invalid user identifier")
        }
        
        // Check if user exists in CloudKit
        if let existingUser = try await fetchUser(id: userIdentifier) {
            var updatedUser = existingUser
            updatedUser.lastLoginAt = Date()
            
            try await saveUser(updatedUser)
            
            await MainActor.run {
                self.currentUser = updatedUser
            }
            
            return updatedUser
        }
        
        // Create new user
        let newUser = User(
            id: userIdentifier,
            email: credential.email,
            displayName: credential.fullName?.formatted(),
            subscriptionTier: .free,
            createdAt: Date(),
            lastLoginAt: Date(),
            hasCompletedOnboarding: false
        )
        
        try await saveUser(newUser)
        
        await MainActor.run {
            self.currentUser = newUser
        }
        
        return newUser
    }
    
    /// Sign out the current user
    func signOut() async throws {
        await MainActor.run {
            self.currentUser = nil
        }
        
        // Clear any cached credentials or tokens here
        logDebug("User signed out successfully")
    }
    
    /// Check current authentication status with iCloud
    func checkAuthenticationStatus() async -> Bool {
        do {
            let status = try await container.accountStatus()
            
            switch status {
            case .available:
                logDebug("iCloud account available")
                return true
            case .noAccount:
                logDebug("No iCloud account")
                return false
            case .restricted:
                logDebug("iCloud account restricted")
                return false
            case .couldNotDetermine:
                logDebug("Could not determine iCloud account status")
                return false
            case .temporarilyUnavailable:
                logDebug("iCloud temporarily unavailable")
                return false
            @unknown default:
                return false
            }
        } catch {
            logDebug("Error checking iCloud status: \(error)")
            return false
        }
    }
    
    /// Refresh user data from CloudKit
    func refreshUserData() async throws -> User? {
        guard let userId = currentUser?.id else {
            throw AuthenticationError.notAuthenticated
        }
        
        if let user = try await fetchUser(id: userId) {
            await MainActor.run {
                self.currentUser = user
            }
            return user
        }
        
        return nil
    }
    
    // MARK: - Private CloudKit Operations
    
    /// Fetch user from CloudKit by ID
    private func fetchUser(id: String) async throws -> User? {
        let recordID = CKRecord.ID(recordName: id)
        
        do {
            let record = try await privateDatabase.record(for: recordID)
            return User(from: record)
        } catch let error as CKError where error.code == .unknownItem {
            return nil
        } catch {
            throw AuthenticationError.cloudKitError(error)
        }
    }
    
    /// Save user to CloudKit
    private func saveUser(_ user: User) async throws {
        let record = user.toRecord()
        
        do {
            _ = try await privateDatabase.save(record)
            logDebug("User saved to CloudKit: \(user.id)")
        } catch {
            throw AuthenticationError.cloudKitError(error)
        }
    }
    
    /// Debug logging helper
    private func logDebug(_ message: String) {
        guard config.isDebugEnabled else { return }
        print("[AuthService] \(message)")
    }
}

// MARK: - Mock Authentication Service for Previews

/// Mock authentication service for SwiftUI previews and testing
final class MockAuthenticationService: ObservableObject, AuthenticationServiceProtocol {
    
    @Published var currentUser: User?
    
    var isAuthenticated: Bool {
        currentUser != nil
    }
    
    init(user: User? = nil) {
        self.currentUser = user
    }
    
    func signInWithApple(credential: ASAuthorizationAppleIDCredential) async throws -> User {
        let user = User.mock
        await MainActor.run {
            self.currentUser = user
        }
        return user
    }
    
    func signOut() async throws {
        await MainActor.run {
            self.currentUser = nil
        }
    }
    
    func checkAuthenticationStatus() async -> Bool {
        return true
    }
    
    func refreshUserData() async throws -> User? {
        return currentUser
    }
}
