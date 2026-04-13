
import SwiftUI
import FirebaseCore
import FirebaseFirestore
 
// MARK: - Supervisor Tab View
struct SupervisorTabView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @StateObject private var vm = SupervisorViewModel()
 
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
    }
}
 
// MARK: - More Tab Content
struct SupervisorMoreContentView: View {
    @ObservedObject var vm: SupervisorViewModel
 
    var body: some View {
        List {
            Section("Company & Contract") {
                NavigationLink {
                    CompanyListView(vm: vm)
                } label: {
                    Label("Manage Companies", systemImage: "building.2.fill")
                }
                NavigationLink {
                    AllContractsListView(vm: vm)
                } label: {
                    Label("Manage Contracts", systemImage: "doc.text.fill")
                }
            }
 
            Section("Users") {
                NavigationLink {
                    CreateTechnicianView(vm: vm)
                } label: {
                    Label("Register Technician", systemImage: "person.badge.plus")
                }
                NavigationLink {
                    CreateTenantView(vm: vm)
                } label: {
                    Label("Register Tenant", systemImage: "person.crop.circle.badge.plus")
                }
            }
 
            Section("Management") {
                NavigationLink {
                    ChecklistListView(vm: vm)
                } label: {
                    Label("Checklists", systemImage: "checklist")
                }
                NavigationLink {
                    AssetCategoryListView(vm: vm)
                } label: {
                    Label("Asset Categories", systemImage: "folder.fill")
                }
                NavigationLink {
                    InventoryManagementView(vm: vm)
                } label: {
                    Label("Inventory", systemImage: "shippingbox.fill")
                }
                NavigationLink {
                    SparePartsReviewListView(vm: vm)
                } label: {
                    Label("Spare Parts Requests", systemImage: "gearshape.2.fill")
                }
            }
 
            Section("Reports") {
                NavigationLink {
                    KPIManagementView(vm: vm)
                } label: {
                    Label("KPI Management", systemImage: "chart.bar.fill")
                }
                NavigationLink {
                    ApprovalManagementView(vm: vm)
                } label: {
                    Label("Approval Management", systemImage: "checkmark.seal.fill")
                }
            }
        }
        .navigationTitle("More")
    }
}
 
// MARK: - Supervisor Work Order List (renamed to avoid conflict)
// The old "WorkOrderListView" name conflicted. This is now "SupervisorWorkOrderListView".
 
struct SupervisorWorkOrderListView: View {
    @ObservedObject var vm: SupervisorViewModel
    @State private var kpiConfigs: [KPIConfig] = []
    @State private var selectedOrderForPDF: WorkOrder?
    @State private var currentPage = 1
    private let pageSize = 10
 
    private var pagedOrders: [WorkOrder] {
        let start = (currentPage - 1) * pageSize
        let end = min(start + pageSize, vm.workOrders.count)
        guard start < vm.workOrders.count else { return [] }
        return Array(vm.workOrders[start..<end])
    }
 
    private var totalPages: Int {
        max(1, Int(ceil(Double(vm.workOrders.count) / Double(pageSize))))
    }
 
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                List {
                    if vm.workOrders.isEmpty && !vm.isLoading {
                        EmptyStateView(
                            icon: "clipboard",
                            title: "No work orders",
                            subtitle: "Create work orders from approved requests"
                        )
                    }
                    ForEach(pagedOrders) { order in
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text(order.orderNumber)
                                    .font(.subheadline.weight(.semibold))
                                Spacer()
                                StatusBadge.forOrderStatus(order.status)
                            }
                            Text(order.description)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .lineLimit(2)
                            HStack {
                                Label(order.technicianName, systemImage: "person.fill")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                Spacer()
                                PriorityBadge(priority: order.priority)
                            }
 
                            // PDF button for completed orders
                            if order.status == .COMPLETED {
                                Button {
                                    selectedOrderForPDF = order
                                } label: {
                                    Label("Generate PDF", systemImage: "doc.richtext")
                                        .font(.caption.weight(.medium))
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(Color.blue.opacity(0.1), in: Capsule())
                                        .foregroundStyle(.blue)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
 
                // Pagination
                PaginationView(currentPage: currentPage, totalPages: totalPages) { page in
                    currentPage = page
                }
            }
            .navigationTitle("Work Orders")
            .refreshable { await vm.loadWorkOrders() }
            .task {
                await vm.loadWorkOrders()
                kpiConfigs = await vm.loadKPIConfigs()
            }
            .sheet(item: $selectedOrderForPDF) { order in
//                WorkOrderPDFPreviewView(order: order, kpiConfigs: kpiConfigs, vm: vm)
                WorkOrderPDFPreviewView(order: order, workRequest: nil, kpiConfigs: kpiConfigs, vm: vm)
            }
        }
    }
}
 
// MARK: - All Contracts List View
 
struct AllContractsListView: View {
    @ObservedObject var vm: SupervisorViewModel
    @State private var showForm = false
    @State private var editingContract: Contract?
    @State private var selectedCompanyId: String?
 
    var body: some View {
        VStack(spacing: 0) {
            Picker("Filter by Company", selection: $selectedCompanyId) {
                Text("All Contracts").tag(nil as String?)
                ForEach(vm.companies) { c in Text(c.companyName).tag(c.id as String?) }
            }
            .pickerStyle(.menu)
            .padding()
            .background(.regularMaterial)
 
            List {
                let filtered = selectedCompanyId == nil
                    ? vm.contracts
                    : vm.contracts.filter { $0.companyId == selectedCompanyId }
 
                if filtered.isEmpty {
                    EmptyStateView(icon: "doc.text", title: "No contracts", subtitle: "Tap + to create a contract")
                }
 
                ForEach(filtered) { contract in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(contract.contractName).font(.headline)
                        Text("Company: \(contract.companyName)")
                            .font(.caption).foregroundStyle(.secondary)
                        HStack {
                            Text(contract.startDate.formatted(date: .abbreviated, time: .omitted))
                            Image(systemName: "arrow.right").font(.caption2)
                            Text(contract.endDate.formatted(date: .abbreviated, time: .omitted))
                        }
                        .font(.caption).foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 4)
                    .swipeActions(edge: .trailing) {
                        Button(role: .destructive) {
                            Task { await vm.deleteContract(contract) }
                        } label: { Label("Delete", systemImage: "trash") }
 
                        Button {
                            editingContract = contract
                            showForm = true
                        } label: { Label("Edit", systemImage: "pencil") }
                            .tint(.orange)
                    }
                }
            }
        }
        .navigationTitle("All Contracts")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button { editingContract = nil; showForm = true } label: { Image(systemName: "plus") }
            }
        }
        .sheet(isPresented: $showForm) {
            if let companyId = editingContract?.companyId,
               let company = vm.companies.first(where: { $0.id == companyId }) {
                ContractFormView(vm: vm, company: company, existing: editingContract)
            } else if let firstCompany = vm.companies.first {
                ContractFormView(vm: vm, company: firstCompany, existing: nil)
            }
        }
        .task { await vm.loadCompanies(); await vm.loadContracts() }
        .refreshable { await vm.loadContracts() }
    }
}
