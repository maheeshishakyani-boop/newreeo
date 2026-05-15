//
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
//
//    @Environment(\.accessibilityReduceMotion) private var reduceMotion
//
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
//                // FIX: explicit HStack with fixed spacing prevents overlap
//                ToolbarItem(placement: .navigationBarTrailing) {
//                    HStack(spacing: 8) {
//                        notificationButton
//                        ProfileAvatarButton().environmentObject(authVM)
//                    }
//                }
//            }
//            .sheet(isPresented: $showNotifications) { TenantNotificationsView(vm: vm) }
//            .navigationDestination(isPresented: $navigateToRequests) { TenantRequestListView(vm: vm) }
//            .navigationDestination(isPresented: $navigateToScan)     { TenantQRScanView(vm: vm) }
//            .task {
//                await vm.loadDashboard()
//                vm.loadNotifications()
//                if reduceMotion { animateCards = true } else {
//                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) { animateCards = true }
//                }
//                UIAccessibility.post(notification: .announcement,
//                    argument: "Dashboard loaded: \(vm.totalRequests) requests")
//            }
//            .refreshable { await vm.loadDashboard() }
//        }
//    }
//
//    // MARK: - Notification Button
//    // Uses .overlay(alignment: .topTrailing) + .offset so the badge sits
//    // inside the button frame and never clips into the adjacent profile avatar.
//    private var notificationButton: some View {
//        Button { showNotifications = true } label: {
//            ZStack {
//                Circle()
//                    .fill(AppTheme.primarySoft)
//                    .frame(width: AppTheme.minTouchTarget, height: AppTheme.minTouchTarget)
//                Image(systemName: "bell.fill")
//                    .foregroundColor(AppTheme.primary)
//                    .font(.callout)
//                    .accessibilityHidden(true)
//            }
//            // Badge anchored top-right inside the same frame
//            .overlay(alignment: .topTrailing) {
//                if unreadCount > 0 {
//                    Circle()
//                        .fill(AppTheme.danger)
//                        .frame(width: 10, height: 10)
//                        .overlay(Circle().stroke(AppTheme.background, lineWidth: 1.5))
//                        .offset(x: -2, y: 2)   // keeps badge inside the 44pt circle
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
//                    .fill(LinearGradient(
//                        colors: [AppTheme.purple, AppTheme.purple.opacity(0.7)],
//                        startPoint: .topLeading, endPoint: .bottomTrailing))
//                    .frame(width: 56, height: 56)
//                Text(initials).font(.title3.weight(.bold)).foregroundStyle(.white)
//            }
//            .accessibilityHidden(true)
//
//            VStack(alignment: .leading, spacing: 4) {
//                Text("Welcome back,").font(.subheadline).foregroundColor(AppTheme.textSecondary)
//                Text(authVM.currentUser?.fullName ?? "Tenant").font(.title2.bold()).foregroundColor(AppTheme.textPrimary)
//                Text("Facility Tenant")
//                    .font(.caption).foregroundColor(AppTheme.purple)
//                    .padding(.horizontal, 8).padding(.vertical, 2)
//                    .background(AppTheme.purpleSoft, in: Capsule())
//            }
//            Spacer()
//        }
//        .padding(16).appCard()
//        .padding(.horizontal, 16).padding(.top, 8)
//        .accessibilityElement(children: .combine)
//        .accessibilityLabel("Welcome back, \(authVM.currentUser?.fullName ?? "Tenant"), Facility Tenant")
//    }
//
//    // MARK: - Stats Section
//    private var statsSection: some View {
//        HStack(spacing: 12) {
//            DashStat(title: "Requests",  value: vm.totalRequests,     icon: "doc.text.fill",    color: AppTheme.primary, soft: AppTheme.primarySoft, animate: animateCards)
//            DashStat(title: "Approved",  value: vm.approvedCount,     icon: "checkmark.circle.fill", color: AppTheme.success, soft: AppTheme.successSoft, animate: animateCards)
//            DashStat(title: "Completed", value: vm.completedOrderCount, icon: "checkmark.seal.fill", color: AppTheme.purple, soft: AppTheme.purpleSoft, animate: animateCards)
//        }
//        .padding(.horizontal, 16)
//    }
//
//    // MARK: - Recent Requests
//    private var recentRequestsSection: some View {
//        VStack(alignment: .leading, spacing: 12) {
//            HStack {
//                Text("Recent Requests").font(.headline).foregroundColor(AppTheme.textPrimary)
//                    .accessibilityAddTraits(.isHeader)
//                Spacer()
//                if !vm.workRequests.isEmpty {
//                    Button("See All") { navigateToRequests = true }
//                        .font(.subheadline).foregroundColor(AppTheme.primary)
//                        .frame(minHeight: AppTheme.minTouchTarget)
//                        .accessibilityLabel("See all requests")
//                }
//            }
//            .padding(.horizontal, 16)
//
//            if vm.isLoading && vm.workRequests.isEmpty {
//                HStack { Spacer(); ProgressView().tint(AppTheme.primary); Spacer() }
//                    .padding(.vertical, 28).appCard().padding(.horizontal, 16)
//                    .accessibilityLabel("Loading requests")
//            } else if vm.workRequests.isEmpty {
//                AppEmptyState(icon: "doc.text", title: "No Requests Yet",
//                              subtitle: "Scan an asset QR code to report your first issue")
//                    .padding(.horizontal, 16)
//            } else {
//                VStack(spacing: 10) {
//                    ForEach(vm.workRequests.prefix(5)) { request in
//                        NavigationLink { TenantRequestDetailView(vm: vm, request: request) } label: {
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
//    // MARK: - Quick Access
//    private var quickAccessSection: some View {
//        VStack(alignment: .leading, spacing: 14) {
//            Text("Quick Access").font(.headline).foregroundColor(AppTheme.textPrimary)
//                .padding(.horizontal, 16).accessibilityAddTraits(.isHeader)
//
//            LazyVGrid(columns: [
//                GridItem(.flexible(), spacing: 12),
//                GridItem(.flexible(), spacing: 12),
//                GridItem(.flexible(), spacing: 12)
//            ], spacing: 12) {
//                Button { navigateToScan = true } label: {
//                    QuickIcon(title: "Scan QR", icon: "qrcode.viewfinder", color: AppTheme.primary, soft: AppTheme.primarySoft)
//                }.buttonStyle(.plain)
//                 .accessibilityLabel("Scan QR Code").accessibilityHint("Opens the QR scanner")
//
//                Button { navigateToRequests = true } label: {
//                    QuickIcon(title: "My Requests", icon: "doc.text.fill", color: AppTheme.warning, soft: AppTheme.warningSoft)
//                }.buttonStyle(.plain)
//                 .accessibilityLabel("My Requests").accessibilityHint("View all your requests")
//
//                Button { showNotifications = true } label: {
//                    QuickIcon(title: "Alerts", icon: "bell.fill", color: AppTheme.info, soft: AppTheme.infoSoft)
//                }.buttonStyle(.plain)
//                 .accessibilityLabel("Alerts").accessibilityHint("View notifications")
//            }
//            .padding(.horizontal, 16)
//        }
//    }
//
//    private var initials: String {
//        let f = authVM.currentUser?.firstName.prefix(1) ?? ""
//        let l = authVM.currentUser?.lastName.prefix(1) ?? ""
//        return "\(f)\(l)".uppercased()
//    }
//}


