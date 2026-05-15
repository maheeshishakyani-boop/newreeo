

import SwiftUI
import FirebaseAuth
import FirebaseFirestore

struct TechnicianDashboardView: View {
    @ObservedObject var vm: TechnicianViewModel
    @EnvironmentObject var authVM: AuthViewModel

    @State private var showNotifications    = false
    @State private var animateStats         = false
    @State private var navigateToAssets     = false
    @State private var navigateToSpareParts = false
    @State private var navigateToKPI        = false
    @State private var navigateToSettings   = false
    @State private var navigateToWorkOrders = false
    @State private var notifications: [AppNotification] = []
    @State private var listenerHandle: Any?
    @State private var showClearConfirm = false

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private let fs = FirestoreService.shared

    private var totalOrders: Int { vm.assignedCount + vm.inProgressCount + vm.completedCount }
    private var recentOrders: [WorkOrder] { Array(vm.workOrders.prefix(5)) }
    private var unreadCount: Int { notifications.filter { !$0.isRead }.count }
    private var initials: String {
        let f = authVM.currentUser?.firstName.prefix(1) ?? ""
        let l = authVM.currentUser?.lastName.prefix(1) ?? ""
        return "\(f)\(l)".uppercased()
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Welcome Header Section
                    headerSection
                        .padding(.horizontal, 16)
                    
                    // Stats Section
                    statsSection
                        .padding(.horizontal, 16)
                    
                    // Recent Work Orders Section
                    recentOrdersSection
                        .padding(.horizontal, 16)
                    
                    // Quick Access Section
                    quickAccessSection
                        .padding(.horizontal, 16)
                }
                .padding(.top, 8)
                .padding(.bottom, 32)
            }
            .background(AppTheme.background)
            .navigationTitle("Dashboard")
            .navigationBarTitleDisplayMode(.inline)
            .navAppearance()
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack(spacing: 14) {
                        // Notifications Button
                        Button {
                            showNotifications = true
                        } label: {
                            ZStack {
                                Circle()
                                    .fill(AppTheme.primarySoft)
                                    .frame(width: AppTheme.minTouchTarget,
                                           height: AppTheme.minTouchTarget)
                                Image(systemName: "bell.fill")
                                    .foregroundColor(AppTheme.primary)
                                    .font(.callout)
                                    .accessibilityHidden(true)
                                
                                if unreadCount > 0 {
                                    Text("\(unreadCount)")
                                        .font(.caption2)
                                        .fontWeight(.bold)
                                        .foregroundColor(.white)
                                        .padding(4)
                                        .background(Color.red, in: Circle())
                                        .offset(x: 8, y: -8)
                                }
                            }
                        }
                        .accessibilityLabel("Notifications")
                        .accessibilityHint("Opens your work order notifications")
                        
                        // Profile Avatar Button
                        ProfileAvatarButton().environmentObject(authVM)
                    }
                }
            }
            .refreshable {
                await vm.loadDashboard()
                await vm.loadWorkOrders()
                await vm.loadAssets()
                await loadNotifications()
            }
            .task {
                await vm.loadDashboard()
                await vm.loadWorkOrders()
                await vm.loadAssets()
                await loadNotifications()
                if reduceMotion {
                    animateStats = true
                } else {
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.1)) {
                        animateStats = true
                    }
                }
                UIAccessibility.post(
                    notification: .announcement,
                    argument: "Dashboard loaded: \(totalOrders) work orders, \(vm.assets.count) assets"
                )
            }
            .sheet(isPresented: $showNotifications) {
                TechnicianNotificationsSheet(
                    notifications: notifications,
                    onMarkRead: { notif in
                        Task {
                            await markNotificationRead(notif)
                        }
                    },
                    onDelete: { notif in
                        Task {
                            await deleteNotification(notif)
                        }
                    },
                    onMarkAllRead: {
                        Task {
                            await markAllNotificationsRead()
                        }
                    },
                    onClearAll: {
                        showClearConfirm = true
                    },
                    onDismiss: {
                        showNotifications = false
                    }
                )
                .environmentObject(authVM)
            }
            .confirmationDialog(
                "Clear all notifications?",
                isPresented: $showClearConfirm,
                titleVisibility: .visible
            ) {
                Button("Clear All", role: .destructive) {
                    Task {
                        await clearAllNotifications()
                    }
                }
                Button("Cancel", role: .cancel) {}
            }
            .onDisappear {
                listenerHandle = nil
            }
            .navigationDestination(isPresented: $navigateToWorkOrders) {
                TechWorkOrderListView(vm: vm)
            }
            .navigationDestination(isPresented: $navigateToAssets) {
                TechAssetListView(vm: vm)
            }
            .navigationDestination(isPresented: $navigateToSpareParts) {
                TechSparePartsListView(vm: vm)
            }
            .navigationDestination(isPresented: $navigateToKPI) {
                TechnicianKPIView(vm: vm)
            }
        }
    }

    // MARK: - Welcome Header Section
    private var headerSection: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(LinearGradient(
                        colors: [AppTheme.primary, AppTheme.primary.opacity(0.7)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))
                    .frame(width: 56, height: 56)
                Text(initials)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(.white)
            }
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 4) {
                Text("Welcome back,")
                    .font(.subheadline)
                    .foregroundColor(AppTheme.textSecondary)
                Text(authVM.currentUser?.fullName ?? "Technician")
                    .font(.title3.weight(.bold))
                    .foregroundColor(AppTheme.textPrimary)
                if let spec = authVM.currentUser?.specialization {
                    Text(spec)
                        .font(.caption)
                        .foregroundColor(AppTheme.primary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(AppTheme.primarySoft, in: Capsule())
                }
            }
            Spacer()
        }
        .padding(16)
        .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 16))
        .accessibilityElement(children: .combine)
        .accessibilityLabel(
            "Welcome back, \(authVM.currentUser?.fullName ?? "Technician")" +
            (authVM.currentUser?.specialization.map { ", \($0)" } ?? "")
        )
    }

    // MARK: - Stats Section
    private var statsSection: some View {
        HStack(spacing: 12) {
            TechStatCard(
                title:   "Work Orders",
                value:   totalOrders,
                icon:    "clipboard.fill",
                color:   AppTheme.primary,
                soft:    AppTheme.primarySoft,
                animate: animateStats
            )
            TechStatCard(
                title:   "In Progress",
                value:   vm.inProgressCount,
                icon:    "wrench.fill",
                color:   AppTheme.warning,
                soft:    AppTheme.warningSoft,
                animate: animateStats
            )
            TechStatCard(
                title:   "My Assets",
                value:   vm.assets.count,
                icon:    "mappin.circle.fill",
                color:   AppTheme.success,
                soft:    AppTheme.successSoft,
                animate: animateStats
            )
        }
    }

    // MARK: - Recent Work Orders
    private var recentOrdersSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Recent Work Orders")
                    .font(.headline)
                    .foregroundColor(AppTheme.textPrimary)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                if !vm.workOrders.isEmpty {
                    Button("See All") { navigateToWorkOrders = true }
                        .font(.subheadline.weight(.medium))
                        .foregroundColor(AppTheme.primary)
                        .frame(minHeight: 44)
                        .accessibilityLabel("See all work orders")
                        .accessibilityHint("Opens the full list of work orders")
                }
            }

            if recentOrders.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "clipboard")
                        .font(.title2)
                        .foregroundColor(AppTheme.textTertiary)
                        .accessibilityHidden(true)
                    Text("No work orders yet")
                        .font(.subheadline)
                        .foregroundColor(AppTheme.textSecondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 28)
                .appCard()
                .accessibilityElement(children: .combine)
                .accessibilityLabel("No work orders yet")
            } else {
                VStack(spacing: 10) {
                    ForEach(recentOrders) { order in
                        NavigationLink {
                            TechWorkOrderDetailView(vm: vm, order: order)
                        } label: {
                            recentOrderRow(order)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(
                            "\(order.orderNumber), \(order.assetName), status \(order.status.rawValue.replacingOccurrences(of: "_", with: " ").lowercased()), priority \(order.priority.rawValue.lowercased())"
                        )
                        .accessibilityHint("Double-tap to view work order details")
                    }
                }
            }
        }
    }
    
    private func recentOrderRow(_ order: WorkOrder) -> some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.priSoft(order.priority))
                    .frame(width: 44, height: 44)
                Image(systemName: "clipboard.fill")
                    .foregroundColor(Color.priColor(order.priority))
                    .accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(order.orderNumber)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(AppTheme.textPrimary)
                Text(order.assetName)
                    .font(.caption)
                    .foregroundColor(AppTheme.textSecondary)
                    .lineLimit(1)
            }
            Spacer()
            StatusBadge.forOrderStatus(order.status)
            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundColor(AppTheme.textTertiary)
                .accessibilityHidden(true)
        }
        .padding(14)
        .appCard()
    }

    // MARK: - Quick Access Section (Only 4 items: Assets, Orders, Spare Parts, KPI)
    private var quickAccessSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Quick Access")
                .font(.headline)
                .foregroundColor(AppTheme.textPrimary)
                .accessibilityAddTraits(.isHeader)

            LazyVGrid(
                columns: [
                    GridItem(.flexible(), spacing: 12),
                    GridItem(.flexible(), spacing: 12)
                ],
                spacing: 12
            ) {
                // Assets
                NavigationLink {
                    TechAssetListView(vm: vm)
                } label: {
                    QuickAccessCard(
                        title: "Assets",
                        icon: "mappin.circle.fill",
                        color: AppTheme.primary
                    )
                }
                .accessibilityLabel("Assets")
                .accessibilityHint("Opens your assigned assets")

                // Work Orders
                NavigationLink {
                    TechWorkOrderListView(vm: vm)
                } label: {
                    QuickAccessCard(
                        title: "Work Orders",
                        icon: "clipboard.fill",
                        color: AppTheme.info
                    )
                }
                .accessibilityLabel("Work Orders")
                .accessibilityHint("View all your work orders")

                // Spare Parts
                NavigationLink {
                    TechSparePartsListView(vm: vm)
                } label: {
                    QuickAccessCard(
                        title: "Spare Parts",
                        icon: "shippingbox.fill",
                        color: AppTheme.purple
                    )
                }
                .accessibilityLabel("Spare Parts")
                .accessibilityHint("Request and view spare parts")

                // KPI Dashboard
                NavigationLink {
                    TechnicianKPIView(vm: vm)
                } label: {
                    QuickAccessCard(
                        title: "KPI",
                        icon: "chart.bar.fill",
                        color: AppTheme.danger
                    )
                }
                .accessibilityLabel("KPI Dashboard")
                .accessibilityHint("View your performance metrics")
            }
        }
    }

    // MARK: - Notification Methods
    private func loadNotifications() async {
        guard let uid = authVM.currentUser?.id else { return }
        do {
            notifications = try await fs.fetchNotifications(userId: uid)
        } catch {
            print("❌ Failed to load notifications: \(error)")
        }
        
        listenerHandle = fs.listenToNotifications(userId: uid) { updated in
            DispatchQueue.main.async {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    self.notifications = updated
                }
            }
        }
    }
    
    private func markNotificationRead(_ notification: AppNotification) async {
        guard let id = notification.id else { return }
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
    
    private func markAllNotificationsRead() async {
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
    
    private func deleteNotification(_ notification: AppNotification) async {
        guard let id = notification.id else { return }
        try? await fs.deleteNotification(id: id)
        
        await MainActor.run {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                notifications.removeAll { $0.id == id }
            }
        }
        UIAccessibility.post(notification: .announcement, argument: "Notification deleted")
    }
    
    private func clearAllNotifications() async {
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

// MARK: - Quick Access Card
struct QuickAccessCard: View {
    let title: String
    let icon: String
    let color: Color

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(color.opacity(0.12))
                    .frame(width: 40, height: 40)
                Image(systemName: icon)
                    .font(.body.weight(.semibold))
                    .foregroundColor(color)
                    .accessibilityHidden(true)
            }
            Text(title)
                .font(.subheadline.weight(.medium))
                .foregroundColor(AppTheme.textPrimary)
                .multilineTextAlignment(.leading)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundColor(AppTheme.textTertiary)
                .accessibilityHidden(true)
        }
        .padding(14)
        .frame(minHeight: AppTheme.minTouchTarget)
        .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 14))
    }
}

