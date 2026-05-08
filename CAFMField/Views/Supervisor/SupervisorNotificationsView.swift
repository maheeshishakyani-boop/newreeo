////
////import SwiftUI
////import FirebaseFirestore
////
////struct SupervisorNotificationsView: View {
////    @EnvironmentObject var authVM: AuthViewModel
////    @Environment(\.dismiss) private var dismiss
////
////    @State private var notifications: [AppNotification] = []
////    @State private var isLoading = false
////    @State private var showClearConfirm = false
////    @State private var listenerHandle: Any?
////
////    private let fs = FirestoreService.shared
////
////    private var unreadCount: Int { notifications.filter { !$0.isRead }.count }
////
////    var body: some View {
////        NavigationStack {
////            Group {
////                if isLoading && notifications.isEmpty {
////                    ProgressView()
////                        .frame(maxWidth: .infinity, maxHeight: .infinity)
////                        .tint(AppTheme.primary)
////                } else if notifications.isEmpty {
////                    AppEmptyState(
////                        icon: "bell.slash",
////                        title: "No Notifications",
////                        subtitle: "Work order updates and alerts will appear here"
////                    )
////                } else {
////                    List {
////                        ForEach(notifications) { notif in
////                            notifRow(notif)
////                                .listRowBackground(
////                                    notif.isRead
////                                        ? Color.clear
////                                        : AppTheme.primarySoft
////                                )
////                                .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
////                                .listRowSeparator(.hidden)
////                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
////                                    Button(role: .destructive) {
////                                        Task { await deleteNotif(notif) }
////                                    } label: {
////                                        Label("Delete", systemImage: "trash")
////                                    }
////                                }
////                                .swipeActions(edge: .leading) {
////                                    if !notif.isRead {
////                                        Button {
////                                            Task { await markRead(notif) }
////                                        } label: {
////                                            Label("Read", systemImage: "envelope.open.fill")
////                                        }
////                                        .tint(AppTheme.primary)
////                                    }
////                                }
////                        }
////                    }
////                    .listStyle(.plain)
////                }
////            }
////            .navigationTitle("Notifications")
////            .navigationBarTitleDisplayMode(.large)
////            .navAppearance()
////            .toolbar {
////                ToolbarItem(placement: .navigationBarLeading) {
////                    Button("Done") { dismiss() }
////                        .foregroundColor(AppTheme.primary)
////                        .fontWeight(.medium)
////                }
////                ToolbarItem(placement: .navigationBarTrailing) {
////                    Menu {
////                        if unreadCount > 0 {
////                            Button {
////                                Task { await markAllRead() }
////                            } label: {
////                                Label("Mark All as Read", systemImage: "envelope.open")
////                            }
////                        }
////                        Button(role: .destructive) {
////                            showClearConfirm = true
////                        } label: {
////                            Label("Clear All", systemImage: "trash")
////                        }
////                        .disabled(notifications.isEmpty)
////                    } label: {
////                        Image(systemName: "ellipsis.circle")
////                            .foregroundColor(AppTheme.primary)
////                    }
////                }
////            }
////            .confirmationDialog(
////                "Clear all notifications?",
////                isPresented: $showClearConfirm,
////                titleVisibility: .visible
////            ) {
////                Button("Clear All", role: .destructive) {
////                    Task { await clearAll() }
////                }
////                Button("Cancel", role: .cancel) {}
////            }
////            .task { await startListening() }
////        }
////    }
////
////    // MARK: - Row
////    @ViewBuilder
////    private func notifRow(_ notif: AppNotification) -> some View {
////        HStack(alignment: .top, spacing: 12) {
////            // Unread dot
////            Circle()
////                .fill(notif.isRead ? Color.clear : AppTheme.primary)
////                .frame(width: 8, height: 8)
////                .padding(.top, 7)
////
////            // Icon
////            ZStack {
////                RoundedRectangle(cornerRadius: 10)
////                    .fill(rowIconColor(notif.type).opacity(0.12))
////                    .frame(width: 42, height: 42)
////                Image(systemName: rowIconName(notif.type))
////                    .font(.system(size: 16, weight: .semibold))
////                    .foregroundColor(rowIconColor(notif.type))
////            }
////
////            // Content
////            VStack(alignment: .leading, spacing: 4) {
////                Text(notif.title)
////                    .font(.subheadline.weight(notif.isRead ? .regular : .semibold))
////                    .foregroundColor(AppTheme.textPrimary)
////                Text(notif.message)
////                    .font(.caption)
////                    .foregroundColor(AppTheme.textSecondary)
////                    .lineLimit(2)
////                if let date = notif.createdAt?.dateValue() {
////                    Text(date.formatted(.relative(presentation: .named)))
////                        .font(.caption2)
////                        .foregroundColor(AppTheme.textTertiary)
////                }
////            }
////
////            Spacer()
////        }
////        .padding(.vertical, 10)
////        .contentShape(Rectangle())
////        .onTapGesture {
////            guard !notif.isRead else { return }
////            Task { await markRead(notif) }
////        }
////    }
////
////    // MARK: - Icon helpers
////    private func rowIconName(_ type: String) -> String {
////        let t = type.uppercased()
////        if t.contains("COMPLETED")     { return "checkmark.circle.fill" }
////        if t.contains("WORK_ORDER")    { return "clipboard.fill" }
////        if t.contains("WORK_REQUEST")  { return "doc.text.fill" }
////        if t.contains("SPARE")         { return "shippingbox.fill" }
////        if t.contains("BOUNDARY")      { return "exclamationmark.triangle.fill" }
////        return "bell.fill"
////    }
////
////    private func rowIconColor(_ type: String) -> Color {
////        let t = type.uppercased()
////        if t.contains("COMPLETED")  { return AppTheme.success }
////        if t.contains("BOUNDARY")   { return AppTheme.danger }
////        if t.contains("SPARE")      { return AppTheme.purple }
////        if t.contains("REJECTED")   { return AppTheme.danger }
////        return AppTheme.primary
////    }
////
////    // MARK: - Actions
////    private func startListening() async {
////        guard let uid = authVM.currentUser?.id else { return }
////        isLoading = true
////        do {
////            notifications = try await fs.fetchNotifications(userId: uid)
////        } catch { print("❌ Notifications fetch: \(error)") }
////        isLoading = false
////        listenerHandle = fs.listenToNotifications(userId: uid) { updated in
////            DispatchQueue.main.async { self.notifications = updated }
////        }
////    }
////
////    private func markRead(_ notif: AppNotification) async {
////        guard let id = notif.id else { return }
////        try? await fs.markNotificationRead(id: id)
////    }
////
////    private func markAllRead() async {
////        await withTaskGroup(of: Void.self) { group in
////            for notif in notifications where !notif.isRead {
////                if let id = notif.id {
////                    group.addTask { try? await fs.markNotificationRead(id: id) }
////                }
////            }
////        }
////    }
////
////    private func deleteNotif(_ notif: AppNotification) async {
////        guard let id = notif.id else { return }
////        try? await fs.deleteNotification(id: id)
////        notifications.removeAll { $0.id == id }
////    }
////
////    private func clearAll() async {
////        let ids = notifications.compactMap { $0.id }
////        await withTaskGroup(of: Void.self) { group in
////            for id in ids {
////                group.addTask { try? await fs.deleteNotification(id: id) }
////            }
////        }
////        notifications.removeAll()
////    }
////}
//
//import SwiftUI
//import FirebaseFirestore
//
//struct SupervisorNotificationsView: View {
//    @EnvironmentObject var authVM: AuthViewModel
//    @Environment(\.dismiss) private var dismiss
//
//    @State private var notifications:   [AppNotification] = []
//    @State private var isLoading        = false
//    @State private var showClearConfirm = false
//    @State private var listenerHandle:  Any?
//
//    private let fs = FirestoreService.shared
//    private var unreadCount: Int { notifications.filter { !$0.isRead }.count }
//
//    var body: some View {
//        NavigationStack {
//            Group {
//                if isLoading && notifications.isEmpty {
//                    ProgressView()
//                        .frame(maxWidth: .infinity, maxHeight: .infinity)
//                        .tint(AppTheme.primary)
//                        .accessibilityLabel("Loading notifications")
//                } else if notifications.isEmpty {
//                    AppEmptyState(
//                        icon:     "bell.slash",
//                        title:    "No Notifications",
//                        subtitle: "Work order updates and alerts will appear here"
//                    )
//                } else {
//                    List {
//                        // Unread count header
//                        if unreadCount > 0 {
//                            Text("\(unreadCount) unread notification\(unreadCount == 1 ? "" : "s")")
//                                .font(.caption)
//                                .foregroundColor(AppTheme.primary)
//                                .listRowBackground(Color.clear)
//                                .accessibilityAddTraits(.isHeader)
//                        }
//
//                        ForEach(notifications) { notif in
//                            notifRow(notif)
//                                .listRowBackground(
//                                    notif.isRead ? Color.clear : AppTheme.primarySoft
//                                )
//                                .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
//                                .listRowSeparator(.hidden)
//                                // Combine entire row into one VoiceOver element
//                                .accessibilityElement(children: .combine)
//                                .accessibilityLabel(notifAccessibilityLabel(notif))
//                                .accessibilityHint(notif.isRead ? "" : "Double-tap to mark as read")
//                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
//                                    Button(role: .destructive) {
//                                        Task { await deleteNotif(notif) }
//                                    } label: {
//                                        Label("Delete", systemImage: "trash")
//                                    }
//                                    .accessibilityLabel("Delete notification")
//                                }
//                                .swipeActions(edge: .leading) {
//                                    if !notif.isRead {
//                                        Button {
//                                            Task { await markRead(notif) }
//                                        } label: {
//                                            Label("Mark Read", systemImage: "envelope.open.fill")
//                                        }
//                                        .tint(AppTheme.primary)
//                                        .accessibilityLabel("Mark as read")
//                                    }
//                                }
//                        }
//                    }
//                    .listStyle(.plain)
//                }
//            }
//            .navigationTitle(
//                unreadCount > 0 ? "Notifications (\(unreadCount))" : "Notifications"
//            )
//            .navigationBarTitleDisplayMode(.large)
//            .navAppearance()
//            .toolbar {
//                ToolbarItem(placement: .navigationBarLeading) {
//                    Button("Done") { dismiss() }
//                        .foregroundColor(AppTheme.primary)
//                        .fontWeight(.medium)
//                        .accessibilityLabel("Close notifications")
//                }
//                ToolbarItem(placement: .navigationBarTrailing) {
//                    Menu {
//                        if unreadCount > 0 {
//                            Button {
//                                Task { await markAllRead() }
//                            } label: {
//                                Label("Mark All as Read", systemImage: "envelope.open")
//                            }
//                            .accessibilityLabel("Mark all \(unreadCount) notifications as read")
//                        }
//                        Button(role: .destructive) {
//                            showClearConfirm = true
//                        } label: {
//                            Label("Clear All", systemImage: "trash")
//                        }
//                        .disabled(notifications.isEmpty)
//                        .accessibilityLabel("Clear all notifications")
//                    } label: {
//                        Image(systemName: "ellipsis.circle")
//                            .foregroundColor(AppTheme.primary)
//                    }
//                    .accessibilityLabel("Notification options")
//                    .accessibilityHint("Mark all as read or clear all notifications")
//                }
//            }
//            .confirmationDialog(
//                "Clear all notifications?",
//                isPresented: $showClearConfirm,
//                titleVisibility: .visible
//            ) {
//                Button("Clear All", role: .destructive) { Task { await clearAll() } }
//                Button("Cancel", role: .cancel) {}
//            }
//            .task { await startListening() }
//        }
//    }
//
//    // MARK: - Row
//    @ViewBuilder
//    private func notifRow(_ notif: AppNotification) -> some View {
//        HStack(alignment: .top, spacing: 12) {
//            // Unread indicator
//            Circle()
//                .fill(notif.isRead ? Color.clear : AppTheme.primary)
//                .frame(width: 8, height: 8)
//                .padding(.top, 7)
//                .accessibilityHidden(true)
//
//            // Icon
//            ZStack {
//                RoundedRectangle(cornerRadius: 10)
//                    .fill(rowIconColor(notif.type).opacity(0.12))
//                    .frame(width: 42, height: 42)
//                Image(systemName: rowIconName(notif.type))
//                    .font(.system(size: 16, weight: .semibold))
//                    .foregroundColor(rowIconColor(notif.type))
//            }
//            .accessibilityHidden(true)
//
//            // Content
//            VStack(alignment: .leading, spacing: 4) {
//                Text(notif.title)
//                    .font(.subheadline.weight(notif.isRead ? .regular : .semibold))
//                    .foregroundColor(AppTheme.textPrimary)
//                Text(notif.message)
//                    .font(.caption)
//                    .foregroundColor(AppTheme.textSecondary)
//                    .lineLimit(2)
//                if let date = notif.createdAt?.dateValue() {
//                    Text(date.formatted(.relative(presentation: .named)))
//                        .font(.caption2)
//                        .foregroundColor(AppTheme.textTertiary)
//                }
//            }
//            Spacer()
//        }
//        .padding(.vertical, 10)
//        .contentShape(Rectangle())
//        .onTapGesture {
//            guard !notif.isRead else { return }
//            Task { await markRead(notif) }
//        }
//    }
//
//    // MARK: - Accessibility label helper
//    private func notifAccessibilityLabel(_ notif: AppNotification) -> String {
//        let readStatus = notif.isRead ? "" : "Unread. "
//        var timeStr = ""
//        if let date = notif.createdAt?.dateValue() {
//            timeStr = ", \(date.formatted(.relative(presentation: .named)))"
//        }
//        return "\(readStatus)\(notif.title). \(notif.message)\(timeStr)"
//    }
//
//    // MARK: - Icon helpers
//    private func rowIconName(_ type: String) -> String {
//        let t = type.uppercased()
//        if t.contains("COMPLETED")    { return "checkmark.circle.fill" }
//        if t.contains("WORK_ORDER")   { return "clipboard.fill" }
//        if t.contains("WORK_REQUEST") { return "doc.text.fill" }
//        if t.contains("SPARE")        { return "shippingbox.fill" }
//        if t.contains("BOUNDARY")     { return "exclamationmark.triangle.fill" }
//        return "bell.fill"
//    }
//    private func rowIconColor(_ type: String) -> Color {
//        let t = type.uppercased()
//        if t.contains("COMPLETED") { return AppTheme.success }
//        if t.contains("BOUNDARY")  { return AppTheme.danger }
//        if t.contains("SPARE")     { return AppTheme.purple }
//        if t.contains("REJECTED")  { return AppTheme.danger }
//        return AppTheme.primary
//    }
//
//    // MARK: - Actions
//    private func startListening() async {
//        guard let uid = authVM.currentUser?.id else { return }
//        isLoading = true
//        do {
//            notifications = try await fs.fetchNotifications(userId: uid)
//        } catch {
//            print("❌ Notifications fetch: \(error)")
//        }
//        isLoading = false
//        listenerHandle = fs.listenToNotifications(userId: uid) { updated in
//            DispatchQueue.main.async { self.notifications = updated }
//        }
//    }
//
//    private func markRead(_ notif: AppNotification) async {
//        guard let id = notif.id else { return }
//        try? await fs.markNotificationRead(id: id)
//        UIAccessibility.post(notification: .announcement, argument: "Notification marked as read")
//    }
//
//    private func markAllRead() async {
//        await withTaskGroup(of: Void.self) { group in
//            for notif in notifications where !notif.isRead {
//                if let id = notif.id {
//                    group.addTask { try? await fs.markNotificationRead(id: id) }
//                }
//            }
//        }
//        UIAccessibility.post(
//            notification: .announcement,
//            argument: "All notifications marked as read"
//        )
//    }
//
//    private func deleteNotif(_ notif: AppNotification) async {
//        guard let id = notif.id else { return }
//        try? await fs.deleteNotification(id: id)
//        notifications.removeAll { $0.id == id }
//        UIAccessibility.post(notification: .announcement, argument: "Notification deleted")
//    }
//
//    private func clearAll() async {
//        let ids = notifications.compactMap { $0.id }
//        await withTaskGroup(of: Void.self) { group in
//            for id in ids {
//                group.addTask { try? await fs.deleteNotification(id: id) }
//            }
//        }
//        notifications.removeAll()
//        UIAccessibility.post(notification: .announcement, argument: "All notifications cleared")
//    }
//}
import SwiftUI
import FirebaseFirestore

