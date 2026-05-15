//
//
//
//import SwiftUI
//
//struct LoginView: View {
//    @EnvironmentObject var authVM: AuthViewModel
//
//    @State private var email = ""
//    @State private var password = ""
//    @State private var showPassword = false
//    @State private var showBiometricPrompt = false
//
//    @FocusState private var focusedField: LoginField?
//
//    private enum LoginField {
//        case email, password
//    }
//
//    var body: some View {
//        NavigationStack {
//            ZStack {
//                AppTheme.background
//                    .ignoresSafeArea()
//
//                VStack {
//                    Spacer()
//
//                    VStack(spacing: 32) {
//                        headerSection
//                        formSection
//                        actionSection
//                    }
//                    .padding(.horizontal, 24)
//
//                    Spacer()
//                }
//            }
//            .navigationBarHidden(true)
//        }
//        .alert("Error", isPresented: $authVM.showError) {
//            Button("OK", role: .cancel) { }
//        } message: {
//            Text(authVM.errorMessage ?? "Something went wrong")
//        }
//        .alert("Enable \(biometricName)?", isPresented: $showBiometricPrompt) {
//            Button("Enable") { }
//            Button("Not Now", role: .cancel) { }
//        } message: {
//            Text("Use \(biometricName) for faster sign in.")
//        }
//    }
//
//    // MARK: - Header
//
//    private var headerSection: some View {
//        VStack(spacing: 18) {
//
//            ZStack {
//                RoundedRectangle(cornerRadius: 26)
//                    .fill(AppTheme.primary.opacity(0.12))
//                    .frame(width: 92, height: 92)
//
//                Image(systemName: "building.2.crop.circle.fill")
//                    .font(.system(size: 42))
//                    .foregroundColor(AppTheme.primary)
//            }
//
//            VStack(spacing: 6) {
//                Text("Welcome Back")
//                    .font(.system(size: 32, weight: .bold))
//                    .foregroundColor(AppTheme.textPrimary)
//
//                Text("Sign in to continue")
//                    .font(.subheadline)
//                    .foregroundColor(AppTheme.textSecondary)
//            }
//        }
//        .accessibilityElement(children: .combine)
//    }
//
//    // MARK: - Form
//
//    private var formSection: some View {
//        VStack(spacing: 16) {
//
//            modernField(
//                icon: "envelope",
//                placeholder: "Email",
//                text: $email
//            )
//            .keyboardType(.emailAddress)
//            .textInputAutocapitalization(.never)
//            .autocorrectionDisabled()
//            .focused($focusedField, equals: .email)
//            .submitLabel(.next)
//            .onSubmit {
//                focusedField = .password
//            }
//
//            passwordField
//        }
//    }
//
//    // MARK: - Password Field
//
//    private var passwordField: some View {
//        HStack(spacing: 14) {
//
//            Image(systemName: "lock")
//                .foregroundColor(AppTheme.textSecondary)
//
//            Group {
//                if showPassword {
//                    TextField("Password", text: $password)
//                } else {
//                    SecureField("Password", text: $password)
//                }
//            }
//            .focused($focusedField, equals: .password)
//            .submitLabel(.go)
//            .onSubmit {
//                submitLogin()
//            }
//
//            Button {
//                withAnimation(.easeInOut(duration: 0.2)) {
//                    showPassword.toggle()
//                }
//            } label: {
//                Image(systemName: showPassword ? "eye.slash" : "eye")
//                    .foregroundColor(AppTheme.textSecondary)
//            }
//        }
//        .padding(.horizontal, 18)
//        .frame(height: 58)
//        .background(
//            RoundedRectangle(cornerRadius: 18)
//                .fill(AppTheme.surface)
//        )
//        .overlay(
//            RoundedRectangle(cornerRadius: 18)
//                .stroke(AppTheme.border.opacity(0.7), lineWidth: 1)
//        )
//    }
//
//    // MARK: - Actions
//
//    private var actionSection: some View {
//        VStack(spacing: 18) {
//
//            Button {
//                submitLogin()
//            } label: {
//                ZStack {
//                    RoundedRectangle(cornerRadius: 18)
//                        .fill(
//                            !isFormValid
//                            ? AppTheme.primary.opacity(0.5)
//                            : AppTheme.primary
//                        )
//
//                    if authVM.isLoading {
//                        ProgressView()
//                            .tint(.white)
//                    } else {
//                        Text("Sign In")
//                            .font(.headline)
//                            .foregroundColor(.white)
//                    }
//                }
//                .frame(height: 58)
//            }
//            .disabled(!isFormValid || authVM.isLoading)
//
//            if authVM.canUseBiometrics {
//                Button {
//                    Task {
//                        await authVM.signInWithBiometrics()
//                    }
//                } label: {
//                    HStack(spacing: 8) {
//
//                        Image(systemName: biometricIcon)
//
//                        Text("Continue with \(biometricName)")
//                            .fontWeight(.medium)
//                    }
//                    .foregroundColor(AppTheme.primary)
//                }
//            }
//        }
//    }
//
//    // MARK: - Reusable Field
//
//    private func modernField(
//        icon: String,
//        placeholder: String,
//        text: Binding<String>
//    ) -> some View {
//
//        HStack(spacing: 14) {
//
//            Image(systemName: icon)
//                .foregroundColor(AppTheme.textSecondary)
//
//            TextField(placeholder, text: text)
//                .foregroundColor(AppTheme.textPrimary)
//        }
//        .padding(.horizontal, 18)
//        .frame(height: 58)
//        .background(
//            RoundedRectangle(cornerRadius: 18)
//                .fill(AppTheme.surface)
//        )
//        .overlay(
//            RoundedRectangle(cornerRadius: 18)
//                .stroke(AppTheme.border.opacity(0.7), lineWidth: 1)
//        )
//    }
//
//    // MARK: - Helpers
//
//    private var isFormValid: Bool {
//        !email.isEmpty && !password.isEmpty
//    }
//
//    private func submitLogin() {
//        guard isFormValid else { return }
//
//        focusedField = nil
//
//        Task {
//            await authVM.signIn(email: email, password: password)
//
//            if authVM.currentUser != nil && !authVM.canUseBiometrics {
//                if BiometricService.shared.biometricType != .none {
//                    showBiometricPrompt = true
//                }
//            }
//        }
//    }
//
//    private var biometricName: String {
//        switch BiometricService.shared.biometricType {
//        case .faceID:
//            return "Face ID"
//        case .touchID:
//            return "Touch ID"
//        case .none:
//            return "Biometrics"
//        }
//    }
//
//    private var biometricIcon: String {
//        switch BiometricService.shared.biometricType {
//        case .faceID:
//            return "faceid"
//        case .touchID:
//            return "touchid"
//        case .none:
//            return "lock"
//        }
//    }
//}

