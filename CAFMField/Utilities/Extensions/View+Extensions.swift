////
////import SwiftUI
////
////// MARK: - Conditional modifier
////extension View {
////    @ViewBuilder
////    func `if`<Content: View>(_ condition: Bool, transform: (Self) -> Content) -> some View {
////        if condition {
////            transform(self)
////        } else {
////            self
////        }
////    }
////}
////
////// MARK: - Card style modifier
////struct CardStyle: ViewModifier {
////    func body(content: Content) -> some View {
////        content
////            .padding(16)
////            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
////    }
////}
////
////extension View {
////    func cardStyle() -> some View {
////        modifier(CardStyle())
////    }
////}
////
////// MARK: - Haptic feedback
////extension View {
////    func hapticOnTap(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .light) -> some View {
////        self.onTapGesture {
////            UIImpactFeedbackGenerator(style: style).impactOccurred()
////        }
////    }
////}
////
////// MARK: - Hide keyboard
////extension View {
////    func hideKeyboard() {
////        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
////    }
////}
////
////// MARK: - Toast/Alert modifiers for ViewModels
////struct SuccessAlertModifier: ViewModifier {
////    @Binding var isPresented: Bool
////    let message: String?
////
////    func body(content: Content) -> some View {
////        content.alert("Success", isPresented: $isPresented) {
////            Button("OK") {}
////        } message: {
////            Text(message ?? "Operation completed successfully.")
////        }
////    }
////}
////
////struct ErrorAlertModifier: ViewModifier {
////    @Binding var isPresented: Bool
////    let message: String?
////
////    func body(content: Content) -> some View {
////        content.alert("Error", isPresented: $isPresented) {
////            Button("OK") {}
////        } message: {
////            Text(message ?? "An error occurred.")
////        }
////    }
////}
////
////extension View {
////    func successAlert(isPresented: Binding<Bool>, message: String?) -> some View {
////        modifier(SuccessAlertModifier(isPresented: isPresented, message: message))
////    }
////
////    func errorAlert(isPresented: Binding<Bool>, message: String?) -> some View {
////        modifier(ErrorAlertModifier(isPresented: isPresented, message: message))
////    }
////}
//
//// Utilities/Extensions/View+Extensions.swift
//// IMPROVEMENTS:
//// - Added accessibilityCard() modifier (combines children for VoiceOver)
//// - Added reducedMotionAnimation() helper
//// - Added accessibilityHideDecoration() for decorative views
//// - All existing extensions preserved
//
//import SwiftUI
//
//// MARK: - Conditional View Transform
//extension View {
//    @ViewBuilder
//    func `if`<Content: View>(
//        _ condition: Bool,
//        transform: (Self) -> Content
//    ) -> some View {
//        if condition { transform(self) } else { self }
//    }
//}
//
//// MARK: - Card Style Modifier (original, preserved)
//struct CardStyle: ViewModifier {
//    func body(content: Content) -> some View {
//        content
//            .padding(16)
//            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
//    }
//}
//extension View {
//    func cardStyle() -> some View { modifier(CardStyle()) }
//}
//
//// MARK: - Haptic Feedback
//extension View {
//    func hapticOnTap(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .light) -> some View {
//        self.onTapGesture {
//            UIImpactFeedbackGenerator(style: style).impactOccurred()
//        }
//    }
//}
//
//// MARK: - Hide Keyboard
//extension View {
//    func hideKeyboard() {
//        UIApplication.shared.sendAction(
//            #selector(UIResponder.resignFirstResponder),
//            to: nil, from: nil, for: nil
//        )
//    }
//}
//
//// MARK: - Alert Modifiers (preserved)
//struct SuccessAlertModifier: ViewModifier {
//    @Binding var isPresented: Bool
//    let message: String?
//    func body(content: Content) -> some View {
//        content.alert("Success", isPresented: $isPresented) {
//            Button("OK") {}
//        } message: {
//            Text(message ?? "Operation completed successfully.")
//        }
//    }
//}
//
//struct ErrorAlertModifier: ViewModifier {
//    @Binding var isPresented: Bool
//    let message: String?
//    func body(content: Content) -> some View {
//        content.alert("Error", isPresented: $isPresented) {
//            Button("OK") {}
//        } message: {
//            Text(message ?? "An error occurred.")
//        }
//    }
//}
//
//extension View {
//    func successAlert(isPresented: Binding<Bool>, message: String?) -> some View {
//        modifier(SuccessAlertModifier(isPresented: isPresented, message: message))
//    }
//    func errorAlert(isPresented: Binding<Bool>, message: String?) -> some View {
//        modifier(ErrorAlertModifier(isPresented: isPresented, message: message))
//    }
//}
//
//// MARK: - Loading Overlay
//struct LoadingOverlay: ViewModifier {
//    let isLoading: Bool
//
//    func body(content: Content) -> some View {
//        content
//            .overlay {
//                if isLoading {
//                    ZStack {
//                        Color.black.opacity(0.15).ignoresSafeArea()
//                        ProgressView()
//                            .controlSize(.large)
//                            .tint(AppTheme.primary)
//                            .padding(24)
//                            .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 16))
//                            .shadow(radius: 12)
//                    }
//                    .accessibilityLabel("Loading, please wait")
//                    .accessibilityAddTraits(.updatesFrequently)
//                }
//            }
//            .onChange(of: isLoading) { loading in
//                // Announce loading state changes to VoiceOver users
//                if loading {
//                    UIAccessibility.post(
//                        notification: .announcement,
//                        argument: "Loading"
//                    )
//                }
//            }
//    }
//}
//
//extension View {
//    func loadingOverlay(_ isLoading: Bool) -> some View {
//        modifier(LoadingOverlay(isLoading: isLoading))
//    }
//}
//
//// MARK: - NEW: Accessibility Card
//// Wraps a card so VoiceOver reads it as a single grouped element
//struct AccessibilityCardModifier: ViewModifier {
//    let label: String
//    var hint:  String? = nil
//
//    func body(content: Content) -> some View {
//        content
//            .accessibilityElement(children: .combine)
//            .accessibilityLabel(label)
//            .if(hint != nil) { $0.accessibilityHint(hint!) }
//    }
//}
//
//extension View {
//    /// Makes a card container a single VoiceOver element with a meaningful label
//    func accessibilityCard(label: String, hint: String? = nil) -> some View {
//        modifier(AccessibilityCardModifier(label: label, hint: hint))
//    }
//}
//
//// MARK: - NEW: Decorative View Helper
//extension View {
//    /// Marks a view as purely decorative so VoiceOver skips it
//    func accessibilityDecoration() -> some View {
//        self.accessibilityHidden(true)
//    }
//}
//
//// MARK: - NEW: Reduced Motion Animation
//extension View {
//    /// Returns an animation that respects the Reduce Motion accessibility setting.
//    /// Pass the value that triggers the animation.
//    func accessibilityAnimation<V: Equatable>(
//        _ animation: Animation,
//        value: V
//    ) -> some View {
//        modifier(ReducedMotionAnimationModifier(animation: animation, value: value))
//    }
//}
//
//private struct ReducedMotionAnimationModifier<V: Equatable>: ViewModifier {
//    let animation: Animation
//    let value: V
//    @Environment(\.accessibilityReduceMotion) private var reduceMotion
//
//    func body(content: Content) -> some View {
//        content.animation(
//            reduceMotion ? .easeInOut(duration: 0.1) : animation,
//            value: value
//        )
//    }
//}
//
//// MARK: - NEW: Minimum Touch Target
//// Expands a view's tap area to meet HIG 44×44 pt minimum
//extension View {
//    func minimumTapTarget(width: CGFloat = AppTheme.minTouchTarget,
//                          height: CGFloat = AppTheme.minTouchTarget) -> some View {
//        self.frame(
//            minWidth: width,
//            minHeight: height
//        )
//        .contentShape(Rectangle())
//    }
//}

