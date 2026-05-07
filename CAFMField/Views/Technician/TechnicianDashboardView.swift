//////
//////  TechnicianDashboardView.swift
//////  CAFMField
//////
//////  Location: Views/Technician/TechnicianDashboardView.swift
//////
////
////import SwiftUI
////import FirebaseAuth
////
////struct TechnicianDashboardView: View {
////    @ObservedObject var vm: TechnicianViewModel
////    @EnvironmentObject var authVM: AuthViewModel
////    @State private var showNotifications = false
////    @State private var animateStats = false
////    @State private var navigateToAssets = false
////    @State private var navigateToKPI = false
////    @State private var navigateToSettings = false
////    @State private var navigateToWorkOrders = false
////
////    private var totalOrders: Int {
////        vm.assignedCount + vm.inProgressCount + vm.completedCount
////    }
////
////    private var recentOrders: [WorkOrder] {
////        Array(vm.workOrders.prefix(5))
////    }
////
////    var body: some View {
////        NavigationStack {
////            ScrollView {
////                VStack(spacing: 20) {
////                    headerSection
////                        .padding(.horizontal, 16)
////
////                    statsSection
////                        .padding(.horizontal, 16)
////
////                    recentOrdersSection
////                        .padding(.horizontal, 16)
////
////                    quickAccessSection
////                        .padding(.horizontal, 16)
////                        .padding(.bottom, 24)
////                }
////                .padding(.top, 8)
////            }
////            .background(Color(.systemGroupedBackground))
////            .navigationTitle("Home")
////            .navigationBarTitleDisplayMode(.inline)
////            .toolbar {
////                // FIX 1: Changed .topBarRight → .navigationBarTrailing
////                ToolbarItem(placement: .navigationBarTrailing) {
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
////                TechNotificationsView()
////                    .environmentObject(authVM)
////            }
////            // FIX 2: Navigation to TechWorkOrderListView
////            .navigationDestination(isPresented: $navigateToWorkOrders) {
////                TechWorkOrderListView(vm: vm)
////            }
////        }
////    }
////
////    // ════════════════════════════════
////    // MARK: - Header
////    // ════════════════════════════════
////
////    private var headerSection: some View {
////        HStack(spacing: 14) {
////            ZStack {
////                Circle()
////                    .fill(
////                        LinearGradient(
////                            colors: [.blue, .blue.opacity(0.7)],
////                            startPoint: .topLeading, endPoint: .bottomTrailing
////                        )
////                    )
////                    .frame(width: 56, height: 56)
////                Text(initials)
////                    .font(.title3.weight(.bold))
////                    .foregroundStyle(.white)
////            }
////
////            VStack(alignment: .leading, spacing: 4) {
////                Text("Welcome back")
////                    .font(.subheadline)
////                    .foregroundStyle(.secondary)
////                Text(authVM.currentUser?.fullName ?? "Technician")
////                    .font(.title3.weight(.bold))
////                if let spec = authVM.currentUser?.specialization {
////                    Text(spec)
////                        .font(.caption)
////                        .foregroundStyle(.blue)
////                        .padding(.horizontal, 8)
////                        .padding(.vertical, 2)
////                        .background(Color.blue.opacity(0.1), in: Capsule())
////                }
////            }
////
////            Spacer()
////
////            ProfileAvatarButton()
////                .environmentObject(authVM)
////        }
////        .padding(16)
////        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
////    }
////
////    // ════════════════════════════════
////    // MARK: - Stats
////    // ════════════════════════════════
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
////    // ════════════════════════════════
////    // MARK: - Recent Work Orders Table
////    // ════════════════════════════════
////
////    private var recentOrdersSection: some View {
////        VStack(alignment: .leading, spacing: 12) {
////            HStack {
////                Text("Recent Work Orders")
////                    .font(.headline)
////                Spacer()
////                if !vm.workOrders.isEmpty {
////                    Button("See All") { navigateToWorkOrders = true }
////                        .font(.subheadline.weight(.medium))
////                        .foregroundStyle(.blue)
////                }
////            }
////
////            if recentOrders.isEmpty {
////                HStack {
////                    Spacer()
////                    VStack(spacing: 8) {
////                        Image(systemName: "clipboard")
////                            .font(.title2)
////                            .foregroundStyle(.tertiary)
////                        Text("No work orders yet")
////                            .font(.subheadline)
////                            .foregroundStyle(.secondary)
////                    }
////                    .padding(.vertical, 24)
////                    Spacer()
////                }
////                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
////            } else {
////                VStack(spacing: 0) {
////                    // Table header
////                    HStack {
////                        Text("Order ID")
////                            .frame(maxWidth: .infinity, alignment: .leading)
////                        Text("Status")
////                            .frame(width: 100, alignment: .center)
////                        Image(systemName: "chevron.right")
////                            .opacity(0)
////                            .frame(width: 24)
////                    }
////                    .font(.caption.weight(.semibold))
////                    .foregroundStyle(.secondary)
////                    .padding(.horizontal, 14)
////                    .padding(.vertical, 10)
////                    .background(Color(.tertiarySystemFill))
////
////                    // Table rows — FIX 3: Uses TechWorkOrderDetailView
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
////
////                                orderStatusBadge(order.status)
////                                    .frame(width: 100)
////
////                                Image(systemName: "chevron.right")
////                                    .font(.caption.weight(.semibold))
////                                    .foregroundStyle(.tertiary)
////                                    .frame(width: 24)
////                            }
////                            .padding(.horizontal, 14)
////                            .padding(.vertical, 12)
////                        }
////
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
////    // ════════════════════════════════
////    // MARK: - Quick Access
////    // ════════════════════════════════
////
////    private var quickAccessSection: some View {
////        VStack(alignment: .leading, spacing: 12) {
////            Text("Quick Access")
////                .font(.headline)
////
////            LazyVGrid(columns: [
////                GridItem(.flexible(), spacing: 10),
////                GridItem(.flexible(), spacing: 10)
////            ], spacing: 10) {
////                QuickAccessCard(
////                    title: "Asset\nManagement",
////                    icon: "mappin.circle.fill",
////                    color: .blue
////                ) { navigateToAssets = true }
////
////                QuickAccessCard(
////                    title: "Inventory\nManagement",
////                    icon: "shippingbox.fill",
////                    color: .orange
////                ) { /* Navigate to spare parts */ }
////
////                QuickAccessCard(
////                    title: "KPI\nDashboard",
////                    icon: "chart.bar.fill",
////                    color: .green
////                ) { navigateToKPI = true }
////
////                QuickAccessCard(
////                    title: "Settings",
////                    icon: "gearshape.fill",
////                    color: .purple
////                ) { navigateToSettings = true }
////            }
////        }
////        .navigationDestination(isPresented: $navigateToAssets) {
////            TechAssetListView(vm: vm)
////        }
////        .navigationDestination(isPresented: $navigateToKPI) {
////            TechnicianKPIView(vm: vm)
////        }
////        .navigationDestination(isPresented: $navigateToSettings) {
////            TechnicianSettingsView()
////                .environmentObject(authVM)
////        }
////    }
////
////    // ── Helpers ──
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
////            .padding(.horizontal, 8).padding(.vertical, 4)
////            .background(statusColor(status).opacity(0.12), in: Capsule())
////            .foregroundStyle(statusColor(status))
////    }
////
////    private func statusLabel(_ s: OrderStatus) -> String {
////        switch s {
////        case .ASSIGNED: return "Assigned"
////        case .IN_PROGRESS: return "In Progress"
////        case .ON_HOLD: return "On Hold"
////        case .COMPLETED: return "Completed"
////        case .CANCELLED: return "Cancelled"
////        }
////    }
////
////    private func statusColor(_ s: OrderStatus) -> Color {
////        switch s {
////        case .ASSIGNED: return .blue
////        case .IN_PROGRESS: return .orange
////        case .ON_HOLD: return .purple
////        case .COMPLETED: return .green
////        case .CANCELLED: return .red
////        }
////    }
////}
////
////
////// ═══════════════════════════════════════════════════════════════
////// MARK: - Stat Card
////// ═══════════════════════════════════════════════════════════════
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
////                Circle()
////                    .fill(color.opacity(0.1))
////                    .frame(width: 40, height: 40)
////                Image(systemName: icon)
////                    .font(.body.weight(.semibold))
////                    .foregroundStyle(color)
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
////
////// ═══════════════════════════════════════════════════════════════
////// MARK: - Quick Access Card
////// ═══════════════════════════════════════════════════════════════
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
////            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
////        }
////        .buttonStyle(.plain)
////    }
////}
////
////
////// ═══════════════════════════════════════════════════════════════
////// MARK: - Notifications Sheet
////// ═══════════════════════════════════════════════════════════════
////
////struct TechNotificationsView: View {
////    @EnvironmentObject var authVM: AuthViewModel
////    @Environment(\.dismiss) private var dismiss
////    @State private var notifications: [AppNotification] = []
////    private let fs = FirestoreService.shared
////
////    var body: some View {
////        NavigationStack {
////            Group {
////                if notifications.isEmpty {
////                    VStack(spacing: 16) {
////                        Spacer()
////                        Image(systemName: "bell.slash")
////                            .font(.system(size: 40, weight: .light))
////                            .foregroundStyle(.tertiary)
////                        Text("No Notifications")
////                            .font(.headline)
////                        Text("You're all caught up")
////                            .font(.subheadline)
////                            .foregroundStyle(.secondary)
////                        Spacer()
////                    }
////                } else {
////                    List {
////                        ForEach(notifications) { notif in
////                            VStack(alignment: .leading, spacing: 6) {
////                                HStack {
////                                    Circle()
////                                        .fill(notif.isRead ? .clear : .blue)
////                                        .frame(width: 8, height: 8)
////                                    Text(notif.title)
////                                        .font(.subheadline.weight(.semibold))
////                                    Spacer()
////                                }
////                                Text(notif.message)
////                                    .font(.caption)
////                                    .foregroundStyle(.secondary)
////                            }
//////                            .padding(.vertical, 4)
//////                        }
//////                    }
//////                }
//////            }
//////            .navigationTitle("Notifications")
//////            .navigationBarTitleDisplayMode(.inline)
//////            .toolbar {
//////                ToolbarItem(placement: .confirmationAction) {
//////                    Button("Done") { dismiss() }
//////                }
//////            }
//////            .task {
//////                if let uid = authVM.currentUser?.id {
//////                    _ = fs.listenToNotifications(userId: uid) { notifs in
//////                        DispatchQueue.main.async { notifications = notifs }
//////                    }
//////                }
//////            }
//////        }
//////    }
//////}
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
////                ToolbarItem(placement: .navigationBarTrailing) {
////                    Button { showNotifications = true } label: {
////                        Image(systemName: "bell.fill").font(.body).foregroundStyle(.primary)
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
////                withAnimation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.1)) { animateStats = true }
////            }
////            .sheet(isPresented: $showNotifications) {
////                TechNotificationsView().environmentObject(authVM)
////            }
////            .navigationDestination(isPresented: $navigateToWorkOrders) { TechWorkOrderListView(vm: vm) }
////        }
////    }
////
////    // ── Header ──
////    private var headerSection: some View {
////        HStack(spacing: 14) {
////            ZStack {
////                Circle()
////                    .fill(LinearGradient(colors: [.blue, .blue.opacity(0.7)], startPoint: .topLeading, endPoint: .bottomTrailing))
////                    .frame(width: 56, height: 56)
////                Text(initials).font(.title3.weight(.bold)).foregroundStyle(.white)
////            }
////            VStack(alignment: .leading, spacing: 4) {
////                Text("Welcome back").font(.subheadline).foregroundStyle(.secondary)
////                Text(authVM.currentUser?.fullName ?? "Technician").font(.title3.weight(.bold))
////                if let spec = authVM.currentUser?.specialization {
////                    Text(spec).font(.caption).foregroundStyle(.blue)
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
////    // ── Stats ──
////    private var statsSection: some View {
////        HStack(spacing: 10) {
////            TechStatCard(title: "Work Orders", value: totalOrders,         icon: "clipboard.fill",      color: .blue,   animate: animateStats)
////            TechStatCard(title: "In Progress", value: vm.inProgressCount,  icon: "wrench.fill",         color: .orange, animate: animateStats)
////            TechStatCard(title: "My Assets",   value: vm.assets.count,     icon: "mappin.circle.fill",  color: .green,  animate: animateStats)
////        }
////    }
////
////    // ── Recent Work Orders Table ──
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
////                        NavigationLink { TechWorkOrderDetailView(vm: vm, order: order) } label: {
////                            HStack {
////                                VStack(alignment: .leading, spacing: 2) {
////                                    Text(order.orderNumber).font(.subheadline.weight(.medium)).foregroundStyle(.primary)
////                                    Text(order.assetName).font(.caption).foregroundStyle(.secondary).lineLimit(1)
////                                }
////                                .frame(maxWidth: .infinity, alignment: .leading)
////                                orderStatusBadge(order.status).frame(width: 100)
////                                Image(systemName: "chevron.right").font(.caption.weight(.semibold)).foregroundStyle(.tertiary).frame(width: 24)
////                            }
////                            .padding(.horizontal, 14).padding(.vertical, 12)
////                        }
////                        if index < recentOrders.count - 1 { Divider().padding(.leading, 14) }
////                    }
////                }
////                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
////            }
////        }
////    }
////
////    // ── Quick Access ──
////    private var quickAccessSection: some View {
////        VStack(alignment: .leading, spacing: 12) {
////            Text("Quick Access").font(.headline)
////            LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
////                QuickAccessCard(title: "Asset\nManagement",  icon: "mappin.circle.fill", color: .blue)   { navigateToAssets = true }
////                QuickAccessCard(title: "Spare Parts",        icon: "shippingbox.fill",   color: .orange) { }
////                QuickAccessCard(title: "KPI\nDashboard",     icon: "chart.bar.fill",     color: .green)  { navigateToKPI = true }
////                QuickAccessCard(title: "Settings",           icon: "gearshape.fill",     color: .purple) { navigateToSettings = true }
////            }
////        }
////        .navigationDestination(isPresented: $navigateToAssets)   { TechAssetListView(vm: vm) }
////        .navigationDestination(isPresented: $navigateToKPI)      { TechnicianKPIView(vm: vm) }
////        .navigationDestination(isPresented: $navigateToSettings) { TechnicianSettingsView().environmentObject(authVM) }
////    }
////
////    private var initials: String {
////        let f = authVM.currentUser?.firstName.prefix(1) ?? ""
////        let l = authVM.currentUser?.lastName.prefix(1) ?? ""
////        return "\(f)\(l)".uppercased()
////    }
////
////    private func orderStatusBadge(_ status: OrderStatus) -> some View {
////        Text(statusLabel(status))
////            .font(.caption2.weight(.bold)).textCase(.uppercase)
////            .padding(.horizontal, 8).padding(.vertical, 4)
////            .background(statusColor(status).opacity(0.12), in: Capsule())
////            .foregroundStyle(statusColor(status))
////    }
////
////    private func statusLabel(_ s: OrderStatus) -> String {
////        switch s { case .ASSIGNED: return "Assigned"; case .IN_PROGRESS: return "In Progress"
////            case .ON_HOLD: return "On Hold"; case .COMPLETED: return "Completed"; case .CANCELLED: return "Cancelled" }
////    }
////    private func statusColor(_ s: OrderStatus) -> Color {
////        switch s { case .ASSIGNED: return .blue; case .IN_PROGRESS: return .orange
////            case .ON_HOLD: return .purple; case .COMPLETED: return .green; case .CANCELLED: return .red }
////    }
////}
////
////// MARK: - Stat Card
////struct TechStatCard: View {
////    let title: String; let value: Int; let icon: String; let color: Color; var animate: Bool = false
////
////    var body: some View {
////        VStack(spacing: 10) {
////            ZStack {
////                Circle().fill(color.opacity(0.1)).frame(width: 40, height: 40)
////                Image(systemName: icon).font(.body.weight(.semibold)).foregroundStyle(color)
////            }
////            Text("\(value)").font(.title2.bold()).contentTransition(.numericText(value: Double(value)))
////            Text(title).font(.caption2.weight(.medium)).foregroundStyle(.secondary).multilineTextAlignment(.center).lineLimit(2).fixedSize(horizontal: false, vertical: true)
////        }
////        .frame(maxWidth: .infinity).padding(.vertical, 16)
////        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
////        .scaleEffect(animate ? 1 : 0.9).opacity(animate ? 1 : 0)
////    }
////}
////
////// MARK: - Quick Access Card
////struct QuickAccessCard: View {
////    let title: String; let icon: String; let color: Color; let action: () -> Void
////
////    var body: some View {
////        Button(action: { UIImpactFeedbackGenerator(style: .light).impactOccurred(); action() }) {
////            HStack(spacing: 12) {
////                ZStack {
////                    RoundedRectangle(cornerRadius: 10).fill(color.opacity(0.12)).frame(width: 40, height: 40)
////                    Image(systemName: icon).font(.body.weight(.semibold)).foregroundStyle(color)
////                }
////                Text(title).font(.subheadline.weight(.medium)).foregroundStyle(.primary).multilineTextAlignment(.leading).lineLimit(2)
////                Spacer()
////                Image(systemName: "chevron.right").font(.caption.weight(.semibold)).foregroundStyle(.tertiary)
////            }
////            .padding(14)
////            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
////        }
////        .buttonStyle(.plain)
////    }
////}
////
////// MARK: - Tech Notifications (Enhanced)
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
////                    ProgressView().frame(maxWidth: .infinity, maxHeight: .infinity).tint(.blue)
////                } else if notifications.isEmpty {
////                    VStack(spacing: 16) {
////                        Spacer()
////                        Image(systemName: "bell.slash").font(.system(size: 40, weight: .light)).foregroundStyle(.tertiary)
////                        Text("No Notifications").font(.headline)
////                        Text("Work order updates appear here").font(.subheadline).foregroundStyle(.secondary)
////                        Spacer()
////                    }
////                } else {
////                    List {
////                        ForEach(notifications) { notif in
////                            notifRow(notif)
////                                .listRowBackground(notif.isRead ? Color.clear : Color.blue.opacity(0.06))
////                                .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
////                                .listRowSeparator(.hidden)
////                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
////                                    Button(role: .destructive) { Task { await deleteNotif(notif) } } label: {
////                                        Label("Delete", systemImage: "trash")
////                                    }
////                                }
////                                .swipeActions(edge: .leading) {
////                                    if !notif.isRead {
////                                        Button { Task { await markRead(notif) } } label: {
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
////                ToolbarItem(placement: .navigationBarLeading) {
////                    Button("Done") { dismiss() }.fontWeight(.medium)
////                }
////                ToolbarItem(placement: .navigationBarTrailing) {
////                    Menu {
////                        if unreadCount > 0 {
////                            Button { Task { await markAllRead() } } label: {
////                                Label("Mark All as Read", systemImage: "envelope.open")
////                            }
////                        }
////                        Button(role: .destructive) { showClearConfirm = true } label: {
////                            Label("Clear All", systemImage: "trash")
////                        }
////                        .disabled(notifications.isEmpty)
////                    } label: {
////                        Image(systemName: "ellipsis.circle")
////                    }
////                }
////            }
////            .confirmationDialog("Clear all notifications?", isPresented: $showClearConfirm, titleVisibility: .visible) {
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
////            Circle().fill(notif.isRead ? Color.clear : .blue).frame(width: 8, height: 8).padding(.top, 7)
////            VStack(alignment: .leading, spacing: 4) {
////                HStack { Circle().fill(notif.isRead ? Color.clear : .blue).frame(width: 0); Spacer() }
////                Text(notif.title).font(.subheadline.weight(notif.isRead ? .regular : .semibold))
////                Text(notif.message).font(.caption).foregroundStyle(.secondary).lineLimit(2)
////                if let date = notif.createdAt?.dateValue() {
////                    Text(date.formatted(.relative(presentation: .named))).font(.caption2).foregroundStyle(.tertiary)
////                }
////            }
////            Spacer()
////        }
////        .padding(.vertical, 10)
////        .contentShape(Rectangle())
////        .onTapGesture { guard !notif.isRead else { return }; Task { await markRead(notif) } }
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
////                if let id = notif.id { group.addTask { try? await fs.markNotificationRead(id: id) } }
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
////            for id in ids { group.addTask { try? await fs.deleteNotification(id: id) } }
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
//    @State private var showNotifications = false
//    @State private var animateStats = false
//    @State private var navigateToAssets = false
//    @State private var navigateToKPI = false
//    @State private var navigateToSettings = false
//    @State private var navigateToWorkOrders = false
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
//                    Button { showNotifications = true } label: {
//                        Image(systemName: "bell.fill")
//                            .font(.body)
//                            .foregroundStyle(.primary)
//                    }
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
//                withAnimation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.1)) { animateStats = true }
//            }
//            .sheet(isPresented: $showNotifications) {
//                TechNotificationsView().environmentObject(authVM)
//            }
//            .navigationDestination(isPresented: $navigateToWorkOrders) { TechWorkOrderListView(vm: vm) }
//        }
//    }
//
//    // ── Header ──
//    private var headerSection: some View {
//        HStack(spacing: 14) {
//            ZStack {
//                Circle()
//                    .fill(LinearGradient(colors: [.blue, .blue.opacity(0.7)], startPoint: .topLeading, endPoint: .bottomTrailing))
//                    .frame(width: 56, height: 56)
//                Text(initials).font(.title3.weight(.bold)).foregroundStyle(.white)
//            }
//            VStack(alignment: .leading, spacing: 4) {
//                Text("Welcome back").font(.subheadline).foregroundStyle(.secondary)
//                Text(authVM.currentUser?.fullName ?? "Technician").font(.title3.weight(.bold))
//                if let spec = authVM.currentUser?.specialization {
//                    Text(spec).font(.caption).foregroundStyle(.blue)
//                        .padding(.horizontal, 8).padding(.vertical, 2)
//                        .background(Color.blue.opacity(0.1), in: Capsule())
//                }
//            }
//            Spacer()
//            ProfileAvatarButton().environmentObject(authVM)
//        }
//        .padding(16)
//        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
//    }
//
//    // ── Stats ──
//    private var statsSection: some View {
//        HStack(spacing: 10) {
//            TechStatCard(title: "Work Orders", value: totalOrders,         icon: "clipboard.fill",      color: .blue,   animate: animateStats)
//            TechStatCard(title: "In Progress", value: vm.inProgressCount,  icon: "wrench.fill",         color: .orange, animate: animateStats)
//            TechStatCard(title: "My Assets",   value: vm.assets.count,     icon: "mappin.circle.fill",  color: .green,  animate: animateStats)
//        }
//    }
//
//    // ── Recent Work Orders Table ──
//    private var recentOrdersSection: some View {
//        VStack(alignment: .leading, spacing: 12) {
//            HStack {
//                Text("Recent Work Orders").font(.headline)
//                Spacer()
//                if !vm.workOrders.isEmpty {
//                    Button("See All") { navigateToWorkOrders = true }
//                        .font(.subheadline.weight(.medium)).foregroundStyle(.blue)
//                }
//            }
//
//            if recentOrders.isEmpty {
//                HStack {
//                    Spacer()
//                    VStack(spacing: 8) {
//                        Image(systemName: "clipboard").font(.title2).foregroundStyle(.tertiary)
//                        Text("No work orders yet").font(.subheadline).foregroundStyle(.secondary)
//                    }
//                    .padding(.vertical, 24)
//                    Spacer()
//                }
//                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
//            } else {
//                VStack(spacing: 0) {
//                    // Header row
//                    HStack {
//                        Text("Order ID").frame(maxWidth: .infinity, alignment: .leading)
//                        Text("Status").frame(width: 100, alignment: .center)
//                        Image(systemName: "chevron.right").opacity(0).frame(width: 24)
//                    }
//                    .font(.caption.weight(.semibold)).foregroundStyle(.secondary)
//                    .padding(.horizontal, 14).padding(.vertical, 10)
//                    .background(Color(.tertiarySystemFill))
//
//                    ForEach(Array(recentOrders.enumerated()), id: \.element.id) { index, order in
//                        NavigationLink { TechWorkOrderDetailView(vm: vm, order: order) } label: {
//                            HStack {
//                                VStack(alignment: .leading, spacing: 2) {
//                                    Text(order.orderNumber).font(.subheadline.weight(.medium)).foregroundStyle(.primary)
//                                    Text(order.assetName).font(.caption).foregroundStyle(.secondary).lineLimit(1)
//                                }
//                                .frame(maxWidth: .infinity, alignment: .leading)
//                                orderStatusBadge(order.status).frame(width: 100)
//                                Image(systemName: "chevron.right").font(.caption.weight(.semibold)).foregroundStyle(.tertiary).frame(width: 24)
//                            }
//                            .padding(.horizontal, 14).padding(.vertical, 12)
//                        }
//                        if index < recentOrders.count - 1 { Divider().padding(.leading, 14) }
//                    }
//                }
//                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
//            }
//        }
//    }
//
//    // ── Quick Access ──
//    private var quickAccessSection: some View {
//        VStack(alignment: .leading, spacing: 12) {
//            Text("Quick Access").font(.headline)
//            LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
//                QuickAccessCard(title: "Asset\nManagement",  icon: "mappin.circle.fill", color: .blue)   { navigateToAssets = true }
//                QuickAccessCard(title: "Spare Parts",        icon: "shippingbox.fill",   color: .orange) { }
//                QuickAccessCard(title: "KPI\nDashboard",     icon: "chart.bar.fill",     color: .green)  { navigateToKPI = true }
//                QuickAccessCard(title: "Settings",           icon: "gearshape.fill",     color: .purple) { navigateToSettings = true }
//            }
//        }
//        .navigationDestination(isPresented: $navigateToAssets)   { TechAssetListView(vm: vm) }
//        .navigationDestination(isPresented: $navigateToKPI)      { TechnicianKPIView(vm: vm) }
//        .navigationDestination(isPresented: $navigateToSettings) { TechnicianSettingsView().environmentObject(authVM) }
//    }
//
//    private var initials: String {
//        let f = authVM.currentUser?.firstName.prefix(1) ?? ""
//        let l = authVM.currentUser?.lastName.prefix(1) ?? ""
//        return "\(f)\(l)".uppercased()
//    }
//
//    private func orderStatusBadge(_ status: OrderStatus) -> some View {
//        Text(statusLabel(status))
//            .font(.caption2.weight(.bold)).textCase(.uppercase)
//            .padding(.horizontal, 8).padding(.vertical, 4)
//            .background(statusColor(status).opacity(0.12), in: Capsule())
//            .foregroundStyle(statusColor(status))
//    }
//
//    private func statusLabel(_ s: OrderStatus) -> String {
//        switch s { case .ASSIGNED: return "Assigned"; case .IN_PROGRESS: return "In Progress"
//            case .ON_HOLD: return "On Hold"; case .COMPLETED: return "Completed"; case .CANCELLED: return "Cancelled" }
//    }
//    private func statusColor(_ s: OrderStatus) -> Color {
//        switch s { case .ASSIGNED: return .blue; case .IN_PROGRESS: return .orange
//            case .ON_HOLD: return .purple; case .COMPLETED: return .green; case .CANCELLED: return .red }
//    }
//}
//
//// MARK: - Stat Card
//struct TechStatCard: View {
//    let title: String; let value: Int; let icon: String; let color: Color; var animate: Bool = false
//
//    var body: some View {
//        VStack(spacing: 10) {
//            ZStack {
//                Circle().fill(color.opacity(0.1)).frame(width: 40, height: 40)
//                Image(systemName: icon).font(.body.weight(.semibold)).foregroundStyle(color)
//            }
//            Text("\(value)").font(.title2.bold()).contentTransition(.numericText(value: Double(value)))
//            Text(title).font(.caption2.weight(.medium)).foregroundStyle(.secondary).multilineTextAlignment(.center).lineLimit(2).fixedSize(horizontal: false, vertical: true)
//        }
//        .frame(maxWidth: .infinity).padding(.vertical, 16)
//        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
//        .scaleEffect(animate ? 1 : 0.9).opacity(animate ? 1 : 0)
//    }
//}
//
//// MARK: - Quick Access Card
//struct QuickAccessCard: View {
//    let title: String; let icon: String; let color: Color; let action: () -> Void
//
//    var body: some View {
//        Button(action: { UIImpactFeedbackGenerator(style: .light).impactOccurred(); action() }) {
//            HStack(spacing: 12) {
//                ZStack {
//                    RoundedRectangle(cornerRadius: 10).fill(color.opacity(0.12)).frame(width: 40, height: 40)
//                    Image(systemName: icon).font(.body.weight(.semibold)).foregroundStyle(color)
//                }
//                Text(title).font(.subheadline.weight(.medium)).foregroundStyle(.primary).multilineTextAlignment(.leading).lineLimit(2)
//                Spacer()
//                Image(systemName: "chevron.right").font(.caption.weight(.semibold)).foregroundStyle(.tertiary)
//            }
//            .padding(14)
//            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
//        }
//        .buttonStyle(.plain)
//    }
//}
//
//// MARK: - Tech Notifications (Enhanced)
//struct TechNotificationsView: View {
//    @EnvironmentObject var authVM: AuthViewModel
//    @Environment(\.dismiss) private var dismiss
//
//    @State private var notifications: [AppNotification] = []
//    @State private var isLoading = false
//    @State private var showClearConfirm = false
//
//    private let fs = FirestoreService.shared
//    private var unreadCount: Int { notifications.filter { !$0.isRead }.count }
//
//    var body: some View {
//        NavigationStack {
//            Group {
//                if isLoading && notifications.isEmpty {
//                    ProgressView().frame(maxWidth: .infinity, maxHeight: .infinity).tint(.blue)
//                } else if notifications.isEmpty {
//                    VStack(spacing: 16) {
//                        Spacer()
//                        Image(systemName: "bell.slash").font(.system(size: 40, weight: .light)).foregroundStyle(.tertiary)
//                        Text("No Notifications").font(.headline)
//                        Text("Work order updates appear here").font(.subheadline).foregroundStyle(.secondary)
//                        Spacer()
//                    }
//                } else {
//                    List {
//                        ForEach(notifications) { notif in
//                            notifRow(notif)
//                                .listRowBackground(notif.isRead ? Color.clear : Color.blue.opacity(0.06))
//                                .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
//                                .listRowSeparator(.hidden)
//                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
//                                    Button(role: .destructive) { Task { await deleteNotif(notif) } } label: {
//                                        Label("Delete", systemImage: "trash")
//                                    }
//                                }
//                                .swipeActions(edge: .leading) {
//                                    if !notif.isRead {
//                                        Button { Task { await markRead(notif) } } label: {
//                                            Label("Read", systemImage: "envelope.open.fill")
//                                        }
//                                        .tint(.blue)
//                                    }
//                                }
//                        }
//                    }
//                    .listStyle(.plain)
//                }
//            }
//            .navigationTitle("Notifications")
//            .navigationBarTitleDisplayMode(.large)
//            .toolbar {
//                ToolbarItem(placement: .topBarLeading) {
//                    Button("Done") { dismiss() }.fontWeight(.medium)
//                }
//                ToolbarItem(placement: .topBarTrailing) {
//                    Menu {
//                        if unreadCount > 0 {
//                            Button { Task { await markAllRead() } } label: {
//                                Label("Mark All as Read", systemImage: "envelope.open")
//                            }
//                        }
//                        Button(role: .destructive) { showClearConfirm = true } label: {
//                            Label("Clear All", systemImage: "trash")
//                        }
//                        .disabled(notifications.isEmpty)
//                    } label: {
//                        Image(systemName: "ellipsis.circle")
//                    }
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
//            Circle().fill(notif.isRead ? Color.clear : .blue).frame(width: 8, height: 8).padding(.top, 7)
//            VStack(alignment: .leading, spacing: 4) {
//                HStack { Circle().fill(notif.isRead ? Color.clear : .blue).frame(width: 0); Spacer() }
//                Text(notif.title).font(.subheadline.weight(notif.isRead ? .regular : .semibold))
//                Text(notif.message).font(.caption).foregroundStyle(.secondary).lineLimit(2)
//                if let date = notif.createdAt?.dateValue() {
//                    Text(date.formatted(.relative(presentation: .named))).font(.caption2).foregroundStyle(.tertiary)
//                }
//            }
//            Spacer()
//        }
//        .padding(.vertical, 10)
//        .contentShape(Rectangle())
//        .onTapGesture { guard !notif.isRead else { return }; Task { await markRead(notif) } }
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
//    }
//
//    private func markAllRead() async {
//        await withTaskGroup(of: Void.self) { group in
//            for notif in notifications where !notif.isRead {
//                if let id = notif.id { group.addTask { try? await fs.markNotificationRead(id: id) } }
//            }
//        }
//    }
//
//    private func deleteNotif(_ notif: AppNotification) async {
//        guard let id = notif.id else { return }
//        try? await fs.deleteNotification(id: id)
//        notifications.removeAll { $0.id == id }
//    }
//
//    private func clearAll() async {
//        let ids = notifications.compactMap { $0.id }
//        await withTaskGroup(of: Void.self) { group in
//            for id in ids { group.addTask { try? await fs.deleteNotification(id: id) } }
//        }
//        notifications.removeAll()
//    }
//}
//
import SwiftUI
import FirebaseAuth
import FirebaseFirestore

