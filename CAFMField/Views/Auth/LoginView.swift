////
////
////import SwiftUI
////
////struct LoginView: View {
////    @EnvironmentObject var authVM: AuthViewModel
////
////    @State private var email = ""
////    @State private var password = ""
////    @State private var showPassword = false
////    @State private var showFaceIDPrompt = false
////
////    var body: some View {
////        ZStack {
////            AppTheme.background.ignoresSafeArea()
////
////            ScrollView {
////                VStack(spacing: 36) {
////                    Spacer(minLength: 48)
////
////                    // MARK: - Logo
////                    VStack(spacing: 16) {
////                        ZStack {
////                            RoundedRectangle(cornerRadius: 24)
////                                .fill(
////                                    LinearGradient(
////                                        colors: [AppTheme.primary, AppTheme.primaryDark],
////                                        startPoint: .topLeading,
////                                        endPoint: .bottomTrailing
////                                    )
////                                )
////                                .frame(width: 90, height: 90)
////                                .shadow(color: AppTheme.primary.opacity(0.35), radius: 18, y: 8)
////
////                            Image(systemName: "building.2.fill")
////                                .font(.system(size: 38, weight: .semibold))
////                                .foregroundColor(.white)
////                        }
////
////                        Text("ECAFM")
////                            .font(.system(size: 34, weight: .bold))
////                            .foregroundColor(AppTheme.textPrimary)
////
////                        Text("Facility Management System")
////                            .font(.subheadline)
////                            .foregroundColor(AppTheme.textSecondary)
////                    }
////
////                    // MARK: - Input Fields
////                    VStack(spacing: 14) {
////                        // Email
////                        ThemedField(
////                            icon: "envelope.fill",
////                            placeholder: "Email address",
////                            text: $email,
////                            keyboardType: .emailAddress,
////                            autocapitalize: .never
////                        )
////
////                        // Password with show/hide
////                        HStack(spacing: 12) {
////                            Image(systemName: "lock.fill")
////                                .foregroundColor(AppTheme.textSecondary)
////                                .frame(width: 22)
////
////                            Group {
////                                if showPassword {
////                                    TextField("Password", text: $password)
////                                } else {
////                                    SecureField("Password", text: $password)
////                                }
////                            }
////                            .foregroundColor(AppTheme.textPrimary)
////                            .textContentType(.password)
////
////                            Button { showPassword.toggle() } label: {
////                                Image(systemName: showPassword ? "eye.slash.fill" : "eye.fill")
////                                    .foregroundColor(AppTheme.textSecondary)
////                            }
////                        }
////                        .padding(14)
////                        .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: AppTheme.fieldRadius))
////                        .overlay(
////                            RoundedRectangle(cornerRadius: AppTheme.fieldRadius)
////                                .stroke(AppTheme.border, lineWidth: 1)
////                        )
////                    }
////                    .padding(.horizontal, 24)
////
////                    // MARK: - Buttons
////                    VStack(spacing: 16) {
////                        ThemedPrimaryButton(
////                            title: "Sign In",
////                            isLoading: authVM.isLoading,
////                            isEnabled: !email.isEmpty && !password.isEmpty
////                        ) {
////                            Task {
////                                await authVM.signIn(email: email, password: password)
////                                if authVM.currentUser != nil && !authVM.canUseBiometrics {
////                                    if BiometricService.shared.biometricType != .none {
////                                        showFaceIDPrompt = true
////                                    }
////                                }
////                            }
////                        }
////                        .padding(.horizontal, 24)
////
////                        if authVM.canUseBiometrics {
////                            Button {
////                                Task { await authVM.signInWithBiometrics() }
////                            } label: {
////                                HStack(spacing: 10) {
////                                    Image(systemName: biometricIcon)
////                                        .font(.body)
////                                    Text("Sign in with \(biometricName)")
////                                        .font(.subheadline.weight(.medium))
////                                }
////                                .foregroundColor(AppTheme.primary)
////                                .padding(.vertical, 4)
////                            }
////                        }
////                    }
////
////                    Spacer(minLength: 32)
////                }
////                .padding(.vertical, 20)
////            }
////        }
////        .alert("Error", isPresented: $authVM.showError) {
////            Button("OK", role: .cancel) {}
////        } message: {
////            Text(authVM.errorMessage ?? "An unknown error occurred")
////        }
////        .alert("Enable \(biometricName)?", isPresented: $showFaceIDPrompt) {
////            Button("Enable") {}
////            Button("Not Now", role: .cancel) {}
////        } message: {
////            Text("Use \(biometricName) for faster sign-in next time.")
////        }
////    }
////
////    // MARK: - Biometrics helpers
////    private var biometricName: String {
////        switch BiometricService.shared.biometricType {
////        case .faceID: return "Face ID"
////        case .touchID: return "Touch ID"
////        case .none: return "Biometrics"
////        }
////    }
////
////    private var biometricIcon: String {
////        switch BiometricService.shared.biometricType {
////        case .faceID: return "faceid"
////        case .touchID: return "touchid"
////        case .none: return "lock"
////        }
////    }
////}
//
//// Views/Auth/LoginView.swift
//// IMPROVEMENTS:
//// - @FocusState for proper keyboard field navigation (Tab key in Simulator)
//// - accessibilityLabel on app logo
//// - Error announced via UIAccessibility.post so VoiceOver users hear it
//// - Submit with Return key from password field
//// - Loading state announced
//// - Biometric button meets 44pt touch target
//
//import SwiftUI
//
//struct LoginView: View {
//    @EnvironmentObject var authVM: AuthViewModel
//
//    @State private var email          = ""
//    @State private var password       = ""
//    @State private var showPassword   = false
//    @State private var showFaceIDPrompt = false
//
//    // Keyboard focus management — allows Tab key navigation in Simulator
//    @FocusState private var focusedField: LoginField?
//
//    private enum LoginField: Hashable {
//        case email, password
//    }
//
//    var body: some View {
//        ZStack {
//            AppTheme.background.ignoresSafeArea()
//
//            ScrollView {
//                VStack(spacing: 36) {
//                    Spacer(minLength: 48)
//                    logoSection
//                    inputSection
//                    buttonSection
//                    Spacer(minLength: 32)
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
//            Text("Use \(biometricName) for faster sign-in next time.")
//        }
//        // Announce errors to VoiceOver users
//        .onChange(of: authVM.showError) { showing in
//            if showing, let msg = authVM.errorMessage {
//                UIAccessibility.post(notification: .announcement, argument: msg)
//            }
//        }
//        // Announce loading state changes
//        .onChange(of: authVM.isLoading) { loading in
//            if loading {
//                UIAccessibility.post(notification: .announcement, argument: "Signing in")
//            }
//        }
//    }
//
//    // MARK: - Logo Section
//    private var logoSection: some View {
//        VStack(spacing: 16) {
//            ZStack {
//                RoundedRectangle(cornerRadius: 24)
//                    .fill(
//                        LinearGradient(
//                            colors: [AppTheme.primary, AppTheme.primaryDark],
//                            startPoint: .topLeading,
//                            endPoint: .bottomTrailing
//                        )
//                    )
//                    .frame(width: 90, height: 90)
//                    .shadow(
//                        color: AppTheme.primary.opacity(0.35),
//                        radius: 18, y: 8
//                    )
//
//                Image(systemName: "building.2.fill")
//                    .font(.system(size: 38, weight: .semibold))
//                    .foregroundColor(.white)
//                    .accessibilityHidden(true)
//            }
//            // Provide a meaningful VoiceOver description of the logo
//            .accessibilityLabel("ECAFM application logo")
//
//            Text("ECAFM")
//                .font(.system(size: 34, weight: .bold))
//                .foregroundColor(AppTheme.textPrimary)
//
//            Text("Facility Management System")
//                .font(.subheadline)
//                .foregroundColor(AppTheme.textSecondary)
//        }
//        // Logo group reads as one element
//        .accessibilityElement(children: .combine)
//        .accessibilityLabel("ECAFM — Facility Management System")
//        .accessibilityAddTraits(.isImage)
//    }
//
//    // MARK: - Input Section
//    private var inputSection: some View {
//        VStack(spacing: 14) {
//            // Email field
//            ThemedField(
//                icon:          "envelope.fill",
//                placeholder:   "Email address",
//                text:          $email,
//                keyboardType:  .emailAddress,
//                autocapitalize: .never
//            )
//            .focused($focusedField, equals: .email)
//            .submitLabel(.next)
//            .onSubmit { focusedField = .password }
//            .accessibilityHint("Enter your registered email address. Press Next to move to password")
//
//            // Password field with show/hide toggle
//            HStack(spacing: 12) {
//                Image(systemName: "lock.fill")
//                    .foregroundColor(AppTheme.textSecondary)
//                    .frame(width: 22)
//                    .accessibilityHidden(true)
//
//                Group {
//                    if showPassword {
//                        TextField("Password", text: $password)
//                            .accessibilityLabel("Password, shown")
//                    } else {
//                        SecureField("Password", text: $password)
//                            .accessibilityLabel("Password, hidden")
//                    }
//                }
//                .foregroundColor(AppTheme.textPrimary)
//                .textContentType(.password)
//                .focused($focusedField, equals: .password)
//                .submitLabel(.go)
//                .onSubmit { submitLogin() }
//                .accessibilityHint("Enter your account password. Press Go to sign in")
//
//                // Show/hide password toggle — meets 44pt target
//                Button {
//                    showPassword.toggle()
//                } label: {
//                    Image(systemName: showPassword ? "eye.slash.fill" : "eye.fill")
//                        .foregroundColor(AppTheme.textSecondary)
//                        .frame(width: AppTheme.minTouchTarget,
//                               height: AppTheme.minTouchTarget)
//                }
//                .accessibilityLabel(showPassword ? "Hide password" : "Show password")
//                .accessibilityHint(showPassword ? "Hides the password characters" : "Shows the password characters")
//            }
//            .padding(14)
//            .frame(minHeight: AppTheme.minTouchTarget)
//            .background(
//                AppTheme.surface,
//                in: RoundedRectangle(cornerRadius: AppTheme.fieldRadius)
//            )
//            .overlay(
//                RoundedRectangle(cornerRadius: AppTheme.fieldRadius)
//                    .stroke(AppTheme.border, lineWidth: 1)
//            )
//        }
//        .padding(.horizontal, 24)
//    }
//
//    // MARK: - Buttons Section
//    private var buttonSection: some View {
//        VStack(spacing: 16) {
//            ThemedPrimaryButton(
//                title:     "Sign In",
//                isLoading: authVM.isLoading,
//                isEnabled: !email.isEmpty && !password.isEmpty
//            ) {
//                submitLogin()
//            }
//            .padding(.horizontal, 24)
//
//            if authVM.canUseBiometrics {
//                Button {
//                    Task { await authVM.signInWithBiometrics() }
//                } label: {
//                    HStack(spacing: 10) {
//                        Image(systemName: biometricIcon)
//                            .font(.body)
//                            .accessibilityHidden(true)
//                        Text("Sign in with \(biometricName)")
//                            .font(.subheadline.weight(.medium))
//                    }
//                    .foregroundColor(AppTheme.primary)
//                    .frame(minHeight: AppTheme.minTouchTarget)  // HIG touch target
//                    .padding(.horizontal, 24)
//                }
//                .accessibilityLabel("Sign in with \(biometricName)")
//                .accessibilityHint("Uses \(biometricName) to authenticate without a password")
//            }
//        }
//    }
//
//    // MARK: - Helpers
//    private func submitLogin() {
//        guard !email.isEmpty, !password.isEmpty else { return }
//        focusedField = nil   // dismiss keyboard
//        Task {
//            await authVM.signIn(email: email, password: password)
//            if authVM.currentUser != nil && !authVM.canUseBiometrics {
//                if BiometricService.shared.biometricType != .none {
//                    showFaceIDPrompt = true
//                }
//            }
//        }
//    }
//
//    private var biometricName: String {
//        switch BiometricService.shared.biometricType {
//        case .faceID:  return "Face ID"
//        case .touchID: return "Touch ID"
//        case .none:    return "Biometrics"
//        }
//    }
//
//    private var biometricIcon: String {
//        switch BiometricService.shared.biometricType {
//        case .faceID:  return "faceid"
//        case .touchID: return "touchid"
//        case .none:    return "lock"
//        }
//    }
//}
//