// Utilities/Extensions/View+Extensions.swift
// FIXED: Removed LoadingOverlay (lives in SharedComponents.swift)
// ADDED: Accessibility helpers, reduced motion, min touch target, decorative helper

import SwiftUI

// MARK: - Conditional Transform
extension View {
    @ViewBuilder
    func `if`<Content: View>(
        _ condition: Bool,
        transform: (Self) -> Content
    ) -> some View {
        if condition { transform(self) } else { self }
    }
}

// MARK: - Card Style (original, preserved)
struct CardStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(16)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
    }
}
extension View {
    func cardStyle() -> some View { modifier(CardStyle()) }
}

// MARK: - Haptic
extension View {
    func hapticOnTap(
        _ style: UIImpactFeedbackGenerator.FeedbackStyle = .light
    ) -> some View {
        self.onTapGesture {
            UIImpactFeedbackGenerator(style: style).impactOccurred()
        }
    }
}

// MARK: - Hide Keyboard
extension View {
    func hideKeyboard() {
        UIApplication.shared.sendAction(
            #selector(UIResponder.resignFirstResponder),
            to: nil, from: nil, for: nil
        )
    }
}

// MARK: - Alert Modifiers (original, preserved)
struct SuccessAlertModifier: ViewModifier {
    @Binding var isPresented: Bool
    let message: String?
    func body(content: Content) -> some View {
        content.alert("Success", isPresented: $isPresented) {
            Button("OK") {}
        } message: {
            Text(message ?? "Operation completed successfully.")
        }
    }
}

