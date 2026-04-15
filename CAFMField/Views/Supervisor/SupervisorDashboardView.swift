//
//  SupervisorDashboardView.swift
//  CAFMField
//
//  Location: Views/Supervisor/SupervisorDashboardView.swift
//
//  FIXED: Uses SupervisorWorkOrderListView (renamed to avoid conflict)
//         Added FirebaseCore import
////
//
//import SwiftUI
//import FirebaseCore
//import FirebaseFirestore
//
//// MARK: - Supervisor Dashboard View
//struct SupervisorDashboardView: View {
//    @ObservedObject var vm: SupervisorViewModel
//    @EnvironmentObject var authVM: AuthViewModel
//
//    @State private var selectedCompanyId = ""
//    @State private var selectedContractId = ""
//    @State private var workRequestCount = 0
//    @State private var workOrderCount = 0
//    @State private var assetCount = 0
//    @State private var recentRequests: [WorkRequest] = []
//    @State private var showNotifications = false
//    @State private var animateCards = false
//
//    private var filteredContracts: [Contract] {
//        guard !selectedCompanyId.isEmpty else { return [] }
//        return vm.contracts.filter { $0.companyId == selectedCompanyId }
//    }
//
//    var body: some View {
//        NavigationStack {
//            ScrollView {
//                VStack(spacing: 20) {
//                    headerSection
//                    filterSection
//                    if !selectedContractId.isEmpty {
//                        statsSection
//                        recentRequestsSection
//                    }
//                    quickAccessSection
//                }
//                .padding(.bottom, 24)
//            }
//            .background(Color(.systemGroupedBackground))
//            .navigationTitle("Dashboard")
//            .navigationBarTitleDisplayMode(.large)
//            .toolbar {
//                ToolbarItem(placement: .navigationBarTrailing) {
//                    HStack(spacing: 12) {
//                        notificationButton
//                        ProfileAvatarButton().environmentObject(authVM)
//                    }
//                }
//            }
//            .sheet(isPresented: $showNotifications) {
//                SupervisorNotificationsView().environmentObject(authVM)
//            }
//            .task {
//                await vm.loadCompanies()
//                await vm.loadContracts()
//            }
//            .onChange(of: selectedCompanyId) { _ in
//                selectedContractId = ""
//                resetStats()
//            }
//            .onChange(of: selectedContractId) { _ in
//                guard !selectedContractId.isEmpty else { return }
//                Task { await loadContractData() }
//            }
//        }
//    }
//
//    // MARK: - Header
//    private var headerSection: some View {
//        HStack(spacing: 14) {
//            VStack(alignment: .leading, spacing: 4) {
//                Text("Welcome back")
//                    .font(.subheadline)
//                    .foregroundStyle(.secondary)
//                Text(authVM.currentUser?.fullName ?? "Supervisor")
//                    .font(.title2.bold())
//            }
//            Spacer()
//        }
//        .padding(.horizontal, 16)
//        .padding(.top, 4)
//    }
//
//    private var notificationButton: some View {
//        Button { showNotifications = true } label: {
//            Image(systemName: "bell.fill")
//                .font(.body)
//                .foregroundStyle(.primary)
//        }
//    }
//
//    // MARK: - Filter Section
//    private var filterSection: some View {
//        VStack(spacing: 10) {
//            HStack(spacing: 10) {
//                Image(systemName: "building.2.fill")
//                    .font(.subheadline).foregroundStyle(.blue).frame(width: 28)
//                Menu {
//                    Button("Select company…") { selectedCompanyId = "" }
//                    Divider()
//                    ForEach(vm.companies) { c in
//                        Button {
//                            selectedCompanyId = c.id ?? ""
//                        } label: {
//                            HStack {
//                                Text(c.companyName)
//                                if selectedCompanyId == c.id { Image(systemName: "checkmark") }
//                            }
//                        }
//                    }
//                } label: {
//                    HStack {
//                        Text(vm.companies.first(where: { $0.id == selectedCompanyId })?.companyName ?? "Select company…")
//                            .foregroundStyle(selectedCompanyId.isEmpty ? .secondary : .primary)
//                            .lineLimit(1)
//                        Spacer()
//                        Image(systemName: "chevron.up.chevron.down")
//                            .font(.caption).foregroundStyle(.tertiary)
//                    }
//                    .padding(.horizontal, 12).padding(.vertical, 10)
//                    .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 10))
//                }
//            }
//
//            HStack(spacing: 10) {
//                Image(systemName: "doc.text.fill")
//                    .font(.subheadline).foregroundStyle(.orange).frame(width: 28)
//                Menu {
//                    Button("Select contract…") { selectedContractId = "" }
//                    Divider()
//                    ForEach(filteredContracts) { c in
//                        Button {
//                            selectedContractId = c.id ?? ""
//                        } label: {
//                            HStack {
//                                Text(c.contractName)
//                                if selectedContractId == c.id { Image(systemName: "checkmark") }
//                            }
//                        }
//                    }
//                } label: {
//                    HStack {
//                        Text(filteredContracts.first(where: { $0.id == selectedContractId })?.contractName ?? "Select contract…")
//                            .foregroundStyle(selectedContractId.isEmpty ? .secondary : .primary)
//                            .lineLimit(1)
//                        Spacer()
//                        Image(systemName: "chevron.up.chevron.down")
//                            .font(.caption).foregroundStyle(.tertiary)
//                    }
//                    .padding(.horizontal, 12).padding(.vertical, 10)
//                    .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 10))
//                }
//                .disabled(selectedCompanyId.isEmpty)
//                .opacity(selectedCompanyId.isEmpty ? 0.5 : 1)
//            }
//        }
//        .padding(.horizontal, 16)
//    }
//
//    // MARK: - Stats Cards
//    private var statsSection: some View {
//        HStack(spacing: 12) {
//            DashboardStatCard(title: "Work Orders", value: workOrderCount, icon: "clipboard.fill", color: .blue, animate: animateCards)
//            DashboardStatCard(title: "Work Requests", value: workRequestCount, icon: "doc.text.fill", color: .orange, animate: animateCards)
//            DashboardStatCard(title: "Assets", value: assetCount, icon: "mappin.circle.fill", color: .green, animate: animateCards)
//        }
//        .padding(.horizontal, 16)
//    }
//
//    // MARK: - Recent Work Requests
//    private var recentRequestsSection: some View {
//        VStack(alignment: .leading, spacing: 12) {
//            Text("Recent Work Requests")
//                .font(.headline)
//                .padding(.horizontal, 16)
//
//            if recentRequests.isEmpty {
//                HStack {
//                    Spacer()
//                    VStack(spacing: 8) {
//                        Image(systemName: "doc.text").font(.title2).foregroundStyle(.tertiary)
//                        Text("No work requests yet").font(.subheadline).foregroundStyle(.secondary)
//                    }
//                    .padding(.vertical, 24)
//                    Spacer()
//                }
//                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
//                .padding(.horizontal, 16)
//            } else {
//                VStack(spacing: 0) {
//                    // Table header
//                    HStack {
//                        Text("Request ID").frame(maxWidth: .infinity, alignment: .leading)
//                        Text("Status").frame(width: 90, alignment: .center)
//                        Image(systemName: "chevron.right").opacity(0).frame(width: 24)
//                    }
//                    .font(.caption.weight(.semibold))
//                    .foregroundStyle(.secondary)
//                    .padding(.horizontal, 14)
//                    .padding(.vertical, 10)
//                    .background(Color(.tertiarySystemFill))
//
//                    ForEach(Array(recentRequests.enumerated()), id: \.element.id) { index, request in
//                        NavigationLink {
//                            WorkRequestReviewDetailView(vm: vm, request: request)
//                        } label: {
//                            HStack {
//                                VStack(alignment: .leading, spacing: 2) {
//                                    Text(request.requestNumber).font(.subheadline.weight(.medium)).foregroundStyle(.primary)
//                                    Text(request.tenantName).font(.caption).foregroundStyle(.secondary).lineLimit(1)
//                                }
//                                .frame(maxWidth: .infinity, alignment: .leading)
//                                dashboardStatusBadge(request.status).frame(width: 90)
//                                Image(systemName: "chevron.right").font(.caption.weight(.semibold)).foregroundStyle(.tertiary).frame(width: 24)
//                            }
//                            .padding(.horizontal, 14)
//                            .padding(.vertical, 12)
//                        }
//                        if index < recentRequests.count - 1 { Divider().padding(.leading, 14) }
//                    }
//
//                    Divider()
//                    NavigationLink {
//                        WorkRequestReviewListView(vm: vm)
//                    } label: {
//                        HStack {
//                            Spacer()
//                            Text("See more").font(.subheadline.weight(.medium)).foregroundStyle(.blue)
//                            Image(systemName: "arrow.right").font(.caption).foregroundStyle(.blue)
//                            Spacer()
//                        }
//                        .padding(.vertical, 12)
//                    }
//                }
//                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
//                .padding(.horizontal, 16)
//            }
//        }
//    }
//
//    // MARK: - Quick Access Cards
//    private var quickAccessSection: some View {
//        VStack(alignment: .leading, spacing: 12) {
//            Text("Quick Access").font(.headline).padding(.horizontal, 16)
//
//            LazyVGrid(columns: [
//                GridItem(.flexible(), spacing: 10),
//                GridItem(.flexible(), spacing: 10)
//            ], spacing: 10) {
//                NavigationLink { AssetManagementHubView(vm: vm) } label: {
//                    SupervisorQuickCard(title: "Asset\nManagement", icon: "mappin.circle.fill", color: .blue)
//                }
//                NavigationLink { WorkRequestReviewListView(vm: vm) } label: {
//                    SupervisorQuickCard(title: "Work Request\nManagement", icon: "doc.text.fill", color: .orange)
//                }
//                NavigationLink { SupervisorWorkOrderListView(vm: vm) } label: {
//                    SupervisorQuickCard(title: "Work Order\nManagement", icon: "clipboard.fill", color: .purple)
//                }
//                NavigationLink { ApprovalManagementView(vm: vm) } label: {
//                    SupervisorQuickCard(title: "Approval\nManagement", icon: "checkmark.seal.fill", color: .green)
//                }
//                NavigationLink { InventoryManagementView(vm: vm) } label: {
//                    SupervisorQuickCard(title: "Inventory\nManagement", icon: "shippingbox.fill", color: .teal)
//                }
//                NavigationLink { KPIManagementView(vm: vm) } label: {
//                    SupervisorQuickCard(title: "KPI\nManagement", icon: "chart.bar.fill", color: .indigo)
//                }
//                NavigationLink { SupervisorMoreContentView(vm: vm) } label: {
//                    SupervisorQuickCard(title: "More", icon: "ellipsis.circle.fill", color: .gray)
//                }
//            }
//            .padding(.horizontal, 16)
//        }
//    }
//
//    // MARK: - Helpers
//    private func loadContractData() async {
//        animateCards = false
//        let stats = await vm.loadContractStats(contractId: selectedContractId)
//        workRequestCount = stats.workRequests
//        workOrderCount = stats.workOrders
//        assetCount = stats.assets
//        recentRequests = await vm.loadRecentWorkRequests(contractId: selectedContractId)
//        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) { animateCards = true }
//    }
//
//    private func resetStats() {
//        workRequestCount = 0; workOrderCount = 0; assetCount = 0
//        recentRequests = []; animateCards = false
//    }
//
//    private func dashboardStatusBadge(_ status: RequestStatus) -> some View {
//        Text(status.rawValue.capitalized)
//            .font(.caption2.weight(.bold))
//            .padding(.horizontal, 8).padding(.vertical, 4)
//            .background(Color.requestStatusColor(status).opacity(0.12), in: Capsule())
//            .foregroundStyle(Color.requestStatusColor(status))
//    }
//}
//
//// MARK: - Dashboard Stat Card
//struct DashboardStatCard: View {
//    let title: String; let value: Int; let icon: String; let color: Color; var animate: Bool = false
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
//struct SupervisorQuickCard: View {
//    let title: String; let icon: String; let color: Color
//    var body: some View {
//        HStack(spacing: 12) {
//            ZStack {
//                RoundedRectangle(cornerRadius: 10).fill(color.opacity(0.12)).frame(width: 40, height: 40)
//                Image(systemName: icon).font(.body.weight(.semibold)).foregroundStyle(color)
//            }
//            Text(title).font(.subheadline.weight(.medium)).foregroundStyle(.primary).multilineTextAlignment(.leading).lineLimit(2)
//            Spacer()
//            Image(systemName: "chevron.right").font(.caption.weight(.semibold)).foregroundStyle(.tertiary)
//        }
//        .padding(14)
//        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
//    }
//}


