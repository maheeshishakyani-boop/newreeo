//////
//////import SwiftUI
//////import FirebaseCore
//////import FirebaseFirestore
////// 
//////// MARK: - Supervisor Tab View
//////struct SupervisorTabView: View {
//////    @EnvironmentObject var authVM: AuthViewModel
//////    @StateObject private var vm = SupervisorViewModel()
////// 
//////    var body: some View {
//////        TabView {
//////            SupervisorDashboardView(vm: vm)
//////                .environmentObject(authVM)
//////                .tabItem { Label("Dashboard", systemImage: "square.grid.2x2.fill") }
////// 
//////            SupervisorAssetListView(vm: vm)
//////                .tabItem { Label("Assets", systemImage: "mappin.and.ellipse") }
////// 
//////            WorkRequestReviewListView(vm: vm)
//////                .tabItem { Label("Requests", systemImage: "doc.text.fill") }
////// 
//////            SupervisorWorkOrderListView(vm: vm)
//////                .tabItem { Label("Orders", systemImage: "clipboard.fill") }
////// 
//////            NavigationStack {
//////                SupervisorMoreContentView(vm: vm)
//////            }
//////            .tabItem { Label("More", systemImage: "ellipsis.circle.fill") }
//////        }
//////    }
//////}
////// 
//////// MARK: - More Tab Content
//////struct SupervisorMoreContentView: View {
//////    @ObservedObject var vm: SupervisorViewModel
////// 
//////    var body: some View {
//////        List {
//////            Section("Company & Contract") {
//////                NavigationLink {
//////                    CompanyListView(vm: vm)
//////                } label: {
//////                    Label("Manage Companies", systemImage: "building.2.fill")
//////                }
//////                NavigationLink {
//////                    AllContractsListView(vm: vm)
//////                } label: {
//////                    Label("Manage Contracts", systemImage: "doc.text.fill")
//////                }
//////            }
////// 
//////            Section("Users") {
//////                NavigationLink {
//////                    CreateTechnicianView(vm: vm)
//////                } label: {
//////                    Label("Register Technician", systemImage: "person.badge.plus")
//////                }
//////                NavigationLink {
//////                    CreateTenantView(vm: vm)
//////                } label: {
//////                    Label("Register Tenant", systemImage: "person.crop.circle.badge.plus")
//////                }
//////            }
////// 
//////            Section("Management") {
//////                NavigationLink {
//////                    ChecklistListView(vm: vm)
//////                } label: {
//////                    Label("Checklists", systemImage: "checklist")
//////                }
//////                NavigationLink {
//////                    AssetCategoryListView(vm: vm)
//////                } label: {
//////                    Label("Asset Categories", systemImage: "folder.fill")
//////                }
//////                NavigationLink {
//////                    InventoryManagementView(vm: vm)
//////                } label: {
//////                    Label("Inventory", systemImage: "shippingbox.fill")
//////                }
//////                NavigationLink {
//////                    SparePartsReviewListView(vm: vm)
//////                } label: {
//////                    Label("Spare Parts Requests", systemImage: "gearshape.2.fill")
//////                }
//////            }
////// 
//////            Section("Reports") {
//////                NavigationLink {
//////                    KPIManagementView(vm: vm)
//////                } label: {
//////                    Label("KPI Management", systemImage: "chart.bar.fill")
//////                }
//////                NavigationLink {
//////                    ApprovalManagementView(vm: vm)
//////                } label: {
//////                    Label("Approval Management", systemImage: "checkmark.seal.fill")
//////                }
//////            }
//////        }
//////        .navigationTitle("More")
//////    }
//////}
////// 
//////// MARK: - Supervisor Work Order List (renamed to avoid conflict)
//////// The old "WorkOrderListView" name conflicted. This is now "SupervisorWorkOrderListView".
////// 
//////struct SupervisorWorkOrderListView: View {
//////    @ObservedObject var vm: SupervisorViewModel
//////    @State private var kpiConfigs: [KPIConfig] = []
//////    @State private var selectedOrderForPDF: WorkOrder?
//////    @State private var currentPage = 1
//////    private let pageSize = 10
////// 
//////    private var pagedOrders: [WorkOrder] {
//////        let start = (currentPage - 1) * pageSize
//////        let end = min(start + pageSize, vm.workOrders.count)
//////        guard start < vm.workOrders.count else { return [] }
//////        return Array(vm.workOrders[start..<end])
//////    }
////// 
//////    private var totalPages: Int {
//////        max(1, Int(ceil(Double(vm.workOrders.count) / Double(pageSize))))
//////    }
////// 
//////    var body: some View {
//////        NavigationStack {
//////            VStack(spacing: 0) {
//////                List {
//////                    if vm.workOrders.isEmpty && !vm.isLoading {
//////                        EmptyStateView(
//////                            icon: "clipboard",
//////                            title: "No work orders",
//////                            subtitle: "Create work orders from approved requests"
//////                        )
//////                    }
//////                    ForEach(pagedOrders) { order in
//////                        VStack(alignment: .leading, spacing: 8) {
//////                            HStack {
//////                                Text(order.orderNumber)
//////                                    .font(.subheadline.weight(.semibold))
//////                                Spacer()
//////                                StatusBadge.forOrderStatus(order.status)
//////                            }
//////                            Text(order.description)
//////                                .font(.caption)
//////                                .foregroundStyle(.secondary)
//////                                .lineLimit(2)
//////                            HStack {
//////                                Label(order.technicianName, systemImage: "person.fill")
//////                                    .font(.caption)
//////                                    .foregroundStyle(.secondary)
//////                                Spacer()
//////                                PriorityBadge(priority: order.priority)
//////                            }
////// 
//////                            // PDF button for completed orders
//////                            if order.status == .COMPLETED {
//////                                Button {
//////                                    selectedOrderForPDF = order
//////                                } label: {
//////                                    Label("Generate PDF", systemImage: "doc.richtext")
//////                                        .font(.caption.weight(.medium))
//////                                        .padding(.horizontal, 12)
//////                                        .padding(.vertical, 6)
//////                                        .background(Color.blue.opacity(0.1), in: Capsule())
//////                                        .foregroundStyle(.blue)
//////                                }
//////                                .buttonStyle(.plain)
//////                            }
//////                        }
//////                        .padding(.vertical, 4)
//////                    }
//////                }
////// 
//////                // Pagination
//////                PaginationView(currentPage: currentPage, totalPages: totalPages) { page in
//////                    currentPage = page
//////                }
//////            }
//////            .navigationTitle("Work Orders")
//////            .refreshable { await vm.loadWorkOrders() }
//////            .task {
//////                await vm.loadWorkOrders()
//////                kpiConfigs = await vm.loadKPIConfigs()
//////            }
//////            .sheet(item: $selectedOrderForPDF) { order in
////////                WorkOrderPDFPreviewView(order: order, kpiConfigs: kpiConfigs, vm: vm)
//////                WorkOrderPDFPreviewView(order: order, workRequest: nil, kpiConfigs: kpiConfigs, vm: vm)
//////            }
//////        }
//////    }
//////}
////// 
//////// MARK: - All Contracts List View
////// 
//////struct AllContractsListView: View {
//////    @ObservedObject var vm: SupervisorViewModel
//////    @State private var showForm = false
//////    @State private var editingContract: Contract?
//////    @State private var selectedCompanyId: String?
////// 
//////    var body: some View {
//////        VStack(spacing: 0) {
//////            Picker("Filter by Company", selection: $selectedCompanyId) {
//////                Text("All Contracts").tag(nil as String?)
//////                ForEach(vm.companies) { c in Text(c.companyName).tag(c.id as String?) }
//////            }
//////            .pickerStyle(.menu)
//////            .padding()
//////            .background(.regularMaterial)
////// 
//////            List {
//////                let filtered = selectedCompanyId == nil
//////                    ? vm.contracts
//////                    : vm.contracts.filter { $0.companyId == selectedCompanyId }
////// 
//////                if filtered.isEmpty {
//////                    EmptyStateView(icon: "doc.text", title: "No contracts", subtitle: "Tap + to create a contract")
//////                }
////// 
//////                ForEach(filtered) { contract in
//////                    VStack(alignment: .leading, spacing: 6) {
//////                        Text(contract.contractName).font(.headline)
//////                        Text("Company: \(contract.companyName)")
//////                            .font(.caption).foregroundStyle(.secondary)
//////                        HStack {
//////                            Text(contract.startDate.formatted(date: .abbreviated, time: .omitted))
//////                            Image(systemName: "arrow.right").font(.caption2)
//////                            Text(contract.endDate.formatted(date: .abbreviated, time: .omitted))
//////                        }
//////                        .font(.caption).foregroundStyle(.secondary)
//////                    }
//////                    .padding(.vertical, 4)
//////                    .swipeActions(edge: .trailing) {
//////                        Button(role: .destructive) {
//////                            Task { await vm.deleteContract(contract) }
//////                        } label: { Label("Delete", systemImage: "trash") }
////// 
//////                        Button {
//////                            editingContract = contract
//////                            showForm = true
//////                        } label: { Label("Edit", systemImage: "pencil") }
//////                            .tint(.orange)
//////                    }
//////                }
//////            }
//////        }
//////        .navigationTitle("All Contracts")
//////        .toolbar {
//////            ToolbarItem(placement: .primaryAction) {
//////                Button { editingContract = nil; showForm = true } label: { Image(systemName: "plus") }
//////            }
//////        }
//////        .sheet(isPresented: $showForm) {
//////            if let companyId = editingContract?.companyId,
//////               let company = vm.companies.first(where: { $0.id == companyId }) {
//////                ContractFormView(vm: vm, company: company, existing: editingContract)
//////            } else if let firstCompany = vm.companies.first {
//////                ContractFormView(vm: vm, company: firstCompany, existing: nil)
//////            }
//////        }
//////        .task { await vm.loadCompanies(); await vm.loadContracts() }
//////        .refreshable { await vm.loadContracts() }
//////    }
//////}
////
////
////import SwiftUI
////import FirebaseCore
////import FirebaseFirestore
////
////struct SupervisorTabView: View {
////    @EnvironmentObject var authVM: AuthViewModel
////    @StateObject private var vm = SupervisorViewModel()
////
////    init() {
////        let appearance = UITabBarAppearance()
////        appearance.configureWithOpaqueBackground()
////        appearance.backgroundColor = UIColor(AppTheme.bgTop)
////        appearance.stackedLayoutAppearance.normal.iconColor = UIColor.white.withAlphaComponent(0.5)
////        appearance.stackedLayoutAppearance.normal.titleTextAttributes = [.foregroundColor: UIColor.white.withAlphaComponent(0.5)]
////        appearance.stackedLayoutAppearance.selected.iconColor = UIColor(AppTheme.accent)
////        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [.foregroundColor: UIColor(AppTheme.accent)]
////        UITabBar.appearance().standardAppearance = appearance
////        UITabBar.appearance().scrollEdgeAppearance = appearance
////    }
////
////    var body: some View {
////        TabView {
////            SupervisorDashboardView(vm: vm)
////                .environmentObject(authVM)
////                .tabItem { Label("Dashboard", systemImage: "square.grid.2x2.fill") }
////
////            SupervisorAssetListView(vm: vm)
////                .tabItem { Label("Assets", systemImage: "mappin.and.ellipse") }
////
////            WorkRequestReviewListView(vm: vm)
////                .tabItem { Label("Requests", systemImage: "doc.text.fill") }
////
////            SupervisorWorkOrderListView(vm: vm)
////                .tabItem { Label("Orders", systemImage: "clipboard.fill") }
////
////            NavigationStack {
////                SupervisorMoreContentView(vm: vm)
////            }
////            .tabItem { Label("More", systemImage: "ellipsis.circle.fill") }
////        }
////        .tint(AppTheme.accent)
////    }
////}
////
////struct SupervisorMoreContentView: View {
////    @ObservedObject var vm: SupervisorViewModel
////
////    var body: some View {
////        ZStack {
////            AppBackground()
////            ScrollView {
////                VStack(spacing: 12) {
////                    moreSection(title: "Company & Contract", items: [
////                        (AnyView(CompanyListView(vm: vm)), "Manage Companies", "building.2.fill"),
////                        (AnyView(AllContractsListView(vm: vm)), "Manage Contracts", "doc.text.fill")
////                    ])
////                    moreSection(title: "Users", items: [
////                        (AnyView(CreateTechnicianView(vm: vm)), "Register Technician", "person.badge.plus"),
////                        (AnyView(CreateTenantView(vm: vm)), "Register Tenant", "person.crop.circle.badge.plus")
////                    ])
////                    moreSection(title: "Management", items: [
////                        (AnyView(ChecklistListView(vm: vm)), "Checklists", "checklist"),
////                        (AnyView(AssetCategoryListView(vm: vm)), "Asset Categories", "folder.fill"),
////                        (AnyView(InventoryManagementView(vm: vm)), "Inventory", "shippingbox.fill"),
////                        (AnyView(SparePartsReviewListView(vm: vm)), "Spare Parts Requests", "gearshape.2.fill")
////                    ])
////                    moreSection(title: "Reports", items: [
////                        (AnyView(KPIManagementView(vm: vm)), "KPI Management", "chart.bar.fill"),
////                        (AnyView(ApprovalManagementView(vm: vm)), "Approval Management", "checkmark.seal.fill")
////                    ])
////                }
////                .padding(16)
////            }
////        }
////        .navigationTitle("More")
////        .preferredColorScheme(.dark)
////        .toolbarBackground(AppTheme.bgTop, for: .navigationBar)
////        .toolbarBackground(.visible, for: .navigationBar)
////        .toolbarColorScheme(.dark, for: .navigationBar)
////    }
////
////    private func moreSection(title: String, items: [(AnyView, String, String)]) -> some View {
////        VStack(alignment: .leading, spacing: 10) {
////            Text(title.uppercased())
////                .font(.caption.weight(.bold))
////                .foregroundColor(AppTheme.textTertiary)
////                .tracking(0.5)
////                .padding(.horizontal, 4)
////
////            VStack(spacing: 0) {
////                ForEach(Array(items.enumerated()), id: \.offset) { idx, item in
////                    NavigationLink(destination: item.0) {
////                        HStack(spacing: 14) {
////                            ZStack {
////                                RoundedRectangle(cornerRadius: 8)
////                                    .fill(AppTheme.accentMuted)
////                                    .frame(width: 34, height: 34)
////                                Image(systemName: item.2)
////                                    .font(.caption.weight(.semibold))
////                                    .foregroundColor(AppTheme.accent)
////                            }
////                            Text(item.1)
////                                .font(.subheadline)
////                                .foregroundColor(.white)
////                            Spacer()
////                            Image(systemName: "chevron.right")
////                                .font(.caption.weight(.semibold))
////                                .foregroundColor(AppTheme.textTertiary)
////                        }
////                        .padding(14)
////                    }
////                    .buttonStyle(.plain)
////                    if idx < items.count - 1 {
////                        Divider().background(AppTheme.divider).padding(.leading, 62)
////                    }
////                }
////            }
////            .glassCard()
////        }
////    }
////}
////
////// MARK: - Supervisor Work Order List
////struct SupervisorWorkOrderListView: View {
////    @ObservedObject var vm: SupervisorViewModel
////    @State private var kpiConfigs: [KPIConfig] = []
////    @State private var selectedOrderForPDF: WorkOrder?
////    @State private var searchText = ""
////    @State private var currentPage = 1
////    private let pageSize = 5
////
////    private var filtered: [WorkOrder] {
////        if searchText.isEmpty { return vm.workOrders }
////        return vm.workOrders.filter {
////            $0.orderNumber.localizedCaseInsensitiveContains(searchText) ||
////            $0.technicianName.localizedCaseInsensitiveContains(searchText) ||
////            $0.assetName.localizedCaseInsensitiveContains(searchText)
////        }
////    }
////
////    private var paged: [WorkOrder] {
////        let s = (currentPage - 1) * pageSize
////        let e = min(s + pageSize, filtered.count)
////        guard s < filtered.count else { return [] }
////        return Array(filtered[s..<e])
////    }
////
////    private var totalPages: Int {
////        max(1, Int(ceil(Double(filtered.count) / Double(pageSize))))
////    }
////
////    var body: some View {
////        NavigationStack {
////            ZStack {
////                AppBackground()
////                VStack(spacing: 0) {
////                    VStack(spacing: 12) {
////                        ThemedSearchBar(text: $searchText, placeholder: "Search orders…")
////                        HStack {
////                            Text("\(filtered.count) order\(filtered.count == 1 ? "" : "s")")
////                                .font(.caption)
////                                .foregroundColor(AppTheme.textSecondary)
////                            Spacer()
////                        }
////                    }
////                    .padding(.horizontal, 16)
////                    .padding(.top, 12)
////                    .padding(.bottom, 8)
////
////                    if paged.isEmpty && !vm.isLoading {
////                        Spacer()
////                        DarkEmptyState(icon: "clipboard",
////                                       title: "No Work Orders",
////                                       subtitle: "Create work orders from approved requests")
////                        Spacer()
////                    } else {
////                        ScrollView {
////                            LazyVStack(spacing: 12) {
////                                ForEach(paged) { order in
////                                    workOrderCard(order)
////                                }
////                            }
////                            .padding(16)
////                        }
////                    }
////
////                    PaginationView(currentPage: currentPage, totalPages: totalPages) { page in
////                        currentPage = page
////                    }
////                    .background(AppTheme.bgTop)
////                }
////            }
////            .navigationTitle("Work Orders")
////            .preferredColorScheme(.dark)
////            .toolbarBackground(AppTheme.bgTop, for: .navigationBar)
////            .toolbarBackground(.visible, for: .navigationBar)
////            .toolbarColorScheme(.dark, for: .navigationBar)
////            .refreshable { await vm.loadWorkOrders() }
////            .task {
////                await vm.loadWorkOrders()
////                kpiConfigs = await vm.loadKPIConfigs()
////            }
////            .onChange(of: searchText) { _ in currentPage = 1 }
////            .sheet(item: $selectedOrderForPDF) { order in
////                WorkOrderPDFPreviewView(order: order, workRequest: nil, kpiConfigs: kpiConfigs, vm: vm)
////            }
////        }
////    }
////
////    private func workOrderCard(_ order: WorkOrder) -> some View {
////        VStack(alignment: .leading, spacing: 12) {
////            HStack {
////                HStack(spacing: 10) {
////                    ZStack {
////                        RoundedRectangle(cornerRadius: 8)
////                            .fill(AppTheme.accentMuted)
////                            .frame(width: 38, height: 38)
////                        Image(systemName: "clipboard.fill")
////                            .foregroundColor(AppTheme.accent)
////                            .font(.caption.weight(.bold))
////                    }
////                    VStack(alignment: .leading, spacing: 2) {
////                        Text(order.orderNumber)
////                            .font(.subheadline.weight(.bold))
////                            .foregroundColor(.white)
////                        Text(order.assetName)
////                            .font(.caption)
////                            .foregroundColor(AppTheme.textSecondary)
////                            .lineLimit(1)
////                    }
////                }
////                Spacer()
////                ThemedChip(text: order.status.rawValue.replacingOccurrences(of: "_", with: " "),
////                           color: Color.darkOrderStatusColor(order.status))
////            }
////
////            Text(order.description)
////                .font(.caption)
////                .foregroundColor(AppTheme.textSecondary)
////                .lineLimit(2)
////
////            Divider().background(AppTheme.divider)
////
////            HStack {
////                Label(order.technicianName, systemImage: "person.fill")
////                    .font(.caption)
////                    .foregroundColor(AppTheme.textSecondary)
////                Spacer()
////                ThemedChip(text: order.priority.rawValue,
////                           color: Color.darkPriorityColor(order.priority))
////            }
////
////            if order.status == .COMPLETED {
////                Button {
////                    selectedOrderForPDF = order
////                } label: {
////                    HStack(spacing: 6) {
////                        Image(systemName: "doc.richtext")
////                        Text("Generate PDF")
////                    }
////                    .font(.caption.weight(.semibold))
////                    .foregroundColor(AppTheme.accent)
////                    .padding(.horizontal, 12)
////                    .padding(.vertical, 8)
////                    .background(AppTheme.accentMuted, in: Capsule())
////                }
////                .buttonStyle(.plain)
////            }
////        }
////        .padding(16)
////        .glassCard()
////    }
////}
//

