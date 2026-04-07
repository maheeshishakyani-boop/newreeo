//
//  LoginView.swift
//  CAFMField
//
//  Location: Views/Login/LoginView.swift
//
//  REPLACE your existing LoginView.swift with this file.
//  Adds Face ID enable prompt after first successful login.
//

import SwiftUI

struct LoginView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @State private var email = ""
    @State private var password = ""
    @State private var showPassword = false
    @State private var showFaceIDPrompt = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 32) {
                    // Header
                    VStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(Color.blue.opacity(0.08))
                                .frame(width: 100, height: 100)
                            Image(systemName: "wrench.and.screwdriver.fill")
                                .font(.system(size: 44))
                                .foregroundStyle(.blue)
                        }
                        .padding(.top, 40)

                        Text("CAFM Field")
                            .font(.largeTitle.bold())

                        Text("Facility maintenance management")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    // Form
                    VStack(spacing: 16) {
                        // Email field
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Email")
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(.secondary)
                            HStack(spacing: 10) {
                                Image(systemName: "envelope.fill")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                    .frame(width: 20)
                                TextField("you@example.com", text: $email)
                                    .textContentType(.emailAddress)
                                    .keyboardType(.emailAddress)
                                    .textInputAutocapitalization(.never)
                            }
                            .padding(14)
                            .background(Color(.tertiarySystemFill), in: RoundedRectangle(cornerRadius: 12))
                        }

                        // Password field
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Password")
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(.secondary)
                            HStack(spacing: 10) {
                                Image(systemName: "lock.fill")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                    .frame(width: 20)
                                Group {
                                    if showPassword {
                                        TextField("Password", text: $password)
                                    } else {
                                        SecureField("Password", text: $password)
                                    }
                                }
                                .textContentType(.password)

                                Button {
                                    showPassword.toggle()
                                } label: {
                                    Image(systemName: showPassword ? "eye.slash.fill" : "eye.fill")
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .padding(14)
                            .background(Color(.tertiarySystemFill), in: RoundedRectangle(cornerRadius: 12))
                        }
                    }
                    .padding(.horizontal)

                    // Sign in buttons
                    VStack(spacing: 12) {
                        Button {
                            Task {
                                await authVM.signIn(email: email, password: password)
                                // After successful sign in, prompt for Face ID if available
                                if authVM.currentUser != nil && !authVM.canUseBiometrics {
                                    let bioType = BiometricService.shared.biometricType
                                    if bioType != .none {
                                        showFaceIDPrompt = true
                                    }
                                }
                            }
                        } label: {
                            HStack(spacing: 8) {
                                if authVM.isLoading {
                                    ProgressView()
                                        .tint(.white)
                                } else {
                                    Text("Sign In")
                                        .font(.headline)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                        .disabled(email.isEmpty || password.isEmpty || authVM.isLoading)

                        // Face ID / Touch ID button
                        if authVM.canUseBiometrics {
                            Button {
                                Task { await authVM.signInWithBiometrics() }
                            } label: {
                                Label(
                                    biometricButtonLabel,
                                    systemImage: biometricIcon
                                )
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.large)
                        }
                    }
                    .padding(.horizontal)

                    // Divider and hint
                    VStack(spacing: 8) {
                        Divider()
                        Text("First time? Create a supervisor account in Firebase Console")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.horizontal)
                    .padding(.top, 8)
                }
                .padding(.bottom, 40)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .alert("Error", isPresented: $authVM.showError) {
            Button("OK") {}
        } message: {
            Text(authVM.errorMessage ?? "")
        }
        .alert("Enable \(biometricName)?", isPresented: $showFaceIDPrompt) {
            Button("Enable") {
                // Credentials are already saved by signIn() method
                // The next time they log out, the Face ID button will appear
            }
            Button("Not Now", role: .cancel) {}
        } message: {
            Text("Use \(biometricName) to sign in quickly next time without entering your email and password.")
        }
    }

    // MARK: - Biometric Helpers

    private var biometricName: String {
        switch BiometricService.shared.biometricType {
        case .faceID: return "Face ID"
        case .touchID: return "Touch ID"
        case .none: return "Biometrics"
        }
    }

    private var biometricButtonLabel: String {
        "Sign in with \(biometricName)"
    }

    private var biometricIcon: String {
        switch BiometricService.shared.biometricType {
        case .faceID: return "faceid"
        case .touchID: return "touchid"
        case .none: return "lock.shield"
        }
    }
}
