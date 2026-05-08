//// Views/Tenant/TenantDashboardView.swift
//
//import SwiftUI
//
//struct TenantDashboardView: View {
//    @ObservedObject var vm: TenantViewModel
//    @EnvironmentObject var authVM: AuthViewModel
//
//    @State private var animateCards = false
//    @State private var showNotifications = false
//    @State private var navigateToRequests = false
//    @State private var navigateToScan = false
//    @Environment(\.accessibilityReduceMotion) private var reduceMotion
//
//    // MARK: - Computed
//    private var unreadCount: Int { vm.notifications.filter { !$0.isRead }.count }
//
//    var body: some View {
//        NavigationStack {
//            ScrollView {
//                VStack(spacing: 24) {
//                    welcomeSection
//                    statsSection
//                    recentRequestsSection
//                    quickAccessSection
//                }
//                .padding(.bottom, 32)
//            }
//            .background(AppTheme.background)
//            .navigationTitle("Dashboard")
//            .navigationBarTitleDisplayMode(.inline)
//            .navAppearance()
//            .toolbar {
//                ToolbarItem(placement: .navigationBarTrailing) {
//                    HStack(spacing: 14) {
//                        notificationButton
//                        ProfileAvatarButton().environmentObject(authVM)
//                    }
//                }
//            }
//            // Sheets & destinations
//            .sheet(isPresented: $showNotifications) {
//                TenantNotificationsView(vm: vm)
//            }
//            .navigationDestination(isPresented: $navigateToRequests) {
//                TenantRequestListView(vm: vm)
//            }
//            .navigationDestination(isPresented: $navigateToScan) {
//                TenantQRScanView(vm: vm)
//            }
//            // Load data
//            .task {
//                await vm.loadDashboard()
//                vm.loadNotifications()
//                if reduceMotion {
//                    animateCards = true
//                } else {
//                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
//                        animateCards = true
//                    }
//                }
//                UIAccessibility.post(
//                    notification: .announcement,
//                    argument: "Dashboard loaded: \(vm.totalRequests) requests"
//                )
//            }
//            .refreshable { await vm.loadDashboard() }
//        }
//    }
//
//    // MARK: - Notifications Button
//    private var notificationButton: some View {
//        Button { showNotifications = true } label: {
//            ZStack(alignment: .topTrailing) {
//                Circle()
//                    .fill(AppTheme.primarySoft)
//                    .frame(width: AppTheme.minTouchTarget, height: AppTheme.minTouchTarget)
//                Image(systemName: "bell.fill")
//                    .foregroundColor(AppTheme.primary)
//                    .font(.callout)
//                    .accessibilityHidden(true)
//                if unreadCount > 0 {
//                    Circle()
//                        .fill(AppTheme.danger)
//                        .frame(width: 9, height: 9)
//                        .padding(6)
//                }
//            }
//        }
//        .accessibilityLabel(unreadCount > 0 ? "Notifications, \(unreadCount) unread" : "Notifications")
//        .accessibilityHint("Opens your notification centre")
//    }
//
//    // MARK: - Welcome Section
//    private var welcomeSection: some View {
//        HStack(spacing: 14) {
//            ZStack {
//                Circle()
//                    .fill(
//                        LinearGradient(
//                            colors: [AppTheme.purple, AppTheme.purple.opacity(0.7)],
//                            startPoint: .topLeading,
//                            endPoint: .bottomTrailing
//                        )
//                    )
//                    .frame(width: 56, height: 56)
//                Text(initials)
//                    .font(.title3.weight(.bold))
//                    .foregroundStyle(.white)
//            }
//            .accessibilityHidden(true)
//
//            VStack(alignment: .leading, spacing: 4) {
//                Text("Welcome back,")
//                    .font(.subheadline)
//                    .foregroundColor(AppTheme.textSecondary)
//                Text(authVM.currentUser?.fullName ?? "Tenant")
//                    .font(.title2.bold())
//                    .foregroundColor(AppTheme.textPrimary)
//                Text("Facility Tenant")
//                    .font(.caption)
//                    .foregroundColor(AppTheme.purple)
//                    .padding(.horizontal, 8)
//                    .padding(.vertical, 2)
//                    .background(AppTheme.purpleSoft, in: Capsule())
//            }
//            Spacer()
//        }
//        .padding(16)
//        .appCard()
//        .padding(.horizontal, 16)
//        .padding(.top, 8)
//        .accessibilityElement(children: .combine)
//        .accessibilityLabel("Welcome back, \(authVM.currentUser?.fullName ?? "Tenant"), Facility Tenant")
//    }
//
//    // MARK: - Stats Section
//    private var statsSection: some View {
//        HStack(spacing: 12) {
//            DashStat(
//                title: "Requests",
//                value: vm.totalRequests,
//                icon: "doc.text.fill",
//                color: AppTheme.primary,
//                soft: AppTheme.primarySoft,
//                animate: animateCards
//            )
//            DashStat(
//                title: "Approved",
//                value: vm.approvedCount,
//                icon: "checkmark.circle.fill",
//                color: AppTheme.success,
//                soft: AppTheme.successSoft,
//                animate: animateCards
//            )
//            DashStat(
//                title: "Completed",
//                value: vm.completedOrderCount,
//                icon: "checkmark.seal.fill",
//                color: AppTheme.purple,
//                soft: AppTheme.purpleSoft,
//                animate: animateCards
//            )
//        }
//        .padding(.horizontal, 16)
//    }
//
//    // MARK: - Recent Requests Section
//    private var recentRequestsSection: some View {
//        VStack(alignment: .leading, spacing: 12) {
//            HStack {
//                Text("Recent Requests")
//                    .font(.headline)
//                    .foregroundColor(AppTheme.textPrimary)
//                    .accessibilityAddTraits(.isHeader)
//                Spacer()
//                if !vm.workRequests.isEmpty {
//                    Button("See All") { navigateToRequests = true }
//                        .font(.subheadline)
//                        .foregroundColor(AppTheme.primary)
//                        .frame(minHeight: AppTheme.minTouchTarget)
//                        .accessibilityLabel("See all requests")
//                        .accessibilityHint("Opens the full list of your work requests")
//                }
//            }
//            .padding(.horizontal, 16)
//
//            if vm.isLoading && vm.workRequests.isEmpty {
//                HStack {
//                    Spacer()
//                    ProgressView().tint(AppTheme.primary)
//                    Spacer()
//                }
//                .padding(.vertical, 28)
//                .appCard()
//                .padding(.horizontal, 16)
//                .accessibilityLabel("Loading requests")
//
//            } else if vm.workRequests.isEmpty {
//                AppEmptyState(
//                    icon: "doc.text",
//                    title: "No Requests Yet",
//                    subtitle: "Scan an asset QR code to report your first issue"
//                )
//                .padding(.horizontal, 16)
//
//            } else {
//                VStack(spacing: 10) {
//                    ForEach(vm.workRequests.prefix(5)) { request in
//                        NavigationLink {
//                            TenantRequestDetailView(vm: vm, request: request)
//                        } label: {
//                            TenantWorkRequestCard(request: request)
//                        }
//                        .buttonStyle(.plain)
//                        .accessibilityLabel(
//                            "\(request.requestNumber), status \(request.status.rawValue.lowercased()), priority \(request.priority.rawValue.lowercased())"
//                        )
//                        .accessibilityHint("Double-tap to view request details")
//                    }
//                }
//                .padding(.horizontal, 16)
//            }
//        }
//    }
//
//    // MARK: - Quick Access Section
//    private var quickAccessSection: some View {
//        VStack(alignment: .leading, spacing: 14) {
//            Text("Quick Access")
//                .font(.headline)
//                .foregroundColor(AppTheme.textPrimary)
//                .padding(.horizontal, 16)
//                .accessibilityAddTraits(.isHeader)
//
//            LazyVGrid(
//                columns: [
//                    GridItem(.flexible(), spacing: 12),
//                    GridItem(.flexible(), spacing: 12),
//                    GridItem(.flexible(), spacing: 12)
//                ],
//                spacing: 12
//            ) {
//                Button { navigateToScan = true } label: {
//                    QuickIcon(
//                        title: "Scan QR",
//                        icon: "qrcode.viewfinder",
//                        color: AppTheme.primary,
//                        soft: AppTheme.primarySoft
//                    )
//                }
//                .buttonStyle(.plain)
//                .accessibilityLabel("Scan QR Code")
//                .accessibilityHint("Opens the QR scanner to report an asset issue")
//
//                Button { navigateToRequests = true } label: {
//                    QuickIcon(
//                        title: "My Requests",
//                        icon: "doc.text.fill",
//                        color: AppTheme.warning,
//                        soft: AppTheme.warningSoft
//                    )
//                }
//                .buttonStyle(.plain)
//                .accessibilityLabel("My Requests")
//                .accessibilityHint("View all your submitted work requests")
//
//                Button { showNotifications = true } label: {
//                    QuickIcon(
//                        title: "Alerts",
//                        icon: "bell.fill",
//                        color: AppTheme.info,
//                        soft: AppTheme.infoSoft
//                    )
//                }
//                .buttonStyle(.plain)
//                .accessibilityLabel("Alerts")
//                .accessibilityHint("View your notifications and work order updates")
//            }
//            .padding(.horizontal, 16)
//        }
//    }
//
//    // MARK: - Helpers
//    private var initials: String {
//        let f = authVM.currentUser?.firstName.prefix(1) ?? ""
//        let l = authVM.currentUser?.lastName.prefix(1) ?? ""
//        return "\(f)\(l)".uppercased()
//    }
//}

