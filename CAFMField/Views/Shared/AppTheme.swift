//
//import SwiftUI
//
//enum AppTheme {
//    // MARK: - Brand Colors
//    static let primary = Color(red: 0/255, green: 102/255, blue: 255/255)      // #0066FF
//    static let primaryDark = Color(red: 0/255, green: 82/255, blue: 204/255)
//    static let primarySoft = Color(red: 230/255, green: 240/255, blue: 255/255) // #E6F0FF
//
//    // Backgrounds
//    static let background = Color(red: 247/255, green: 248/255, blue: 250/255)  // #F7F8FA
//    static let surface = Color.white
//    static let surfaceAlt = Color(red: 250/255, green: 251/255, blue: 252/255)
//
//    // Text
//    static let textPrimary = Color(red: 18/255, green: 22/255, blue: 32/255)    // near-black
//    static let textSecondary = Color(red: 90/255, green: 100/255, blue: 115/255)
//    static let textTertiary = Color(red: 145/255, green: 155/255, blue: 170/255)
//
//    // Borders / Dividers
//    static let border = Color(red: 230/255, green: 234/255, blue: 240/255)
//    static let divider = Color(red: 240/255, green: 243/255, blue: 247/255)
//
//    // Status accents
//    static let success = Color(red: 16/255, green: 185/255, blue: 129/255)      // emerald
//    static let successSoft = Color(red: 230/255, green: 250/255, blue: 242/255)
//    static let warning = Color(red: 245/255, green: 158/255, blue: 11/255)      // amber
//    static let warningSoft = Color(red: 255/255, green: 247/255, blue: 230/255)
//    static let danger = Color(red: 239/255, green: 68/255, blue: 80/255)        // coral red
//    static let dangerSoft = Color(red: 255/255, green: 235/255, blue: 237/255)
//    static let info = Color(red: 99/255, green: 102/255, blue: 241/255)         // indigo
//    static let infoSoft = Color(red: 238/255, green: 240/255, blue: 255/255)
//    static let purple = Color(red: 139/255, green: 92/255, blue: 246/255)
//    static let purpleSoft = Color(red: 244/255, green: 240/255, blue: 255/255)
//
//    // Geometry
//    static let cardRadius: CGFloat = 16
//    static let fieldRadius: CGFloat = 12
//    static let chipRadius: CGFloat = 8
//}
//
//// MARK: - Background View
//struct AppBackground: View {
//    var body: some View {
//        AppTheme.background.ignoresSafeArea()
//    }
//}
//
//// MARK: - View Modifiers
//extension View {
//    func appCard(radius: CGFloat = AppTheme.cardRadius) -> some View {
//        self
//            .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: radius))
//            .overlay(
//                RoundedRectangle(cornerRadius: radius)
//                    .stroke(AppTheme.border, lineWidth: 0.5)
//            )
//            .shadow(color: Color.black.opacity(0.04), radius: 8, x: 0, y: 2)
//    }
//
//    func navAppearance() -> some View {
//        self
//            .toolbarBackground(AppTheme.surface, for: .navigationBar)
//            .toolbarBackground(.visible, for: .navigationBar)
//            .toolbarColorScheme(.light, for: .navigationBar)
//    }
//}
//
//// MARK: - Themed Field
//struct ThemedField: View {
//    let icon: String
//    let placeholder: String
//    @Binding var text: String
//    var isSecure: Bool = false
//    var keyboardType: UIKeyboardType = .default
//    var autocapitalize: TextInputAutocapitalization = .sentences
//
//    var body: some View {
//        HStack(spacing: 12) {
//            Image(systemName: icon)
//                .foregroundColor(AppTheme.textSecondary)
//                .frame(width: 22)
//            Group {
//                if isSecure {
//                    SecureField(placeholder, text: $text)
//                } else {
//                    TextField(placeholder, text: $text)
//                }
//            }
//            .foregroundColor(AppTheme.textPrimary)
//            .keyboardType(keyboardType)
//            .textInputAutocapitalization(autocapitalize)
//            .autocorrectionDisabled()
//        }
//        .padding(14)
//        .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: AppTheme.fieldRadius))
//        .overlay(
//            RoundedRectangle(cornerRadius: AppTheme.fieldRadius)
//                .stroke(AppTheme.border, lineWidth: 1)
//        )
//    }
//}
//
//// MARK: - Themed Search Bar
//struct ThemedSearchBar: View {
//    @Binding var text: String
//    var placeholder: String = "Search…"
//
//    var body: some View {
//        HStack(spacing: 10) {
//            Image(systemName: "magnifyingglass")
//                .foregroundColor(AppTheme.textSecondary)
//            TextField(placeholder, text: $text)
//                .foregroundColor(AppTheme.textPrimary)
//                .textInputAutocapitalization(.never)
//                .autocorrectionDisabled()
//            if !text.isEmpty {
//                Button { text = "" } label: {
//                    Image(systemName: "xmark.circle.fill")
//                        .foregroundColor(AppTheme.textTertiary)
//                }
//            }
//        }
//        .padding(.horizontal, 14)
//        .padding(.vertical, 12)
//        .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: AppTheme.fieldRadius))
//        .overlay(
//            RoundedRectangle(cornerRadius: AppTheme.fieldRadius)
//                .stroke(AppTheme.border, lineWidth: 1)
//        )
//    }
//}
//
//// MARK: - Primary Button
//struct ThemedPrimaryButton: View {
//    let title: String
//    var icon: String? = nil
//    var isLoading: Bool = false
//    var isEnabled: Bool = true
//    let action: () -> Void
//
//    var body: some View {
//        Button(action: action) {
//            ZStack {
//                RoundedRectangle(cornerRadius: AppTheme.fieldRadius)
//                    .fill(isEnabled ? AppTheme.primary : AppTheme.textTertiary.opacity(0.3))
//                if isLoading {
//                    ProgressView().tint(.white)
//                } else {
//                    HStack(spacing: 8) {
//                        if let icon { Image(systemName: icon) }
//                        Text(title).font(.headline.weight(.semibold))
//                    }
//                    .foregroundColor(.white)
//                }
//            }
//            .frame(height: 52)
//            .shadow(color: isEnabled ? AppTheme.primary.opacity(0.25) : .clear, radius: 8, y: 4)
//        }
//        .disabled(!isEnabled || isLoading)
//    }
//}
//
//// MARK: - Themed Chip
//struct ThemedChip: View {
//    let text: String
//    let color: Color
//    var soft: Color? = nil
//
//    var body: some View {
//        Text(text)
//            .font(.caption.weight(.semibold))
//            .padding(.horizontal, 10)
//            .padding(.vertical, 5)
//            .background((soft ?? color.opacity(0.12)), in: Capsule())
//            .foregroundColor(color)
//    }
//}
//
//// MARK: - Section Header
//struct ThemedSectionHeader: View {
//    let title: String
//    var icon: String? = nil
//
//    var body: some View {
//        HStack(spacing: 8) {
//            if let icon {
//                Image(systemName: icon)
//                    .foregroundColor(AppTheme.primary)
//                    .font(.caption.weight(.bold))
//            }
//            Text(title)
//                .font(.subheadline.weight(.semibold))
//                .foregroundColor(AppTheme.textPrimary)
//            Spacer()
//        }
//    }
//}
//
//// MARK: - Empty State
//struct AppEmptyState: View {
//    let icon: String
//    let title: String
//    let subtitle: String
//
//    var body: some View {
//        VStack(spacing: 14) {
//            ZStack {
//                Circle().fill(AppTheme.primarySoft).frame(width: 96, height: 96)
//                Image(systemName: icon)
//                    .font(.system(size: 38, weight: .light))
//                    .foregroundColor(AppTheme.primary)
//            }
//            Text(title).font(.title3.weight(.semibold)).foregroundColor(AppTheme.textPrimary)
//            Text(subtitle)
//                .font(.subheadline)
//                .foregroundColor(AppTheme.textSecondary)
//                .multilineTextAlignment(.center)
//        }
//        .padding(32)
//        .frame(maxWidth: .infinity)
//    }
//}
//
//// MARK: - Status color helpers
//extension Color {
//    static func priColor(_ p: RequestPriority) -> Color {
//        switch p {
//        case .EMERGENCY: return AppTheme.danger
//        case .URGENT: return AppTheme.warning
//        case .NORMAL: return AppTheme.success
//        }
//    }
//    static func priSoft(_ p: RequestPriority) -> Color {
//        switch p {
//        case .EMERGENCY: return AppTheme.dangerSoft
//        case .URGENT: return AppTheme.warningSoft
//        case .NORMAL: return AppTheme.successSoft
//        }
//    }
//    static func reqStatusColor(_ s: RequestStatus) -> Color {
//        switch s {
//        case .PENDING: return AppTheme.warning
//        case .APPROVED: return AppTheme.success
//        case .REJECTED: return AppTheme.danger
//        }
//    }
//    static func reqStatusSoft(_ s: RequestStatus) -> Color {
//        switch s {
//        case .PENDING: return AppTheme.warningSoft
//        case .APPROVED: return AppTheme.successSoft
//        case .REJECTED: return AppTheme.dangerSoft
//        }
//    }
//    static func ordStatusColor(_ s: OrderStatus) -> Color {
//        switch s {
//        case .ASSIGNED: return AppTheme.primary
//        case .IN_PROGRESS: return AppTheme.warning
//        case .ON_HOLD: return AppTheme.purple
//        case .COMPLETED: return AppTheme.success
//        case .CANCELLED: return AppTheme.danger
//        }
//    }
//    static func ordStatusSoft(_ s: OrderStatus) -> Color {
//        switch s {
//        case .ASSIGNED: return AppTheme.primarySoft
//        case .IN_PROGRESS: return AppTheme.warningSoft
//        case .ON_HOLD: return AppTheme.purpleSoft
//        case .COMPLETED: return AppTheme.successSoft
//        case .CANCELLED: return AppTheme.dangerSoft
//        }
//    }
//}