import SwiftUI
import FirebaseCore
import FirebaseFirestore

struct SupervisorTabView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @StateObject private var vm = SupervisorViewModel()

    init() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(AppTheme.surface)
        appearance.shadowColor = UIColor(AppTheme.border)
        appearance.stackedLayoutAppearance.normal.iconColor = UIColor(AppTheme.textTertiary)
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = [.foregroundColor: UIColor(AppTheme.textTertiary)]
        appearance.stackedLayoutAppearance.selected.iconColor = UIColor(AppTheme.primary)
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [.foregroundColor: UIColor(AppTheme.primary)]
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance

        let nav = UINavigationBarAppearance()
        nav.configureWithOpaqueBackground()
        nav.backgroundColor = UIColor(AppTheme.surface)
        nav.shadowColor = .clear
        nav.titleTextAttributes = [.foregroundColor: UIColor(AppTheme.textPrimary)]
        nav.largeTitleTextAttributes = [.foregroundColor: UIColor(AppTheme.textPrimary)]
        UINavigationBar.appearance().standardAppearance = nav
        UINavigationBar.appearance().scrollEdgeAppearance = nav
        UINavigationBar.appearance().compactAppearance = nav
    }

    var body: some View {
        TabView {
            SupervisorDashboardView(vm: vm)
                .environmentObject(authVM)
                .tabItem { Label("Dashboard", systemImage: "square.grid.2x2.fill") }

            SupervisorAssetListView(vm: vm)
                .tabItem { Label("Assets", systemImage: "mappin.and.ellipse") }

            WorkRequestReviewListView(vm: vm)
                .tabItem { Label("Requests", systemImage: "doc.text.fill") }

            SupervisorWorkOrderListView(vm: vm)
                .tabItem { Label("Orders", systemImage: "clipboard.fill") }

            NavigationStack {
                SupervisorMoreContentView(vm: vm)
            }
            .tabItem { Label("More", systemImage: "ellipsis.circle.fill") }
        }
        .tint(AppTheme.primary)
    }
}