// MARK: - Technician Notifications Sheet
struct TechnicianNotificationsSheet: View {
    let notifications: [AppNotification]
    let onMarkRead: (AppNotification) -> Void
    let onDelete: (AppNotification) -> Void
    let onMarkAllRead: () -> Void
    let onClearAll: () -> Void
    let onDismiss: () -> Void
    
    @Environment(\.dismiss) private var dismiss
    @State private var showClearConfirm = false
    
    private var unreadCount: Int { notifications.filter { !$0.isRead }.count }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()
                
                if notifications.isEmpty {
                    VStack(spacing: 20) {
                        ZStack {
                            Circle()
                                .fill(AppTheme.primarySoft)
                                .frame(width: 100, height: 100)
                            
                            Image(systemName: "bell.slash")
                                .font(.system(size: 44))
                                .foregroundColor(AppTheme.primary.opacity(0.6))
                        }
                        
                        VStack(spacing: 8) {
                            Text("No Notifications")
                                .font(.title2.weight(.semibold))
                                .foregroundColor(AppTheme.textPrimary)
                            
                            Text("Work order assignments and updates will appear here")
                                .font(.subheadline)
                                .foregroundColor(AppTheme.textSecondary)
                                .multilineTextAlignment(.center)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(notifications) { notif in
                                TechNotificationRow(
                                    notification: notif,
                                    onMarkRead: { onMarkRead(notif) },
                                    onDelete: { onDelete(notif) }
                                )
                                .padding(.horizontal, 16)
                            }
                        }
                        .padding(.vertical, 8)
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Done") {
                        onDismiss()
                        dismiss()
                    }
                    .foregroundColor(AppTheme.primary)
                }
                
