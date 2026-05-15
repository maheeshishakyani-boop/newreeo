//
//
//
//import Foundation
//import FirebaseAuth
//import SwiftUI
//import Combine
//
//@MainActor
//class AuthViewModel: ObservableObject {
//    @Published var currentUser: AppUser?
//    @Published var isLoading = true
//    @Published var errorMessage: String?
//    @Published var showError = false
//    
//    // Static flag so SupervisorViewModel can block the listener during user creation
//    static var isCreatingUser = false
//    
//    @AppStorage("savedEmail") private var savedEmail = ""
//    @AppStorage("hasSavedCredentials") private var hasSavedCredentials = false
//    
//    private var savedPassword: String? {
//        get { KeychainHelper.get(key: "cafm_password") }
//        set { if let v = newValue { KeychainHelper.save(key: "cafm_password", value: v) } }
//    }
//    
//    private var authStateListener: AuthStateDidChangeListenerHandle?
//    private var isSigningIn = false
//    
//    init() {
//        authStateListener = Auth.auth().addStateDidChangeListener { [weak self] _, user in
//            Task { @MainActor in
//                guard let self = self else { return }
//                // Skip if signIn() or createUser is actively running
//                if self.isSigningIn || AuthViewModel.isCreatingUser { return }
//                await self.handleAuthChange(uid: user?.uid)
//            }
//        }
//    }
//    
//    deinit {
//        if let listener = authStateListener {
//            Auth.auth().removeStateDidChangeListener(listener)
//        }
//    }
//    
//    private func handleAuthChange(uid: String?) async {
//        guard let uid else {
//            currentUser = nil
//            isLoading = false
//            return
//        }
//        do {
//            let user = try await FirestoreService.shared.getUser(uid: uid)
//            if let user = user {
//                currentUser = user
//                print("✅ Auth state: user loaded \(user.email) role: \(user.role)")
//            } else {
//                print("⚠️ Auth state: no user document for UID: \(uid)")
//                currentUser = nil
//            }
//        } catch {
//            print("❌ handleAuthChange error: \(error)")
//            currentUser = nil
//        }
//        isLoading = false
//    }
//    
//    func signIn(email: String, password: String) async {
//        isLoading = true
//        isSigningIn = true
//        errorMessage = nil
//        
//        do {
//            let uid = try await AuthService.shared.signIn(email: email, password: password)
//            print("✅ Firebase Auth sign in OK, UID: \(uid)")
//            
//            let user = try await FirestoreService.shared.getUser(uid: uid)
//            
//            if let user = user {
//                self.currentUser = user
//                savedEmail = email
//                savedPassword = password
//                hasSavedCredentials = true
//                print("✅ Sign in successful: \(user.email) role: \(user.role)")
//            } else {
//                try? AuthService.shared.signOut()
//                setError("User profile not found. Check Xcode console for decode errors.")
//            }
//        } catch {
//            setError(error.localizedDescription)
//        }
//        
//        isSigningIn = false
//        isLoading = false
//    }
//    
//    func signInWithBiometrics() async {
//        guard hasSavedCredentials, let password = savedPassword, !savedEmail.isEmpty else {
//            setError("No saved credentials. Please sign in with email first.")
//            return
//        }
//        let success = await BiometricService.shared.authenticate()
//        if success {
//            await signIn(email: savedEmail, password: password)
//        } else {
//            setError("Biometric authentication failed.")
//        }
//    }
//    
//    func signOut() {
//        do {
//            try AuthService.shared.signOut()
//            currentUser = nil
//        } catch {
//            setError(error.localizedDescription)
//        }
//    }
//    
//    var canUseBiometrics: Bool {
//        hasSavedCredentials && BiometricService.shared.biometricType != .none
//    }
//    
//    private func setError(_ message: String) {
//        errorMessage = message
//        showError = true
//        print("❌ Auth error: \(message)")
//    }
//}
//
//// MARK: - Simple Keychain Helper
//struct KeychainHelper {
//    static func save(key: String, value: String) {
//        let data = value.data(using: .utf8)!
//        let query: [String: Any] = [
//            kSecClass as String: kSecClassGenericPassword,
//            kSecAttrAccount as String: key
//        ]
//        SecItemDelete(query as CFDictionary)
//        var newItem = query
//        newItem[kSecValueData as String] = data
//        SecItemAdd(newItem as CFDictionary, nil)
//    }
//    
//    static func get(key: String) -> String? {
//        let query: [String: Any] = [
//            kSecClass as String: kSecClassGenericPassword,
//            kSecAttrAccount as String: key,
//            kSecReturnData as String: true,
//            kSecMatchLimit as String: kSecMatchLimitOne
//        ]
//        var result: AnyObject?
//        SecItemCopyMatching(query as CFDictionary, &result)
//        guard let data = result as? Data else { return nil }
//        return String(data: data, encoding: .utf8)
//    }
//}

