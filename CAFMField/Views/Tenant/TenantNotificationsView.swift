
import SwiftUI
import FirebaseFirestore

struct TenantNotificationsView: View {
    @ObservedObject var vm: TenantViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showClearConfirm = false

    private var unreadCount: Int { vm.notifications.filter { !$0.isRead }.count }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()
                
                if vm.isLoading && vm.notifications.isEmpty {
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
                } else if vm.notifications.isEmpty {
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
                            
                            Text("Request approvals and work order updates will appear here")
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
                            ForEach(vm.notifications) { notif in
                                TenantNotificationRowView(
                                    notification: notif,
                                    onMarkRead: {
                                        Task {
                                            await vm.markNotificationRead(notif)
                                        }
                                    },
                                    onDelete: {
                                        Task {
                                            await vm.deleteNotification(notif)
                                        }
                                    }
                                )
                                .padding(.horizontal, 16)
                            }
                        }
                        .padding(.vertical, 8)
                    }
                    .refreshable {
                        await vm.loadNotifications()
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(.blue)
                }
                
                ToolbarItem(placement: .principal) {
                    Text(unreadCount > 0 ? "Alerts (\(unreadCount))" : "Alerts")
                        .font(.headline)
                        .foregroundColor(.primary)
                }
                
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        if unreadCount > 0 {
                            Button {
                                Task {
                                    await vm.markAllNotificationsRead()
                                    UIAccessibility.post(notification: .announcement, argument: "All notifications marked as read")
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
                        .disabled(vm.notifications.isEmpty)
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
                        await vm.clearAllNotifications()
                        UIAccessibility.post(notification: .announcement, argument: "All notifications cleared")
                    }
                }
                Button("Cancel", role: .cancel) {}
            }
        }
        .task {
            await vm.loadNotifications()
        }
    }
    
    @ViewBuilder
    private func TenantNotificationRowView(notification: AppNotification, onMarkRead: @escaping () -> Void, onDelete: @escaping () -> Void) -> some View {
        let type = notification.type.uppercased()
        let iconName: String = {
            if type.contains("APPROVED") { return "checkmark.circle.fill" }
            if type.contains("REJECTED") { return "xmark.circle.fill" }
            if type.contains("COMPLETED") { return "wrench.and.screwdriver.fill" }
            if type.contains("ASSIGNED") { return "person.fill.badge.plus" }
            return "bell.fill"
        }()
        
        let iconColor: Color = {
            if type.contains("APPROVED") || type.contains("COMPLETED") { return .green }
            if type.contains("REJECTED") { return .red }
            if type.contains("ASSIGNED") { return .blue }
            return .orange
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
                    await vm.deleteNotification(notification)
                }
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
        .swipeActions(edge: .leading) {
            if !notification.isRead {
                Button {
                    Task {
                        await vm.markNotificationRead(notification)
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
}
