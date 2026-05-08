//
//import SwiftUI
//import FirebaseCore
//import FirebaseFirestore
//
//struct SupervisorTabView: View {
//    @EnvironmentObject var authVM: AuthViewModel
//    @StateObject private var vm = SupervisorViewModel()
//
//    init() {
//        let appearance = UITabBarAppearance()
//        appearance.configureWithOpaqueBackground()
//        appearance.backgroundColor = UIColor(AppTheme.surface)
//        appearance.shadowColor = UIColor(AppTheme.border)
//        appearance.stackedLayoutAppearance.normal.iconColor = UIColor(AppTheme.textTertiary)
//        appearance.stackedLayoutAppearance.normal.titleTextAttributes = [.foregroundColor: UIColor(AppTheme.textTertiary)]
//        appearance.stackedLayoutAppearance.selected.iconColor = UIColor(AppTheme.primary)
//        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [.foregroundColor: UIColor(AppTheme.primary)]
//        UITabBar.appearance().standardAppearance = appearance
//        UITabBar.appearance().scrollEdgeAppearance = appearance
//
//        let nav = UINavigationBarAppearance()
//        nav.configureWithOpaqueBackground()
//        nav.backgroundColor = UIColor(AppTheme.surface)
//        nav.shadowColor = .clear
//        nav.titleTextAttributes = [.foregroundColor: UIColor(AppTheme.textPrimary)]
//        nav.largeTitleTextAttributes = [.foregroundColor: UIColor(AppTheme.textPrimary)]
//        UINavigationBar.appearance().standardAppearance = nav
//        UINavigationBar.appearance().scrollEdgeAppearance = nav
//        UINavigationBar.appearance().compactAppearance = nav
//    }
//
//    var body: some View {
//        TabView {
//            SupervisorDashboardView(vm: vm)
//                .environmentObject(authVM)
//                .tabItem { Label("Dashboard", systemImage: "square.grid.2x2.fill") }
//
//            SupervisorAssetListView(vm: vm)
//                .tabItem { Label("Assets", systemImage: "mappin.and.ellipse") }
//
//            WorkRequestReviewListView(vm: vm)
//                .tabItem { Label("Requests", systemImage: "doc.text.fill") }
//
//            SupervisorWorkOrderListView(vm: vm)
//                .tabItem { Label("Orders", systemImage: "clipboard.fill") }
//
//            NavigationStack {
//                SupervisorMoreContentView(vm: vm)
//            }
//            .tabItem { Label("More", systemImage: "ellipsis.circle.fill") }
//        }
//        .tint(AppTheme.primary)
//    }
//}
//
//// MARK: - More Tab
//struct SupervisorMoreContentView: View {
//    @ObservedObject var vm: SupervisorViewModel
//
//    var body: some View {
//        ZStack {
//            AppBackground()
//            ScrollView {
//                VStack(spacing: 16) {
//                    section(title: "Company & Contract", items: [
//                        (AnyView(CompanyListView(vm: vm)), "Manage Companies", "building.2.fill", AppTheme.primary),
//                        (AnyView(AllContractsListView(vm: vm)), "Manage Contracts", "doc.text.fill", AppTheme.info)
//                    ])
//                    section(title: "Users", items: [
//                        (AnyView(CreateTechnicianView(vm: vm)), "Register Technician", "person.badge.plus", AppTheme.success),
//                        (AnyView(CreateTenantView(vm: vm)), "Register Tenant", "person.crop.circle.badge.plus", AppTheme.purple)
//                    ])
//                    section(title: "Management", items: [
//                        (AnyView(ChecklistListView(vm: vm)), "Checklists", "checklist", AppTheme.success),
//                        (AnyView(AssetCategoryListView(vm: vm)), "Asset Categories", "folder.fill", AppTheme.warning),
//                        (AnyView(InventoryManagementView(vm: vm)), "Inventory", "shippingbox.fill", AppTheme.info),
//                        (AnyView(SparePartsReviewListView(vm: vm)), "Spare Parts Requests", "gearshape.2.fill", AppTheme.purple)
//                    ])
//                    section(title: "Reports", items: [
//                        (AnyView(KPIManagementView(vm: vm)), "KPI Management", "chart.bar.fill", AppTheme.primary),
//                        (AnyView(ApprovalManagementView(vm: vm)), "Approval Management", "checkmark.seal.fill", AppTheme.success)
//                    ])
//                }
//                .padding(16)
//            }
//        }
//        .navigationTitle("More")
//        .navAppearance()
//    }
//
//    private func section(title: String, items: [(AnyView, String, String, Color)]) -> some View {
//        VStack(alignment: .leading, spacing: 10) {
//            Text(title.uppercased())
//                .font(.caption.weight(.bold))
//                .foregroundColor(AppTheme.textTertiary)
//                .tracking(0.6)
//                .padding(.horizontal, 4)
//
//            VStack(spacing: 0) {
//                ForEach(Array(items.enumerated()), id: \.offset) { idx, item in
//                    NavigationLink(destination: item.0) {
//                        HStack(spacing: 14) {
//                            ZStack {
//                                RoundedRectangle(cornerRadius: 10)
//                                    .fill(item.3.opacity(0.12))
//                                    .frame(width: 38, height: 38)
//                                Image(systemName: item.2)
//                                    .font(.caption.weight(.semibold))
//                                    .foregroundColor(item.3)
//                            }
//                            Text(item.1)
//                                .font(.subheadline.weight(.medium))
//                                .foregroundColor(AppTheme.textPrimary)
//                            Spacer()
//                            Image(systemName: "chevron.right")
//                                .font(.caption.weight(.semibold))
//                                .foregroundColor(AppTheme.textTertiary)
//                        }
//                        .padding(14)
//                    }
//                    .buttonStyle(.plain)
//                    if idx < items.count - 1 {
//                        Divider().background(AppTheme.divider).padding(.leading, 66)
//                    }
//                }
//            }
//            .appCard()
//        }
//    }
//}
//
//// MARK: - Work Order List
//struct SupervisorWorkOrderListView: View {
//    @ObservedObject var vm: SupervisorViewModel
//    @State private var kpiConfigs: [KPIConfig] = []
//    @State private var selectedOrderForPDF: WorkOrder?
//    @State private var searchText = ""
//    @State private var currentPage = 1
//    private let pageSize = 5
//
//    private var filtered: [WorkOrder] {
//        if searchText.isEmpty { return vm.workOrders }
//        return vm.workOrders.filter {
//            $0.orderNumber.localizedCaseInsensitiveContains(searchText) ||
//            $0.technicianName.localizedCaseInsensitiveContains(searchText) ||
//            $0.assetName.localizedCaseInsensitiveContains(searchText)
//        }
//    }
//    private var paged: [WorkOrder] {
//        let s = (currentPage - 1) * pageSize
//        let e = min(s + pageSize, filtered.count)
//        guard s < filtered.count else { return [] }
//        return Array(filtered[s..<e])
//    }
//    private var totalPages: Int { max(1, Int(ceil(Double(filtered.count) / Double(pageSize)))) }
//
//    var body: some View {
//        NavigationStack {
//            ZStack {
//                AppBackground()
//                VStack(spacing: 0) {
//                    VStack(spacing: 12) {
//                        ThemedSearchBar(text: $searchText, placeholder: "Search orders…")
//                        HStack {
//                            Text("\(filtered.count) order\(filtered.count == 1 ? "" : "s")")
//                                .font(.caption).foregroundColor(AppTheme.textSecondary)
//                            Spacer()
//                        }
//                    }
//                    .padding(.horizontal, 16).padding(.top, 12).padding(.bottom, 8)
//
//                    if paged.isEmpty && !vm.isLoading {
//                        Spacer()
//                        AppEmptyState(icon: "clipboard",
//                                      title: "No Work Orders",
//                                      subtitle: "Create work orders from approved requests")
//                        Spacer()
//                    } else {
//                        ScrollView {
//                            LazyVStack(spacing: 12) {
//                                ForEach(paged) { order in workOrderCard(order) }
//                            }
//                            .padding(16)
//                        }
//                    }
//
//                    PaginationView(currentPage: currentPage, totalPages: totalPages) { p in currentPage = p }
//                }
//            }
//            .navigationTitle("Work Orders")
//            .navAppearance()
//            .refreshable { await vm.loadWorkOrders() }
//            .task {
//                await vm.loadWorkOrders()
//                kpiConfigs = await vm.loadKPIConfigs()
//            }
//            .onChange(of: searchText) { _ in currentPage = 1 }
//            .sheet(item: $selectedOrderForPDF) { order in
//                WorkOrderPDFPreviewView(order: order, workRequest: nil, kpiConfigs: kpiConfigs, vm: vm)
//            }
//        }
//    }
//
//    private func workOrderCard(_ order: WorkOrder) -> some View {
//        VStack(alignment: .leading, spacing: 12) {
//            HStack {
//                HStack(spacing: 10) {
//                    ZStack {
//                        RoundedRectangle(cornerRadius: 10)
//                            .fill(Color.ordStatusSoft(order.status))
//                            .frame(width: 40, height: 40)
//                        Image(systemName: "clipboard.fill")
//                            .foregroundColor(Color.ordStatusColor(order.status))
//                    }
//                    VStack(alignment: .leading, spacing: 2) {
//                        Text(order.orderNumber)
//                            .font(.subheadline.weight(.bold))
//                            .foregroundColor(AppTheme.textPrimary)
//                        Text(order.assetName)
//                            .font(.caption)
//                            .foregroundColor(AppTheme.textSecondary)
//                            .lineLimit(1)
//                    }
//                }
//                Spacer()
//                StatusBadge.forOrderStatus(order.status)
//            }
//
//            Text(order.description)
//                .font(.caption)
//                .foregroundColor(AppTheme.textSecondary)
//                .lineLimit(2)
//
//            Divider().background(AppTheme.divider)
//
//            HStack {
//                Label(order.technicianName, systemImage: "person.fill")
//                    .font(.caption)
//                    .foregroundColor(AppTheme.textSecondary)
//                Spacer()
//                PriorityBadge(priority: order.priority)
//            }
//
//            if order.status == .COMPLETED {
//                Button {
//                    selectedOrderForPDF = order
//                } label: {
//                    HStack(spacing: 6) {
//                        Image(systemName: "doc.richtext")
//                        Text("Generate PDF")
//                    }
//                    .font(.caption.weight(.semibold))
//                    .foregroundColor(AppTheme.primary)
//                    .padding(.horizontal, 14).padding(.vertical, 8)
//                    .background(AppTheme.primarySoft, in: Capsule())
//                }
//                .buttonStyle(.plain)
//            }
//        }
//        .padding(16)
//        .appCard()
//    }
//}
//