                ToolbarItem(placement: .principal) {
                    Text(unreadCount > 0 ? "Notifications (\(unreadCount))" : "Notifications")
                        .font(.headline)
                        .foregroundColor(AppTheme.textPrimary)
                }
                
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        if unreadCount > 0 {
                            Button {
                                let generator = UIImpactFeedbackGenerator(style: .medium)
                                generator.impactOccurred()
                                onMarkAllRead()
                            } label: {
                                Label("Mark All as Read", systemImage: "envelope.open")
                            }
                        }
                        
                        Button(role: .destructive) {
                            let generator = UINotificationFeedbackGenerator()
                            generator.notificationOccurred(.warning)
                            showClearConfirm = true
                        } label: {
                            Label("Clear All", systemImage: "trash")
                        }
                        .disabled(notifications.isEmpty)
                    } label: {
                        Image(systemName: "ellipsis")
                            .font(.body.weight(.semibold))
                            .foregroundColor(AppTheme.primary)
                            .frame(width: 44, height: 44)
                    }
                    .accessibilityLabel("Notification options")
                    .accessibilityHint("Mark all as read or clear all notifications")
                }
            }
            .confirmationDialog(
                "Clear all notifications?",
                isPresented: $showClearConfirm,
                titleVisibility: .visible
            ) {
                Button("Clear All", role: .destructive) {
                    onClearAll()
                }
                Button("Cancel", role: .cancel) {}
            }
        }
    }
}