// MARK: - More Tab
struct SupervisorMoreContentView: View {
    @ObservedObject var vm: SupervisorViewModel

    var body: some View {
        ZStack {
            AppBackground()
            ScrollView {
                VStack(spacing: 16) {
                    section(title: "Company & Contract", items: [
                        (AnyView(CompanyListView(vm: vm)), "Manage Companies", "building.2.fill", AppTheme.primary),
                        (AnyView(AllContractsListView(vm: vm)), "Manage Contracts", "doc.text.fill", AppTheme.info)
                    ])
                    section(title: "Users", items: [
                        (AnyView(CreateTechnicianView(vm: vm)), "Register Technician", "person.badge.plus", AppTheme.success),
                        (AnyView(CreateTenantView(vm: vm)), "Register Tenant", "person.crop.circle.badge.plus", AppTheme.purple)
                    ])
                    section(title: "Management", items: [
                        (AnyView(ChecklistListView(vm: vm)), "Checklists", "checklist", AppTheme.success),
                        (AnyView(AssetCategoryListView(vm: vm)), "Asset Categories", "folder.fill", AppTheme.warning),
                        (AnyView(InventoryManagementView(vm: vm)), "Inventory", "shippingbox.fill", AppTheme.info),
                        (AnyView(SparePartsReviewListView(vm: vm)), "Spare Parts Requests", "gearshape.2.fill", AppTheme.purple)
                    ])
                    section(title: "Reports", items: [
                        (AnyView(KPIManagementView(vm: vm)), "KPI Management", "chart.bar.fill", AppTheme.primary),
                        (AnyView(ApprovalManagementView(vm: vm)), "Approval Management", "checkmark.seal.fill", AppTheme.success)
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
                            }
                            Text(item.1)
                                .font(.subheadline.weight(.medium))
                                .foregroundColor(AppTheme.textPrimary)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(AppTheme.textTertiary)
                        }
                        .padding(14)
                    }
                    .buttonStyle(.plain)
                    if idx < items.count - 1 {
                        Divider().background(AppTheme.divider).padding(.leading, 66)
                    }
                }
            }
            .appCard()
        }
    }
}