struct TechnicianDashboardView: View {
    @ObservedObject var vm: TechnicianViewModel
    @EnvironmentObject var authVM: AuthViewModel
    @State private var showNotifications = false
    @State private var animateStats = false
    @State private var navigateToAssets = false
    @State private var navigateToSpareParts = false   // ← FIXED: was missing
    @State private var navigateToKPI = false
    @State private var navigateToSettings = false
    @State private var navigateToWorkOrders = false

    private var totalOrders: Int { vm.assignedCount + vm.inProgressCount + vm.completedCount }
    private var recentOrders: [WorkOrder] { Array(vm.workOrders.prefix(5)) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    headerSection.padding(.horizontal, 16)
                    statsSection.padding(.horizontal, 16)
                    recentOrdersSection.padding(.horizontal, 16)
                    quickAccessSection.padding(.horizontal, 16).padding(.bottom, 24)
                }
                .padding(.top, 8)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Home")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showNotifications = true } label: {
                        Image(systemName: "bell.fill")
                            .font(.body)
                            .foregroundStyle(.primary)
                    }
                }
            }
            .refreshable {
                await vm.loadDashboard()
                await vm.loadWorkOrders()
                await vm.loadAssets()
            }
            .task {
                await vm.loadDashboard()
                await vm.loadWorkOrders()
                await vm.loadAssets()
                withAnimation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.1)) {
                    animateStats = true
                }
            }
            .sheet(isPresented: $showNotifications) {
                TechNotificationsView().environmentObject(authVM)
            }
            .navigationDestination(isPresented: $navigateToWorkOrders) {
                TechWorkOrderListView(vm: vm)
            }
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(LinearGradient(
                        colors: [.blue, .blue.opacity(0.7)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))
                    .frame(width: 56, height: 56)
                Text(initials).font(.title3.weight(.bold)).foregroundStyle(.white)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text("Welcome back").font(.subheadline).foregroundStyle(.secondary)
                Text(authVM.currentUser?.fullName ?? "Technician").font(.title3.weight(.bold))
                if let spec = authVM.currentUser?.specialization {
                    Text(spec)
                        .font(.caption).foregroundStyle(.blue)
                        .padding(.horizontal, 8).padding(.vertical, 2)
                        .background(Color.blue.opacity(0.1), in: Capsule())
                }
            }
            Spacer()
            ProfileAvatarButton().environmentObject(authVM)
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Stats

    private var statsSection: some View {
        HStack(spacing: 10) {
            TechStatCard(
                title: "Work Orders",
                value: totalOrders,
                icon: "clipboard.fill",
                color: .blue,
                animate: animateStats
            )
            TechStatCard(
                title: "In Progress",
                value: vm.inProgressCount,
                icon: "wrench.fill",
                color: .orange,
                animate: animateStats
            )
            TechStatCard(
                title: "My Assets",
                value: vm.assets.count,
                icon: "mappin.circle.fill",
                color: .green,
                animate: animateStats
            )
        }
    }

    // MARK: - Recent Work Orders

    private var recentOrdersSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Recent Work Orders").font(.headline)
                Spacer()
                if !vm.workOrders.isEmpty {
                    Button("See All") { navigateToWorkOrders = true }
                        .font(.subheadline.weight(.medium)).foregroundStyle(.blue)
                }
            }

            if recentOrders.isEmpty {
                HStack {
                    Spacer()
                    VStack(spacing: 8) {
                        Image(systemName: "clipboard").font(.title2).foregroundStyle(.tertiary)
                        Text("No work orders yet").font(.subheadline).foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 24)
                    Spacer()
                }
                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
            } else {
                VStack(spacing: 0) {
                    // Header row
                    HStack {
                        Text("Order ID").frame(maxWidth: .infinity, alignment: .leading)
                        Text("Status").frame(width: 100, alignment: .center)
                        Image(systemName: "chevron.right").opacity(0).frame(width: 24)
                    }
                    .font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                    .padding(.horizontal, 14).padding(.vertical, 10)
                    .background(Color(.tertiarySystemFill))

                    ForEach(Array(recentOrders.enumerated()), id: \.element.id) { index, order in
                        NavigationLink {
                            TechWorkOrderDetailView(vm: vm, order: order)
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(order.orderNumber)
                                        .font(.subheadline.weight(.medium))
                                        .foregroundStyle(.primary)
                                    Text(order.assetName)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(1)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                orderStatusBadge(order.status).frame(width: 100)
                                Image(systemName: "chevron.right")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(.tertiary)
                                    .frame(width: 24)
                            }
                            .padding(.horizontal, 14).padding(.vertical, 12)
                        }
                        if index < recentOrders.count - 1 {
                            Divider().padding(.leading, 14)
                        }
                    }
                }
                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
            }
        }
    }

    // MARK: - Quick Access
    // ← FIXED: added navigateToSpareParts state and its navigationDestination

    private var quickAccessSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quick Access").font(.headline)
            LazyVGrid(
                columns: [
                    GridItem(.flexible(), spacing: 10),
                    GridItem(.flexible(), spacing: 10)
                ],
                spacing: 10
            ) {
                QuickAccessCard(
                    title: "Asset\nManagement",
                    icon: "mappin.circle.fill",
                    color: .blue
                ) {
                    navigateToAssets = true
                }

                QuickAccessCard(
                    title: "Spare Parts",
                    icon: "shippingbox.fill",
                    color: .orange
                ) {
                    navigateToSpareParts = true    // ← FIXED: was empty {}
                }

                QuickAccessCard(
                    title: "KPI\nDashboard",
                    icon: "chart.bar.fill",
                    color: .green
                ) {
                    navigateToKPI = true
                }

                QuickAccessCard(
                    title: "Settings",
                    icon: "gearshape.fill",
                    color: .purple
                ) {
                    navigateToSettings = true
                }
            }
        }
        // All navigationDestinations must be attached to a view inside the NavigationStack
        .navigationDestination(isPresented: $navigateToAssets) {
            TechAssetListView(vm: vm)
        }
        .navigationDestination(isPresented: $navigateToSpareParts) {  // ← FIXED: new destination
            TechSparePartsListView(vm: vm)
        }
        .navigationDestination(isPresented: $navigateToKPI) {
            TechnicianKPIView(vm: vm)
        }
        .navigationDestination(isPresented: $navigateToSettings) {
            TechnicianSettingsView().environmentObject(authVM)
        }
    }

    // MARK: - Helpers

    private var initials: String {
        let f = authVM.currentUser?.firstName.prefix(1) ?? ""
        let l = authVM.currentUser?.lastName.prefix(1) ?? ""
        return "\(f)\(l)".uppercased()
    }

    private func orderStatusBadge(_ status: OrderStatus) -> some View {
        Text(statusLabel(status))
            .font(.caption2.weight(.bold))
            .textCase(.uppercase)
            .padding(.horizontal, 8).padding(.vertical, 4)
            .background(statusColor(status).opacity(0.12), in: Capsule())
            .foregroundStyle(statusColor(status))
    }

    private func statusLabel(_ s: OrderStatus) -> String {
        switch s {
        case .ASSIGNED:    return "Assigned"
        case .IN_PROGRESS: return "In Progress"
        case .ON_HOLD:     return "On Hold"
        case .COMPLETED:   return "Completed"
        case .CANCELLED:   return "Cancelled"
        }
    }

    private func statusColor(_ s: OrderStatus) -> Color {
        switch s {
        case .ASSIGNED:    return .blue
        case .IN_PROGRESS: return .orange
        case .ON_HOLD:     return .purple
        case .COMPLETED:   return .green
        case .CANCELLED:   return .red
        }
    }
}

