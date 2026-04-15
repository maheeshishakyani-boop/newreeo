////
////  LoginView.swift
////  CAFMField
////
////  Location: Views/Login/LoginView.swift
////
////  REPLACE your existing LoginView.swift with this file.
////  Adds Face ID enable prompt after first successful login.
////
//
//import SwiftUI
//
//struct LoginView: View {
//    @EnvironmentObject var authVM: AuthViewModel
//    @State private var email = ""
//    @State private var password = ""
//    @State private var showPassword = false
//    @State private var showFaceIDPrompt = false
//
//    var body: some View {
//        NavigationStack {
//            ScrollView {
//                VStack(spacing: 32) {
//                    // Header
//                    VStack(spacing: 12) {
//                        ZStack {
//                            Circle()
//                                .fill(Color.blue.opacity(0.08))
//                                .frame(width: 100, height: 100)
//                            Image(systemName: "wrench.and.screwdriver.fill")
//                                .font(.system(size: 44))
//                                .foregroundStyle(.blue)
//                        }
//                        .padding(.top, 40)
//
//                        Text("CAFM Field")
//                            .font(.largeTitle.bold())
//
//                        Text("Facility maintenance management")
//                            .font(.subheadline)
//                            .foregroundStyle(.secondary)
//                    }
//
//                    // Form
//                    VStack(spacing: 16) {
//                        // Email field
//                        VStack(alignment: .leading, spacing: 6) {
//                            Text("Email")
//                                .font(.subheadline.weight(.medium))
//                                .foregroundStyle(.secondary)
//                            HStack(spacing: 10) {
//                                Image(systemName: "envelope.fill")
//                                    .font(.subheadline)
//                                    .foregroundStyle(.secondary)
//                                    .frame(width: 20)
//                                TextField("you@example.com", text: $email)
//                                    .textContentType(.emailAddress)
//                                    .keyboardType(.emailAddress)
//                                    .textInputAutocapitalization(.never)
//                            }
//                            .padding(14)
//                            .background(Color(.tertiarySystemFill), in: RoundedRectangle(cornerRadius: 12))
//                        }
//
//                        // Password field
//                        VStack(alignment: .leading, spacing: 6) {
//                            Text("Password")
//                                .font(.subheadline.weight(.medium))
//                                .foregroundStyle(.secondary)
//                            HStack(spacing: 10) {
//                                Image(systemName: "lock.fill")
//                                    .font(.subheadline)
//                                    .foregroundStyle(.secondary)
//                                    .frame(width: 20)
//                                Group {
//                                    if showPassword {
//                                        TextField("Password", text: $password)
//                                    } else {
//                                        SecureField("Password", text: $password)
//                                    }
//                                }
//                                .textContentType(.password)
//
//                                Button {
//                                    showPassword.toggle()
//                                } label: {
//                                    Image(systemName: showPassword ? "eye.slash.fill" : "eye.fill")
//                                        .foregroundStyle(.secondary)
//                                }
//                            }
//                            .padding(14)
//                            .background(Color(.tertiarySystemFill), in: RoundedRectangle(cornerRadius: 12))
//                        }
//                    }
//                    .padding(.horizontal)
//
//                    // Sign in buttons
//                    VStack(spacing: 12) {
//                        Button {
//                            Task {
//                                await authVM.signIn(email: email, password: password)
//                                // After successful sign in, prompt for Face ID if available
//                                if authVM.currentUser != nil && !authVM.canUseBiometrics {
//                                    let bioType = BiometricService.shared.biometricType
//                                    if bioType != .none {
//                                        showFaceIDPrompt = true
//                                    }
//                                }
//                            }
//                        } label: {
//                            HStack(spacing: 8) {
//                                if authVM.isLoading {
//                                    ProgressView()
//                                        .tint(.white)
//                                } else {
//                                    Text("Sign In")
//                                        .font(.headline)
//                                }
//                            }
//                            .frame(maxWidth: .infinity)
//                            .padding(.vertical, 16)
//                        }
//                        .buttonStyle(.borderedProminent)
//                        .controlSize(.large)
//                        .disabled(email.isEmpty || password.isEmpty || authVM.isLoading)
//
//                        // Face ID / Touch ID button
//                        if authVM.canUseBiometrics {
//                            Button {
//                                Task { await authVM.signInWithBiometrics() }
//                            } label: {
//                                Label(
//                                    biometricButtonLabel,
//                                    systemImage: biometricIcon
//                                )
//                                .font(.headline)
//                                .frame(maxWidth: .infinity)
//                                .padding(.vertical, 16)
//                            }
//                            .buttonStyle(.bordered)
//                            .controlSize(.large)
//                        }
//                    }
//                    .padding(.horizontal)
//
//                    // Divider and hint
//                    VStack(spacing: 8) {
//                        Divider()
//                        Text("First time? Create a supervisor account in Firebase Console")
//                            .font(.caption)
//                            .foregroundStyle(.tertiary)
//                            .multilineTextAlignment(.center)
//                    }
//                    .padding(.horizontal)
//                    .padding(.top, 8)
//                }
//                .padding(.bottom, 40)
//            }
//            .scrollDismissesKeyboard(.interactively)
//        }
//        .alert("Error", isPresented: $authVM.showError) {
//            Button("OK") {}
//        } message: {
//            Text(authVM.errorMessage ?? "")
//        }
//        .alert("Enable \(biometricName)?", isPresented: $showFaceIDPrompt) {
//            Button("Enable") {
//                // Credentials are already saved by signIn() method
//                // The next time they log out, the Face ID button will appear
//            }
//            Button("Not Now", role: .cancel) {}
//        } message: {
//            Text("Use \(biometricName) to sign in quickly next time without entering your email and password.")
//        }
//    }
//
//    // MARK: - Biometric Helpers
//
//    private var biometricName: String {
//        switch BiometricService.shared.biometricType {
//        case .faceID: return "Face ID"
//        case .touchID: return "Touch ID"
//        case .none: return "Biometrics"
//        }
//    }
//
//    private var biometricButtonLabel: String {
//        "Sign in with \(biometricName)"
//    }
//
//    private var biometricIcon: String {
//        switch BiometricService.shared.biometricType {
//        case .faceID: return "faceid"
//        case .touchID: return "touchid"
//        case .none: return "lock.shield"
//        }
//    }
//}

