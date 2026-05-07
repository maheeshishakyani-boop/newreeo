////
////  SupervisorNotificationsView.swift
////  CAFMField
////
////  Location: Views/Supervisor/SupervisorNotificationsView.swift
////
////  FIXED: Added import FirebaseCore for dateValue()
////
//
//import SwiftUI
//import FirebaseCore
//import FirebaseFirestore
//
//struct SupervisorNotificationsView: View {
//    @EnvironmentObject var authVM: AuthViewModel
//    @Environment(\.dismiss) private var dismiss
//    @State private var notifications: [AppNotification] = []
//    private let fs = FirestoreService.shared
//
//    var body: some View {
//        NavigationStack {
//            Group {
//                if notifications.isEmpty {
//                    VStack(spacing: 16) {
//                        Spacer()
//                        Image(systemName: "bell.slash")
//                            .font(.system(size: 40, weight: .light))
//                            .foregroundStyle(.tertiary)
//                        Text("No Notifications")
//                            .font(.headline)
//                        Text("You're all caught up")
//                            .font(.subheadline)
//                            .foregroundStyle(.secondary)
//                        Spacer()
//                    }
//                } else {
//                    List {
//                        ForEach(notifications) { notif in
//                            HStack(spacing: 12) {
//                                Circle()
//                                    .fill(notif.isRead ? .clear : .blue)
//                                    .frame(width: 8, height: 8)
//                                VStack(alignment: .leading, spacing: 4) {
//                                    Text(notif.title)
//                                        .font(.subheadline.weight(.semibold))
//                                    Text(notif.message)
//                                        .font(.caption)
//                                        .foregroundStyle(.secondary)
//                                    if let date = notif.createdAt?.dateValue() {
//                                        Text(date.formatted(.relative(presentation: .named)))
//                                            .font(.caption2)
//                                            .foregroundStyle(.tertiary)
//                                    }
//                                }
//                            }
//                            .padding(.vertical, 4)
//                            .onTapGesture {
//                                if let id = notif.id {
//                                    Task { try? await fs.markNotificationRead(id: id) }
//                                }
//                            }
//                        }
//                    }
//                }
//            }
//            .navigationTitle("Notifications")
//            .navigationBarTitleDisplayMode(.inline)
//            .toolbar {
//                ToolbarItem(placement: .confirmationAction) {
//                    Button("Done") { dismiss() }
//                }
//            }
//            .task {
//                if let uid = authVM.currentUser?.id {
//                    _ = fs.listenToNotifications(userId: uid) { notifs in
//                        DispatchQueue.main.async { notifications = notifs }
//                    }
//                }
//            }
//        }
//    }
//}

//
//
//import SwiftUI
//import FirebaseCore
//import FirebaseFirestore
//
//struct SupervisorNotificationsView: View {
//    @EnvironmentObject var authVM: AuthViewModel
//    @Environment(\.dismiss) private var dismiss
//    @State private var notifications: [AppNotification] = []
//    private let fs = FirestoreService.shared
//
//    var body: some View {
//        NavigationStack {
//            ZStack {
//                AppBackground()
//                if notifications.isEmpty {
//                    DarkEmptyState(icon: "bell.slash",
//                                   title: "No Notifications",
//                                   subtitle: "You're all caught up")
//                } else {
//                    ScrollView {
//                        LazyVStack(spacing: 10) {
//                            ForEach(notifications) { notif in
//                                notifRow(notif)
//                            }
//                        }
//                        .padding(16)
//                    }
//                }
//            }
//            .navigationTitle("Notifications")
//            .navigationBarTitleDisplayMode(.inline)
//            .preferredColorScheme(.dark)
//            .toolbarBackground(AppTheme.bgTop, for: .navigationBar)
//            .toolbarBackground(.visible, for: .navigationBar)
//            .toolbarColorScheme(.dark, for: .navigationBar)
//            .toolbar {
//                ToolbarItem(placement: .confirmationAction) {
//                    Button("Done") { dismiss() }.foregroundColor(AppTheme.accent)
//                }
//            }
//            .task {
//                if let uid = authVM.currentUser?.id {
//                    _ = fs.listenToNotifications(userId: uid) { notifs in
//                        DispatchQueue.main.async { notifications = notifs }
//                    }
//                }
//            }
//        }
//    }
//
//    private func notifRow(_ notif: AppNotification) -> some View {
//        HStack(alignment: .top, spacing: 12) {
//            Circle()
//                .fill(notif.isRead ? AppTheme.textTertiary : AppTheme.accent)
//                .frame(width: 8, height: 8)
//                .padding(.top, 6)
//            VStack(alignment: .leading, spacing: 4) {
//                Text(notif.title)
//                    .font(.subheadline.weight(.semibold))
//                    .foregroundColor(.white)
//                Text(notif.message)
//                    .font(.caption)
//                    .foregroundColor(AppTheme.textSecondary)
//                if let date = notif.createdAt?.dateValue() {
//                    Text(date.formatted(.relative(presentation: .named)))
//                        .font(.caption2)
//                        .foregroundColor(AppTheme.textTertiary)
//                }
//            }
//            Spacer()
//        }
//        .padding(14)
//        .glassCard()
//        .onTapGesture {
//            if let id = notif.id {
//                Task { try? await fs.markNotificationRead(id: id) }
//            }
//        }
//    }
//}

import SwiftUI
import FirebaseCore
import FirebaseFirestore

struct SupervisorNotificationsView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var notifications: [AppNotification] = []
    private let fs = FirestoreService.shared

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()
                if notifications.isEmpty {
                    AppEmptyState(icon: "bell.slash",
                                  title: "No Notifications",
                                  subtitle: "You're all caught up")
                } else {
                    ScrollView {
                        LazyVStack(spacing: 10) {
                            ForEach(notifications) { notif in
                                notifRow(notif)
                            }
                        }
                        .padding(16)
                    }
                }
            }
            .navigationTitle("Notifications")
            .navigationBarTitleDisplayMode(.inline)
            .navAppearance()
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }.foregroundColor(AppTheme.primary)
                }
            }
            .task {
                if let uid = authVM.currentUser?.id {
                    _ = fs.listenToNotifications(userId: uid) { notifs in
                        DispatchQueue.main.async { notifications = notifs }
                    }
                }
            }
        }
    }

    private func notifRow(_ notif: AppNotification) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Circle()
                .fill(notif.isRead ? AppTheme.textTertiary : AppTheme.primary)
                .frame(width: 8, height: 8)
                .padding(.top, 6)
            VStack(alignment: .leading, spacing: 4) {
                Text(notif.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(AppTheme.textPrimary)
                Text(notif.message)
                    .font(.caption)
                    .foregroundColor(AppTheme.textSecondary)
                if let date = notif.createdAt?.dateValue() {
                    Text(date.formatted(.relative(presentation: .named)))
                        .font(.caption2)
                        .foregroundColor(AppTheme.textTertiary)
                }
            }
            Spacer()
        }
        .padding(14)
        .appCard()
        .onTapGesture {
            if let id = notif.id {
                Task { try? await fs.markNotificationRead(id: id) }
            }
        }
    }
}