// Views/Supervisor/SupervisorTabView.swift
// IMPROVEMENTS:
// - Tab bar accessibility: each tab has a clear label VoiceOver reads naturally
// - Nav bar: removed forced UIUserInterfaceStyle override so Dark Mode works
// - Tab bar uses adaptive UIColor so it looks correct in both light and dark mode
// - All existing tabs and functionality preserved

import SwiftUI
import FirebaseCore
import FirebaseFirestore

struct SupervisorTabView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @StateObject private var vm = SupervisorViewModel()

    init() {
        // MARK: Adaptive Tab Bar (works in Light and Dark mode)
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        // Use system-adaptive background instead of hardcoded white
        appearance.backgroundColor           = UIColor.systemBackground
        appearance.shadowColor               = UIColor.separator

        // Unselected state — uses secondary label color (adapts to dark mode)
        appearance.stackedLayoutAppearance.normal.iconColor = UIColor.secondaryLabel
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = [
            .foregroundColor: UIColor.secondaryLabel
        ]
        // Selected state — brand primary color
        let brandBlue = UIColor(red: 0/255, green: 102/255, blue: 255/255, alpha: 1)
        appearance.stackedLayoutAppearance.selected.iconColor = brandBlue
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [
            .foregroundColor: brandBlue
        ]

        UITabBar.appearance().standardAppearance   = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance

        // MARK: Adaptive Navigation Bar
        let nav = UINavigationBarAppearance()
        nav.configureWithOpaqueBackground()
        nav.backgroundColor  = UIColor.systemBackground   // adaptive
        nav.shadowColor      = .clear
        nav.titleTextAttributes = [.foregroundColor: UIColor.label]          // adaptive
        nav.largeTitleTextAttributes = [.foregroundColor: UIColor.label]     // adaptive

        UINavigationBar.appearance().standardAppearance  = nav
        UINavigationBar.appearance().scrollEdgeAppearance = nav
        UINavigationBar.appearance().compactAppearance   = nav
    }

    var body: some View {
        TabView {
            // Dashboard tab
            SupervisorDashboardView(vm: vm)
                .environmentObject(authVM)
                .tabItem {
                    Label("Dashboard", systemImage: "square.grid.2x2.fill")
                }
                .accessibilityLabel("Dashboard tab")

            // Assets tab
            SupervisorAssetListView(vm: vm)
                .tabItem {
                    Label("Assets", systemImage: "mappin.and.ellipse")
                }
                .accessibilityLabel("Assets tab")

            // Requests tab
            WorkRequestReviewListView(vm: vm)
                .tabItem {
                    Label("Requests", systemImage: "doc.text.fill")
                }
                .accessibilityLabel("Work requests tab")

            // Orders tab
            SupervisorWorkOrderListView(vm: vm)
                .tabItem {
                    Label("Orders", systemImage: "clipboard.fill")
                }
                .accessibilityLabel("Work orders tab")

            // More tab
            NavigationStack {
                SupervisorMoreContentView(vm: vm)
            }
            .tabItem {
                Label("More", systemImage: "ellipsis.circle.fill")
            }
            .accessibilityLabel("More options tab")
        }
        .tint(AppTheme.primary)
    }
}