import SwiftUI

struct LoginView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @FocusState private var focusedField: Field?
    
    @State private var email = ""
    @State private var password = ""
    @State private var showPassword = false
    @State private var showFaceIDPrompt = false
    
    enum Field {
        case email, password
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 32) {
                    // MARK: - Header
                    VStack(spacing: 12) {
                        Image(systemName: "building.2.fill")
                            .font(.system(size: 60))
                            .foregroundStyle(.tint)
                            .symbolRenderingMode(.hierarchical)
                        
                        Text("ECAFM")
                            .font(.largeTitle.bold())
                        
                        Text("Facility Management System")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.top, 60)
                    
                    // MARK: - Fields
                    VStack(spacing: 20) {
                        // Email/Username
                        HStack {
                            Image(systemName: "envelope")
                                .foregroundStyle(.secondary)
                                .frame(width: 24)
                            
                            TextField("Email", text: $email)
                                .textContentType(.emailAddress)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .focused($focusedField, equals: .email)
                                .submitLabel(.next)
                                .onSubmit {
                                    focusedField = .password
                                }
                        }
                        .padding(.vertical, 12)
                        .overlay(alignment: .bottom) {
                            Divider()
                                .offset(y: 12)
                        }
                        
                        // Password
                        HStack {
                            Image(systemName: "lock")
                                .foregroundStyle(.secondary)
                                .frame(width: 24)
                            
                            Group {
                                if showPassword {
                                    TextField("Password", text: $password)
                                } else {
                                    SecureField("Password", text: $password)
                                }
                            }
                            .textContentType(.password)
                            .focused($focusedField, equals: .password)
                            .submitLabel(.done)
                            .onSubmit(handleLogin)
                            
                            Button {
                                showPassword.toggle()
                            } label: {
                                Image(systemName: showPassword ? "eye.slash" : "eye")
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .padding(.vertical, 12)
                        .overlay(alignment: .bottom) {
                            Divider()
                                .offset(y: 12)
                        }
                    }
                    .padding(.horizontal)
                    
                    // MARK: - Sign In Button
                    Button(action: handleLogin) {
                        HStack {
                            if authVM.isLoading {
                                ProgressView()
                                    .controlSize(.small)
                            }
                            Text(authVM.isLoading ? "Signing In..." : "Sign In")
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .disabled(email.isEmpty || password.isEmpty || authVM.isLoading)
                    .padding(.horizontal)
                    
                    // MARK: - Biometric Option
                    if authVM.canUseBiometrics {
                        VStack(spacing: 16) {
                            Divider()
                                .overlay {
                                    Text("OR")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .background(Color(UIColor.systemBackground))
                                        .padding(.horizontal, 8)
                                }
                            
                            Button {
                                Task { await authVM.signInWithBiometrics() }
                            } label: {
                                Label(
                                    "Sign in with \(biometricName)",
                                    systemImage: biometricIcon
                                )
                                .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.bordered)
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.bottom, 40)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Color(UIColor.systemBackground))
            .navigationBarHidden(true)
        }
        .alert("Sign In Failed", isPresented: $authVM.showError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(authVM.errorMessage ?? "Please check your credentials and try again.")
        }
        .alert("Enable \(biometricName)?", isPresented: $showFaceIDPrompt) {
            Button("Enable") {
                // Enable Face ID/Touch ID for future logins
            }
            Button("Not Now", role: .cancel) { }
        } message: {
            Text("Use \(biometricName) for faster and more secure login next time.")
        }
    }
    
    private func handleLogin() {
        focusedField = nil
        Task {
            await authVM.signIn(email: email, password: password)
            if authVM.currentUser != nil && !authVM.canUseBiometrics {
                let bioType = BiometricService.shared.biometricType
                if bioType != .none {
                    showFaceIDPrompt = true
                }
            }
        }
    }
    
    private var biometricName: String {
        switch BiometricService.shared.biometricType {
        case .faceID: return "Face ID"
        case .touchID: return "Touch ID"
        case .none: return "Biometrics"
        }
    }
    
    private var biometricIcon: String {
        switch BiometricService.shared.biometricType {
        case .faceID: return "faceid"
        case .touchID: return "touchid"
        case .none: return "lock"
        }
    }
}
