//////
//////  AppTheme.swift
//////  CAFMField
//////
//////  Created by maheeshi on 2026-04-15.
//////
////
//////
//////  AppTheme.swift
//////  CAFMField
//////
//////  Dark navy + teal premium theme matching LoginView.
//////
////
////import SwiftUI
////
////enum AppTheme {
////    // MARK: - Colors
////    static let bgTop = Color(red: 10/255, green: 35/255, blue: 66/255)
////    static let bgBottom = Color(red: 15/255, green: 55/255, blue: 95/255)
////
////    static let accent = Color.teal
////    static let accentMuted = Color.teal.opacity(0.15)
////
////    static let surface = Color.white.opacity(0.08)
////    static let surfaceElevated = Color.white.opacity(0.12)
////    static let surfaceStrong = Color.white.opacity(0.16)
////
////    static let textPrimary = Color.white
////    static let textSecondary = Color.white.opacity(0.7)
////    static let textTertiary = Color.white.opacity(0.5)
////    static let divider = Color.white.opacity(0.1)
////
////    static let success = Color(red: 80/255, green: 220/255, blue: 160/255)
////    static let warning = Color.orange
////    static let danger = Color(red: 255/255, green: 100/255, blue: 110/255)
////
////    // MARK: - Radii / Spacing
////    static let cardRadius: CGFloat = 16
////    static let fieldRadius: CGFloat = 12
////    static let chipRadius: CGFloat = 10
////}
////
////// MARK: - Gradient Background
////struct AppBackground: View {
////    var body: some View {
////        LinearGradient(
////            colors: [AppTheme.bgTop, AppTheme.bgBottom],
////            startPoint: .top,
////            endPoint: .bottom
////        )
////        .ignoresSafeArea()
////    }
////}
////
////// MARK: - View Modifiers
////struct DarkScreen: ViewModifier {
////    func body(content: Content) -> some View {
////        ZStack {
////            AppBackground()
////            content
////        }
////        .preferredColorScheme(.dark)
////        .tint(AppTheme.accent)
////        .toolbarBackground(AppTheme.bgTop, for: .navigationBar)
////        .toolbarBackground(.visible, for: .navigationBar)
////        .toolbarColorScheme(.dark, for: .navigationBar)
////    }
////}
////
////extension View {
////    func darkScreen() -> some View { modifier(DarkScreen()) }
////
////    func glassCard(radius: CGFloat = AppTheme.cardRadius) -> some View {
////        self
////            .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: radius))
////            .overlay(
////                RoundedRectangle(cornerRadius: radius)
////                    .stroke(AppTheme.divider, lineWidth: 0.5)
////            )
////    }
////
////    /// Makes List/Form transparent so gradient shows through
////    func transparentList() -> some View {
////        self
////            .scrollContentBackground(.hidden)
////            .background(Color.clear)
////    }
////}
////
////// MARK: - Themed Components
////
////struct ThemedField: View {
////    let icon: String
////    let placeholder: String
////    @Binding var text: String
////    var isSecure: Bool = false
////    var keyboardType: UIKeyboardType = .default
////    var autocapitalize: TextInputAutocapitalization = .sentences
////
////    var body: some View {
////        HStack(spacing: 12) {
////            Image(systemName: icon)
////                .foregroundColor(AppTheme.textSecondary)
////                .frame(width: 22)
////            Group {
////                if isSecure {
////                    SecureField("", text: $text, prompt: Text(placeholder).foregroundColor(AppTheme.textTertiary))
////                } else {
////                    TextField("", text: $text, prompt: Text(placeholder).foregroundColor(AppTheme.textTertiary))
////                }
////            }
////            .foregroundColor(.white)
////            .keyboardType(keyboardType)
////            .textInputAutocapitalization(autocapitalize)
////            .autocorrectionDisabled()
////        }
////        .padding(14)
////        .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: AppTheme.fieldRadius))
////    }
////}
////
////struct ThemedSearchBar: View {
////    @Binding var text: String
////    var placeholder: String = "Search…"
////
////    var body: some View {
////        HStack(spacing: 10) {
////            Image(systemName: "magnifyingglass")
////                .foregroundColor(AppTheme.textSecondary)
////            TextField("", text: $text,
////                      prompt: Text(placeholder).foregroundColor(AppTheme.textTertiary))
////                .foregroundColor(.white)
////                .textInputAutocapitalization(.never)
////                .autocorrectionDisabled()
////            if !text.isEmpty {
////                Button { text = "" } label: {
////                    Image(systemName: "xmark.circle.fill")
////                        .foregroundColor(AppTheme.textSecondary)
////                }
////            }
////        }
////        .padding(.horizontal, 14)
////        .padding(.vertical, 12)
////        .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: AppTheme.fieldRadius))
////    }
////}
////
////struct ThemedPrimaryButton: View {
////    let title: String
////    var icon: String? = nil
////    var isLoading: Bool = false
////    var isEnabled: Bool = true
////    let action: () -> Void
////
////    var body: some View {
////        Button(action: action) {
////            ZStack {
////                RoundedRectangle(cornerRadius: AppTheme.fieldRadius)
////                    .fill(AppTheme.accent)
////                if isLoading {
////                    ProgressView().tint(.white)
////                } else {
////                    HStack(spacing: 8) {
////                        if let icon { Image(systemName: icon) }
////                        Text(title).font(.headline.weight(.semibold))
////                    }
////                    .foregroundColor(.white)
////                }
////            }
////            .frame(height: 50)
////        }
////        .disabled(!isEnabled || isLoading)
////        .opacity((!isEnabled || isLoading) ? 0.6 : 1)
////    }
////}
////
////struct ThemedSecondaryButton: View {
////    let title: String
////    var icon: String? = nil
////    let action: () -> Void
////
////    var body: some View {
////        Button(action: action) {
////            HStack(spacing: 8) {
////                if let icon { Image(systemName: icon) }
////                Text(title).font(.headline.weight(.semibold))
////            }
////            .foregroundColor(.white)
////            .frame(maxWidth: .infinity)
////            .frame(height: 50)
////            .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: AppTheme.fieldRadius))
////            .overlay(
////                RoundedRectangle(cornerRadius: AppTheme.fieldRadius)
////                    .stroke(AppTheme.divider, lineWidth: 1)
////            )
////        }
////    }
////}
////
////struct ThemedChip: View {
////    let text: String
////    let color: Color
////    var body: some View {
////        Text(text)
////            .font(.caption.weight(.semibold))
////            .padding(.horizontal, 10)
////            .padding(.vertical, 5)
////            .background(color.opacity(0.18), in: Capsule())
////            .foregroundColor(color)
////            .overlay(Capsule().stroke(color.opacity(0.4), lineWidth: 0.5))
////    }
////}
////
////struct ThemedSectionHeader: View {
////    let title: String
////    var icon: String? = nil
////    var body: some View {
////        HStack(spacing: 8) {
////            if let icon {
////                Image(systemName: icon)
////                    .foregroundColor(AppTheme.accent)
////                    .font(.caption.weight(.bold))
////            }
////            Text(title)
////                .font(.subheadline.weight(.semibold))
////                .foregroundColor(.white)
////            Spacer()
////        }
////    }
////}
////
////struct DarkEmptyState: View {
////    let icon: String
////    let title: String
////    let subtitle: String
////    var body: some View {
////        VStack(spacing: 14) {
////            ZStack {
////                Circle().fill(AppTheme.accentMuted).frame(width: 100, height: 100)
////                Image(systemName: icon)
////                    .font(.system(size: 40, weight: .light))
////                    .foregroundColor(AppTheme.accent)
////            }
////            Text(title).font(.title3.weight(.semibold)).foregroundColor(.white)
////            Text(subtitle)
////                .font(.subheadline)
////                .foregroundColor(AppTheme.textSecondary)
////                .multilineTextAlignment(.center)
////        }
////        .padding(32)
////        .frame(maxWidth: .infinity)
////    }
////}
////
////// MARK: - Status color helpers tuned for dark theme
////extension Color {
////    static func darkPriorityColor(_ p: RequestPriority) -> Color {
////        switch p {
////        case .EMERGENCY: return AppTheme.danger
////        case .URGENT: return .orange
////        case .NORMAL: return AppTheme.success
////        }
////    }
////    static func darkRequestStatusColor(_ s: RequestStatus) -> Color {
////        switch s {
////        case .PENDING: return .orange
////        case .APPROVED: return AppTheme.success
////        case .REJECTED: return AppTheme.danger
////        }
////    }
////    static func darkOrderStatusColor(_ s: OrderStatus) -> Color {
////        switch s {
////        case .ASSIGNED: return AppTheme.accent
////        case .IN_PROGRESS: return .orange
////        case .ON_HOLD: return .purple
////        case .COMPLETED: return AppTheme.success
////        case .CANCELLED: return AppTheme.danger
////        }
////    }
////}
////
////
////  
//
//
//
import SwiftUI