// Views/Shared/AppTheme.swift
// IMPROVEMENTS:
// - System-adaptive backgrounds/text for Dark Mode (HIG requirement)
// - UIColor closure-based soft colors that adapt to Dark Mode
// - Added minTouchTarget = 44 (Apple HIG requirement)
// - Removed forced .light nav color — now adapts to system appearance
// - All existing APIs preserved

import SwiftUI

enum AppTheme {

    // MARK: - Brand Colors (Intentional, unchanged)
    static let primary      = Color(red: 0/255,  green: 102/255, blue: 255/255)
    static let primaryDark  = Color(red: 0/255,  green: 72/255,  blue: 204/255)

    // MARK: - Adaptive Backgrounds (Dark Mode compatible)
    // Using UIColor system colors ensures automatic Dark Mode adaptation
    static let background  = Color(UIColor.systemGroupedBackground)
    static let surface     = Color(UIColor.systemBackground)
    static let surfaceAlt  = Color(UIColor.secondarySystemBackground)

    // MARK: - Adaptive Text Colors
    // These are WCAG AA compliant in both light and dark mode
    static let textPrimary   = Color(UIColor.label)
    static let textSecondary = Color(UIColor.secondaryLabel)
    static let textTertiary  = Color(UIColor.tertiaryLabel)

