//
//import SwiftUI
//
//struct LoginView: View {
//    @EnvironmentObject var authVM: AuthViewModel
//
//    @State private var email = ""
//    @State private var password = ""
//    @State private var showPassword = false
//    @State private var showFaceIDPrompt = false
//
//    var body: some View {
//        ZStack {
//            // MARK: - Custom Dark Premium Background
//            LinearGradient(
//                colors: [
//                    Color(red: 10/255, green: 35/255, blue: 66/255),
//                    Color(red: 15/255, green: 55/255, blue: 95/255)
//                ],
//                startPoint: .top,
//                endPoint: .bottom
//            )
//            .ignoresSafeArea()
//
//            ScrollView {
//                VStack(spacing: 28) {
//                    Spacer(minLength: 20)
//
//                    // MARK: - Logo
//                    VStack(spacing: 14) {
//                        ZStack {
//                            RoundedRectangle(cornerRadius: 20)
//                                .fill(Color.white.opacity(0.08))
//                                .frame(width: 85, height: 85)
//
//                            Image(systemName: "building.2.fill")
//                                .font(.system(size: 34))
//                                .foregroundColor(Color.teal)
//                        }
//
//                        Text("ECAFM")
//                            .font(.system(size: 32, weight: .bold))
//                            .foregroundColor(.white)
//
//                        Text("Facility Management System")
//                            .font(.subheadline)
//                            .foregroundColor(.white.opacity(0.7))
//                    }
//
//                    // MARK: - Fields
//                    VStack(spacing: 16) {
//                        // Email Field
//                        HStack {
//                            Image(systemName: "envelope.fill")
//                                .foregroundColor(.white.opacity(0.6))
//                                .frame(width: 24)
//
//                            TextField("Email", text: $email)
//                                .foregroundColor(.white)
//                                .textContentType(.emailAddress)
//                                .keyboardType(.emailAddress)
//                                .textInputAutocapitalization(.never)
//                                .autocorrectionDisabled()
//                        }
//                        .padding()
//                        .background(Color.white.opacity(0.08))
//                        .clipShape(RoundedRectangle(cornerRadius: 12))
//
//                        // Password Field
//                        HStack {
//                            Image(systemName: "lock.fill")
//                                .foregroundColor(.white.opacity(0.6))
//                                .frame(width: 24)
//
//                            Group {
//                                if showPassword {
//                                    TextField("Password", text: $password)
//                                } else {
//                                    SecureField("Password", text: $password)
//                                }
//                            }
//                            .foregroundColor(.white)
//                            .textContentType(.password)
//
//                            Button {
//                                showPassword.toggle()
//                            } label: {
//                                Image(systemName: showPassword ? "eye.slash.fill" : "eye.fill")
//                                    .foregroundColor(.white.opacity(0.6))
//                            }
//                        }
//                        .padding()
//                        .background(Color.white.opacity(0.08))
//                        .clipShape(RoundedRectangle(cornerRadius: 12))
//                    }
//                    .padding(.horizontal)
//
//                    // MARK: - Buttons
//                    VStack(spacing: 14) {
//                        Button {
//                            Task {
//                                await authVM.signIn(email: email, password: password)
//
//                                if authVM.currentUser != nil && !authVM.canUseBiometrics {
//                                    let bioType = BiometricService.shared.biometricType
//                                    if bioType != .none {
//                                        showFaceIDPrompt = true
//                                    }
//                                }
//                            }
//                        } label: {
//                            ZStack {
//                                RoundedRectangle(cornerRadius: 12)
//                                    .fill(Color.teal)
//
//                                if authVM.isLoading {
//                                    ProgressView()
//                                        .tint(.white)
//                                        .scaleEffect(0.9)
//                                } else {
//                                    Text("Sign In")
//                                        .font(.headline)
//                                        .fontWeight(.semibold)
//                                        .foregroundColor(.white)
//                                }
//                            }
//                            .frame(height: 50)
//                        }
//                        .disabled(email.isEmpty || password.isEmpty)
//                        .opacity(email.isEmpty || password.isEmpty ? 0.6 : 1.0)
//
//                        if authVM.canUseBiometrics {
//                            Button {
//                                Task { await authVM.signInWithBiometrics() }
//                            } label: {
//                                HStack(spacing: 12) {
//                                    Image(systemName: biometricIcon)
//                                        .font(.body)
//                                    Text("Sign in with \(biometricName)")
//                                        .font(.body)
//                                }
//                                .foregroundColor(.white.opacity(0.9))
//                            }
//                        }
//                    }
//                    .padding(.horizontal)
//
//                    Spacer(minLength: 20)
//                }
//                .padding(.vertical, 20)
//            }
//        }
//        .alert("Error", isPresented: $authVM.showError) {
//            Button("OK", role: .cancel) {}
//        } message: {
//            Text(authVM.errorMessage ?? "An unknown error occurred")
//        }
//        .alert("Enable \(biometricName)?", isPresented: $showFaceIDPrompt) {
//            Button("Enable") {}
//            Button("Not Now", role: .cancel) {}
//        } message: {
//            Text("Use \(biometricName) for faster login.")
//        }
//    }
//
//    // MARK: - Biometrics
//    private var biometricName: String {
//        switch BiometricService.shared.biometricType {
//        case .faceID: return "Face ID"
//        case .touchID: return "Touch ID"
//        case .none: return "Biometrics"
//        }
//    }
//
//    private var biometricIcon: String {
//        switch BiometricService.shared.biometricType {
//        case .faceID: return "faceid"
//        case .touchID: return "touchid"
//        case .none: return "lock"
//        }
//    }
//}