// MARK: - Stat Card

struct TechStatCard: View {
    let title: String
    let value: Int
    let icon: String
    let color: Color
    var animate: Bool = false

    var body: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle().fill(color.opacity(0.1)).frame(width: 40, height: 40)
                Image(systemName: icon).font(.body.weight(.semibold)).foregroundStyle(color)
            }
            Text("\(value)")
                .font(.title2.bold())
                .contentTransition(.numericText(value: Double(value)))
            Text(title)
                .font(.caption2.weight(.medium))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
        .scaleEffect(animate ? 1 : 0.9)
        .opacity(animate ? 1 : 0)
    }
}

// MARK: - Quick Access Card

struct QuickAccessCard: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            action()
        }) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(color.opacity(0.12))
                        .frame(width: 40, height: 40)
                    Image(systemName: icon)
                        .font(.body.weight(.semibold))
                        .foregroundStyle(color)
                }
                Text(title)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
            .padding(14)
            .background(
                Color(.secondarySystemGroupedBackground),
                in: RoundedRectangle(cornerRadius: 14)
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Tech Notifications

struct TechNotificationsView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var notifications: [AppNotification] = []
    @State private var isLoading = false
    @State private var showClearConfirm = false

    private let fs = FirestoreService.shared
    private var unreadCount: Int { notifications.filter { !$0.isRead }.count }

    var body: some View {
        NavigationStack {
            Group {
                if isLoading && notifications.isEmpty {
                    ProgressView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .tint(.blue)
                } else if notifications.isEmpty {
                    VStack(spacing: 16) {
                        Spacer()
                        Image(systemName: "bell.slash")
                            .font(.system(size: 40, weight: .light))
                            .foregroundStyle(.tertiary)
                        Text("No Notifications").font(.headline)
                        Text("Work order updates appear here")
                            .font(.subheadline).foregroundStyle(.secondary)
                        Spacer()
                    }
                } else {
                    List {
                        ForEach(notifications) { notif in
                            notifRow(notif)
                                .listRowBackground(
                                    notif.isRead ? Color.clear : Color.blue.opacity(0.06)
                                )
                                .listRowInsets(
                                    EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16)
                                )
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
                                        .tint(.blue)
                                    }
                                }
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Notifications")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Done") { dismiss() }.fontWeight(.medium)
                }
                ToolbarItem(placement: .topBarTrailing) {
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
                    }
                }
            }
            .confirmationDialog(
                "Clear all notifications?",
                isPresented: $showClearConfirm,
                titleVisibility: .visible
            ) {
                Button("Clear All", role: .destructive) { Task { await clearAll() } }
                Button("Cancel", role: .cancel) {}
            }
            .task { await startListening() }
        }
    }

    @ViewBuilder
    private func notifRow(_ notif: AppNotification) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Circle()
                .fill(notif.isRead ? Color.clear : .blue)
                .frame(width: 8, height: 8)
                .padding(.top, 7)
            VStack(alignment: .leading, spacing: 4) {
                Text(notif.title)
                    .font(.subheadline.weight(notif.isRead ? .regular : .semibold))
                Text(notif.message)
                    .font(.caption).foregroundStyle(.secondary).lineLimit(2)
                if let date = notif.createdAt?.dateValue() {
                    Text(date.formatted(.relative(presentation: .named)))
                        .font(.caption2).foregroundStyle(.tertiary)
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

    private func startListening() async {
        guard let uid = authVM.currentUser?.id else { return }
        isLoading = true
        do { notifications = try await fs.fetchNotifications(userId: uid) } catch {}
        isLoading = false
        _ = fs.listenToNotifications(userId: uid) { updated in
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