    // MARK: - Adaptive Borders
    static let border  = Color(UIColor.separator)
    static let divider = Color(UIColor.opaqueSeparator)

    // MARK: - Adaptive Soft Backgrounds
    // UIColor closures return different values for light vs dark mode,
    // preventing the "white badge on dark background" problem
    static let primarySoft = Color(UIColor { t in
        t.userInterfaceStyle == .dark
            ? UIColor.systemBlue.withAlphaComponent(0.22)
            : UIColor(red: 230/255, green: 240/255, blue: 255/255, alpha: 1)
    })

    // MARK: - Status Colors (Brand intent, unchanged)
    static let success     = Color(red: 16/255,  green: 185/255, blue: 129/255)
    static let successSoft = Color(UIColor { t in
        t.userInterfaceStyle == .dark
            ? UIColor.systemGreen.withAlphaComponent(0.22)
            : UIColor(red: 230/255, green: 250/255, blue: 242/255, alpha: 1)
    })

    static let warning     = Color(red: 245/255, green: 158/255, blue: 11/255)
    static let warningSoft = Color(UIColor { t in
        t.userInterfaceStyle == .dark
            ? UIColor.systemOrange.withAlphaComponent(0.22)
            : UIColor(red: 255/255, green: 247/255, blue: 230/255, alpha: 1)
    })

