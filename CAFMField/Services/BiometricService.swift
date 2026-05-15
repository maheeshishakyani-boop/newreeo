//
//import Foundation
//import LocalAuthentication
//
//class BiometricService {
//    static let shared = BiometricService()
//    private init() {}
//
//    enum BiometricType {
//        case faceID, touchID, none
//    }
//
//    var biometricType: BiometricType {
//        let context = LAContext()
//        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: nil) else {
//            return .none
//        }
//        switch context.biometryType {
//        case .faceID: return .faceID
//        case .touchID: return .touchID
//        default: return .none
//        }
//    }
//
//    func authenticate() async -> Bool {
//        let context = LAContext()
//        context.localizedFallbackTitle = "Use password"
//        var error: NSError?
//        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
//            return false
//        }
//        do {
//            return try await context.evaluatePolicy(
//                .deviceOwnerAuthenticationWithBiometrics,
//                localizedReason: "Sign in to CAFM Field"
//            )
//        } catch {
//            return false
//        }
//    }
//}

// BiometricService.swift
// CAFMField
//
// KEY FIX: The original code used canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics)
// to detect biometric type. That returns false if Face ID is not yet enrolled in the
// Simulator (Features > Face ID > Enrolled not checked), so biometricType returned .none
// and the login button never appeared.
//
// The fix: read LAContext.biometryType DIRECTLY. This property reflects the device's
// hardware capability regardless of whether the user has enrolled. On an iPhone X+
// Simulator (even without Face ID enrolled), biometryType == .faceID, so the button
// correctly appears after the first email login.
//
// The actual authentication (authenticate()) still goes through evaluatePolicy, which
// will fail with a clear error if the user hasn't enrolled — that error is caught and
// returned as false so the UI can show a friendly message.

import Foundation
import LocalAuthentication

class BiometricService {

    static let shared = BiometricService()
    private init() {}

    // MARK: - Biometric type

    enum BiometricType {
        case faceID, touchID, none
    }

    /// Returns the biometric hardware type available on this device.
    /// Uses LAContext.biometryType which reflects hardware capability
    /// INDEPENDENT of enrollment status — so the login button can appear
    /// even before the user has enrolled Face ID in the Simulator.
    var biometricType: BiometricType {
        let context = LAContext()
        // biometryType is populated after calling canEvaluatePolicy,
        // but only if we call it first. The result of canEvaluate is
        // intentionally IGNORED here — we only care about the hardware type.
        var error: NSError?
        _ = context.canEvaluatePolicy(
            .deviceOwnerAuthenticationWithBiometrics,
            error: &error
        )
        // Now biometryType reflects hardware regardless of enrollment.
        switch context.biometryType {
        case .faceID:  return .faceID
        case .touchID: return .touchID
        default:       return .none
        }
    }

    /// Returns true only if biometrics are BOTH available on this hardware AND enrolled.
    /// Use this before trying to authenticate; if false, show a helpful message.
    var isBiometricEnrolled: Bool {
        let context = LAContext()
        var error: NSError?
        let canEvaluate = context.canEvaluatePolicy(
            .deviceOwnerAuthenticationWithBiometrics,
            error: &error
        )
        return canEvaluate
    }

    // MARK: - Authenticate

    /// Attempts biometric authentication.
    /// Returns true on success, false on any failure (cancel, lockout, not enrolled).
    func authenticate() async -> Bool {
        let context = LAContext()
        context.localizedFallbackTitle = "Use Password"

        var error: NSError?
        guard context.canEvaluatePolicy(
            .deviceOwnerAuthenticationWithBiometrics,
            error: &error
        ) else {
            print("⚠️ Biometric not available: \(error?.localizedDescription ?? "unknown")")
            return false
        }

        do {
            return try await context.evaluatePolicy(
                .deviceOwnerAuthenticationWithBiometrics,
                localizedReason: "Sign in to CAFM Field"
            )
        } catch {
            print("⚠️ Biometric auth failed: \(error.localizedDescription)")
            return false
        }
    }
}
