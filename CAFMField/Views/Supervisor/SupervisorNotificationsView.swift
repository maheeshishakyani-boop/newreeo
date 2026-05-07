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
//                    AppEmptyState(icon: "bell.slash",
//                                  title: "No Notifications",
//                                  subtitle: "You're all caught up")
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
//            .navAppearance()
//            .toolbar {
//                ToolbarItem(placement: .confirmationAction) {
//                    Button("Done") { dismiss() }.foregroundColor(AppTheme.primary)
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
//                .fill(notif.isRead ? AppTheme.textTertiary : AppTheme.primary)
//                .frame(width: 8, height: 8)
//                .padding(.top, 6)
//            VStack(alignment: .leading, spacing: 4) {
//                Text(notif.title)
//                    .font(.subheadline.weight(.semibold))
//                    .foregroundColor(AppTheme.textPrimary)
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
//        .appCard()
//        .onTapGesture {
//            if let id = notif.id {
//                Task { try? await fs.markNotificationRead(id: id) }
//            }
//        }
//    }
//}
import SwiftUI
import FirebaseFirestore

struct SupervisorNotificationsView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var notifications: [AppNotification] = []
    @State private var isLoading = false
    @State private var showClearConfirm = false
    @State private var listenerHandle: Any?

    private let fs = FirestoreService.shared

    private var unreadCount: Int { notifications.filter { !$0.isRead }.count }

    var body: some View {
        NavigationStack {
            Group {
                if isLoading && notifications.isEmpty {
                    ProgressView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .tint(AppTheme.primary)
                } else if notifications.isEmpty {
                    AppEmptyState(
                        icon: "bell.slash",
                        title: "No Notifications",
                        subtitle: "Work order updates and alerts will appear here"
                    )
                } else {
                    List {
                        ForEach(notifications) { notif in
                            notifRow(notif)
                                .listRowBackground(
                                    notif.isRead
                                        ? Color.clear
                                        : AppTheme.primarySoft
                                )
                                .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
                                .listRowSeparator(.hidden)
                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                    Button(role: .destructive) {
                                        Task { await deleteNotif(notif) }
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                                .swipeActions(edge: .leading) {
                                    if !notif.isRead {
                                        Button {
                                            Task { await markRead(notif) }
                                        } label: {
                                            Label("Read", systemImage: "envelope.open.fill")
                                        }
                                        .tint(AppTheme.primary)
                                    }
                                }
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Notifications")
            .navigationBarTitleDisplayMode(.large)
            .navAppearance()
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") { dismiss() }
                        .foregroundColor(AppTheme.primary)
                        .fontWeight(.medium)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        if unreadCount > 0 {
                            Button {
                                Task { await markAllRead() }
                            } label: {
                                Label("Mark All as Read", systemImage: "envelope.open")
                            }
                        }
                        Button(role: .destructive) {
                            showClearConfirm = true
                        } label: {
                            Label("Clear All", systemImage: "trash")
                        }
                        .disabled(notifications.isEmpty)
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .foregroundColor(AppTheme.primary)
                    }
                }
            }
            .confirmationDialog(
                "Clear all notifications?",
                isPresented: $showClearConfirm,
                titleVisibility: .visible
            ) {
                Button("Clear All", role: .destructive) {
                    Task { await clearAll() }
                }
                Button("Cancel", role: .cancel) {}
            }
            .task { await startListening() }
        }
    }

    // MARK: - Row
    @ViewBuilder
    private func notifRow(_ notif: AppNotification) -> some View {
        HStack(alignment: .top, spacing: 12) {
            // Unread dot
            Circle()
                .fill(notif.isRead ? Color.clear : AppTheme.primary)
                .frame(width: 8, height: 8)
                .padding(.top, 7)

            // Icon
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(rowIconColor(notif.type).opacity(0.12))
                    .frame(width: 42, height: 42)
                Image(systemName: rowIconName(notif.type))
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(rowIconColor(notif.type))
            }

            // Content
            VStack(alignment: .leading, spacing: 4) {
                Text(notif.title)
                    .font(.subheadline.weight(notif.isRead ? .regular : .semibold))
                    .foregroundColor(AppTheme.textPrimary)
                Text(notif.message)
                    .font(.caption)
                    .foregroundColor(AppTheme.textSecondary)
                    .lineLimit(2)
                if let date = notif.createdAt?.dateValue() {
                    Text(date.formatted(.relative(presentation: .named)))
                        .font(.caption2)
                        .foregroundColor(AppTheme.textTertiary)
                }
            }

            Spacer()
        }
        .padding(.vertical, 10)
        .contentShape(Rectangle())
        .onTapGesture {
            guard !notif.isRead else { return }
            Task { await markRead(notif) }
        }
    }

    // MARK: - Icon helpers
    private func rowIconName(_ type: String) -> String {
        let t = type.uppercased()
        if t.contains("COMPLETED")     { return "checkmark.circle.fill" }
        if t.contains("WORK_ORDER")    { return "clipboard.fill" }
        if t.contains("WORK_REQUEST")  { return "doc.text.fill" }
        if t.contains("SPARE")         { return "shippingbox.fill" }
        if t.contains("BOUNDARY")      { return "exclamationmark.triangle.fill" }
        return "bell.fill"
    }

    private func rowIconColor(_ type: String) -> Color {
        let t = type.uppercased()
        if t.contains("COMPLETED")  { return AppTheme.success }
        if t.contains("BOUNDARY")   { return AppTheme.danger }
        if t.contains("SPARE")      { return AppTheme.purple }
        if t.contains("REJECTED")   { return AppTheme.danger }
        return AppTheme.primary
    }

    // MARK: - Actions
    private func startListening() async {
        guard let uid = authVM.currentUser?.id else { return }
        isLoading = true
        do {
            notifications = try await fs.fetchNotifications(userId: uid)
        } catch { print("❌ Notifications fetch: \(error)") }
        isLoading = false
        listenerHandle = fs.listenToNotifications(userId: uid) { updated in
            DispatchQueue.main.async { self.notifications = updated }
        }
    }

    private func markRead(_ notif: AppNotification) async {
        guard let id = notif.id else { return }
        try? await fs.markNotificationRead(id: id)
    }

    private func markAllRead() async {
        await withTaskGroup(of: Void.self) { group in
            for notif in notifications where !notif.isRead {
                if let id = notif.id {
                    group.addTask { try? await fs.markNotificationRead(id: id) }
                }
            }
        }
    }

    private func deleteNotif(_ notif: AppNotification) async {
        guard let id = notif.id else { return }
        try? await fs.deleteNotification(id: id)
        notifications.removeAll { $0.id == id }
    }

    private func clearAll() async {
        let ids = notifications.compactMap { $0.id }
        await withTaskGroup(of: Void.self) { group in
            for id in ids {
                group.addTask { try? await fs.deleteNotification(id: id) }
            }
        }
        notifications.removeAll()
    }
}
