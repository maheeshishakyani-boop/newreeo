////////
////////  TechnicianSettingsView.swift
////////  CAFMField
////////
////////  Created by maheeshi on 18/01/1405 AP.
////////
//////
////////
////////  TechnicianSettingsView.swift
////////  CAFMField
////////
////////  Location: Views/Technician/TechnicianSettingsView.swift
////////
//////
//////import SwiftUI
//////
//////struct TechnicianSettingsView: View {
//////    @EnvironmentObject var authVM: AuthViewModel
//////    @State private var showProfile = false
//////    @State private var showEditProfile = false
//////    @State private var showSignOutConfirm = false
//////    @State private var showAbout = false
//////    @State private var notificationsEnabled = true
//////
//////    private var user: AppUser? { authVM.currentUser }
//////
//////    var body: some View {
//////        List {
//////            // ── Profile Section ──
//////            Section {
//////                HStack(spacing: 14) {
//////                    ZStack {
//////                        Circle()
//////                            .fill(
//////                                LinearGradient(
//////                                    colors: [.blue, .blue.opacity(0.7)],
//////                                    startPoint: .topLeading, endPoint: .bottomTrailing
//////                                )
//////                            )
//////                            .frame(width: 60, height: 60)
//////                        Text(initials)
//////                            .font(.title3.bold())
//////                            .foregroundStyle(.white)
//////                    }
//////
//////                    VStack(alignment: .leading, spacing: 4) {
//////                        Text(user?.fullName ?? "Technician")
//////                            .font(.headline)
//////                        Text(user?.email ?? "")
//////                            .font(.caption)
//////                            .foregroundStyle(.secondary)
//////                        if let spec = user?.specialization {
//////                            Text(spec)
//////                                .font(.caption2.weight(.medium))
//////                                .padding(.horizontal, 8)
//////                                .padding(.vertical, 2)
//////                                .background(Color.blue.opacity(0.1), in: Capsule())
//////                                .foregroundStyle(.blue)
//////                        }
//////                    }
//////
//////                    Spacer()
//////
//////                    Image(systemName: "chevron.right")
//////                        .font(.caption.weight(.semibold))
//////                        .foregroundStyle(.tertiary)
//////                }
//////                .padding(.vertical, 6)
//////                .contentShape(Rectangle())
//////                .onTapGesture { showProfile = true }
//////            }
//////
//////            // ── Account ──
//////            Section("Account") {
//////                Button {
//////                    showEditProfile = true
//////                } label: {
//////                    Label("Edit Profile", systemImage: "person.crop.circle")
//////                        .foregroundStyle(.primary)
//////                }
//////
//////                HStack {
//////                    Label("Role", systemImage: "person.text.rectangle")
//////                    Spacer()
//////                    Text(user?.role.rawValue.capitalized ?? "—")
//////                        .foregroundStyle(.secondary)
//////                }
//////
//////                HStack {
//////                    Label("Phone", systemImage: "phone")
//////                    Spacer()
//////                    Text(user?.phone ?? "—")
//////                        .foregroundStyle(.secondary)
//////                }
//////            }
//////
//////            // ── Preferences ──
//////            Section("Preferences") {
//////                Toggle(isOn: $notificationsEnabled) {
//////                    Label("Push Notifications", systemImage: "bell.badge")
//////                }
//////                .tint(.blue)
//////
//////                HStack {
//////                    Label("Offline Mode", systemImage: "wifi.slash")
//////                    Spacer()
//////                    Text(NetworkMonitor.shared.isConnected ? "Online" : "Offline")
//////                        .font(.subheadline)
//////                        .foregroundStyle(NetworkMonitor.shared.isConnected ? .green : .orange)
//////                }
//////            }
//////
//////            // ── Data ──
//////            Section("Data & Cache") {
//////                Button {
//////                    CoreDataService.shared.clearAllCache()
//////                    UINotificationFeedbackGenerator().notificationOccurred(.success)
//////                } label: {
//////                    Label("Clear Offline Cache", systemImage: "trash.circle")
//////                        .foregroundStyle(.primary)
//////                }
//////
//////                HStack {
//////                    Label("Pending Syncs", systemImage: "arrow.triangle.2.circlepath")
//////                    Spacer()
//////                    let pending = CoreDataService.shared.getPendingUpdates().count
//////                    Text("\(pending)")
//////                        .font(.subheadline)
//////                        .foregroundStyle(pending > 0 ? .orange : .secondary)
//////                }
//////            }
//////
//////            // ── About ──
//////            Section("About") {
//////                HStack {
//////                    Label("Version", systemImage: "info.circle")
//////                    Spacer()
//////                    Text("1.0.0")
//////                        .foregroundStyle(.secondary)
//////                }
//////
//////                HStack {
//////                    Label("App", systemImage: "wrench.and.screwdriver")
//////                    Spacer()
//////                    Text("CAFM Field")
//////                        .foregroundStyle(.secondary)
//////                }
//////            }
//////
//////            // ── Sign Out ──
//////            Section {
//////                Button(role: .destructive) {
//////                    showSignOutConfirm = true
//////                } label: {
//////                    HStack {
//////                        Spacer()
//////                        Label("Sign Out", systemImage: "rectangle.portrait.and.arrow.right")
//////                            .font(.body.weight(.medium))
//////                        Spacer()
//////                    }
//////                }
//////            }
//////        }
//////        .navigationTitle("Settings")
//////        .sheet(isPresented: $showProfile) {
//////            UserProfileView().environmentObject(authVM)
//////        }
//////        .sheet(isPresented: $showEditProfile) {
//////            EditProfileView().environmentObject(authVM)
//////        }
//////        .confirmationDialog(
//////            "Are you sure you want to sign out?",
//////            isPresented: $showSignOutConfirm,
//////            titleVisibility: .visible
//////        ) {
//////            Button("Sign Out", role: .destructive) {
//////                authVM.signOut()
//////            }
//////            Button("Cancel", role: .cancel) {}
//////        }
//////    }
//////
//////    private var initials: String {
//////        let f = user?.firstName.prefix(1) ?? ""
//////        let l = user?.lastName.prefix(1) ?? ""
//////        return "\(f)\(l)".uppercased()
//////    }
//////}
////
////import SwiftUI
////
////struct TechnicianSettingsView: View {
////    @EnvironmentObject var authVM: AuthViewModel
////    @State private var showProfile = false
////    @State private var showEditProfile = false
////    @State private var showSignOutConfirm = false
////    @State private var notificationsEnabled = true
////
////    private var user: AppUser? { authVM.currentUser }
////
////    var body: some View {
////        List {
////            // ── Profile Header ──
////            Section {
////                HStack(spacing: 14) {
////                    ZStack {
////                        Circle()
////                            .fill(LinearGradient(colors: [.blue, .blue.opacity(0.7)], startPoint: .topLeading, endPoint: .bottomTrailing))
////                            .frame(width: 60, height: 60)
////                        Text(initials).font(.title3.bold()).foregroundStyle(.white)
////                    }
////                    VStack(alignment: .leading, spacing: 4) {
////                        Text(user?.fullName ?? "Technician").font(.headline)
////                        Text(user?.email ?? "").font(.caption).foregroundStyle(.secondary)
////                        if let spec = user?.specialization {
////                            Text(spec)
////                                .font(.caption2.weight(.medium))
////                                .padding(.horizontal, 8).padding(.vertical, 2)
////                                .background(Color.blue.opacity(0.1), in: Capsule())
////                                .foregroundStyle(.blue)
////                        }
////                    }
////                    Spacer()
////                    Image(systemName: "chevron.right").font(.caption.weight(.semibold)).foregroundStyle(.tertiary)
////                }
////                .padding(.vertical, 6)
////                .contentShape(Rectangle())
////                .onTapGesture { showProfile = true }
////            }
////
////            // ── Account ──
////            Section("Account") {
////                Button { showEditProfile = true } label: {
////                    Label("Edit Profile", systemImage: "person.crop.circle").foregroundStyle(.primary)
////                }
////                HStack {
////                    Label("Role", systemImage: "person.text.rectangle")
////                    Spacer()
////                    Text(user?.role.rawValue.capitalized ?? "—").foregroundStyle(.secondary)
////                }
////                HStack {
////                    Label("Phone", systemImage: "phone")
////                    Spacer()
////                    Text(user?.phone ?? "—").foregroundStyle(.secondary)
////                }
////            }
////
////            // ── Preferences ──
////            Section("Preferences") {
////                Toggle(isOn: $notificationsEnabled) {
////                    Label("Push Notifications", systemImage: "bell.badge")
////                }
////                .tint(.blue)
////                HStack {
////                    Label("Offline Mode", systemImage: "wifi.slash")
////                    Spacer()
////                    Text(NetworkMonitor.shared.isConnected ? "Online" : "Offline")
////                        .font(.subheadline)
////                        .foregroundStyle(NetworkMonitor.shared.isConnected ? .green : .orange)
////                }
////            }
////
////            // ── Data ──
////            Section("Data & Cache") {
////                Button {
////                    CoreDataService.shared.clearAllCache()
////                    UINotificationFeedbackGenerator().notificationOccurred(.success)
////                } label: {
////                    Label("Clear Offline Cache", systemImage: "trash.circle").foregroundStyle(.primary)
////                }
////                HStack {
////                    Label("Pending Syncs", systemImage: "arrow.triangle.2.circlepath")
////                    Spacer()
////                    let pending = CoreDataService.shared.getPendingUpdates().count
////                    Text("\(pending)")
////                        .font(.subheadline)
////                        .foregroundStyle(pending > 0 ? .orange : .secondary)
////                }
////            }
////
////            // ── About ──
////            Section("About") {
////                HStack {
////                    Label("Version", systemImage: "info.circle")
////                    Spacer()
////                    Text("1.0.0").foregroundStyle(.secondary)
////                }
////                HStack {
////                    Label("App", systemImage: "wrench.and.screwdriver")
////                    Spacer()
////                    Text("CAFM Field").foregroundStyle(.secondary)
////                }
////            }
////
////            // ── Sign Out ──
////            Section {
////                Button(role: .destructive) {
////                    showSignOutConfirm = true
////                } label: {
////                    HStack {
////                        Spacer()
////                        Label("Sign Out", systemImage: "rectangle.portrait.and.arrow.right")
////                            .font(.body.weight(.medium))
////                        Spacer()
////                    }
////                }
////            }
////        }
////        .navigationTitle("Settings")
////        .navigationBarTitleDisplayMode(.large)
////        .navAppearance()
////        .sheet(isPresented: $showProfile) { UserProfileView().environmentObject(authVM) }
////        .sheet(isPresented: $showEditProfile) { EditProfileView().environmentObject(authVM) }
////        .confirmationDialog(
////            "Are you sure you want to sign out?",
////            isPresented: $showSignOutConfirm,
////            titleVisibility: .visible
////        ) {
////            Button("Sign Out", role: .destructive) { authVM.signOut() }
////            Button("Cancel", role: .cancel) {}
////        }
////    }
////
////    private var initials: String {
////        let f = user?.firstName.prefix(1) ?? ""
////        let l = user?.lastName.prefix(1) ?? ""
////        return "\(f)\(l)".uppercased()
////    }
////}
//
//
//
//import SwiftUI
//
//struct TechnicianSettingsView: View {
//    @EnvironmentObject var authVM: AuthViewModel
//    @State private var showProfile = false
//    @State private var showEditProfile = false
//    @State private var showSignOutConfirm = false
//    @State private var notificationsEnabled = true
//
//    private var user: AppUser? { authVM.currentUser }
//
//    var body: some View {
//        List {
//            // ── Profile Header ──
//            Section {
//                HStack(spacing: 14) {
//                    ZStack {
//                        Circle()
//                            .fill(LinearGradient(colors: [.blue, .blue.opacity(0.7)], startPoint: .topLeading, endPoint: .bottomTrailing))
//                            .frame(width: 60, height: 60)
//                        Text(initials).font(.title3.bold()).foregroundStyle(.white)
//                    }
//                    VStack(alignment: .leading, spacing: 4) {
//                        Text(user?.fullName ?? "Technician").font(.headline)
//                        Text(user?.email ?? "").font(.caption).foregroundStyle(.secondary)
//                        if let spec = user?.specialization {
//                            Text(spec)
//                                .font(.caption2.weight(.medium))
//                                .padding(.horizontal, 8).padding(.vertical, 2)
//                                .background(Color.blue.opacity(0.1), in: Capsule())
//                                .foregroundStyle(.blue)
//                        }
//                    }
//                    Spacer()
//                    Image(systemName: "chevron.right").font(.caption.weight(.semibold)).foregroundStyle(.tertiary)
//                }
//                .padding(.vertical, 6)
//                .contentShape(Rectangle())
//                .onTapGesture { showProfile = true }
//            }
//
//            // ── Account ──
//            Section("Account") {
//                Button { showEditProfile = true } label: {
//                    Label("Edit Profile", systemImage: "person.crop.circle").foregroundStyle(.primary)
//                }
//                HStack {
//                    Label("Role", systemImage: "person.text.rectangle")
//                    Spacer()
//                    Text(user?.role.rawValue.capitalized ?? "—").foregroundStyle(.secondary)
//                }
//                HStack {
//                    Label("Phone", systemImage: "phone")
//                    Spacer()
//                    Text(user?.phone ?? "—").foregroundStyle(.secondary)
//                }
//            }
//
//            // ── Preferences ──
//            Section("Preferences") {
//                Toggle(isOn: $notificationsEnabled) {
//                    Label("Push Notifications", systemImage: "bell.badge")
//                }
//                .tint(.blue)
//                HStack {
//                    Label("Offline Mode", systemImage: "wifi.slash")
//                    Spacer()
//                    Text(NetworkMonitor.shared.isConnected ? "Online" : "Offline")
//                        .font(.subheadline)
//                        .foregroundStyle(NetworkMonitor.shared.isConnected ? .green : .orange)
//                }
//            }
//
//            // ── Data ──
//            Section("Data & Cache") {
//                Button {
//                    CoreDataService.shared.clearAllCache()
//                    UINotificationFeedbackGenerator().notificationOccurred(.success)
//                } label: {
//                    Label("Clear Offline Cache", systemImage: "trash.circle").foregroundStyle(.primary)
//                }
//                HStack {
//                    Label("Pending Syncs", systemImage: "arrow.triangle.2.circlepath")
//                    Spacer()
//                    let pending = CoreDataService.shared.getPendingUpdates().count
//                    Text("\(pending)")
//                        .font(.subheadline)
//                        .foregroundStyle(pending > 0 ? .orange : .secondary)
//                }
//            }
//
//            // ── About ──
//            Section("About") {
//                HStack {
//                    Label("Version", systemImage: "info.circle")
//                    Spacer()
//                    Text("1.0.0").foregroundStyle(.secondary)
//                }
//                HStack {
//                    Label("App", systemImage: "wrench.and.screwdriver")
//                    Spacer()
//                    Text("CAFM Field").foregroundStyle(.secondary)
//                }
//            }
//
//            // ── Sign Out ──
//            Section {
//                Button(role: .destructive) {
//                    showSignOutConfirm = true
//                } label: {
//                    HStack {
//                        Spacer()
//                        Label("Sign Out", systemImage: "rectangle.portrait.and.arrow.right")
//                            .font(.body.weight(.medium))
//                        Spacer()
//                    }
//                }
//            }
//        }
//        .navigationTitle("Settings")
//        .navigationBarTitleDisplayMode(.inline)
//        .sheet(isPresented: $showProfile) { UserProfileView().environmentObject(authVM) }
//        .sheet(isPresented: $showEditProfile) { EditProfileView().environmentObject(authVM) }
//        .confirmationDialog(
//            "Are you sure you want to sign out?",
//            isPresented: $showSignOutConfirm,
//            titleVisibility: .visible
//        ) {
//            Button("Sign Out", role: .destructive) { authVM.signOut() }
//            Button("Cancel", role: .cancel) {}
//        }
//    }
//
//    private var initials: String {
//        let f = user?.firstName.prefix(1) ?? ""
//        let l = user?.lastName.prefix(1) ?? ""
//        return "\(f)\(l)".uppercased()
//    }
//}