struct SupervisorNotificationsView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var notifications:   [AppNotification] = []
    @State private var isLoading        = false
    @State private var showClearConfirm = false
    @State private var listenerHandle:  Any?

    private let fs = FirestoreService.shared
    private var unreadCount: Int { notifications.filter { !$0.isRead }.count }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()
                
                if isLoading && notifications.isEmpty {
                    VStack(spacing: 12) {
                        ForEach(0..<5, id: \.self) { _ in
                            HStack(alignment: .top, spacing: 14) {
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.gray.opacity(0.2))
                                    .frame(width: 44, height: 44)
                                
                                VStack(alignment: .leading, spacing: 8) {
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(Color.gray.opacity(0.2))
                                        .frame(height: 16)
                                        .frame(width: 150)
                                    
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(Color.gray.opacity(0.15))
                                        .frame(height: 12)
                                        .frame(maxWidth: .infinity)
                                    
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(Color.gray.opacity(0.1))
                                        .frame(height: 10)
                                        .frame(width: 80)
                                }
                                Spacer()
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(Color(.secondarySystemGroupedBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                    }
                    .padding(.horizontal, 16)
                } else if notifications.isEmpty {
                    VStack(spacing: 20) {
                        ZStack {
                            Circle()
                                .fill(Color.blue.opacity(0.1))
                                .frame(width: 100, height: 100)
                            
                            Image(systemName: "bell.slash")
                                .font(.system(size: 44))
                                .foregroundColor(.blue.opacity(0.6))
                        }
                        
                        VStack(spacing: 8) {
                            Text("No Notifications")
                                .font(.title2.weight(.semibold))
                                .foregroundColor(.primary)
                            
                            Text("Work order updates and approvals will appear here")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(notifications) { notif in
                                NotificationRowView(
                                    notification: notif,
                                    onMarkRead: {
                                        Task {
                                            await markRead(notif)
                                        }
                                    },
                                    onDelete: {
                                        Task {
                                            await deleteNotif(notif)
                                        }
                                    }
                                )
                                .padding(.horizontal, 16)
                            }
                        }
                        .padding(.vertical, 8)
                    }
                    .refreshable {
                        await startListening()
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "chevron.left")
                                .font(.body.weight(.semibold))
                            Text("Back")
                        }
                        .foregroundColor(.blue)
                    }
                }
                
                ToolbarItem(placement: .principal) {
                    Text(unreadCount > 0 ? "Notifications (\(unreadCount))" : "Notifications")
                        .font(.headline)
                        .foregroundColor(.primary)
                }
                
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        if unreadCount > 0 {
                            Button {
                                Task {
                                    await markAllRead()
                                }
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
                        Image(systemName: "ellipsis")
                            .font(.body.weight(.semibold))
                            .foregroundColor(.blue)
                            .frame(width: 44, height: 44)
                    }
                }
            }
            .confirmationDialog(
                "Clear all notifications?",
                isPresented: $showClearConfirm,
                titleVisibility: .visible
            ) {
                Button("Clear All", role: .destructive) {
                    Task {
                        await clearAll()
                    }
                }
                Button("Cancel", role: .cancel) {}
            }
        }
        .task {
            await startListening()
        }
        .onDisappear {
            listenerHandle = nil
        }
    }
    
    @ViewBuilder
    private func NotificationRowView(notification: AppNotification, onMarkRead: @escaping () -> Void, onDelete: @escaping () -> Void) -> some View {
        let type = notification.type.uppercased()
        let iconName: String = {
            if type.contains("ASSIGNED") { return "person.fill.badge.plus" }
            if type.contains("COMPLETED") { return "checkmark.circle.fill" }
            if type.contains("APPROVED") { return "checkmark.seal.fill" }
            if type.contains("REJECTED") { return "xmark.seal.fill" }
            if type.contains("SPARE") { return "shippingbox.fill" }
            if type.contains("BOUNDARY") { return "exclamationmark.triangle.fill" }
            return "bell.fill"
        }()
        
        let iconColor: Color = {
            if type.contains("ASSIGNED") { return .blue }
            if type.contains("COMPLETED") || type.contains("APPROVED") { return .green }
            if type.contains("REJECTED") || type.contains("BOUNDARY") { return .red }
            if type.contains("SPARE") { return .orange }
            return .purple
        }()
        
        Button {
            if !notification.isRead {
                let generator = UIImpactFeedbackGenerator(style: .light)
                generator.impactOccurred()
                onMarkRead()
            }
        } label: {
            HStack(alignment: .top, spacing: 14) {
                if !notification.isRead {
                    Circle()
                        .fill(iconColor)
                        .frame(width: 10, height: 10)
                        .padding(.top, 6)
                } else {
                    Color.clear
                        .frame(width: 10, height: 10)
                        .padding(.top, 6)
                }
                
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(iconColor.opacity(0.12))
                        .frame(width: 44, height: 44)
                    
                    Image(systemName: iconName)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(iconColor)
                }
                
                VStack(alignment: .leading, spacing: 6) {
                    Text(notification.title)
                        .font(.subheadline.weight(notification.isRead ? .regular : .semibold))
                        .foregroundColor(.primary)
                        .lineLimit(1)
                    
                    Text(notification.message)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                    
                    if let date = notification.createdAt?.dateValue() {
                        Text(date.formatted(.relative(presentation: .named)))
                            .font(.caption2)
                            .foregroundColor(.gray)
                    }
                }
                
                Spacer()
                
                if !notification.isRead {
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.gray)
                }
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 16)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(notification.isRead ? Color(.secondarySystemGroupedBackground) : iconColor.opacity(0.08))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(notification.isRead ? Color.clear : iconColor.opacity(0.2), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .contextMenu {
            if !notification.isRead {
                Button {
                    onMarkRead()
                } label: {
                    Label("Mark as Read", systemImage: "envelope.open.fill")
                }
            }
            
            Button(role: .destructive) {
                let generator = UINotificationFeedbackGenerator()
                generator.notificationOccurred(.warning)
                onDelete()
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            Button(role: .destructive) {
                Task {
                    await deleteNotif(notification)
                }
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
        .swipeActions(edge: .leading) {
            if !notification.isRead {
                Button {
                    Task {
                        await markRead(notification)
                    }
                } label: {
                    Label("Mark Read", systemImage: "envelope.open.fill")
                }
                .tint(.blue)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(notificationAccessibilityLabel(notification))
        .accessibilityHint(notification.isRead ? "" : "Double-tap to mark as read")
    }
    
    private func notificationAccessibilityLabel(_ notif: AppNotification) -> String {
        let readStatus = notif.isRead ? "" : "Unread. "
        var timeStr = ""
        if let date = notif.createdAt?.dateValue() {
            timeStr = ", \(date.formatted(.relative(presentation: .named)))"
        }
        return "\(readStatus)\(notif.title). \(notif.message)\(timeStr)"
    }
    
    private func startListening() async {
        guard let uid = authVM.currentUser?.id else { return }
        isLoading = true
        do {
            notifications = try await fs.fetchNotifications(userId: uid)
        } catch {
            print("❌ Notifications fetch: \(error)")
        }
        isLoading = false
        
        listenerHandle = fs.listenToNotifications(userId: uid) { updated in
            DispatchQueue.main.async {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    self.notifications = updated
                }
            }
        }
    }
    
    private func markRead(_ notif: AppNotification) async {
        guard let id = notif.id else { return }
        try? await fs.markNotificationRead(id: id)
        
        if let index = notifications.firstIndex(where: { $0.id == id }) {
            await MainActor.run {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    notifications[index].isRead = true
                }
            }
        }
        UIAccessibility.post(notification: .announcement, argument: "Notification marked as read")
    }
    
    private func markAllRead() async {
        let unreadNotifs = notifications.filter { !$0.isRead }
        
        await withTaskGroup(of: Void.self) { group in
            for notif in unreadNotifs {
                if let id = notif.id {
                    group.addTask {
                        try? await self.fs.markNotificationRead(id: id)
                    }
                }
            }
        }
        
        await MainActor.run {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                for index in notifications.indices {
                    notifications[index].isRead = true
                }
            }
        }
        UIAccessibility.post(notification: .announcement, argument: "All notifications marked as read")
    }
    
    private func deleteNotif(_ notif: AppNotification) async {
        guard let id = notif.id else { return }
        try? await fs.deleteNotification(id: id)
        
        await MainActor.run {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                notifications.removeAll { $0.id == id }
            }
        }
        UIAccessibility.post(notification: .announcement, argument: "Notification deleted")
    }
    
    private func clearAll() async {
        let ids = notifications.compactMap { $0.id }
        
        await withTaskGroup(of: Void.self) { group in
            for id in ids {
                group.addTask {
                    try? await self.fs.deleteNotification(id: id)
                }
            }
        }
        
        await MainActor.run {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                notifications.removeAll()
            }
        }
        UIAccessibility.post(notification: .announcement, argument: "All notifications cleared")
    }
}
