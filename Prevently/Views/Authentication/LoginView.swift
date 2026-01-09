//
//  LoginView.swift
//  Prevently
//
//  Created on 2024-12-21.
//

import SwiftUI
import AuthenticationServices

/// Login view with Sign in with Apple
struct LoginView: View {
    @EnvironmentObject var authService: AuthenticationService
    @State private var isSigningIn = false
    @State private var errorMessage: String?
    @State private var showError = false
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            // App branding
            VStack(spacing: 16) {
                Image(systemName: "book.closed.fill")
                    .font(.system(size: 80))
                    .foregroundStyle(.tint)
                
                Text("Prevently")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text("Your daily companion for prayer and reflection")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
            
            Spacer()
            
            // Sign in section
            VStack(spacing: 20) {
                SignInWithAppleButton(.signIn) { request in
                    request.requestedScopes = [.email, .fullName]
                } onCompletion: { result in
                    handleSignInResult(result)
                }
                .signInWithAppleButtonStyle(.black)
                .frame(height: 50)
                .cornerRadius(10)
                .disabled(isSigningIn)
                
                if isSigningIn {
                    ProgressView("Signing in...")
                        .font(.caption)
                }
                
                Text("Sign in with your Apple ID to sync your data across devices")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 40)
            
            Spacer()
                .frame(height: 60)
        }
        .alert("Sign In Error", isPresented: $showError) {
            Button("OK") {
                errorMessage = nil
            }
        } message: {
            Text(errorMessage ?? "An unknown error occurred")
        }
    }
    
    /// Handle Sign in with Apple result
    private func handleSignInResult(_ result: Result<ASAuthorization, Error>) {
        switch result {
        case .success(let authorization):
            if let credential = authorization.credential as? ASAuthorizationAppleIDCredential {
                Task {
                    await signIn(with: credential)
                }
            }
        case .failure(let error):
            // Don't show error for user cancellation
            if let authError = error as? ASAuthorizationError,
               authError.code == .canceled {
                return
            }
            
            errorMessage = error.localizedDescription
            showError = true
        }
    }
    
    /// Perform sign in with credential
    private func signIn(with credential: ASAuthorizationAppleIDCredential) async {
        await MainActor.run {
            isSigningIn = true
        }
        
        do {
            _ = try await authService.signInWithApple(credential: credential)
        } catch {
            await MainActor.run {
                errorMessage = error.localizedDescription
                showError = true
            }
        }
        
        await MainActor.run {
            isSigningIn = false
        }
    }
}

// MARK: - Preview

#Preview {
    LoginView()
        .environmentObject(AuthenticationService.shared)
}
