//
//  SignUpView.swift
//  Prevently
//
//  Created on 2024-12-21.
//

import SwiftUI
import AuthenticationServices

/// Sign up view with subscription tier selection
struct SignUpView: View {
    @EnvironmentObject var authService: AuthenticationService
    @Environment(\.dismiss) private var dismiss
    
    @State private var selectedTier: SubscriptionTier = .free
    @State private var isSigningUp = false
    @State private var errorMessage: String?
    @State private var showError = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 32) {
                    // Header
                    headerSection
                    
                    // Subscription tiers
                    subscriptionSection
                    
                    // Sign up button
                    signUpSection
                }
                .padding()
            }
            .navigationTitle("Get Started")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .alert("Sign Up Error", isPresented: $showError) {
                Button("OK") {
                    errorMessage = nil
                }
            } message: {
                Text(errorMessage ?? "An unknown error occurred")
            }
        }
    }
    
    // MARK: - Sections
    
    private var headerSection: some View {
        VStack(spacing: 12) {
            Image(systemName: "sparkles")
                .font(.system(size: 50))
                .foregroundStyle(.yellow)
            
            Text("Choose Your Plan")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("Start with our free plan or unlock all features with Premium")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
    }
    
    private var subscriptionSection: some View {
        VStack(spacing: 16) {
            ForEach(SubscriptionTier.allCases, id: \.self) { tier in
                SubscriptionTierCard(
                    tier: tier,
                    isSelected: selectedTier == tier
                ) {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedTier = tier
                    }
                }
            }
        }
    }
    
    private var signUpSection: some View {
        VStack(spacing: 16) {
            SignInWithAppleButton(.signUp) { request in
                request.requestedScopes = [.email, .fullName]
            } onCompletion: { result in
                handleSignUpResult(result)
            }
            .signInWithAppleButtonStyle(.black)
            .frame(height: 50)
            .cornerRadius(10)
            .disabled(isSigningUp)
            
            if isSigningUp {
                ProgressView("Creating account...")
            }
            
            if selectedTier == .premium {
                Text("Premium subscription will be available after sign up")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
    
    // MARK: - Actions
    
    private func handleSignUpResult(_ result: Result<ASAuthorization, Error>) {
        switch result {
        case .success(let authorization):
            if let credential = authorization.credential as? ASAuthorizationAppleIDCredential {
                Task {
                    await signUp(with: credential)
                }
            }
        case .failure(let error):
            if let authError = error as? ASAuthorizationError,
               authError.code == .canceled {
                return
            }
            
            errorMessage = error.localizedDescription
            showError = true
        }
    }
    
    private func signUp(with credential: ASAuthorizationAppleIDCredential) async {
        await MainActor.run {
            isSigningUp = true
        }
        
        do {
            _ = try await authService.signInWithApple(credential: credential)
            // Note: Premium subscription would be handled through StoreKit
            // after account creation
            await MainActor.run {
                dismiss()
            }
        } catch {
            await MainActor.run {
                errorMessage = error.localizedDescription
                showError = true
            }
        }
        
        await MainActor.run {
            isSigningUp = false
        }
    }
}

/// Card component for subscription tier selection
struct SubscriptionTierCard: View {
    let tier: SubscriptionTier
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 8) {
                            Text(tier.displayName)
                                .font(.headline)
                            
                            if tier == .premium {
                                Text("Recommended")
                                    .font(.caption2)
                                    .fontWeight(.semibold)
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(Color.orange)
                                    .clipShape(Capsule())
                            }
                        }
                        
                        Text(priceText)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    
                    Spacer()
                    
                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                        .font(.title2)
                        .foregroundStyle(isSelected ? .tint : .secondary)
                }
                
                Divider()
                
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(tier.features, id: \.self) { feature in
                        HStack(spacing: 8) {
                            Image(systemName: "checkmark")
                                .font(.caption)
                                .foregroundStyle(.green)
                            
                            Text(feature)
                                .font(.subheadline)
                                .foregroundStyle(.primary)
                        }
                    }
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.secondarySystemBackground))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.accentColor : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
    }
    
    private var priceText: String {
        switch tier {
        case .free:
            return "Free forever"
        case .premium:
            return "$4.99/month or $39.99/year"
        }
    }
}

// MARK: - Preview

#Preview {
    SignUpView()
        .environmentObject(AuthenticationService.shared)
}

#Preview("Tier Card - Free") {
    SubscriptionTierCard(tier: .free, isSelected: true) {}
        .padding()
}

#Preview("Tier Card - Premium") {
    SubscriptionTierCard(tier: .premium, isSelected: false) {}
        .padding()
}