// LoginView.swift
// CAFMField
//
// FLOW:
//   First launch  → only email + password fields shown.
//   After first successful email login → alert appears:
//       "Enable Face ID for future logins?"   Yes / Not Now
//   If user taps Yes → biometricEnabled = true stored in UserDefaults.
//   Second launch  → Face ID button appears automatically.
//   Tap Face ID    → iOS Face ID prompt → success → logged in.
//
// In the Xcode Simulator you still need to enable enrollment once:
//   Simulator menu → Features → Face ID → Enrolled  ✓  (one-time setup)
// Then when the Face ID prompt appears:
//   Simulator menu → Features → Face ID → Matching Face   (to approve)
//   Simulator menu → Features → Face ID → Non-matching Face (to test failure)

import SwiftUI

struct LoginView: View {

    @EnvironmentObject var authVM: AuthViewModel

    @State private var email       = ""
    @State private var password    = ""
    @State private var showPassword = false
    @FocusState private var focusedField: LoginField?

    private enum LoginField { case email, password }

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.background.ignoresSafeArea()

                VStack {
                    Spacer()
                    VStack(spacing: 32) {
                        headerSection
                        formSection
                        actionSection
                    }
                    .padding(.horizontal, 24)
                    Spacer()
                }
            }
            .navigationBarHidden(true)
        }
        // ── Error alert ──────────────────────────────────────────────
        .alert("Error", isPresented: $authVM.showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(authVM.errorMessage ?? "Something went wrong.")
        }
        // ── Face ID / Touch ID setup prompt ─────────────────────────
        // Appears automatically after the first successful email login
        // when the device has biometric hardware.
        .alert(
            "Enable \(authVM.biometricName)?",
            isPresented: $authVM.showBiometricSetupPrompt
        ) {
            Button("Enable \(authVM.biometricName)") {
                authVM.enableBiometricLogin()
            }
            Button("Not Now", role: .cancel) {
                authVM.dismissBiometricSetupPrompt()
            }
        } message: {
            Text(
                "Sign in faster next time using \(authVM.biometricName). " +
                "Your password is kept securely in the Keychain."
            )
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(spacing: 18) {
            ZStack {
                RoundedRectangle(cornerRadius: 26)
                    .fill(AppTheme.primary.opacity(0.12))
                    .frame(width: 92, height: 92)
                Image(systemName: "building.2.crop.circle.fill")
                    .font(.system(size: 42))
                    .foregroundColor(AppTheme.primary)
            }
            VStack(spacing: 6) {
                Text("Welcome Back")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(AppTheme.textPrimary)
                Text("Sign in to continue")
                    .font(.subheadline)
                    .foregroundColor(AppTheme.textSecondary)
            }
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: - Form

    private var formSection: some View {
        VStack(spacing: 16) {
            modernField(icon: "envelope", placeholder: "Email", text: $email)
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .focused($focusedField, equals: .email)
                .submitLabel(.next)
                .onSubmit { focusedField = .password }
            passwordField
        }
    }

    private var passwordField: some View {
        HStack(spacing: 14) {
            Image(systemName: "lock")
                .foregroundColor(AppTheme.textSecondary)
            Group {
                if showPassword {
                    TextField("Password", text: $password)
                } else {
                    SecureField("Password", text: $password)
                }
            }
            .focused($focusedField, equals: .password)
            .submitLabel(.go)
            .onSubmit { submitLogin() }
            Button {
                withAnimation(.easeInOut(duration: 0.2)) { showPassword.toggle() }
            } label: {
                Image(systemName: showPassword ? "eye.slash" : "eye")
                    .foregroundColor(AppTheme.textSecondary)
            }
        }
        .padding(.horizontal, 18)
        .frame(height: 58)
        .background(RoundedRectangle(cornerRadius: 18).fill(AppTheme.surface))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(AppTheme.border.opacity(0.7), lineWidth: 1))
    }

    // MARK: - Actions

    private var actionSection: some View {
        VStack(spacing: 18) {

            // ── Primary: Sign In with email ──────────────────────────
            Button { submitLogin() } label: {
                ZStack {
                    RoundedRectangle(cornerRadius: 18)
                        .fill(!isFormValid
                              ? AppTheme.primary.opacity(0.5)
                              : AppTheme.primary)
                    if authVM.isLoading {
                        ProgressView().tint(.white)
                    } else {
                        Text("Sign In")
                            .font(.headline)
                            .foregroundColor(.white)
                    }
                }
                .frame(height: 58)
            }
            .disabled(!isFormValid || authVM.isLoading)
            .accessibilityLabel("Sign in with email and password")

            // ── Secondary: Biometric login ───────────────────────────
            // Visible only when the user previously enabled it
            // (hasSavedCredentials + biometricEnabled + hardware present).
            if authVM.canUseBiometrics {
                biometricButton
            }
        }
    }

    private var biometricButton: some View {
        Button {
            Task { await authVM.signInWithBiometrics() }
        } label: {
            HStack(spacing: 10) {
                Image(systemName: authVM.biometricIcon)
                    .font(.title3)
                Text("Continue with \(authVM.biometricName)")
                    .font(.headline)
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 58)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(
                        authVM.biometricIcon == "faceid"
                        ? Color(red: 0.1, green: 0.55, blue: 0.25)   // green for Face ID
                        : Color(red: 0.35, green: 0.18, blue: 0.75)  // purple for Touch ID
                    )
            )
        }
        .accessibilityLabel("Sign in with \(authVM.biometricName)")
        .accessibilityHint("Uses saved biometric credentials to log you in")
    }

    // MARK: - Reusable field builder

    private func modernField(
        icon: String,
        placeholder: String,
        text: Binding<String>
    ) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .foregroundColor(AppTheme.textSecondary)
            TextField(placeholder, text: text)
                .foregroundColor(AppTheme.textPrimary)
        }
        .padding(.horizontal, 18)
        .frame(height: 58)
        .background(RoundedRectangle(cornerRadius: 18).fill(AppTheme.surface))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(AppTheme.border.opacity(0.7), lineWidth: 1))
    }

    // MARK: - Helpers

    private var isFormValid: Bool { !email.isEmpty && !password.isEmpty }

    private func submitLogin() {
        guard isFormValid else { return }
        focusedField = nil
        Task { await authVM.signIn(email: email, password: password) }
    }
}