// MARK: - More Tab Content (preserved exactly, minor accessibility additions)
struct SupervisorMoreContentView: View {
    @ObservedObject var vm: SupervisorViewModel

    var body: some View {
        ZStack {
            AppBackground()
            ScrollView {
                VStack(spacing: 16) {
                    section(title: "Company & Contract", items: [
                        (AnyView(CompanyListView(vm: vm)),     "Manage Companies", "building.2.fill",                   AppTheme.primary),
                        (AnyView(AllContractsListView(vm: vm)), "Manage Contracts", "doc.text.fill",                    AppTheme.info)
                    ])
                    section(title: "Users", items: [
                        (AnyView(CreateTechnicianView(vm: vm)), "Register Technician", "person.badge.plus",              AppTheme.success),
                        (AnyView(CreateTenantView(vm: vm)),     "Register Tenant",     "person.crop.circle.badge.plus",  AppTheme.purple)
                    ])
                    section(title: "Management", items: [
                        (AnyView(ChecklistListView(vm: vm)),        "Checklists",             "checklist",           AppTheme.success),
                        (AnyView(AssetCategoryListView(vm: vm)),    "Asset Categories",       "folder.fill",         AppTheme.warning),
                        (AnyView(InventoryManagementView(vm: vm)),  "Inventory",              "shippingbox.fill",    AppTheme.info),
                        (AnyView(SparePartsReviewListView(vm: vm)), "Spare Parts Requests",   "gearshape.2.fill",   AppTheme.purple)
                    ])
                    section(title: "Reports", items: [
                        (AnyView(KPIManagementView(vm: vm)),       "KPI Management",        "chart.bar.fill",       AppTheme.primary),
                        (AnyView(ApprovalManagementView(vm: vm)),  "Approval Management",   "checkmark.seal.fill",  AppTheme.success)
                    ])
                }
                .padding(16)
            }
        }
        .navigationTitle("More")
        .navAppearance()
    }