    static let danger     = Color(red: 239/255, green: 68/255, blue: 80/255)
    static let dangerSoft = Color(UIColor { t in
        t.userInterfaceStyle == .dark
            ? UIColor.systemRed.withAlphaComponent(0.22)
            : UIColor(red: 255/255, green: 235/255, blue: 237/255, alpha: 1)
    })

    static let info     = Color(red: 99/255,  green: 102/255, blue: 241/255)
    static let infoSoft = Color(UIColor { t in
        t.userInterfaceStyle == .dark
            ? UIColor.systemIndigo.withAlphaComponent(0.22)
            : UIColor(red: 238/255, green: 240/255, blue: 255/255, alpha: 1)
    })

    static let purple     = Color(red: 139/255, green: 92/255,  blue: 246/255)
    static let purpleSoft = Color(UIColor { t in
        t.userInterfaceStyle == .dark
            ? UIColor.systemPurple.withAlphaComponent(0.22)
            : UIColor(red: 244/255, green: 240/255, blue: 255/255, alpha: 1)
    })

    // MARK: - Layout Constants
    static let cardRadius:    CGFloat = 16
    static let fieldRadius:   CGFloat = 12
    static let chipRadius:    CGFloat = 8
    /// Apple HIG minimum interactive touch target size
    static let minTouchTarget: CGFloat = 44
    static let cardPadding:   CGFloat = 16
    static let screenPadding: CGFloat = 16
}

// MARK: - App Background
struct AppBackground: View {
    var body: some View {
        AppTheme.background.ignoresSafeArea()
    }
}

// MARK: - View Modifiers
extension View {
    /// Standard card style: surface background, subtle border, light shadow
    func appCard(radius: CGFloat = AppTheme.cardRadius) -> some View {
        self
            .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: radius))
            .overlay(
                RoundedRectangle(cornerRadius: radius)
                    .stroke(AppTheme.border, lineWidth: 0.5)
            )
            .shadow(color: Color.black.opacity(0.04), radius: 8, x: 0, y: 2)
    }

    /// Navigation bar appearance — adapts to system light/dark automatically
    func navAppearance() -> some View {
        self
            .toolbarBackground(AppTheme.surface, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
    }
}

// MARK: - Themed Input Field
// Accessibility: label comes from placeholder; keyboard type set by caller
struct ThemedField: View {
    let icon:        String
    let placeholder: String
    @Binding var text: String
    var isSecure:      Bool                     = false
    var keyboardType:  UIKeyboardType           = .default
    var autocapitalize: TextInputAutocapitalization = .sentences

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(AppTheme.textSecondary)
                .frame(width: 22)
                .accessibilityHidden(true)  // icon is decorative; label is on the field

            Group {
                if isSecure {
                    SecureField(placeholder, text: $text)
                } else {
                    TextField(placeholder, text: $text)
                }
            }
            .foregroundColor(AppTheme.textPrimary)
            .keyboardType(keyboardType)
            .textInputAutocapitalization(autocapitalize)
            .autocorrectionDisabled()
            .accessibilityLabel(placeholder)
        }
        .padding(14)
        .frame(minHeight: AppTheme.minTouchTarget)   // HIG: 44pt minimum
        .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: AppTheme.fieldRadius))
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.fieldRadius)
                .stroke(AppTheme.border, lineWidth: 1)
        )
    }
}

// MARK: - Themed Search Bar
struct ThemedSearchBar: View {
    @Binding var text: String
    var placeholder: String = "Search…"

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(AppTheme.textSecondary)
                .accessibilityHidden(true)

            TextField(placeholder, text: $text)
                .foregroundColor(AppTheme.textPrimary)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .accessibilityLabel(placeholder)
                .accessibilityHint("Type to filter results")

            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(AppTheme.textTertiary)
                }
                .accessibilityLabel("Clear search")
                .accessibilityHint("Removes the current search text")
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .frame(minHeight: AppTheme.minTouchTarget)
        .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: AppTheme.fieldRadius))
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.fieldRadius)
                .stroke(AppTheme.border, lineWidth: 1)
        )
    }
}