import SwiftUI

struct TechnicianSettingsView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @State private var showProfile = false
    @State private var showEditProfile = false
    @State private var showSignOutConfirm = false

    private var user: AppUser? { authVM.currentUser }

    var body: some View {
        List {
            // ── Profile Header ──
            Section {
                HStack(spacing: 14) {
                    ZStack {
                        Circle()
                            .fill(LinearGradient(
                                colors: [.blue, .blue.opacity(0.7)],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            ))
                            .frame(width: 60, height: 60)
                        Text(initials).font(.title3.bold()).foregroundStyle(.white)
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        Text(user?.fullName ?? "Technician").font(.headline)
                        Text(user?.email ?? "").font(.caption).foregroundStyle(.secondary)
                        if let spec = user?.specialization {
                            Text(spec)
                                .font(.caption2.weight(.medium))
                                .padding(.horizontal, 8).padding(.vertical, 2)
                                .background(Color.blue.opacity(0.1), in: Capsule())
                                .foregroundStyle(.blue)
                        }
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.semibold)).foregroundStyle(.tertiary)
                }
                .padding(.vertical, 6)
                .contentShape(Rectangle())
                .onTapGesture { showProfile = true }
            }

            // ── Account ──
            Section("Account") {
                Button { showEditProfile = true } label: {
                    Label("Edit Profile", systemImage: "person.crop.circle")
                        .foregroundStyle(.primary)
                }
                HStack {
                    Label("Role", systemImage: "person.text.rectangle")
                    Spacer()
                    Text(user?.role.rawValue.capitalized ?? "—").foregroundStyle(.secondary)
                }
                HStack {
                    Label("Phone", systemImage: "phone")
                    Spacer()
                    Text(user?.phone ?? "—").foregroundStyle(.secondary)
                }
            }

            // ── Sign Out ──
            Section {
                Button(role: .destructive) {
                    showSignOutConfirm = true
                } label: {
                    HStack {
                        Spacer()
                        Label("Sign Out", systemImage: "rectangle.portrait.and.arrow.right")
                            .font(.body.weight(.medium))
                        Spacer()
                    }
                }
            }
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showProfile) {
            UserProfileView().environmentObject(authVM)
        }
        .sheet(isPresented: $showEditProfile) {
            EditProfileView().environmentObject(authVM)
        }
        .confirmationDialog(
            "Are you sure you want to sign out?",
            isPresented: $showSignOutConfirm,
            titleVisibility: .visible
        ) {
            Button("Sign Out", role: .destructive) { authVM.signOut() }
            Button("Cancel", role: .cancel) {}
        }
    }

    private var initials: String {
        let f = user?.firstName.prefix(1) ?? ""
        let l = user?.lastName.prefix(1) ?? ""
        return "\(f)\(l)".uppercased()
    }
}