// MARK: - Tech Notification Row
struct TechNotificationRow: View {
    let notification: AppNotification
    let onMarkRead: () -> Void
    let onDelete: () -> Void
    
    @State private var isPressed = false
    
    private var notificationType: NotificationCategory {
        let type = notification.type.uppercased()
        if type.contains("ASSIGNED") { return .assigned }
        if type.contains("COMPLETED") { return .completed }
        if type.contains("SPARE") { return .spare }
        return .general
    }
    
    var body: some View {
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
                        .fill(notificationType.color)
                        .frame(width: 10, height: 10)
                        .padding(.top, 6)
                } else {
                    Color.clear
                        .frame(width: 10, height: 10)
                        .padding(.top, 6)
                }
                
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(notificationType.color.opacity(0.12))
                        .frame(width: 44, height: 44)
                    
                    Image(systemName: notificationType.iconName)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(notificationType.color)
                }
                
                VStack(alignment: .leading, spacing: 6) {
                    Text(notification.title)
                        .font(.subheadline.weight(notification.isRead ? .regular : .semibold))
                        .foregroundColor(AppTheme.textPrimary)
                        .lineLimit(1)
                    
                    Text(notification.message)
                        .font(.caption)
                        .foregroundColor(AppTheme.textSecondary)
                        .lineLimit(2)
                    
                    if let date = notification.createdAt?.dateValue() {
                        Text(date.formatted(.relative(presentation: .named)))
                            .font(.caption2)
                            .foregroundColor(AppTheme.textTertiary)
                    }
                }
                
                Spacer()
                
                if !notification.isRead {
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(AppTheme.textTertiary)
                }
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 16)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(notification.isRead ? AppTheme.surface : notificationType.color.opacity(0.08))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(notification.isRead ? Color.clear : notificationType.color.opacity(0.2), lineWidth: 1)
            )
            .scaleEffect(isPressed ? 0.98 : 1)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isPressed)
        }
        .buttonStyle(.plain)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    withAnimation(.easeOut(duration: 0.1)) {
                        isPressed = true
                    }
                }
                .onEnded { _ in
                    withAnimation(.spring(response: 0.2, dampingFraction: 0.6)) {
                        isPressed = false
                    }
                }
        )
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
                onDelete()
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
        .swipeActions(edge: .leading) {
            if !notification.isRead {
                Button {
                    onMarkRead()
                } label: {
                    Label("Mark Read", systemImage: "envelope.open.fill")
                }
                .tint(AppTheme.primary)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityLabel)
        .accessibilityHint(notification.isRead ? "" : "Double-tap to mark as read")
    }
    
    private var accessibilityLabel: String {
        let readStatus = notification.isRead ? "" : "Unread. "
        var timeStr = ""
        if let date = notification.createdAt?.dateValue() {
            timeStr = ", \(date.formatted(.relative(presentation: .named)))"
        }
        return "\(readStatus)\(notification.title). \(notification.message)\(timeStr)"
    }
}