struct ErrorAlertModifier: ViewModifier {
    @Binding var isPresented: Bool
    let message: String?
    func body(content: Content) -> some View {
        content.alert("Error", isPresented: $isPresented) {
            Button("OK") {}
        } message: {
            Text(message ?? "An error occurred.")
        }
    }
}

extension View {
    func successAlert(isPresented: Binding<Bool>, message: String?) -> some View {
        modifier(SuccessAlertModifier(isPresented: isPresented, message: message))
    }
    func errorAlert(isPresented: Binding<Bool>, message: String?) -> some View {
        modifier(ErrorAlertModifier(isPresented: isPresented, message: message))
    }
}

// MARK: - NEW: Accessibility Card
// Makes a card container readable as a single VoiceOver element
struct AccessibilityCardModifier: ViewModifier {
    let label: String
    var hint: String?
    func body(content: Content) -> some View {
        content
            .accessibilityElement(children: .combine)
            .accessibilityLabel(label)
            .if(hint != nil) { $0.accessibilityHint(hint!) }
    }
}
extension View {
    func accessibilityCard(label: String, hint: String? = nil) -> some View {
        modifier(AccessibilityCardModifier(label: label, hint: hint))
    }
}

// MARK: - NEW: Decorative View Helper
extension View {
    /// Marks a view as purely decorative — VoiceOver skips it
    func accessibilityDecoration() -> some View {
        self.accessibilityHidden(true)
    }
}

// MARK: - NEW: Reduced Motion Animation
extension View {
    func accessibilityAnimation<V: Equatable>(
        _ animation: Animation,
        value: V
    ) -> some View {
        modifier(ReducedMotionModifier(animation: animation, value: value))
    }
}

private struct ReducedMotionModifier<V: Equatable>: ViewModifier {
    let animation: Animation
    let value: V
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    func body(content: Content) -> some View {
        content.animation(
            reduceMotion ? .easeInOut(duration: 0.1) : animation,
            value: value
        )
    }
}

// MARK: - NEW: Minimum Touch Target (Apple HIG 44pt)
extension View {
    func minimumTapTarget(
        width: CGFloat  = AppTheme.minTouchTarget,
        height: CGFloat = AppTheme.minTouchTarget
    ) -> some View {
        self
            .frame(minWidth: width, minHeight: height)
            .contentShape(Rectangle())
    }
}
