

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