enum AppTheme {
    // MARK: - Brand Colors
    static let primary = Color(red: 0/255, green: 102/255, blue: 255/255)      // #0066FF
    static let primaryDark = Color(red: 0/255, green: 82/255, blue: 204/255)
    static let primarySoft = Color(red: 230/255, green: 240/255, blue: 255/255) // #E6F0FF

    // Backgrounds
    static let background = Color(red: 247/255, green: 248/255, blue: 250/255)  // #F7F8FA
    static let surface = Color.white
    static let surfaceAlt = Color(red: 250/255, green: 251/255, blue: 252/255)

    // Text
    static let textPrimary = Color(red: 18/255, green: 22/255, blue: 32/255)    // near-black
    static let textSecondary = Color(red: 90/255, green: 100/255, blue: 115/255)
    static let textTertiary = Color(red: 145/255, green: 155/255, blue: 170/255)

    // Borders / Dividers
    static let border = Color(red: 230/255, green: 234/255, blue: 240/255)
    static let divider = Color(red: 240/255, green: 243/255, blue: 247/255)

    // Status accents
    static let success = Color(red: 16/255, green: 185/255, blue: 129/255)      // emerald
    static let successSoft = Color(red: 230/255, green: 250/255, blue: 242/255)
    static let warning = Color(red: 245/255, green: 158/255, blue: 11/255)      // amber
    static let warningSoft = Color(red: 255/255, green: 247/255, blue: 230/255)
    static let danger = Color(red: 239/255, green: 68/255, blue: 80/255)        // coral red
    static let dangerSoft = Color(red: 255/255, green: 235/255, blue: 237/255)
    static let info = Color(red: 99/255, green: 102/255, blue: 241/255)         // indigo
    static let infoSoft = Color(red: 238/255, green: 240/255, blue: 255/255)
    static let purple = Color(red: 139/255, green: 92/255, blue: 246/255)
    static let purpleSoft = Color(red: 244/255, green: 240/255, blue: 255/255)