// AuthViewModel.swift
// CAFMField
//
// KEY FIX: Added a biometricEnabled flag stored in UserDefaults.
// The Face ID button now appears when:
//   hasSavedCredentials == true   (user has logged in at least once before)
//   AND biometricEnabled == true  (user explicitly said "Yes" to Face ID setup)
//   AND biometricType != .none    (device hardware supports it)
//
// After a successful email+password login, showBiometricSetupPrompt is set true.
// LoginView observes this and shows an alert asking the user to enable Face ID.
// If they say yes, biometricEnabled is set true and the button appears on next launch.
//
// This is the standard pattern used by banking and enterprise apps:
//   1. User logs in once with credentials.
//   2. App asks: "Enable Face ID for future logins?"
//   3. User taps Yes → Face ID button appears on every subsequent launch.

import Foundation
import FirebaseAuth
import SwiftUI
import Combine

@MainActor
class AuthViewModel: ObservableObject {

    // ── Published UI state ────────────────────────────────────────────
    @Published var currentUser: AppUser?
    @Published var isLoading   = false
    @Published var errorMessage: String?
    @Published var showError   = false

    /// Set to true after a successful email login when the device has biometrics
    /// but biometricEnabled is still false. LoginView listens and shows the prompt.
    @Published var showBiometricSetupPrompt = false

    // ── Persisted preferences ─────────────────────────────────────────
    @AppStorage("savedEmail")           private var savedEmail           = ""
    @AppStorage("hasSavedCredentials")  private var hasSavedCredentials  = false
    /// Explicit user choice: "Yes, use Face ID / Touch ID to log me in."
    @AppStorage("biometricEnabled")     private var biometricEnabled     = false

    private var savedPassword: String? {
        get { KeychainHelper.get(key: "cafm_password") }
        set { if let v = newValue { KeychainHelper.save(key: "cafm_password", value: v) } }
    }

    // ── Internal flags ────────────────────────────────────────────────
    /// Blocks the auth state listener while a new user account is being created
    /// so the supervisor's session is not cleared mid-process.
    static var isCreatingUser = false

    private var authStateListener: AuthStateDidChangeListenerHandle?
    private var isSigningIn = false