// MARK: - Work Order List
struct SupervisorWorkOrderListView: View {
    @ObservedObject var vm: SupervisorViewModel
    @State private var kpiConfigs: [KPIConfig] = []
    @State private var selectedOrderForPDF: WorkOrder?
    @State private var searchText = ""
    @State private var currentPage = 1
    private let pageSize = 5

    private var filtered: [WorkOrder] {
        if searchText.isEmpty { return vm.workOrders }
        return vm.workOrders.filter {
            $0.orderNumber.localizedCaseInsensitiveContains(searchText) ||
            $0.technicianName.localizedCaseInsensitiveContains(searchText) ||
            $0.assetName.localizedCaseInsensitiveContains(searchText)
        }
    }
    private var paged: [WorkOrder] {
        let s = (currentPage - 1) * pageSize
        let e = min(s + pageSize, filtered.count)
        guard s < filtered.count else { return [] }
        return Array(filtered[s..<e])
    }
    private var totalPages: Int { max(1, Int(ceil(Double(filtered.count) / Double(pageSize)))) }

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()
                VStack(spacing: 0) {
                    VStack(spacing: 12) {
                        ThemedSearchBar(text: $searchText, placeholder: "Search orders…")
                        HStack {
                            Text("\(filtered.count) order\(filtered.count == 1 ? "" : "s")")
                                .font(.caption).foregroundColor(AppTheme.textSecondary)
                            Spacer()
                        }
                    }
                    .padding(.horizontal, 16).padding(.top, 12).padding(.bottom, 8)

                    if paged.isEmpty && !vm.isLoading {
                        Spacer()
                        AppEmptyState(icon: "clipboard",
                                      title: "No Work Orders",
                                      subtitle: "Create work orders from approved requests")
                        Spacer()
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 12) {
                                ForEach(paged) { order in workOrderCard(order) }
                            }
                            .padding(16)
                        }
                    }

                    PaginationView(currentPage: currentPage, totalPages: totalPages) { p in currentPage = p }
                }
            }
            .navigationTitle("Work Orders")
            .navAppearance()
            .refreshable { await vm.loadWorkOrders() }
            .task {
                await vm.loadWorkOrders()
                kpiConfigs = await vm.loadKPIConfigs()
            }
            .onChange(of: searchText) { _ in currentPage = 1 }
            .sheet(item: $selectedOrderForPDF) { order in
                WorkOrderPDFPreviewView(order: order, workRequest: nil, kpiConfigs: kpiConfigs, vm: vm)
            }
        }
    }

    private func workOrderCard(_ order: WorkOrder) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                HStack(spacing: 10) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.ordStatusSoft(order.status))
                            .frame(width: 40, height: 40)
                        Image(systemName: "clipboard.fill")
                            .foregroundColor(Color.ordStatusColor(order.status))
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(order.orderNumber)
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(AppTheme.textPrimary)
                        Text(order.assetName)
                            .font(.caption)
                            .foregroundColor(AppTheme.textSecondary)
                            .lineLimit(1)
                    }
                }
                Spacer()
                StatusBadge.forOrderStatus(order.status)
            }

            Text(order.description)
                .font(.caption)
                .foregroundColor(AppTheme.textSecondary)
                .lineLimit(2)

            Divider().background(AppTheme.divider)

            HStack {
                Label(order.technicianName, systemImage: "person.fill")
                    .font(.caption)
                    .foregroundColor(AppTheme.textSecondary)
                Spacer()
                PriorityBadge(priority: order.priority)
            }

            if order.status == .COMPLETED {
                Button {
                    selectedOrderForPDF = order
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "doc.richtext")
                        Text("Generate PDF")
                    }
                    .font(.caption.weight(.semibold))
                    .foregroundColor(AppTheme.primary)
                    .padding(.horizontal, 14).padding(.vertical, 8)
                    .background(AppTheme.primarySoft, in: Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(16)
        .appCard()
    }
}