import SwiftUI

struct LoginView: View {
    @EnvironmentObject var authVM: AuthViewModel

    @State private var email = ""
    @State private var password = ""
    @State private var showPassword = false
    @State private var showBiometricPrompt = false

    @FocusState private var focusedField: LoginField?

    private enum LoginField {
        case email, password
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.background
                    .ignoresSafeArea()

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
        .alert("Error", isPresented: $authVM.showError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(authVM.errorMessage ?? "Something went wrong")
        }
        .alert("Enable \(biometricName)?", isPresented: $showBiometricPrompt) {
            Button("Enable") { }
            Button("Not Now", role: .cancel) { }
        } message: {
            Text("Use \(biometricName) for faster sign in.")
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

            modernField(
                icon: "envelope",
                placeholder: "Email",
                text: $email
            )
            .keyboardType(.emailAddress)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .focused($focusedField, equals: .email)
            .submitLabel(.next)
            .onSubmit {
                focusedField = .password
            }

            passwordField
        }
    }

    // MARK: - Password Field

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
            .onSubmit {
                submitLogin()
            }

            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    showPassword.toggle()
                }
            } label: {
                Image(systemName: showPassword ? "eye.slash" : "eye")
                    .foregroundColor(AppTheme.textSecondary)
            }
        }
        .padding(.horizontal, 18)
        .frame(height: 58)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(AppTheme.surface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(AppTheme.border.opacity(0.7), lineWidth: 1)
        )
    }

    // MARK: - Actions

    private var actionSection: some View {
        VStack(spacing: 18) {

            Button {
                submitLogin()
            } label: {
                ZStack {
                    RoundedRectangle(cornerRadius: 18)
                        .fill(
                            !isFormValid
                            ? AppTheme.primary.opacity(0.5)
                            : AppTheme.primary
                        )

                    if authVM.isLoading {
                        ProgressView()
                            .tint(.white)
                    } else {
                        Text("Sign In")
                            .font(.headline)
                            .foregroundColor(.white)
                    }
                }
                .frame(height: 58)
            }
            .disabled(!isFormValid || authVM.isLoading)

            if authVM.canUseBiometrics {
                Button {
                    Task {
                        await authVM.signInWithBiometrics()
                    }
                } label: {
                    HStack(spacing: 8) {

                        Image(systemName: biometricIcon)

                        Text("Continue with \(biometricName)")
                            .fontWeight(.medium)
                    }
                    .foregroundColor(AppTheme.primary)
                }
            }
        }
    }

    // MARK: - Reusable Field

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
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(AppTheme.surface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(AppTheme.border.opacity(0.7), lineWidth: 1)
        )
    }

    // MARK: - Helpers

    private var isFormValid: Bool {
        !email.isEmpty && !password.isEmpty
    }

    private func submitLogin() {
        guard isFormValid else { return }

        focusedField = nil

        Task {
            await authVM.signIn(email: email, password: password)

            if authVM.currentUser != nil && !authVM.canUseBiometrics {
                if BiometricService.shared.biometricType != .none {
                    showBiometricPrompt = true
                }
            }
        }
    }

    private var biometricName: String {
        switch BiometricService.shared.biometricType {
        case .faceID:
            return "Face ID"
        case .touchID:
            return "Touch ID"
        case .none:
            return "Biometrics"
        }
    }

    private var biometricIcon: String {
        switch BiometricService.shared.biometricType {
        case .faceID:
            return "faceid"
        case .touchID:
            return "touchid"
        case .none:
            return "lock"
        }
    }
}