    // Geometry
    static let cardRadius: CGFloat = 16
    static let fieldRadius: CGFloat = 12
    static let chipRadius: CGFloat = 8
}

// MARK: - Background View
struct AppBackground: View {
    var body: some View {
        AppTheme.background.ignoresSafeArea()
    }
}

// MARK: - View Modifiers
extension View {
    func appCard(radius: CGFloat = AppTheme.cardRadius) -> some View {
        self
            .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: radius))
            .overlay(
                RoundedRectangle(cornerRadius: radius)
                    .stroke(AppTheme.border, lineWidth: 0.5)
            )
            .shadow(color: Color.black.opacity(0.04), radius: 8, x: 0, y: 2)
    }

    func navAppearance() -> some View {
        self
            .toolbarBackground(AppTheme.surface, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.light, for: .navigationBar)
    }
}

// MARK: - Themed Field
struct ThemedField: View {
    let icon: String
    let placeholder: String
    @Binding var text: String
    var isSecure: Bool = false
    var keyboardType: UIKeyboardType = .default
    var autocapitalize: TextInputAutocapitalization = .sentences

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(AppTheme.textSecondary)
                .frame(width: 22)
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
        }
        .padding(14)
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
            TextField(placeholder, text: $text)
                .foregroundColor(AppTheme.textPrimary)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
            if !text.isEmpty {
                Button { text = "" } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(AppTheme.textTertiary)
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: AppTheme.fieldRadius))
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.fieldRadius)
                .stroke(AppTheme.border, lineWidth: 1)
        )
    }
}

