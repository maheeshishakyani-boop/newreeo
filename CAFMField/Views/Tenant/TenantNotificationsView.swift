//
//  TenantNotificationsView.swift
//  CAFMField
//
//  Created by maheeshi on 2026-05-07.
//

import SwiftUI
import FirebaseFirestore  
// MARK: - Tenant Notifications View
// Separate file per project requirements.
// Tenant receives: Work Request Approved/Rejected, Work Order Assigned, Work Order Completed.

struct TenantNotificationsView: View {
    @ObservedObject var vm: TenantViewModel
    @State private var showClearConfirm = false

    private var unreadCount: Int { vm.notifications.filter { !$0.isRead }.count }

    var body: some View {
        NavigationStack {
            Group {
                if vm.notifications.isEmpty {
                    AppEmptyState(
                        icon: "bell.slash",
                        title: "No Notifications",
                        subtitle: "Request approvals and work order updates appear here"
                    )
                } else {
                    List {
                        ForEach(vm.notifications) { notif in
                            notifRow(notif)
                                .listRowBackground(
                                    notif.isRead ? Color.clear : AppTheme.primarySoft
                                )
                                .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
                                .listRowSeparator(.hidden)
                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                    Button(role: .destructive) {
                                        Task { await vm.deleteNotification(notif) }
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                                .swipeActions(edge: .leading) {
                                    if !notif.isRead {
                                        Button {
                                            Task { await vm.markNotificationRead(notif) }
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
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        if unreadCount > 0 {
                            Button {
                                Task { await vm.markAllNotificationsRead() }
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
                    Task { await vm.clearAllNotifications() }
                }
                Button("Cancel", role: .cancel) {}
            }
            .task { vm.loadNotifications() }
        }
    }

    // MARK: - Row
    @ViewBuilder
    private func notifRow(_ notif: AppNotification) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Circle()
                .fill(notif.isRead ? Color.clear : AppTheme.primary)
                .frame(width: 8, height: 8)
                .padding(.top, 7)

            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(rowColor(notif.type).opacity(0.12))
                    .frame(width: 42, height: 42)
                Image(systemName: rowIcon(notif.type))
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(rowColor(notif.type))
            }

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
            Task { await vm.markNotificationRead(notif) }
        }
    }

    private func rowIcon(_ type: String) -> String {
        let t = type.uppercased()
        if t.contains("APPROVED")   { return "checkmark.circle.fill" }
        if t.contains("REJECTED")   { return "xmark.circle.fill" }
        if t.contains("COMPLETED")  { return "wrench.and.screwdriver.fill" }
        if t.contains("ASSIGNED")   { return "person.fill.badge.plus" }
        return "bell.fill"
    }

    private func rowColor(_ type: String) -> Color {
        let t = type.uppercased()
        if t.contains("APPROVED") || t.contains("COMPLETED") { return AppTheme.success }
        if t.contains("REJECTED")  { return AppTheme.danger }
        if t.contains("ASSIGNED")  { return AppTheme.primary }
        return AppTheme.warning
    }
}
