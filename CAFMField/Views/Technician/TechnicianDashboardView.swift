////
////import SwiftUI
////import FirebaseAuth
////import FirebaseFirestore
////
////struct TechnicianDashboardView: View {
////    @ObservedObject var vm: TechnicianViewModel
////    @EnvironmentObject var authVM: AuthViewModel
////    @State private var showNotifications = false
////    @State private var animateStats = false
////    @State private var navigateToAssets = false
////    @State private var navigateToSpareParts = false   // ← FIXED: was missing
////    @State private var navigateToKPI = false
////    @State private var navigateToSettings = false
////    @State private var navigateToWorkOrders = false
////
////    private var totalOrders: Int { vm.assignedCount + vm.inProgressCount + vm.completedCount }
////    private var recentOrders: [WorkOrder] { Array(vm.workOrders.prefix(5)) }
////
////    var body: some View {
////        NavigationStack {
////            ScrollView {
////                VStack(spacing: 20) {
////                    headerSection.padding(.horizontal, 16)
////                    statsSection.padding(.horizontal, 16)
////                    recentOrdersSection.padding(.horizontal, 16)
////                    quickAccessSection.padding(.horizontal, 16).padding(.bottom, 24)
////                }
////                .padding(.top, 8)
////            }
////            .background(Color(.systemGroupedBackground))
////            .navigationTitle("Home")
////            .navigationBarTitleDisplayMode(.large)
////            .toolbar {
////                ToolbarItem(placement: .topBarTrailing) {
////                    Button { showNotifications = true } label: {
////                        Image(systemName: "bell.fill")
////                            .font(.body)
////                            .foregroundStyle(.primary)
////                    }
////                }
////            }
////            .refreshable {
////                await vm.loadDashboard()
////                await vm.loadWorkOrders()
////                await vm.loadAssets()
////            }
////            .task {
////                await vm.loadDashboard()
////                await vm.loadWorkOrders()
////                await vm.loadAssets()
////                withAnimation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.1)) {
////                    animateStats = true
////                }
////            }
////            .sheet(isPresented: $showNotifications) {
////                TechNotificationsView().environmentObject(authVM)
////            }
////            .navigationDestination(isPresented: $navigateToWorkOrders) {
////                TechWorkOrderListView(vm: vm)
////            }
////        }
////    }
////
////    // MARK: - Header
////
////    private var headerSection: some View {
////        HStack(spacing: 14) {
////            ZStack {
////                Circle()
////                    .fill(LinearGradient(
////                        colors: [.blue, .blue.opacity(0.7)],
////                        startPoint: .topLeading,
////                        endPoint: .bottomTrailing
////                    ))
////                    .frame(width: 56, height: 56)
////                Text(initials).font(.title3.weight(.bold)).foregroundStyle(.white)
////            }
////            VStack(alignment: .leading, spacing: 4) {
////                Text("Welcome back").font(.subheadline).foregroundStyle(.secondary)
////                Text(authVM.currentUser?.fullName ?? "Technician").font(.title3.weight(.bold))
////                if let spec = authVM.currentUser?.specialization {
////                    Text(spec)
////                        .font(.caption).foregroundStyle(.blue)
////                        .padding(.horizontal, 8).padding(.vertical, 2)
////                        .background(Color.blue.opacity(0.1), in: Capsule())
////                }
////            }
////            Spacer()
////            ProfileAvatarButton().environmentObject(authVM)
////        }
////        .padding(16)
////        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
////    }
////
////    // MARK: - Stats
////
////    private var statsSection: some View {
////        HStack(spacing: 10) {
////            TechStatCard(
////                title: "Work Orders",
////                value: totalOrders,
////                icon: "clipboard.fill",
////                color: .blue,
////                animate: animateStats
////            )
////            TechStatCard(
////                title: "In Progress",
////                value: vm.inProgressCount,
////                icon: "wrench.fill",
////                color: .orange,
////                animate: animateStats
////            )
////            TechStatCard(
////                title: "My Assets",
////                value: vm.assets.count,
////                icon: "mappin.circle.fill",
////                color: .green,
////                animate: animateStats
////            )
////        }
////    }
////
////    // MARK: - Recent Work Orders
////
////    private var recentOrdersSection: some View {
////        VStack(alignment: .leading, spacing: 12) {
////            HStack {
////                Text("Recent Work Orders").font(.headline)
////                Spacer()
////                if !vm.workOrders.isEmpty {
////                    Button("See All") { navigateToWorkOrders = true }
////                        .font(.subheadline.weight(.medium)).foregroundStyle(.blue)
////                }
////            }
////
////            if recentOrders.isEmpty {
////                HStack {
////                    Spacer()
////                    VStack(spacing: 8) {
////                        Image(systemName: "clipboard").font(.title2).foregroundStyle(.tertiary)
////                        Text("No work orders yet").font(.subheadline).foregroundStyle(.secondary)
////                    }
////                    .padding(.vertical, 24)
////                    Spacer()
////                }
////                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
////            } else {
////                VStack(spacing: 0) {
////                    // Header row
////                    HStack {
////                        Text("Order ID").frame(maxWidth: .infinity, alignment: .leading)
////                        Text("Status").frame(width: 100, alignment: .center)
////                        Image(systemName: "chevron.right").opacity(0).frame(width: 24)
////                    }
////                    .font(.caption.weight(.semibold)).foregroundStyle(.secondary)
////                    .padding(.horizontal, 14).padding(.vertical, 10)
////                    .background(Color(.tertiarySystemFill))
////
////                    ForEach(Array(recentOrders.enumerated()), id: \.element.id) { index, order in
////                        NavigationLink {
////                            TechWorkOrderDetailView(vm: vm, order: order)
////                        } label: {
////                            HStack {
////                                VStack(alignment: .leading, spacing: 2) {
////                                    Text(order.orderNumber)
////                                        .font(.subheadline.weight(.medium))
////                                        .foregroundStyle(.primary)
////                                    Text(order.assetName)
////                                        .font(.caption)
////                                        .foregroundStyle(.secondary)
////                                        .lineLimit(1)
////                                }
////                                .frame(maxWidth: .infinity, alignment: .leading)
////                                orderStatusBadge(order.status).frame(width: 100)
////                                Image(systemName: "chevron.right")
////                                    .font(.caption.weight(.semibold))
////                                    .foregroundStyle(.tertiary)
////                                    .frame(width: 24)
////                            }
////                            .padding(.horizontal, 14).padding(.vertical, 12)
////                        }
////                        if index < recentOrders.count - 1 {
////                            Divider().padding(.leading, 14)
////                        }
////                    }
////                }
////                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
////            }
////        }
////    }
////
////    // MARK: - Quick Access
////    // ← FIXED: added navigateToSpareParts state and its navigationDestination
////
////    private var quickAccessSection: some View {
////        VStack(alignment: .leading, spacing: 12) {
////            Text("Quick Access").font(.headline)
////            LazyVGrid(
////                columns: [
////                    GridItem(.flexible(), spacing: 10),
////                    GridItem(.flexible(), spacing: 10)
////                ],
////                spacing: 10
////            ) {
////                QuickAccessCard(
////                    title: "Asset\nManagement",
////                    icon: "mappin.circle.fill",
////                    color: .blue
////                ) {
////                    navigateToAssets = true
////                }
////
////                QuickAccessCard(
////                    title: "Spare Parts",
////                    icon: "shippingbox.fill",
////                    color: .orange
////                ) {
////                    navigateToSpareParts = true    // ← FIXED: was empty {}
////                }
////
////                QuickAccessCard(
////                    title: "KPI\nDashboard",
////                    icon: "chart.bar.fill",
////                    color: .green
////                ) {
////                    navigateToKPI = true
////                }
////
////                QuickAccessCard(
////                    title: "Settings",
////                    icon: "gearshape.fill",
////                    color: .purple
////                ) {
////                    navigateToSettings = true
////                }
////            }
////        }
////        // All navigationDestinations must be attached to a view inside the NavigationStack
////        .navigationDestination(isPresented: $navigateToAssets) {
////            TechAssetListView(vm: vm)
////        }
////        .navigationDestination(isPresented: $navigateToSpareParts) {  // ← FIXED: new destination
////            TechSparePartsListView(vm: vm)
////        }
////        .navigationDestination(isPresented: $navigateToKPI) {
////            TechnicianKPIView(vm: vm)
////        }
////        .navigationDestination(isPresented: $navigateToSettings) {
////            TechnicianSettingsView().environmentObject(authVM)
////        }
////    }
////
////    // MARK: - Helpers
////
////    private var initials: String {
////        let f = authVM.currentUser?.firstName.prefix(1) ?? ""
////        let l = authVM.currentUser?.lastName.prefix(1) ?? ""
////        return "\(f)\(l)".uppercased()
////    }
////
////    private func orderStatusBadge(_ status: OrderStatus) -> some View {
////        Text(statusLabel(status))
////            .font(.caption2.weight(.bold))
////            .textCase(.uppercase)
////            .padding(.horizontal, 8).padding(.vertical, 4)
////            .background(statusColor(status).opacity(0.12), in: Capsule())
////            .foregroundStyle(statusColor(status))
////    }
////
////    private func statusLabel(_ s: OrderStatus) -> String {
////        switch s {
////        case .ASSIGNED:    return "Assigned"
////        case .IN_PROGRESS: return "In Progress"
////        case .ON_HOLD:     return "On Hold"
////        case .COMPLETED:   return "Completed"
////        case .CANCELLED:   return "Cancelled"
////        }
////    }
////
////    private func statusColor(_ s: OrderStatus) -> Color {
////        switch s {
////        case .ASSIGNED:    return .blue
////        case .IN_PROGRESS: return .orange
////        case .ON_HOLD:     return .purple
////        case .COMPLETED:   return .green
////        case .CANCELLED:   return .red
////        }
////    }
////}
////
////// MARK: - Stat Card
////
////struct TechStatCard: View {
////    let title: String
////    let value: Int
////    let icon: String
////    let color: Color
////    var animate: Bool = false
////
////    var body: some View {
////        VStack(spacing: 10) {
////            ZStack {
////                Circle().fill(color.opacity(0.1)).frame(width: 40, height: 40)
////                Image(systemName: icon).font(.body.weight(.semibold)).foregroundStyle(color)
////            }
////            Text("\(value)")
////                .font(.title2.bold())
////                .contentTransition(.numericText(value: Double(value)))
////            Text(title)
////                .font(.caption2.weight(.medium))
////                .foregroundStyle(.secondary)
////                .multilineTextAlignment(.center)
////                .lineLimit(2)
////                .fixedSize(horizontal: false, vertical: true)
////        }
////        .frame(maxWidth: .infinity)
////        .padding(.vertical, 16)
////        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
////        .scaleEffect(animate ? 1 : 0.9)
////        .opacity(animate ? 1 : 0)
////    }
////}
////
////// MARK: - Quick Access Card
////
////struct QuickAccessCard: View {
////    let title: String
////    let icon: String
////    let color: Color
////    let action: () -> Void
////
////    var body: some View {
////        Button(action: {
////            UIImpactFeedbackGenerator(style: .light).impactOccurred()
////            action()
////        }) {
////            HStack(spacing: 12) {
////                ZStack {
////                    RoundedRectangle(cornerRadius: 10)
////                        .fill(color.opacity(0.12))
////                        .frame(width: 40, height: 40)
////                    Image(systemName: icon)
////                        .font(.body.weight(.semibold))
////                        .foregroundStyle(color)
////                }
////                Text(title)
////                    .font(.subheadline.weight(.medium))
////                    .foregroundStyle(.primary)
////                    .multilineTextAlignment(.leading)
////                    .lineLimit(2)
////                Spacer()
////                Image(systemName: "chevron.right")
////                    .font(.caption.weight(.semibold))
////                    .foregroundStyle(.tertiary)
////            }
////            .padding(14)
////            .background(
////                Color(.secondarySystemGroupedBackground),
////                in: RoundedRectangle(cornerRadius: 14)
////            )
////        }
////        .buttonStyle(.plain)
////    }
////}
////
////// MARK: - Tech Notifications
////
////struct TechNotificationsView: View {
////    @EnvironmentObject var authVM: AuthViewModel
////    @Environment(\.dismiss) private var dismiss
////
////    @State private var notifications: [AppNotification] = []
////    @State private var isLoading = false
////    @State private var showClearConfirm = false
////
////    private let fs = FirestoreService.shared
////    private var unreadCount: Int { notifications.filter { !$0.isRead }.count }
////
////    var body: some View {
////        NavigationStack {
////            Group {
////                if isLoading && notifications.isEmpty {
////                    ProgressView()
////                        .frame(maxWidth: .infinity, maxHeight: .infinity)
////                        .tint(.blue)
////                } else if notifications.isEmpty {
////                    VStack(spacing: 16) {
////                        Spacer()
////                        Image(systemName: "bell.slash")
////                            .font(.system(size: 40, weight: .light))
////                            .foregroundStyle(.tertiary)
////                        Text("No Notifications").font(.headline)
////                        Text("Work order updates appear here")
////                            .font(.subheadline).foregroundStyle(.secondary)
////                        Spacer()
////                    }
////                } else {
////                    List {
////                        ForEach(notifications) { notif in
////                            notifRow(notif)
////                                .listRowBackground(
////                                    notif.isRead ? Color.clear : Color.blue.opacity(0.06)
////                                )
////                                .listRowInsets(
////                                    EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16)
////                                )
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
////                                        .tint(.blue)
////                                    }
////                                }
////                        }
////                    }
////                    .listStyle(.plain)
////                }
////            }
////            .navigationTitle("Notifications")
////            .navigationBarTitleDisplayMode(.large)
////            .toolbar {
////                ToolbarItem(placement: .topBarLeading) {
////                    Button("Done") { dismiss() }.fontWeight(.medium)
////                }
////                ToolbarItem(placement: .topBarTrailing) {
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
////                    }
////                }
////            }
////            .confirmationDialog(
////                "Clear all notifications?",
////                isPresented: $showClearConfirm,
////                titleVisibility: .visible
////            ) {
////                Button("Clear All", role: .destructive) { Task { await clearAll() } }
////                Button("Cancel", role: .cancel) {}
////            }
////            .task { await startListening() }
////        }
////    }
////
////    @ViewBuilder
////    private func notifRow(_ notif: AppNotification) -> some View {
////        HStack(alignment: .top, spacing: 12) {
////            Circle()
////                .fill(notif.isRead ? Color.clear : .blue)
////                .frame(width: 8, height: 8)
////                .padding(.top, 7)
////            VStack(alignment: .leading, spacing: 4) {
////                Text(notif.title)
////                    .font(.subheadline.weight(notif.isRead ? .regular : .semibold))
////                Text(notif.message)
////                    .font(.caption).foregroundStyle(.secondary).lineLimit(2)
////                if let date = notif.createdAt?.dateValue() {
////                    Text(date.formatted(.relative(presentation: .named)))
////                        .font(.caption2).foregroundStyle(.tertiary)
////                }
////            }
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
////    private func startListening() async {
////        guard let uid = authVM.currentUser?.id else { return }
////        isLoading = true
////        do { notifications = try await fs.fetchNotifications(userId: uid) } catch {}
////        isLoading = false
////        _ = fs.listenToNotifications(userId: uid) { updated in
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
//import FirebaseAuth
//import FirebaseFirestore
//
//struct TechnicianDashboardView: View {
//    @ObservedObject var vm: TechnicianViewModel
//    @EnvironmentObject var authVM: AuthViewModel
//
//    @State private var showNotifications    = false
//    @State private var animateStats         = false
//    @State private var navigateToAssets     = false
//    @State private var navigateToSpareParts = false
//    @State private var navigateToKPI        = false
//    @State private var navigateToSettings   = false
//    @State private var navigateToWorkOrders = false
//
//    @Environment(\.accessibilityReduceMotion) private var reduceMotion
//
//    private var totalOrders: Int { vm.assignedCount + vm.inProgressCount + vm.completedCount }
//    private var recentOrders: [WorkOrder] { Array(vm.workOrders.prefix(5)) }
//
//    var body: some View {
//        NavigationStack {
//            ScrollView {
//                VStack(spacing: 20) {
//                    headerSection.padding(.horizontal, 16)
//                    statsSection.padding(.horizontal, 16)
//                    recentOrdersSection.padding(.horizontal, 16)
//                    quickAccessSection.padding(.horizontal, 16).padding(.bottom, 24)
//                }
//                .padding(.top, 8)
//            }
//            .background(Color(.systemGroupedBackground))
//            .navigationTitle("Home")
//            .navigationBarTitleDisplayMode(.large)
//            .toolbar {
//                ToolbarItem(placement: .topBarTrailing) {
//                    Button {
//                        showNotifications = true
//                    } label: {
//                        Image(systemName: "bell.fill")
//                            .font(.body)
//                            .foregroundStyle(.primary)
//                            .frame(width: 44, height: 44)
//                    }
//                    .accessibilityLabel("Notifications")
//                    .accessibilityHint("Opens your work order notifications")
//                }
//            }
//            .refreshable {
//                await vm.loadDashboard()
//                await vm.loadWorkOrders()
//                await vm.loadAssets()
//            }
//            .task {
//                await vm.loadDashboard()
//                await vm.loadWorkOrders()
//                await vm.loadAssets()
//                if reduceMotion {
//                    animateStats = true
//                } else {
//                    withAnimation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.1)) {
//                        animateStats = true
//                    }
//                }
//                UIAccessibility.post(
//                    notification: .announcement,
//                    argument: "Dashboard loaded: \(totalOrders) work orders, \(vm.assets.count) assets"
//                )
//            }
//            .sheet(isPresented: $showNotifications) {
//                TechNotificationsView().environmentObject(authVM)
//            }
//            .navigationDestination(isPresented: $navigateToWorkOrders) {
//                TechWorkOrderListView(vm: vm)
//            }
//        }
//    }
//
//    // MARK: - Header
//    private var headerSection: some View {
//        HStack(spacing: 14) {
//            ZStack {
//                Circle()
//                    .fill(LinearGradient(
//                        colors: [.blue, .blue.opacity(0.7)],
//                        startPoint: .topLeading,
//                        endPoint: .bottomTrailing
//                    ))
//                    .frame(width: 56, height: 56)
//                Text(initials)
//                    .font(.title3.weight(.bold))
//                    .foregroundStyle(.white)
//            }
//            .accessibilityHidden(true)
//
//            VStack(alignment: .leading, spacing: 4) {
//                Text("Welcome back")
//                    .font(.subheadline)
//                    .foregroundStyle(.secondary)
//                Text(authVM.currentUser?.fullName ?? "Technician")
//                    .font(.title3.weight(.bold))
//                if let spec = authVM.currentUser?.specialization {
//                    Text(spec)
//                        .font(.caption)
//                        .foregroundStyle(.blue)
//                        .padding(.horizontal, 8)
//                        .padding(.vertical, 2)
//                        .background(Color.blue.opacity(0.1), in: Capsule())
//                }
//            }
//            Spacer()
//            ProfileAvatarButton().environmentObject(authVM)
//        }
//        .padding(16)
//        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
//        .accessibilityElement(children: .combine)
//        .accessibilityLabel(
//            "Welcome back, \(authVM.currentUser?.fullName ?? "Technician")" +
//            (authVM.currentUser?.specialization.map { ", \($0)" } ?? "")
//        )
//    }
//
//    // MARK: - Stats
//    private var statsSection: some View {
//        HStack(spacing: 10) {
//            TechStatCard(
//                title:   "Work Orders",
//                value:   totalOrders,
//                icon:    "clipboard.fill",
//                color:   .blue,
//                animate: animateStats
//            )
//            TechStatCard(
//                title:   "In Progress",
//                value:   vm.inProgressCount,
//                icon:    "wrench.fill",
//                color:   .orange,
//                animate: animateStats
//            )
//            TechStatCard(
//                title:   "My Assets",
//                value:   vm.assets.count,
//                icon:    "mappin.circle.fill",
//                color:   .green,
//                animate: animateStats
//            )
//        }
//    }
//
//    // MARK: - Recent Work Orders
//    private var recentOrdersSection: some View {
//        VStack(alignment: .leading, spacing: 12) {
//            HStack {
//                Text("Recent Work Orders")
//                    .font(.headline)
//                    .accessibilityAddTraits(.isHeader)
//                Spacer()
//                if !vm.workOrders.isEmpty {
//                    Button("See All") { navigateToWorkOrders = true }
//                        .font(.subheadline.weight(.medium))
//                        .foregroundStyle(.blue)
//                        .frame(minHeight: 44)
//                        .accessibilityLabel("See all work orders")
//                        .accessibilityHint("Opens the full list of work orders")
//                }
//            }
//
//            if recentOrders.isEmpty {
//                HStack {
//                    Spacer()
//                    VStack(spacing: 8) {
//                        Image(systemName: "clipboard")
//                            .font(.title2)
//                            .foregroundStyle(.tertiary)
//                            .accessibilityHidden(true)
//                        Text("No work orders yet")
//                            .font(.subheadline)
//                            .foregroundStyle(.secondary)
//                    }
//                    .padding(.vertical, 24)
//                    Spacer()
//                }
//                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
//                .accessibilityElement(children: .combine)
//                .accessibilityLabel("No work orders yet")
//            } else {
//                VStack(spacing: 0) {
//                    // Header row
//                    HStack {
//                        Text("Order ID").frame(maxWidth: .infinity, alignment: .leading)
//                        Text("Status").frame(width: 100, alignment: .center)
//                        Image(systemName: "chevron.right").opacity(0).frame(width: 24)
//                    }
//                    .font(.caption.weight(.semibold))
//                    .foregroundStyle(.secondary)
//                    .padding(.horizontal, 14)
//                    .padding(.vertical, 10)
//                    .background(Color(.tertiarySystemFill))
//                    .accessibilityHidden(true)
//
//                    ForEach(Array(recentOrders.enumerated()), id: \.element.id) { index, order in
//                        NavigationLink {
//                            TechWorkOrderDetailView(vm: vm, order: order)
//                        } label: {
//                            HStack {
//                                VStack(alignment: .leading, spacing: 2) {
//                                    Text(order.orderNumber)
//                                        .font(.subheadline.weight(.medium))
//                                        .foregroundStyle(.primary)
//                                    Text(order.assetName)
//                                        .font(.caption)
//                                        .foregroundStyle(.secondary)
//                                        .lineLimit(1)
//                                }
//                                .frame(maxWidth: .infinity, alignment: .leading)
//                                orderStatusBadge(order.status).frame(width: 100)
//                                Image(systemName: "chevron.right")
//                                    .font(.caption.weight(.semibold))
//                                    .foregroundStyle(.tertiary)
//                                    .frame(width: 24)
//                                    .accessibilityHidden(true)
//                            }
//                            .padding(.horizontal, 14)
//                            .padding(.vertical, 12)
//                            .frame(minHeight: 44)
//                        }
//                        .accessibilityLabel(
//                            "\(order.orderNumber), \(order.assetName), status \(order.status.rawValue.replacingOccurrences(of: "_", with: " ").lowercased())"
//                        )
//                        .accessibilityHint("Double-tap to view work order details")
//
//                        if index < recentOrders.count - 1 {
//                            Divider().padding(.leading, 14)
//                        }
//                    }
//                }
//                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
//            }
//        }
//    }
//
//    // MARK: - Quick Access
//    private var quickAccessSection: some View {
//        VStack(alignment: .leading, spacing: 12) {
//            Text("Quick Access")
//                .font(.headline)
//                .accessibilityAddTraits(.isHeader)
//
//            LazyVGrid(
//                columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)],
//                spacing: 10
//            ) {
//                QuickAccessCard(title: "Asset\nManagement", icon: "mappin.circle.fill", color: .blue) {
//                    navigateToAssets = true
//                }
//                .accessibilityLabel("Asset Management")
//                .accessibilityHint("Opens the list of your assigned assets")
//
//                QuickAccessCard(title: "Spare Parts", icon: "shippingbox.fill", color: .orange) {
//                    navigateToSpareParts = true
//                }
//                .accessibilityLabel("Spare Parts")
//                .accessibilityHint("View your spare parts requests")
//
//                QuickAccessCard(title: "KPI\nDashboard", icon: "chart.bar.fill", color: .green) {
//                    navigateToKPI = true
//                }
//                .accessibilityLabel("KPI Dashboard")
//                .accessibilityHint("View your performance metrics")
//
//                QuickAccessCard(title: "Settings", icon: "gearshape.fill", color: .purple) {
//                    navigateToSettings = true
//                }
//                .accessibilityLabel("Settings")
//                .accessibilityHint("Opens your account settings")
//            }
//        }
//        .navigationDestination(isPresented: $navigateToAssets)     { TechAssetListView(vm: vm) }
//        .navigationDestination(isPresented: $navigateToSpareParts) { TechSparePartsListView(vm: vm) }
//        .navigationDestination(isPresented: $navigateToKPI)        { TechnicianKPIView(vm: vm) }
//        .navigationDestination(isPresented: $navigateToSettings)   { TechnicianSettingsView().environmentObject(authVM) }
//    }
//
//    // MARK: - Helpers
//    private var initials: String {
//        let f = authVM.currentUser?.firstName.prefix(1) ?? ""
//        let l = authVM.currentUser?.lastName.prefix(1) ?? ""
//        return "\(f)\(l)".uppercased()
//    }
//
//    private func orderStatusBadge(_ status: OrderStatus) -> some View {
//        Text(statusLabel(status))
//            .font(.caption2.weight(.bold))
//            .textCase(.uppercase)
//            .padding(.horizontal, 8)
//            .padding(.vertical, 4)
//            .background(statusColor(status).opacity(0.12), in: Capsule())
//            .foregroundStyle(statusColor(status))
//    }
//
//    private func statusLabel(_ s: OrderStatus) -> String {
//        switch s {
//        case .ASSIGNED:    return "Assigned"
//        case .IN_PROGRESS: return "In Progress"
//        case .ON_HOLD:     return "On Hold"
//        case .COMPLETED:   return "Completed"
//        case .CANCELLED:   return "Cancelled"
//        }
//    }
//
//    private func statusColor(_ s: OrderStatus) -> Color {
//        switch s {
//        case .ASSIGNED:    return .blue
//        case .IN_PROGRESS: return .orange
//        case .ON_HOLD:     return .purple
//        case .COMPLETED:   return .green
//        case .CANCELLED:   return .red
//        }
//    }
//}
//
//// MARK: - Stat Card
//struct TechStatCard: View {
//    let title:   String
//    let value:   Int
//    let icon:    String
//    let color:   Color
//    var animate: Bool = false
//
//    @Environment(\.accessibilityReduceMotion) private var reduceMotion
//    @ScaledMetric private var iconSize: CGFloat = 40
//
//    var body: some View {
//        VStack(spacing: 10) {
//            ZStack {
//                Circle().fill(color.opacity(0.1)).frame(width: iconSize, height: iconSize)
//                Image(systemName: icon)
//                    .font(.body.weight(.semibold))
//                    .foregroundStyle(color)
//                    .accessibilityHidden(true)
//            }
//            Text("\(value)")
//                .font(.title2.bold())
//                .contentTransition(.numericText(value: Double(value)))
//            Text(title)
//                .font(.caption2.weight(.medium))
//                .foregroundStyle(.secondary)
//                .multilineTextAlignment(.center)
//                .lineLimit(2)
//                .fixedSize(horizontal: false, vertical: true)
//                .minimumScaleFactor(0.8)
//        }
//        .frame(maxWidth: .infinity)
//        .padding(.vertical, 16)
//        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
//        .scaleEffect(animate ? 1 : (reduceMotion ? 1 : 0.9))
//        .opacity(animate ? 1 : (reduceMotion ? 1 : 0))
//        .accessibilityElement(children: .combine)
//        .accessibilityLabel("\(title): \(value)")
//    }
//}
//
//// MARK: - Quick Access Card
//struct QuickAccessCard: View {
//    let title:  String
//    let icon:   String
//    let color:  Color
//    let action: () -> Void
//
//    var body: some View {
//        Button(action: {
//            UIImpactFeedbackGenerator(style: .light).impactOccurred()
//            action()
//        }) {
//            HStack(spacing: 12) {
//                ZStack {
//                    RoundedRectangle(cornerRadius: 10)
//                        .fill(color.opacity(0.12))
//                        .frame(width: 40, height: 40)
//                    Image(systemName: icon)
//                        .font(.body.weight(.semibold))
//                        .foregroundStyle(color)
//                        .accessibilityHidden(true)
//                }
//                Text(title)
//                    .font(.subheadline.weight(.medium))
//                    .foregroundStyle(.primary)
//                    .multilineTextAlignment(.leading)
//                    .lineLimit(2)
//                    .minimumScaleFactor(0.8)
//                Spacer()
//                Image(systemName: "chevron.right")
//                    .font(.caption.weight(.semibold))
//                    .foregroundStyle(.tertiary)
//                    .accessibilityHidden(true)
//            }
//            .padding(14)
//            .frame(minHeight: AppTheme.minTouchTarget)
//            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
//        }
//        .buttonStyle(.plain)
//    }
//}
//
//// MARK: - Tech Notifications
//struct TechNotificationsView: View {
//    @EnvironmentObject var authVM: AuthViewModel
//    @Environment(\.dismiss) private var dismiss
//
//    @State private var notifications:   [AppNotification] = []
//    @State private var isLoading        = false
//    @State private var showClearConfirm = false
//
//    private let fs            = FirestoreService.shared
//    private var unreadCount: Int { notifications.filter { !$0.isRead }.count }
//
//    var body: some View {
//        NavigationStack {
//            Group {
//                if isLoading && notifications.isEmpty {
//                    ProgressView()
//                        .frame(maxWidth: .infinity, maxHeight: .infinity)
//                        .tint(.blue)
//                        .accessibilityLabel("Loading notifications")
//                } else if notifications.isEmpty {
//                    AppEmptyState(
//                        icon:     "bell.slash",
//                        title:    "No Notifications",
//                        subtitle: "Work order updates appear here"
//                    )
//                } else {
//                    List {
//                        ForEach(notifications) { notif in
//                            notifRow(notif)
//                                .listRowBackground(notif.isRead ? Color.clear : Color.blue.opacity(0.06))
//                                .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
//                                .listRowSeparator(.hidden)
//                                .accessibilityElement(children: .combine)
//                                .accessibilityLabel(notifLabel(notif))
//                                .accessibilityHint(notif.isRead ? "" : "Double-tap to mark as read")
//                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
//                                    Button(role: .destructive) {
//                                        Task { await deleteNotif(notif) }
//                                    } label: { Label("Delete", systemImage: "trash") }
//                                    .accessibilityLabel("Delete notification")
//                                }
//                                .swipeActions(edge: .leading) {
//                                    if !notif.isRead {
//                                        Button { Task { await markRead(notif) } } label: {
//                                            Label("Mark Read", systemImage: "envelope.open.fill")
//                                        }
//                                        .tint(.blue)
//                                        .accessibilityLabel("Mark as read")
//                                    }
//                                }
//                        }
//                    }
//                    .listStyle(.plain)
//                }
//            }
//            .navigationTitle(unreadCount > 0 ? "Notifications (\(unreadCount))" : "Notifications")
//            .navigationBarTitleDisplayMode(.large)
//            .toolbar {
//                ToolbarItem(placement: .topBarLeading) {
//                    Button("Done") { dismiss() }
//                        .fontWeight(.medium)
//                        .accessibilityLabel("Close notifications")
//                }
//                ToolbarItem(placement: .topBarTrailing) {
//                    Menu {
//                        if unreadCount > 0 {
//                            Button { Task { await markAllRead() } } label: {
//                                Label("Mark All as Read", systemImage: "envelope.open")
//                            }
//                            .accessibilityLabel("Mark all \(unreadCount) as read")
//                        }
//                        Button(role: .destructive) { showClearConfirm = true } label: {
//                            Label("Clear All", systemImage: "trash")
//                        }
//                        .disabled(notifications.isEmpty)
//                    } label: {
//                        Image(systemName: "ellipsis.circle")
//                    }
//                    .accessibilityLabel("Notification options")
//                }
//            }
//            .confirmationDialog("Clear all notifications?", isPresented: $showClearConfirm, titleVisibility: .visible) {
//                Button("Clear All", role: .destructive) { Task { await clearAll() } }
//                Button("Cancel", role: .cancel) {}
//            }
//            .task { await startListening() }
//        }
//    }
//
//    @ViewBuilder
//    private func notifRow(_ notif: AppNotification) -> some View {
//        HStack(alignment: .top, spacing: 12) {
//            Circle()
//                .fill(notif.isRead ? Color.clear : .blue)
//                .frame(width: 8, height: 8)
//                .padding(.top, 7)
//                .accessibilityHidden(true)
//            VStack(alignment: .leading, spacing: 4) {
//                Text(notif.title)
//                    .font(.subheadline.weight(notif.isRead ? .regular : .semibold))
//                Text(notif.message)
//                    .font(.caption).foregroundStyle(.secondary).lineLimit(2)
//                if let date = notif.createdAt?.dateValue() {
//                    Text(date.formatted(.relative(presentation: .named)))
//                        .font(.caption2).foregroundStyle(.tertiary)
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
//    private func notifLabel(_ notif: AppNotification) -> String {
//        let readStatus = notif.isRead ? "" : "Unread. "
//        var timeStr = ""
//        if let date = notif.createdAt?.dateValue() {
//            timeStr = ", \(date.formatted(.relative(presentation: .named)))"
//        }
//        return "\(readStatus)\(notif.title). \(notif.message)\(timeStr)"
//    }
//
//    private func startListening() async {
//        guard let uid = authVM.currentUser?.id else { return }
//        isLoading = true
//        do { notifications = try await fs.fetchNotifications(userId: uid) } catch {}
//        isLoading = false
//        _ = fs.listenToNotifications(userId: uid) { updated in
//            DispatchQueue.main.async { self.notifications = updated }
//        }
//    }
//
//    private func markRead(_ notif: AppNotification) async {
//        guard let id = notif.id else { return }
//        try? await fs.markNotificationRead(id: id)
//        UIAccessibility.post(notification: .announcement, argument: "Marked as read")
//    }
//
//    private func markAllRead() async {
//        await withTaskGroup(of: Void.self) { group in
//            for notif in notifications where !notif.isRead {
//                if let id = notif.id { group.addTask { try? await fs.markNotificationRead(id: id) } }
//            }
//        }
//        UIAccessibility.post(notification: .announcement, argument: "All notifications marked as read")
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
//            for id in ids { group.addTask { try? await fs.deleteNotification(id: id) } }
//        }
//        notifications.removeAll()
//        UIAccessibility.post(notification: .announcement, argument: "All notifications cleared")
//    }
//}
//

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