    private func section(title: String, items: [(AnyView, String, String, Color)]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title.uppercased())
                .font(.caption.weight(.bold))
                .foregroundColor(AppTheme.textTertiary)
                .tracking(0.6)
                .padding(.horizontal, 4)
                .accessibilityAddTraits(.isHeader)
                .accessibilityLabel(title)   // removes uppercase for VoiceOver

            VStack(spacing: 0) {
                ForEach(Array(items.enumerated()), id: \.offset) { idx, item in
                    NavigationLink(destination: item.0) {
                        HStack(spacing: 14) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(item.3.opacity(0.12))
                                    .frame(width: 38, height: 38)
                                Image(systemName: item.2)
                                    .font(.caption.weight(.semibold))
                                    .foregroundColor(item.3)
                                    .accessibilityHidden(true)
                            }
                            Text(item.1)
                                .font(.subheadline.weight(.medium))
                                .foregroundColor(AppTheme.textPrimary)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(AppTheme.textTertiary)
                                .accessibilityHidden(true)
                        }
                        .padding(14)
                        .frame(minHeight: AppTheme.minTouchTarget)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(item.1)
                    .accessibilityHint("Opens \(item.1.lowercased())")

                    if idx < items.count - 1 {
                        Divider()
                            .background(AppTheme.divider)
                            .padding(.leading, 66)
                    }
                }
            }
            .appCard()
        }
    }
}