// TenantDashboardView.swift
// CAFMField  — UPDATED
//
// Changes vs original:
//  1. Offline mode banner when effectivelyConnected == false
//  2. Pending offline badge on the Requests stat card
//  3. DEBUG-only "Simulate Offline" toggle button for Xcode Simulator testing
//     (disappears in Release builds — safe to ship)

import SwiftUI

struct TenantDashboardView: View {
    @ObservedObject var vm: TenantViewModel
    @EnvironmentObject var authVM: AuthViewModel
    @ObservedObject private var network = NetworkMonitor.shared

    @State private var animateCards    = false
    @State private var showNotifications = false
    @State private var navigateToRequests = false
    @State private var navigateToScan     = false

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var unreadCount: Int { vm.notifications.filter { !$0.isRead }.count }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {

                    // ── Offline banner ───────────────────────────────
                    if !network.effectivelyConnected {
                        offlineBanner
                            .padding(.horizontal, 16)
                            .padding(.top, 8)
                    }

                    welcomeSection
                    statsSection
                    recentRequestsSection
                    quickAccessSection

                    // ── DEBUG: Simulator offline toggle ──────────────
                    #if DEBUG
                    debugOfflineToggle
                        .padding(.horizontal, 16)
                        .padding(.bottom, 8)
                    #endif
                }
                .padding(.bottom, 32)
            }
            .background(AppTheme.background)
            .navigationTitle("Dashboard")
            .navigationBarTitleDisplayMode(.inline)
            .navAppearance()
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack(spacing: 8) {
                        notificationButton
                        ProfileAvatarButton().environmentObject(authVM)
                    }
                }
            }
            .sheet(isPresented: $showNotifications) {
                TenantNotificationsView(vm: vm)
            }
            .navigationDestination(isPresented: $navigateToRequests) {
                TenantRequestListView(vm: vm)
            }
            .navigationDestination(isPresented: $navigateToScan) {
                TenantQRScanView(vm: vm)
            }
            .task {
                await vm.loadDashboard()
                vm.loadNotifications()
                vm.refreshPendingCount()
                if reduceMotion { animateCards = true }
                else { withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) { animateCards = true } }
            }
            .onReceive(NotificationCenter.default.publisher(for: .offlineWorkRequestSynced)) { _ in
                Task {
                    await vm.loadDashboard()
                    vm.refreshPendingCount()
                }
            }
            .refreshable {
                await vm.loadDashboard()
                await vm.syncOfflineRequests()
            }
        }
    }

    // MARK: - Offline Banner

    private var offlineBanner: some View {
        HStack(spacing: 12) {
            Image(systemName: "wifi.slash")
                .font(.title3).foregroundColor(.white)
            VStack(alignment: .leading, spacing: 2) {
                Text("Offline Mode")
                    .font(.subheadline.weight(.bold)).foregroundColor(.white)
                if vm.pendingOfflineCount > 0 {
                    Text("\(vm.pendingOfflineCount) request(s) waiting to upload")
                        .font(.caption).foregroundColor(.white.opacity(0.9))
                } else {
                    Text("You can still submit requests — they'll sync when you reconnect.")
                        .font(.caption).foregroundColor(.white.opacity(0.9))
                }
            }
            Spacer()
            if vm.pendingOfflineCount > 0 {
                Text("\(vm.pendingOfflineCount)")
                    .font(.headline.bold()).foregroundColor(.orange)
                    .padding(.horizontal, 10).padding(.vertical, 5)
                    .background(Color.white, in: Capsule())
            }
        }
        .padding(14)
        .background(Color.orange, in: RoundedRectangle(cornerRadius: 12))
        .accessibilityElement(children: .combine)
        .accessibilityLabel(
            vm.pendingOfflineCount > 0
            ? "Offline. \(vm.pendingOfflineCount) request(s) waiting to upload."
            : "Offline mode. Requests will sync when internet returns."
        )
    }

    // MARK: - Notification Button

    private var notificationButton: some View {
        Button { showNotifications = true } label: {
            ZStack {
                Circle().fill(AppTheme.primarySoft)
                    .frame(width: AppTheme.minTouchTarget, height: AppTheme.minTouchTarget)
                Image(systemName: "bell.fill").foregroundColor(AppTheme.primary).font(.callout)
            }
            .overlay(alignment: .topTrailing) {
                if unreadCount > 0 {
                    Circle().fill(AppTheme.danger).frame(width: 10, height: 10)
                        .overlay(Circle().stroke(AppTheme.background, lineWidth: 1.5))
                        .offset(x: -2, y: 2)
                }
            }
        }
        .accessibilityLabel(unreadCount > 0 ? "Notifications, \(unreadCount) unread" : "Notifications")
    }

    // MARK: - Welcome Section

    private var welcomeSection: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(LinearGradient(colors: [AppTheme.purple, AppTheme.purple.opacity(0.7)],
                                        startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 56, height: 56)
                Text(initials).font(.title3.weight(.bold)).foregroundStyle(.white)
            }
            .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text("Welcome back,").font(.subheadline).foregroundColor(AppTheme.textSecondary)
                Text(authVM.currentUser?.fullName ?? "Tenant").font(.title2.bold())
                    .foregroundColor(AppTheme.textPrimary)
                Text("Facility Tenant").font(.caption).foregroundColor(AppTheme.purple)
                    .padding(.horizontal, 8).padding(.vertical, 2)
                    .background(AppTheme.purpleSoft, in: Capsule())
            }
            Spacer()
        }
        .padding(16).appCard()
        .padding(.horizontal, 16).padding(.top, 8)
    }

    // MARK: - Stats Section
    // Pending offline count is shown as an orange badge below the Requests card.

    private var statsSection: some View {
        VStack(spacing: 8) {
            HStack(spacing: 12) {
                DashStat(title: "Requests",  value: vm.totalRequests,
                         icon: "doc.text.fill",       color: AppTheme.primary, soft: AppTheme.primarySoft, animate: animateCards)
                DashStat(title: "Approved",  value: vm.approvedCount,
                         icon: "checkmark.circle.fill", color: AppTheme.success, soft: AppTheme.successSoft, animate: animateCards)
                DashStat(title: "Completed", value: vm.completedOrderCount,
                         icon: "checkmark.seal.fill", color: AppTheme.purple, soft: AppTheme.purpleSoft, animate: animateCards)
            }
            if vm.pendingOfflineCount > 0 {
                HStack(spacing: 8) {
                    Image(systemName: "tray.and.arrow.down.fill")
                        .font(.caption).foregroundColor(.orange)
                    Text("\(vm.pendingOfflineCount) request(s) saved offline — will upload when connected")
                        .font(.caption).foregroundColor(.orange)
                    Spacer()
                }
                .padding(.horizontal, 6)
            }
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
                        .frame(minHeight: 44)
                }
            }
            .padding(.horizontal, 16)

            if vm.workRequests.isEmpty {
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
                    QuickIcon(title: "Scan QR", icon: "qrcode.viewfinder",
                              color: AppTheme.primary, soft: AppTheme.primarySoft)
                }.buttonStyle(.plain)
                Button { navigateToRequests = true } label: {
                    QuickIcon(title: "My Requests", icon: "doc.text.fill",
                              color: AppTheme.warning, soft: AppTheme.warningSoft)
                }.buttonStyle(.plain)
                Button { showNotifications = true } label: {
                    QuickIcon(title: "Alerts", icon: "bell.fill",
                              color: AppTheme.info, soft: AppTheme.infoSoft)
                }.buttonStyle(.plain)
            }
            .padding(.horizontal, 16)
        }
    }

    // MARK: - DEBUG Offline Toggle

    #if DEBUG
    /// Visible ONLY in Debug builds.
    /// Tap to toggle simulated offline mode so you can test without
    /// disconnecting your Mac from the internet.
    private var debugOfflineToggle: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("DEBUG — TESTING ONLY")
                .font(.caption2.weight(.bold))
                .foregroundColor(.red)

            Button {
                NetworkMonitor.shared.simulateOffline.toggle()
                vm.refreshPendingCount()
            } label: {
                HStack {
                    Image(systemName: network.simulateOffline ? "wifi.slash" : "wifi")
                    Text(network.simulateOffline ? "Tap to Simulate Going Online" : "Tap to Simulate Offline Mode")
                        .font(.subheadline.weight(.semibold))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(network.simulateOffline ? Color.red.opacity(0.15) : Color.green.opacity(0.15),
                            in: RoundedRectangle(cornerRadius: 10))
                .foregroundColor(network.simulateOffline ? .red : .green)
                .overlay(RoundedRectangle(cornerRadius: 10)
                    .stroke(network.simulateOffline ? Color.red.opacity(0.4) : Color.green.opacity(0.4),
                            lineWidth: 1))
            }
            .buttonStyle(.plain)

            if vm.pendingOfflineCount > 0 {
                Button {
                    Task { await vm.syncOfflineRequests() }
                } label: {
                    HStack {
                        Image(systemName: "arrow.triangle.2.circlepath")
                        Text("Force Sync Now (\(vm.pendingOfflineCount) pending)")
                            .font(.subheadline.weight(.semibold))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color.blue.opacity(0.12), in: RoundedRectangle(cornerRadius: 10))
                    .foregroundColor(.blue)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(14)
        .background(Color.red.opacity(0.05), in: RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.red.opacity(0.3), lineWidth: 1))
    }
    #endif

    private var initials: String {
        let f = authVM.currentUser?.firstName.prefix(1) ?? ""
        let l = authVM.currentUser?.lastName.prefix(1) ?? ""
        return "\(f)\(l)".uppercased()
    }
}