// Replace the entire SupervisorDashboardView.swift with this fixed version
//
//  SupervisorDashboardView.swift
//  CAFMField
//
//  FIXED: Recent work requests now display correctly
//

import SwiftUI
import FirebaseCore
import FirebaseFirestore

// MARK: - Supervisor Dashboard View
struct SupervisorDashboardView: View {
    @ObservedObject var vm: SupervisorViewModel
    @EnvironmentObject var authVM: AuthViewModel

    @State private var selectedCompanyId = ""
    @State private var selectedContractId = ""
    @State private var workRequestCount = 0
    @State private var workOrderCount = 0
    @State private var assetCount = 0
    @State private var recentRequests: [WorkRequest] = []
    @State private var showNotifications = false
    @State private var animateCards = false
    @State private var isLoadingRecent = false  // Add loading state

    private var filteredContracts: [Contract] {
        guard !selectedCompanyId.isEmpty else { return [] }
        return vm.contracts.filter { $0.companyId == selectedCompanyId }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    headerSection
                    filterSection
                    if !selectedContractId.isEmpty {
                        statsSection
                        recentRequestsSection
                    }
                    quickAccessSection
                }
                .padding(.bottom, 24)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Dashboard")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack(spacing: 12) {
                        notificationButton
                        ProfileAvatarButton().environmentObject(authVM)
                    }
                }
            }
            .sheet(isPresented: $showNotifications) {
                SupervisorNotificationsView().environmentObject(authVM)
            }
            .task {
                await vm.loadCompanies()
                await vm.loadContracts()
            }
            .onChange(of: selectedCompanyId) { _ in
                selectedContractId = ""
                resetStats()
            }
            .onChange(of: selectedContractId) { newValue in
                guard !newValue.isEmpty else { return }
                Task { await loadContractData() }
            }
        }
    }

    // MARK: - Header
    private var headerSection: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Welcome back")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text(authVM.currentUser?.fullName ?? "Supervisor")
                    .font(.title2.bold())
            }
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.top, 4)
    }

    private var notificationButton: some View {
        Button { showNotifications = true } label: {
            Image(systemName: "bell.fill")
                .font(.body)
                .foregroundStyle(.primary)
        }
    }

    // MARK: - Filter Section
    private var filterSection: some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                Image(systemName: "building.2.fill")
                    .font(.subheadline).foregroundStyle(.blue).frame(width: 28)
                Menu {
                    Button("Select company…") { selectedCompanyId = "" }
                    Divider()
                    ForEach(vm.companies) { c in
                        Button {
                            selectedCompanyId = c.id ?? ""
                        } label: {
                            HStack {
                                Text(c.companyName)
                                if selectedCompanyId == c.id { Image(systemName: "checkmark") }
                            }
                        }
                    }
                } label: {
                    HStack {
                        Text(vm.companies.first(where: { $0.id == selectedCompanyId })?.companyName ?? "Select company…")
                            .foregroundStyle(selectedCompanyId.isEmpty ? .secondary : .primary)
                            .lineLimit(1)
                        Spacer()
                        Image(systemName: "chevron.up.chevron.down")
                            .font(.caption).foregroundStyle(.tertiary)
                    }
                    .padding(.horizontal, 12).padding(.vertical, 10)
                    .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 10))
                }
            }

            HStack(spacing: 10) {
                Image(systemName: "doc.text.fill")
                    .font(.subheadline).foregroundStyle(.orange).frame(width: 28)
                Menu {
                    Button("Select contract…") { selectedContractId = "" }
                    Divider()
                    ForEach(filteredContracts) { c in
                        Button {
                            selectedContractId = c.id ?? ""
                        } label: {
                            HStack {
                                Text(c.contractName)
                                if selectedContractId == c.id { Image(systemName: "checkmark") }
                            }
                        }
                    }
                } label: {
                    HStack {
                        Text(filteredContracts.first(where: { $0.id == selectedContractId })?.contractName ?? "Select contract…")
                            .foregroundStyle(selectedContractId.isEmpty ? .secondary : .primary)
                            .lineLimit(1)
                        Spacer()
                        Image(systemName: "chevron.up.chevron.down")
                            .font(.caption).foregroundStyle(.tertiary)
                    }
                    .padding(.horizontal, 12).padding(.vertical, 10)
                    .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 10))
                }
                .disabled(selectedCompanyId.isEmpty)
                .opacity(selectedCompanyId.isEmpty ? 0.5 : 1)
            }
        }
        .padding(.horizontal, 16)
    }

    // MARK: - Stats Cards
    private var statsSection: some View {
        HStack(spacing: 12) {
            DashboardStatCard(title: "Work Orders", value: workOrderCount, icon: "clipboard.fill", color: .blue, animate: animateCards)
            DashboardStatCard(title: "Work Requests", value: workRequestCount, icon: "doc.text.fill", color: .orange, animate: animateCards)
            DashboardStatCard(title: "Assets", value: assetCount, icon: "mappin.circle.fill", color: .green, animate: animateCards)
        }
        .padding(.horizontal, 16)
    }

    // MARK: - Recent Work Requests (FIXED)
    private var recentRequestsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Recent Work Requests")
                    .font(.headline)
                
                if isLoadingRecent {
                    Spacer()
                    ProgressView()
                        .scaleEffect(0.8)
                }
            }
            .padding(.horizontal, 16)

            if isLoadingRecent {
                // Loading state
                HStack {
                    Spacer()
                    VStack(spacing: 8) {
                        ProgressView()
                        Text("Loading requests...")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 24)
                    Spacer()
                }
                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
                .padding(.horizontal, 16)
            } else if recentRequests.isEmpty {
                // Empty state with helpful message
                HStack {
                    Spacer()
                    VStack(spacing: 8) {
                        Image(systemName: "doc.text")
                            .font(.title2)
                            .foregroundStyle(.tertiary)
                        Text("No work requests yet")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Text("Requests from tenants will appear here")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                    }
                    .padding(.vertical, 24)
                    Spacer()
                }
                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
                .padding(.horizontal, 16)
            } else {
                // Display requests
                VStack(spacing: 0) {
                    // Table header
                    HStack {
                        Text("Request ID")
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Text("Status")
                            .frame(width: 90, alignment: .center)
                        Image(systemName: "chevron.right")
                            .opacity(0)
                            .frame(width: 24)
                    }
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(Color(.tertiarySystemFill))

                    ForEach(Array(recentRequests.enumerated()), id: \.element.id) { index, request in
                        NavigationLink {
                            WorkRequestReviewDetailView(vm: vm, request: request)
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(request.requestNumber)
                                        .font(.subheadline.weight(.medium))
                                        .foregroundStyle(.primary)
                                    Text(request.tenantName)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(1)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                
                                dashboardStatusBadge(request.status)
                                    .frame(width: 90)
                                
                                Image(systemName: "chevron.right")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(.tertiary)
                                    .frame(width: 24)
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 12)
                        }
                        
                        if index < recentRequests.count - 1 {
                            Divider().padding(.leading, 14)
                        }
                    }

                    // See more button only if there are more than 5 requests
                    if recentRequests.count >= 5 {
                        Divider()
                        NavigationLink {
                            WorkRequestReviewListView(vm: vm)
                        } label: {
                            HStack {
                                Spacer()
                                Text("See all work requests")
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(.blue)
                                Image(systemName: "arrow.right")
                                    .font(.caption)
                                    .foregroundStyle(.blue)
                                Spacer()
                            }
                            .padding(.vertical, 12)
                        }
                    }
                }
                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
                .padding(.horizontal, 16)
            }
        }
    }

    // MARK: - Quick Access Cards
    private var quickAccessSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quick Access").font(.headline).padding(.horizontal, 16)

            LazyVGrid(columns: [
                GridItem(.flexible(), spacing: 10),
                GridItem(.flexible(), spacing: 10)
            ], spacing: 10) {
                NavigationLink { AssetManagementHubView(vm: vm) } label: {
                    SupervisorQuickCard(title: "Asset\nManagement", icon: "mappin.circle.fill", color: .blue)
                }
                NavigationLink { WorkRequestReviewListView(vm: vm) } label: {
                    SupervisorQuickCard(title: "Work Request\nManagement", icon: "doc.text.fill", color: .orange)
                }
                NavigationLink { SupervisorWorkOrderListView(vm: vm) } label: {
                    SupervisorQuickCard(title: "Work Order\nManagement", icon: "clipboard.fill", color: .purple)
                }
                NavigationLink { ApprovalManagementView(vm: vm) } label: {
                    SupervisorQuickCard(title: "Approval\nManagement", icon: "checkmark.seal.fill", color: .green)
                }
                NavigationLink { InventoryManagementView(vm: vm) } label: {
                    SupervisorQuickCard(title: "Inventory\nManagement", icon: "shippingbox.fill", color: .teal)
                }
                NavigationLink { KPIManagementView(vm: vm) } label: {
                    SupervisorQuickCard(title: "KPI\nManagement", icon: "chart.bar.fill", color: .indigo)
                }
                NavigationLink { SupervisorMoreContentView(vm: vm) } label: {
                    SupervisorQuickCard(title: "More", icon: "ellipsis.circle.fill", color: .gray)
                }
            }
            .padding(.horizontal, 16)
        }
    }

    // MARK: - Helpers
    private func loadContractData() async {
        animateCards = false
        isLoadingRecent = true
        
        print("📊 Loading contract data for ID: \(selectedContractId)")
        
        let stats = await vm.loadContractStats(contractId: selectedContractId)
        workRequestCount = stats.workRequests
        workOrderCount = stats.workOrders
        assetCount = stats.assets
        
        print("📊 Stats loaded - Work Requests: \(workRequestCount), Work Orders: \(workOrderCount), Assets: \(assetCount)")
        
        recentRequests = await vm.loadRecentWorkRequests(contractId: selectedContractId)
        print("📋 Recent requests loaded: \(recentRequests.count)")
        
        isLoadingRecent = false
        
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            animateCards = true
        }
    }

    private func resetStats() {
        workRequestCount = 0
        workOrderCount = 0
        assetCount = 0
        recentRequests = []
        animateCards = false
        isLoadingRecent = false
    }

    private func dashboardStatusBadge(_ status: RequestStatus) -> some View {
        Text(status.rawValue.capitalized)
            .font(.caption2.weight(.bold))
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Color.requestStatusColor(status).opacity(0.12), in: Capsule())
            .foregroundStyle(Color.requestStatusColor(status))
    }
}

// MARK: - Dashboard Stat Card
struct DashboardStatCard: View {
    let title: String
    let value: Int
    let icon: String
    let color: Color
    var animate: Bool = false
    
    var body: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.1))
                    .frame(width: 40, height: 40)
                Image(systemName: icon)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(color)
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
struct SupervisorQuickCard: View {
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
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
    }
}