// Views/Tenant/TenantDashboardView.swift

import SwiftUI

struct TenantDashboardView: View {
    @ObservedObject var vm: TenantViewModel
    @EnvironmentObject var authVM: AuthViewModel

    @State private var animateCards = false
    @State private var showNotifications = false
    @State private var navigateToRequests = false
    @State private var navigateToScan = false

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var unreadCount: Int { vm.notifications.filter { !$0.isRead }.count }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    welcomeSection
                    statsSection
                    recentRequestsSection
                    quickAccessSection
                }
                .padding(.bottom, 32)
            }
            .background(AppTheme.background)
            .navigationTitle("Dashboard")
            .navigationBarTitleDisplayMode(.inline)
            .navAppearance()
            .toolbar {
                // FIX: explicit HStack with fixed spacing prevents overlap
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack(spacing: 8) {
                        notificationButton
                        ProfileAvatarButton().environmentObject(authVM)
                    }
                }
            }
            .sheet(isPresented: $showNotifications) { TenantNotificationsView(vm: vm) }
            .navigationDestination(isPresented: $navigateToRequests) { TenantRequestListView(vm: vm) }
            .navigationDestination(isPresented: $navigateToScan)     { TenantQRScanView(vm: vm) }
            .task {
                await vm.loadDashboard()
                vm.loadNotifications()
                if reduceMotion { animateCards = true } else {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) { animateCards = true }
                }
                UIAccessibility.post(notification: .announcement,
                    argument: "Dashboard loaded: \(vm.totalRequests) requests")
            }
            .refreshable { await vm.loadDashboard() }
        }
    }

    // MARK: - Notification Button
    // Uses .overlay(alignment: .topTrailing) + .offset so the badge sits
    // inside the button frame and never clips into the adjacent profile avatar.
    private var notificationButton: some View {
        Button { showNotifications = true } label: {
            ZStack {
                Circle()
                    .fill(AppTheme.primarySoft)
                    .frame(width: AppTheme.minTouchTarget, height: AppTheme.minTouchTarget)
                Image(systemName: "bell.fill")
                    .foregroundColor(AppTheme.primary)
                    .font(.callout)
                    .accessibilityHidden(true)
            }
            // Badge anchored top-right inside the same frame
            .overlay(alignment: .topTrailing) {
                if unreadCount > 0 {
                    Circle()
                        .fill(AppTheme.danger)
                        .frame(width: 10, height: 10)
                        .overlay(Circle().stroke(AppTheme.background, lineWidth: 1.5))
                        .offset(x: -2, y: 2)   // keeps badge inside the 44pt circle
                }
            }
        }
        .accessibilityLabel(unreadCount > 0 ? "Notifications, \(unreadCount) unread" : "Notifications")
        .accessibilityHint("Opens your notification centre")
    }

    // MARK: - Welcome Section
    private var welcomeSection: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(LinearGradient(
                        colors: [AppTheme.purple, AppTheme.purple.opacity(0.7)],
                        startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 56, height: 56)
                Text(initials).font(.title3.weight(.bold)).foregroundStyle(.white)
            }
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 4) {
                Text("Welcome back,").font(.subheadline).foregroundColor(AppTheme.textSecondary)
                Text(authVM.currentUser?.fullName ?? "Tenant").font(.title2.bold()).foregroundColor(AppTheme.textPrimary)
                Text("Facility Tenant")
                    .font(.caption).foregroundColor(AppTheme.purple)
                    .padding(.horizontal, 8).padding(.vertical, 2)
                    .background(AppTheme.purpleSoft, in: Capsule())
            }
            Spacer()
        }
        .padding(16).appCard()
        .padding(.horizontal, 16).padding(.top, 8)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Welcome back, \(authVM.currentUser?.fullName ?? "Tenant"), Facility Tenant")
    }

    // MARK: - Stats Section
    private var statsSection: some View {
        HStack(spacing: 12) {
            DashStat(title: "Requests",  value: vm.totalRequests,     icon: "doc.text.fill",    color: AppTheme.primary, soft: AppTheme.primarySoft, animate: animateCards)
            DashStat(title: "Approved",  value: vm.approvedCount,     icon: "checkmark.circle.fill", color: AppTheme.success, soft: AppTheme.successSoft, animate: animateCards)
            DashStat(title: "Completed", value: vm.completedOrderCount, icon: "checkmark.seal.fill", color: AppTheme.purple, soft: AppTheme.purpleSoft, animate: animateCards)
        }
        .padding(.horizontal, 16)
    }

    // MARK: - Recent Requests
    private var recentRequestsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Recent Requests").font(.headline).foregroundColor(AppTheme.textPrimary)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                if !vm.workRequests.isEmpty {
                    Button("See All") { navigateToRequests = true }
                        .font(.subheadline).foregroundColor(AppTheme.primary)
                        .frame(minHeight: AppTheme.minTouchTarget)
                        .accessibilityLabel("See all requests")
                }
            }
            .padding(.horizontal, 16)

            if vm.isLoading && vm.workRequests.isEmpty {
                HStack { Spacer(); ProgressView().tint(AppTheme.primary); Spacer() }
                    .padding(.vertical, 28).appCard().padding(.horizontal, 16)
                    .accessibilityLabel("Loading requests")
            } else if vm.workRequests.isEmpty {
                AppEmptyState(icon: "doc.text", title: "No Requests Yet",
                              subtitle: "Scan an asset QR code to report your first issue")
                    .padding(.horizontal, 16)
            } else {
                VStack(spacing: 10) {
                    ForEach(vm.workRequests.prefix(5)) { request in
                        NavigationLink { TenantRequestDetailView(vm: vm, request: request) } label: {
                            TenantWorkRequestCard(request: request)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(
                            "\(request.requestNumber), status \(request.status.rawValue.lowercased()), priority \(request.priority.rawValue.lowercased())"
                        )
                        .accessibilityHint("Double-tap to view request details")
                    }
                }
                .padding(.horizontal, 16)
            }
        }
    }

    // MARK: - Quick Access
    private var quickAccessSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Quick Access").font(.headline).foregroundColor(AppTheme.textPrimary)
                .padding(.horizontal, 16).accessibilityAddTraits(.isHeader)

            LazyVGrid(columns: [
                GridItem(.flexible(), spacing: 12),
                GridItem(.flexible(), spacing: 12),
                GridItem(.flexible(), spacing: 12)
            ], spacing: 12) {
                Button { navigateToScan = true } label: {
                    QuickIcon(title: "Scan QR", icon: "qrcode.viewfinder", color: AppTheme.primary, soft: AppTheme.primarySoft)
                }.buttonStyle(.plain)
                 .accessibilityLabel("Scan QR Code").accessibilityHint("Opens the QR scanner")

                Button { navigateToRequests = true } label: {
                    QuickIcon(title: "My Requests", icon: "doc.text.fill", color: AppTheme.warning, soft: AppTheme.warningSoft)
                }.buttonStyle(.plain)
                 .accessibilityLabel("My Requests").accessibilityHint("View all your requests")

                Button { showNotifications = true } label: {
                    QuickIcon(title: "Alerts", icon: "bell.fill", color: AppTheme.info, soft: AppTheme.infoSoft)
                }.buttonStyle(.plain)
                 .accessibilityLabel("Alerts").accessibilityHint("View notifications")
            }
            .padding(.horizontal, 16)
        }
    }

    private var initials: String {
        let f = authVM.currentUser?.firstName.prefix(1) ?? ""
        let l = authVM.currentUser?.lastName.prefix(1) ?? ""
        return "\(f)\(l)".uppercased()
    }
}
