//////
//////  LoginView.swift
//////  CAFMField
//////
//////  Location: Views/Login/LoginView.swift
//////
//////  REPLACE your existing LoginView.swift with this file.
//////  Adds Face ID enable prompt after first successful login.
//////
////
////import SwiftUI
////
////struct LoginView: View {
////    @EnvironmentObject var authVM: AuthViewModel
////    @State private var email = ""
////    @State private var password = ""
////    @State private var showPassword = false
////    @State private var showFaceIDPrompt = false
////
////    var body: some View {
////        NavigationStack {
////            ScrollView {
////                VStack(spacing: 32) {
////                    // Header
////                    VStack(spacing: 12) {
////                        ZStack {
////                            Circle()
////                                .fill(Color.blue.opacity(0.08))
////                                .frame(width: 100, height: 100)
////                            Image(systemName: "wrench.and.screwdriver.fill")
////                                .font(.system(size: 44))
////                                .foregroundStyle(.blue)
////                        }
////                        .padding(.top, 40)
////
////                        Text("CAFM Field")
////                            .font(.largeTitle.bold())
////
////                        Text("Facility maintenance management")
////                            .font(.subheadline)
////                            .foregroundStyle(.secondary)
////                    }
////
////                    // Form
////                    VStack(spacing: 16) {
////                        // Email field
////                        VStack(alignment: .leading, spacing: 6) {
////                            Text("Email")
////                                .font(.subheadline.weight(.medium))
////                                .foregroundStyle(.secondary)
////                            HStack(spacing: 10) {
////                                Image(systemName: "envelope.fill")
////                                    .font(.subheadline)
////                                    .foregroundStyle(.secondary)
////                                    .frame(width: 20)
////                                TextField("you@example.com", text: $email)
////                                    .textContentType(.emailAddress)
////                                    .keyboardType(.emailAddress)
////                                    .textInputAutocapitalization(.never)
////                            }
////                            .padding(14)
////                            .background(Color(.tertiarySystemFill), in: RoundedRectangle(cornerRadius: 12))
////                        }
////
////                        // Password field
////                        VStack(alignment: .leading, spacing: 6) {
////                            Text("Password")
////                                .font(.subheadline.weight(.medium))
////                                .foregroundStyle(.secondary)
////                            HStack(spacing: 10) {
////                                Image(systemName: "lock.fill")
////                                    .font(.subheadline)
////                                    .foregroundStyle(.secondary)
////                                    .frame(width: 20)
////                                Group {
////                                    if showPassword {
////                                        TextField("Password", text: $password)
////                                    } else {
////                                        SecureField("Password", text: $password)
////                                    }
////                                }
////                                .textContentType(.password)
////
////                                Button {
////                                    showPassword.toggle()
////                                } label: {
////                                    Image(systemName: showPassword ? "eye.slash.fill" : "eye.fill")
////                                        .foregroundStyle(.secondary)
////                                }
////                            }
////                            .padding(14)
////                            .background(Color(.tertiarySystemFill), in: RoundedRectangle(cornerRadius: 12))
////                        }
////                    }
////                    .padding(.horizontal)
////
////                    // Sign in buttons
////                    VStack(spacing: 12) {
////                        Button {
////                            Task {
////                                await authVM.signIn(email: email, password: password)
////                                // After successful sign in, prompt for Face ID if available
////                                if authVM.currentUser != nil && !authVM.canUseBiometrics {
////                                    let bioType = BiometricService.shared.biometricType
////                                    if bioType != .none {
////                                        showFaceIDPrompt = true
////                                    }
////                                }
////                            }
////                        } label: {
////                            HStack(spacing: 8) {
////                                if authVM.isLoading {
////                                    ProgressView()
////                                        .tint(.white)
////                                } else {
////                                    Text("Sign In")
////                                        .font(.headline)
////                                }
////                            }
////                            .frame(maxWidth: .infinity)
////                            .padding(.vertical, 16)
////                        }
////                        .buttonStyle(.borderedProminent)
////                        .controlSize(.large)
////                        .disabled(email.isEmpty || password.isEmpty || authVM.isLoading)
////
////                        // Face ID / Touch ID button
////                        if authVM.canUseBiometrics {
////                            Button {
////                                Task { await authVM.signInWithBiometrics() }
////                            } label: {
////                                Label(
////                                    biometricButtonLabel,
////                                    systemImage: biometricIcon
////                                )
////                                .font(.headline)
////                                .frame(maxWidth: .infinity)
////                                .padding(.vertical, 16)
////                            }
////                            .buttonStyle(.bordered)
////                            .controlSize(.large)
////                        }
////                    }
////                    .padding(.horizontal)
////
////                    // Divider and hint
////                    VStack(spacing: 8) {
////                        Divider()
////                        Text("First time? Create a supervisor account in Firebase Console")
////                            .font(.caption)
////                            .foregroundStyle(.tertiary)
////                            .multilineTextAlignment(.center)
////                    }
////                    .padding(.horizontal)
////                    .padding(.top, 8)
////                }
////                .padding(.bottom, 40)
////            }
////            .scrollDismissesKeyboard(.interactively)
////        }
////        .alert("Error", isPresented: $authVM.showError) {
////            Button("OK") {}
////        } message: {
////            Text(authVM.errorMessage ?? "")
////        }
////        .alert("Enable \(biometricName)?", isPresented: $showFaceIDPrompt) {
////            Button("Enable") {
////                // Credentials are already saved by signIn() method
////                // The next time they log out, the Face ID button will appear
////            }
////            Button("Not Now", role: .cancel) {}
////        } message: {
////            Text("Use \(biometricName) to sign in quickly next time without entering your email and password.")
////        }
////    }
////
////    // MARK: - Biometric Helpers
////
////    private var biometricName: String {
////        switch BiometricService.shared.biometricType {
////        case .faceID: return "Face ID"
////        case .touchID: return "Touch ID"
////        case .none: return "Biometrics"
////        }
////    }
////
////    private var biometricButtonLabel: String {
////        "Sign in with \(biometricName)"
////    }
////
////    private var biometricIcon: String {
////        switch BiometricService.shared.biometricType {
////        case .faceID: return "faceid"
////        case .touchID: return "touchid"
////        case .none: return "lock.shield"
////        }
////    }
////}
////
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
//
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
//            VStack(spacing: 28) {
//
//                Spacer()
//
//                // MARK: - Logo
//                VStack(spacing: 14) {
//                    ZStack {
//                        RoundedRectangle(cornerRadius: 20)
//                            .fill(Color.white.opacity(0.08))
//                            .frame(width: 85, height: 85)
//
//                        Image(systemName: "building.2.fill")
//                            .font(.system(size: 34))
//                            .foregroundColor(Color.teal)
//                    }
//
//                    Text("ECAFM")
//                        .font(.system(size: 32, weight: .bold))
//                        .foregroundColor(.white)
//
//                    Text("Facility Management System")
//                        .font(.subheadline)
//                        .foregroundColor(.white.opacity(0.7))
//                }
//
//                // MARK: - Fields
//                VStack(spacing: 16) {
//
//                    // Username
//                    HStack {
//                        Image(systemName: "person.fill")
//                            .foregroundColor(.white.opacity(0.6))
//
//                        TextField("Username", text: $email)
//                            .foregroundColor(.white)
//                            .textInputAutocapitalization(.never)
//                    }
//                    .padding()
//                    .background(Color.white.opacity(0.08))
//                    .clipShape(RoundedRectangle(cornerRadius: 14))
//
//                    // Password
//                    HStack {
//                        Image(systemName: "lock.fill")
//                            .foregroundColor(.white.opacity(0.6))
//
//                        Group {
//                            if showPassword {
//                                TextField("Password", text: $password)
//                            } else {
//                                SecureField("Password", text: $password)
//                            }
//                        }
//                        .foregroundColor(.white)
//
//                        Button {
//                            showPassword.toggle()
//                        } label: {
//                            Image(systemName: showPassword ? "eye.slash.fill" : "eye.fill")
//                                .foregroundColor(.white.opacity(0.6))
//                        }
//                    }
//                    .padding()
//                    .background(Color.white.opacity(0.08))
//                    .clipShape(RoundedRectangle(cornerRadius: 14))
//                }
//                .padding(.horizontal)
//
//                // MARK: - Buttons
//                VStack(spacing: 14) {
//
//                    Button {
//                        Task {
//                            await authVM.signIn(email: email, password: password)
//
//                            if authVM.currentUser != nil && !authVM.canUseBiometrics {
//                                let bioType = BiometricService.shared.biometricType
//                                if bioType != .none {
//                                    showFaceIDPrompt = true
//                                }
//                            }
//                        }
//                    } label: {
//                        ZStack {
//                            RoundedRectangle(cornerRadius: 16)
//                                .fill(Color.teal)
//
//                            if authVM.isLoading {
//                                ProgressView().tint(.white)
//                            } else {
//                                Text("Sign In")
//                                    .font(.headline)
//                                    .foregroundColor(.white)
//                            }
//                        }
//                        .frame(height: 55)
//                    }
//                    .disabled(email.isEmpty || password.isEmpty)
//
//                    if authVM.canUseBiometrics {
//                        Button {
//                            Task { await authVM.signInWithBiometrics() }
//                        } label: {
//                            HStack {
//                                Image(systemName: biometricIcon)
//                                Text("Sign in with \(biometricName)")
//                            }
//                            .foregroundColor(.white.opacity(0.9))
//                        }
//                    }
//                }
//                .padding(.horizontal)
//
//                Spacer()
//            }
//        }
//        .alert("Error", isPresented: $authVM.showError) {
//            Button("OK") {}
//        } message: {
//            Text(authVM.errorMessage ?? "")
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
//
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
            // MARK: - Custom Dark Premium Background
            LinearGradient(
                colors: [
                    Color(red: 10/255, green: 35/255, blue: 66/255),
                    Color(red: 15/255, green: 55/255, blue: 95/255)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 28) {
                    Spacer(minLength: 20)

                    // MARK: - Logo
                    VStack(spacing: 14) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color.white.opacity(0.08))
                                .frame(width: 85, height: 85)

                            Image(systemName: "building.2.fill")
                                .font(.system(size: 34))
                                .foregroundColor(Color.teal)
                        }

                        Text("ECAFM")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.white)

                        Text("Facility Management System")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.7))
                    }

                    // MARK: - Fields
                    VStack(spacing: 16) {
                        // Email Field
                        HStack {
                            Image(systemName: "envelope.fill")
                                .foregroundColor(.white.opacity(0.6))
                                .frame(width: 24)

                            TextField("Email", text: $email)
                                .foregroundColor(.white)
                                .textContentType(.emailAddress)
                                .keyboardType(.emailAddress)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                        }
                        .padding()
                        .background(Color.white.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: 12))

                        // Password Field
                        HStack {
                            Image(systemName: "lock.fill")
                                .foregroundColor(.white.opacity(0.6))
                                .frame(width: 24)

                            Group {
                                if showPassword {
                                    TextField("Password", text: $password)
                                } else {
                                    SecureField("Password", text: $password)
                                }
                            }
                            .foregroundColor(.white)
                            .textContentType(.password)

                            Button {
                                showPassword.toggle()
                            } label: {
                                Image(systemName: showPassword ? "eye.slash.fill" : "eye.fill")
                                    .foregroundColor(.white.opacity(0.6))
                            }
                        }
                        .padding()
                        .background(Color.white.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .padding(.horizontal)

                    // MARK: - Buttons
                    VStack(spacing: 14) {
                        Button {
                            Task {
                                await authVM.signIn(email: email, password: password)

                                if authVM.currentUser != nil && !authVM.canUseBiometrics {
                                    let bioType = BiometricService.shared.biometricType
                                    if bioType != .none {
                                        showFaceIDPrompt = true
                                    }
                                }
                            }
                        } label: {
                            ZStack {
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.teal)

                                if authVM.isLoading {
                                    ProgressView()
                                        .tint(.white)
                                        .scaleEffect(0.9)
                                } else {
                                    Text("Sign In")
                                        .font(.headline)
                                        .fontWeight(.semibold)
                                        .foregroundColor(.white)
                                }
                            }
                            .frame(height: 50)
                        }
                        .disabled(email.isEmpty || password.isEmpty)
                        .opacity(email.isEmpty || password.isEmpty ? 0.6 : 1.0)

                        if authVM.canUseBiometrics {
                            Button {
                                Task { await authVM.signInWithBiometrics() }
                            } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: biometricIcon)
                                        .font(.body)
                                    Text("Sign in with \(biometricName)")
                                        .font(.body)
                                }
                                .foregroundColor(.white.opacity(0.9))
                            }
                        }
                    }
                    .padding(.horizontal)

                    Spacer(minLength: 20)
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
            Text("Use \(biometricName) for faster login.")
        }
    }

    // MARK: - Biometrics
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