    // ── Init ──────────────────────────────────────────────────────────
    init() {
        authStateListener = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            Task { @MainActor in
                guard let self else { return }
                if self.isSigningIn || AuthViewModel.isCreatingUser { return }
                await self.handleAuthChange(uid: user?.uid)
            }
        }
    }

    deinit {
        if let listener = authStateListener {
            Auth.auth().removeStateDidChangeListener(listener)
        }
    }

    // ── Auth change ───────────────────────────────────────────────────
    private func handleAuthChange(uid: String?) async {
        guard let uid else {
            currentUser = nil; isLoading = false; return
        }
        do {
            let user = try await FirestoreService.shared.getUser(uid: uid)
            currentUser = user
        } catch {
            currentUser = nil
        }
        isLoading = false
    }

    // MARK: - Sign In (email + password)

    func signIn(email: String, password: String) async {
        isLoading    = true
        isSigningIn  = true
        errorMessage = nil

        do {
            let uid = try await AuthService.shared.signIn(email: email, password: password)

            guard let user = try await FirestoreService.shared.getUser(uid: uid) else {
                try? AuthService.shared.signOut()
                setError("User profile not found. Please contact your administrator.")
                isSigningIn = false; isLoading = false; return
            }

            currentUser = user

            // Save credentials for biometric reuse
            savedEmail       = email
            savedPassword    = password
            hasSavedCredentials = true

            // After a successful credential login, check whether we should
            // prompt the user to enable biometric login for next time.
            // Show the prompt only if:
            //   • device has Face ID / Touch ID hardware
            //   • the user has NOT already enabled it
            let bio = BiometricService.shared
            if bio.biometricType != .none && !biometricEnabled {
                showBiometricSetupPrompt = true
            }

        } catch {
            setError(error.localizedDescription)
        }

        isSigningIn = false
        isLoading   = false
    }

    // MARK: - Sign In (biometrics)

    func signInWithBiometrics() async {
        guard canUseBiometrics else {
            setError("Biometric login is not set up. Please sign in with your email and password first.")
            return
        }

        // Check that Face ID is actually enrolled before attempting.
        guard BiometricService.shared.isBiometricEnrolled else {
            setError("""
                \(biometricName) is not enrolled on this device. \
                Go to Settings > \(biometricName) & Passcode and add your face / fingerprint first.
                """)
            return
        }

        let success = await BiometricService.shared.authenticate()
        guard success else {
            setError("Biometric authentication was not successful. Please try again or use email.")
            return
        }

        guard let password = savedPassword, !savedEmail.isEmpty else {
            setError("No saved credentials. Please sign in with email first.")
            return
        }

        await signIn(email: savedEmail, password: password)
    }

    // MARK: - Sign Out

    func signOut() {
        do {
            try AuthService.shared.signOut()
            currentUser = nil
        } catch {
            setError(error.localizedDescription)
        }
    }

    // MARK: - Enable / Disable biometric login

    /// Called when user taps "Yes" on the setup prompt.
    func enableBiometricLogin() {
        biometricEnabled = true
        showBiometricSetupPrompt = false
    }

    /// Called when user taps "Not Now" on the setup prompt.
    func dismissBiometricSetupPrompt() {
        showBiometricSetupPrompt = false
    }

    /// Called from Settings if user wants to turn Face ID off.
    func disableBiometricLogin() {
        biometricEnabled = false
    }

    // MARK: - Computed properties

    /// True when the Face ID / Touch ID login button should be visible on LoginView.
    var canUseBiometrics: Bool {
        hasSavedCredentials
            && biometricEnabled
            && BiometricService.shared.biometricType != .none
    }

    /// Human-readable name: "Face ID" or "Touch ID".
    var biometricName: String {
        switch BiometricService.shared.biometricType {
        case .faceID:  return "Face ID"
        case .touchID: return "Touch ID"
        case .none:    return "Biometrics"
        }
    }

    /// SF Symbol name for the active biometric type.
    var biometricIcon: String {
        switch BiometricService.shared.biometricType {
        case .faceID:  return "faceid"
        case .touchID: return "touchid"
        case .none:    return "lock"
        }
    }

    // MARK: - Private helpers

    private func setError(_ message: String) {
        errorMessage = message
        showError    = true
        print("❌ Auth error: \(message)")
    }
}

// MARK: - Keychain Helper (unchanged)

struct KeychainHelper {
    static func save(key: String, value: String) {
        let data = value.data(using: .utf8)!
        let query: [String: Any] = [
            kSecClass      as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key
        ]
        SecItemDelete(query as CFDictionary)
        var newItem = query
        newItem[kSecValueData as String] = data
        SecItemAdd(newItem as CFDictionary, nil)
    }

    static func get(key: String) -> String? {
        let query: [String: Any] = [
            kSecClass       as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecReturnData  as String: true,
            kSecMatchLimit  as String: kSecMatchLimitOne
        ]
        var result: AnyObject?
        SecItemCopyMatching(query as CFDictionary, &result)
        guard let data = result as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }
}