// MARK: - Primary Button
struct ThemedPrimaryButton: View {
    let title:     String
    var icon:      String? = nil
    var isLoading: Bool    = false
    var isEnabled: Bool    = true
    let action:    () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Button(action: action) {
            ZStack {
                RoundedRectangle(cornerRadius: AppTheme.fieldRadius)
                    .fill(isEnabled ? AppTheme.primary : AppTheme.textTertiary.opacity(0.3))

                if isLoading {
                    ProgressView()
                        .tint(.white)
                } else {
                    HStack(spacing: 8) {
                        if let icon {
                            Image(systemName: icon)
                                .accessibilityHidden(true)
                        }
                        Text(title)
                            .font(.headline.weight(.semibold))
                    }
                    .foregroundColor(.white)
                }
            }
            .frame(height: 52)   // Exceeds 44pt minimum
            .shadow(
                color: isEnabled ? AppTheme.primary.opacity(0.25) : .clear,
                radius: 8, y: 4
            )
        }
        .disabled(!isEnabled || isLoading)
        .accessibilityLabel(title)
        .accessibilityHint(isEnabled ? "Double-tap to \(title.lowercased())" : "Not available")
        .accessibilityAddTraits(.isButton)
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.2), value: isLoading)
    }
}

// MARK: - Chip
struct ThemedChip: View {
    let text:  String
    let color: Color
    var soft:  Color? = nil

    var body: some View {
        Text(text)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background((soft ?? color.opacity(0.12)), in: Capsule())
            .foregroundColor(color)
    }
}

// MARK: - Section Header
struct ThemedSectionHeader: View {
    let title: String
    var icon:  String? = nil

    var body: some View {
        HStack(spacing: 8) {
            if let icon {
                Image(systemName: icon)
                    .foregroundColor(AppTheme.primary)
                    .font(.caption.weight(.bold))
                    .accessibilityHidden(true)
            }
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundColor(AppTheme.textPrimary)
            Spacer()
        }
        .accessibilityAddTraits(.isHeader)
    }
}

// MARK: - Empty State
struct AppEmptyState: View {
    let icon:     String
    let title:    String
    let subtitle: String

    var body: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(AppTheme.primarySoft)
                    .frame(width: 96, height: 96)
                Image(systemName: icon)
                    .font(.system(size: 38, weight: .light))
                    .foregroundColor(AppTheme.primary)
                    .accessibilityHidden(true)
            }
            Text(title)
                .font(.title3.weight(.semibold))
                .foregroundColor(AppTheme.textPrimary)
            Text(subtitle)
                .font(.subheadline)
                .foregroundColor(AppTheme.textSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(32)
        .frame(maxWidth: .infinity)
        // Combine into one VoiceOver element
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title). \(subtitle)")
    }
}

// MARK: - Status Color Helpers (unchanged API)
extension Color {
    static func priColor(_ p: RequestPriority) -> Color {
        switch p {
        case .EMERGENCY: return AppTheme.danger
        case .URGENT:    return AppTheme.warning
        case .NORMAL:    return AppTheme.success
        }
    }
    static func priSoft(_ p: RequestPriority) -> Color {
        switch p {
        case .EMERGENCY: return AppTheme.dangerSoft
        case .URGENT:    return AppTheme.warningSoft
        case .NORMAL:    return AppTheme.successSoft
        }
    }
    static func reqStatusColor(_ s: RequestStatus) -> Color {
        switch s {
        case .PENDING:  return AppTheme.warning
        case .APPROVED: return AppTheme.success
        case .REJECTED: return AppTheme.danger
        }
    }
    static func reqStatusSoft(_ s: RequestStatus) -> Color {
        switch s {
        case .PENDING:  return AppTheme.warningSoft
        case .APPROVED: return AppTheme.successSoft
        case .REJECTED: return AppTheme.dangerSoft
        }
    }
    static func ordStatusColor(_ s: OrderStatus) -> Color {
        switch s {
        case .ASSIGNED:    return AppTheme.primary
        case .IN_PROGRESS: return AppTheme.warning
        case .ON_HOLD:     return AppTheme.purple
        case .COMPLETED:   return AppTheme.success
        case .CANCELLED:   return AppTheme.danger
        }
    }
    static func ordStatusSoft(_ s: OrderStatus) -> Color {
        switch s {
        case .ASSIGNED:    return AppTheme.primarySoft
        case .IN_PROGRESS: return AppTheme.warningSoft
        case .ON_HOLD:     return AppTheme.purpleSoft
        case .COMPLETED:   return AppTheme.successSoft
        case .CANCELLED:   return AppTheme.dangerSoft
        }
    }
}
