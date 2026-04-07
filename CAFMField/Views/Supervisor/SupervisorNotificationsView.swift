//
//  SupervisorNotificationsView.swift
//  CAFMField
//
//  Location: Views/Supervisor/SupervisorNotificationsView.swift
//
//  FIXED: Added import FirebaseCore for dateValue()
//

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
            Group {
                if notifications.isEmpty {
                    VStack(spacing: 16) {
                        Spacer()
                        Image(systemName: "bell.slash")
                            .font(.system(size: 40, weight: .light))
                            .foregroundStyle(.tertiary)
                        Text("No Notifications")
                            .font(.headline)
                        Text("You're all caught up")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Spacer()
                    }
                } else {
                    List {
                        ForEach(notifications) { notif in
                            HStack(spacing: 12) {
                                Circle()
                                    .fill(notif.isRead ? .clear : .blue)
                                    .frame(width: 8, height: 8)
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(notif.title)
                                        .font(.subheadline.weight(.semibold))
                                    Text(notif.message)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                    if let date = notif.createdAt?.dateValue() {
                                        Text(date.formatted(.relative(presentation: .named)))
                                            .font(.caption2)
                                            .foregroundStyle(.tertiary)
                                    }
                                }
                            }
                            .padding(.vertical, 4)
                            .onTapGesture {
                                if let id = notif.id {
                                    Task { try? await fs.markNotificationRead(id: id) }
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Notifications")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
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
}