// MARK: - Primary Button
struct ThemedPrimaryButton: View {
    let title: String
    var icon: String? = nil
    var isLoading: Bool = false
    var isEnabled: Bool = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                RoundedRectangle(cornerRadius: AppTheme.fieldRadius)
                    .fill(isEnabled ? AppTheme.primary : AppTheme.textTertiary.opacity(0.3))
                if isLoading {
                    ProgressView().tint(.white)
                } else {
                    HStack(spacing: 8) {
                        if let icon { Image(systemName: icon) }
                        Text(title).font(.headline.weight(.semibold))
                    }
                    .foregroundColor(.white)
                }
            }
            .frame(height: 52)
            .shadow(color: isEnabled ? AppTheme.primary.opacity(0.25) : .clear, radius: 8, y: 4)
        }
        .disabled(!isEnabled || isLoading)
    }
}

// MARK: - Themed Chip
struct ThemedChip: View {
    let text: String
    let color: Color
    var soft: Color? = nil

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
    var icon: String? = nil

    var body: some View {
        HStack(spacing: 8) {
            if let icon {
                Image(systemName: icon)
                    .foregroundColor(AppTheme.primary)
                    .font(.caption.weight(.bold))
            }
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundColor(AppTheme.textPrimary)
            Spacer()
        }
    }
}

// MARK: - Empty State
struct AppEmptyState: View {
    let icon: String
    let title: String
    let subtitle: String

    var body: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle().fill(AppTheme.primarySoft).frame(width: 96, height: 96)
                Image(systemName: icon)
                    .font(.system(size: 38, weight: .light))
                    .foregroundColor(AppTheme.primary)
            }
            Text(title).font(.title3.weight(.semibold)).foregroundColor(AppTheme.textPrimary)
            Text(subtitle)
                .font(.subheadline)
                .foregroundColor(AppTheme.textSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(32)
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Status color helpers
extension Color {
    static func priColor(_ p: RequestPriority) -> Color {
        switch p {
        case .EMERGENCY: return AppTheme.danger
        case .URGENT: return AppTheme.warning
        case .NORMAL: return AppTheme.success
        }
    }
    static func priSoft(_ p: RequestPriority) -> Color {
        switch p {
        case .EMERGENCY: return AppTheme.dangerSoft
        case .URGENT: return AppTheme.warningSoft
        case .NORMAL: return AppTheme.successSoft
        }
    }
    static func reqStatusColor(_ s: RequestStatus) -> Color {
        switch s {
        case .PENDING: return AppTheme.warning
        case .APPROVED: return AppTheme.success
        case .REJECTED: return AppTheme.danger
        }
    }
    static func reqStatusSoft(_ s: RequestStatus) -> Color {
        switch s {
        case .PENDING: return AppTheme.warningSoft
        case .APPROVED: return AppTheme.successSoft
        case .REJECTED: return AppTheme.dangerSoft
        }
    }
    static func ordStatusColor(_ s: OrderStatus) -> Color {
        switch s {
        case .ASSIGNED: return AppTheme.primary
        case .IN_PROGRESS: return AppTheme.warning
        case .ON_HOLD: return AppTheme.purple
        case .COMPLETED: return AppTheme.success
        case .CANCELLED: return AppTheme.danger
        }
    }
    static func ordStatusSoft(_ s: OrderStatus) -> Color {
        switch s {
        case .ASSIGNED: return AppTheme.primarySoft
        case .IN_PROGRESS: return AppTheme.warningSoft
        case .ON_HOLD: return AppTheme.purpleSoft
        case .COMPLETED: return AppTheme.successSoft
        case .CANCELLED: return AppTheme.dangerSoft
        }
    }
}