// MARK: - Notification Category
enum NotificationCategory {
    case assigned, completed, spare, general
    
    var iconName: String {
        switch self {
        case .assigned: return "person.fill.badge.plus"
        case .completed: return "checkmark.circle.fill"
        case .spare: return "shippingbox.fill"
        case .general: return "bell.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .assigned: return AppTheme.primary
        case .completed: return AppTheme.success
        case .spare: return AppTheme.purple
        case .general: return AppTheme.warning
        }
    }
}

// MARK: - Tech Stat Card
struct TechStatCard: View {
    let title: String
    let value: Int
    let icon: String
    let color: Color
    let soft: Color
    var animate: Bool = false

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ScaledMetric private var iconSize: CGFloat = 44

    var body: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(soft)
                    .frame(width: iconSize, height: iconSize)
                Image(systemName: icon)
                    .font(.body.weight(.semibold))
                    .foregroundColor(color)
                    .accessibilityHidden(true)
            }
            Text("\(value)")
                .font(.title2.bold())
                .foregroundColor(AppTheme.textPrimary)
                .contentTransition(.numericText(value: Double(value)))
            Text(title)
                .font(.caption2.weight(.medium))
                .foregroundColor(AppTheme.textSecondary)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
        .appCard()
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title): \(value)")
        .scaleEffect(animate ? 1 : (reduceMotion ? 1 : 0.9))
        .opacity(animate ? 1 : (reduceMotion ? 1 : 0))
    }
}