import SwiftUI

struct LoginView: View {
    @EnvironmentObject var authVM: AuthViewModel

    @State private var email = ""
    @State private var password = ""
    @State private var showPassword = false
    @State private var showFaceIDPrompt = false

    var body: some View {
        ZStack {
            AppTheme.background.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 36) {
                    Spacer(minLength: 48)

                    // MARK: - Logo
                    VStack(spacing: 16) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 24)
                                .fill(
                                    LinearGradient(
                                        colors: [AppTheme.primary, AppTheme.primaryDark],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 90, height: 90)
                                .shadow(color: AppTheme.primary.opacity(0.35), radius: 18, y: 8)

                            Image(systemName: "building.2.fill")
                                .font(.system(size: 38, weight: .semibold))
                                .foregroundColor(.white)
                        }

                        Text("ECAFM")
                            .font(.system(size: 34, weight: .bold))
                            .foregroundColor(AppTheme.textPrimary)

                        Text("Facility Management System")
                            .font(.subheadline)
                            .foregroundColor(AppTheme.textSecondary)
                    }

                    // MARK: - Input Fields
                    VStack(spacing: 14) {
                        // Email
                        ThemedField(
                            icon: "envelope.fill",
                            placeholder: "Email address",
                            text: $email,
                            keyboardType: .emailAddress,
                            autocapitalize: .never
                        )

                        // Password with show/hide
                        HStack(spacing: 12) {
                            Image(systemName: "lock.fill")
                                .foregroundColor(AppTheme.textSecondary)
                                .frame(width: 22)

                            Group {
                                if showPassword {
                                    TextField("Password", text: $password)
                                } else {
                                    SecureField("Password", text: $password)
                                }
                            }
                            .foregroundColor(AppTheme.textPrimary)
                            .textContentType(.password)

                            Button { showPassword.toggle() } label: {
                                Image(systemName: showPassword ? "eye.slash.fill" : "eye.fill")
                                    .foregroundColor(AppTheme.textSecondary)
                            }
                        }
                        .padding(14)
                        .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: AppTheme.fieldRadius))
                        .overlay(
                            RoundedRectangle(cornerRadius: AppTheme.fieldRadius)
                                .stroke(AppTheme.border, lineWidth: 1)
                        )
                    }
                    .padding(.horizontal, 24)

                    // MARK: - Buttons
                    VStack(spacing: 16) {
                        ThemedPrimaryButton(
                            title: "Sign In",
                            isLoading: authVM.isLoading,
                            isEnabled: !email.isEmpty && !password.isEmpty
                        ) {
                            Task {
                                await authVM.signIn(email: email, password: password)
                                if authVM.currentUser != nil && !authVM.canUseBiometrics {
                                    if BiometricService.shared.biometricType != .none {
                                        showFaceIDPrompt = true
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 24)

                        if authVM.canUseBiometrics {
                            Button {
                                Task { await authVM.signInWithBiometrics() }
                            } label: {
                                HStack(spacing: 10) {
                                    Image(systemName: biometricIcon)
                                        .font(.body)
                                    Text("Sign in with \(biometricName)")
                                        .font(.subheadline.weight(.medium))
                                }
                                .foregroundColor(AppTheme.primary)
                                .padding(.vertical, 4)
                            }
                        }
                    }

                    Spacer(minLength: 32)
                }
                .padding(.vertical, 20)
            }
        }
        .alert("Error", isPresented: $authVM.showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(authVM.errorMessage ?? "An unknown error occurred")
        }
        .alert("Enable \(biometricName)?", isPresented: $showFaceIDPrompt) {
            Button("Enable") {}
            Button("Not Now", role: .cancel) {}
        } message: {
            Text("Use \(biometricName) for faster sign-in next time.")
        }
    }

    // MARK: - Biometrics helpers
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
