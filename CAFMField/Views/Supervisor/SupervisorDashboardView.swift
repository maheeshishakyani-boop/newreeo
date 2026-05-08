//
//
//import SwiftUI
//import FirebaseCore
//import FirebaseFirestore
//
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
//    @State private var isLoadingRecent = false
//
//    private var filteredContracts: [Contract] {
//        guard !selectedCompanyId.isEmpty else { return [] }
//        return vm.contracts.filter { $0.companyId == selectedCompanyId }
//    }
//
//    var body: some View {
//        NavigationStack {
//            ScrollView {
//                VStack(spacing: 24) {
//                    // Welcome section inside scrollable content
//                    welcomeSection
//                    
//                    if !selectedContractId.isEmpty {
//                        statsSection
//                        recentRequestsSection
//                    }
//                    quickAccessSection
//                }
//                .padding(.bottom, 32)
//            }
//            .background(AppTheme.background)
//            .navigationTitle("Dashboard")
//            .navigationBarTitleDisplayMode(.inline) // Changed from .large to .inline
//            .navAppearance()
//            .toolbar {
//                ToolbarItem(placement: .navigationBarLeading) {
//                    // Empty to keep title centered or left aligned
//                }
//                ToolbarItem(placement: .navigationBarTrailing) {
//                    HStack(spacing: 14) {
//                        Button { showNotifications = true } label: {
//                            ZStack {
//                                Circle()
//                                    .fill(AppTheme.primarySoft)
//                                    .frame(width: 36, height: 36)
//                                Image(systemName: "bell.fill")
//                                    .foregroundColor(AppTheme.primary)
//                                    .font(.callout)
//                            }
//                        }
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
//            .onChange(of: selectedContractId) { newValue in
//                guard !newValue.isEmpty else { return }
//                Task { await loadContractData() }
//            }
//        }
//    }
//    
//    // MARK: - Welcome Section (moved from filter section)
//    private var welcomeSection: some View {
//        VStack(spacing: 16) {
//            HStack {
//                VStack(alignment: .leading, spacing: 4) {
//                    Text("Welcome back,")
//                        .font(.subheadline)
//                        .foregroundColor(AppTheme.textSecondary)
//                    Text(authVM.currentUser?.fullName ?? "Supervisor")
//                        .font(.title2.bold())
//                        .foregroundColor(AppTheme.textPrimary)
//                }
//                Spacer()
//            }
//            .padding(.horizontal, 16)
//            .padding(.top, 8)
//            
//            // Filter menus
//            VStack(spacing: 12) {
//                filterMenu(
//                    icon: "building.2.fill",
//                    placeholder: "Select company…",
//                    selection: $selectedCompanyId,
//                    items: vm.companies.map { ($0.id ?? "", $0.companyName) }
//                )
//                filterMenu(
//                    icon: "doc.text.fill",
//                    placeholder: "Select contract…",
//                    selection: $selectedContractId,
//                    items: filteredContracts.map { ($0.id ?? "", $0.contractName) }
//                )
//                .disabled(selectedCompanyId.isEmpty)
//                .opacity(selectedCompanyId.isEmpty ? 0.5 : 1)
//            }
//            .padding(.horizontal, 16)
//        }
//    }
//
//    private func filterMenu(icon: String, placeholder: String, selection: Binding<String>, items: [(String, String)]) -> some View {
//        Menu {
//            Button(placeholder) { selection.wrappedValue = "" }
//            Divider()
//            ForEach(items, id: \.0) { id, name in
//                Button { selection.wrappedValue = id } label: {
//                    HStack {
//                        Text(name)
//                        if selection.wrappedValue == id { Image(systemName: "checkmark") }
//                    }
//                }
//            }
//        } label: {
//            HStack(spacing: 12) {
//                Image(systemName: icon).foregroundColor(AppTheme.primary).frame(width: 22)
//                Text(items.first(where: { $0.0 == selection.wrappedValue })?.1 ?? placeholder)
//                    .foregroundColor(selection.wrappedValue.isEmpty ? AppTheme.textTertiary : AppTheme.textPrimary)
//                    .lineLimit(1)
//                Spacer()
//                Image(systemName: "chevron.up.chevron.down").font(.caption).foregroundColor(AppTheme.textTertiary)
//            }
//            .padding(14)
//            .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: AppTheme.fieldRadius))
//            .overlay(RoundedRectangle(cornerRadius: AppTheme.fieldRadius).stroke(AppTheme.border, lineWidth: 1))
//        }
//    }
//
//    // MARK: - Stats
//    private var statsSection: some View {
//        HStack(spacing: 12) {
//            DashStat(title: "Orders",   value: workOrderCount,   icon: "clipboard.fill",      color: AppTheme.primary,  soft: AppTheme.primarySoft,  animate: animateCards)
//            DashStat(title: "Requests", value: workRequestCount, icon: "doc.text.fill",       color: AppTheme.warning,  soft: AppTheme.warningSoft,  animate: animateCards)
//            DashStat(title: "Assets",   value: assetCount,       icon: "mappin.circle.fill",  color: AppTheme.success,  soft: AppTheme.successSoft,  animate: animateCards)
//        }
//        .padding(.horizontal, 16)
//    }
//
//    // MARK: - Recent Requests
//    private var recentRequestsSection: some View {
//        VStack(alignment: .leading, spacing: 12) {
//            HStack {
//                Text("Recent Work Requests").font(.headline).foregroundColor(AppTheme.textPrimary)
//                Spacer()
//                if isLoadingRecent { ProgressView().scaleEffect(0.8).tint(AppTheme.primary) }
//            }
//            .padding(.horizontal, 16)
//
//            if isLoadingRecent {
//                HStack { Spacer(); ProgressView().tint(AppTheme.primary); Spacer() }
//                    .padding(.vertical, 28).appCard().padding(.horizontal, 16)
//            } else if recentRequests.isEmpty {
//                VStack(spacing: 8) {
//                    Image(systemName: "doc.text").font(.title2).foregroundColor(AppTheme.textTertiary)
//                    Text("No work requests yet").font(.subheadline).foregroundColor(AppTheme.textSecondary)
//                }
//                .frame(maxWidth: .infinity).padding(.vertical, 28).appCard().padding(.horizontal, 16)
//            } else {
//                VStack(spacing: 10) {
//                    ForEach(recentRequests.prefix(3)) { request in
//                        NavigationLink { WorkRequestReviewDetailView(vm: vm, request: request) } label: {
//                            recentRequestRow(request)
//                        }
//                        .buttonStyle(.plain)
//                    }
//                }
//                .padding(.horizontal, 16)
//            }
//        }
//    }
//
//    private func recentRequestRow(_ request: WorkRequest) -> some View {
//        HStack(spacing: 12) {
//            ZStack {
//                RoundedRectangle(cornerRadius: 10).fill(Color.priSoft(request.priority)).frame(width: 44, height: 44)
//                Image(systemName: "doc.text.fill").foregroundColor(Color.priColor(request.priority))
//            }
//            VStack(alignment: .leading, spacing: 3) {
//                Text(request.requestNumber).font(.subheadline.weight(.semibold)).foregroundColor(AppTheme.textPrimary)
//                Text(request.tenantName).font(.caption).foregroundColor(AppTheme.textSecondary).lineLimit(1)
//            }
//            Spacer()
//            StatusBadge.forRequestStatus(request.status)
//            Image(systemName: "chevron.right").font(.caption.weight(.semibold)).foregroundColor(AppTheme.textTertiary)
//        }
//        .padding(14)
//        .appCard()
//    }
//
//    // MARK: - Quick Access
//    private var quickAccessSection: some View {
//        VStack(alignment: .leading, spacing: 14) {
//            Text("Quick Access").font(.headline).foregroundColor(AppTheme.textPrimary).padding(.horizontal, 16)
//
//            LazyVGrid(columns: [
//                GridItem(.flexible(), spacing: 12),
//                GridItem(.flexible(), spacing: 12),
//                GridItem(.flexible(), spacing: 12),
//                GridItem(.flexible(), spacing: 12)
//            ], spacing: 12) {
//                NavigationLink { AssetManagementHubView(vm: vm) } label: {
//                    QuickIcon(title: "Assets",    icon: "mappin.circle.fill",   color: AppTheme.primary,  soft: AppTheme.primarySoft)
//                }
//                NavigationLink { WorkRequestReviewListView(vm: vm) } label: {
//                    QuickIcon(title: "Requests",  icon: "doc.text.fill",        color: AppTheme.warning,  soft: AppTheme.warningSoft)
//                }
//                NavigationLink { SupervisorWorkOrderListView(vm: vm) } label: {
//                    QuickIcon(title: "Orders",    icon: "clipboard.fill",       color: AppTheme.info,     soft: AppTheme.infoSoft)
//                }
//                NavigationLink { ApprovalManagementView(vm: vm) } label: {
//                    QuickIcon(title: "Approvals", icon: "checkmark.seal.fill",  color: AppTheme.success,  soft: AppTheme.successSoft)
//                }
//                NavigationLink { InventoryManagementView(vm: vm) } label: {
//                    QuickIcon(title: "Inventory", icon: "shippingbox.fill",     color: AppTheme.purple,   soft: AppTheme.purpleSoft)
//                }
//                NavigationLink { KPIManagementView(vm: vm) } label: {
//                    QuickIcon(title: "KPI",       icon: "chart.bar.fill",       color: AppTheme.danger,   soft: AppTheme.dangerSoft)
//                }
//                NavigationLink { CreateTechnicianView(vm: vm) } label: {
//                    QuickIcon(title: "Users",     icon: "person.2.fill",        color: AppTheme.primary,  soft: AppTheme.primarySoft)
//                }
//                NavigationLink { SupervisorMoreContentView(vm: vm) } label: {
//                    QuickIcon(title: "More",      icon: "ellipsis.circle.fill", color: AppTheme.textSecondary, soft: AppTheme.surfaceAlt)
//                }
//            }
//            .padding(.horizontal, 16)
//        }
//    }
//
//    // MARK: - Data Loading
//    private func loadContractData() async {
//        animateCards = false
//        isLoadingRecent = true
//        let stats = await vm.loadContractStats(contractId: selectedContractId)
//        workRequestCount = stats.workRequests
//        workOrderCount   = stats.workOrders
//        assetCount       = stats.assets
//        recentRequests   = await vm.loadRecentWorkRequests(contractId: selectedContractId)
//        isLoadingRecent  = false
//        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) { animateCards = true }
//    }
//
//    private func resetStats() {
//        workRequestCount = 0; workOrderCount = 0; assetCount = 0
//        recentRequests = []; animateCards = false; isLoadingRecent = false
//    }
//}
//
//// MARK: - Stat Card
//struct DashStat: View {
//    let title: String; let value: Int; let icon: String
//    let color: Color; let soft: Color; var animate: Bool = false
//
//    var body: some View {
//        VStack(spacing: 10) {
//            ZStack {
//                Circle().fill(soft).frame(width: 44, height: 44)
//                Image(systemName: icon).font(.body.weight(.semibold)).foregroundColor(color)
//            }
//            Text("\(value)").font(.title2.bold()).foregroundColor(AppTheme.textPrimary)
//                .contentTransition(.numericText(value: Double(value)))
//            Text(title).font(.caption2.weight(.medium)).foregroundColor(AppTheme.textSecondary).lineLimit(1)
//        }
//        .frame(maxWidth: .infinity).padding(.vertical, 18).appCard()
//        .scaleEffect(animate ? 1 : 0.9).opacity(animate ? 1 : 0)
//    }
//}
//
//// MARK: - Quick Icon
//struct QuickIcon: View {
//    let title: String; let icon: String; let color: Color; let soft: Color
//
//    var body: some View {
//        VStack(spacing: 8) {
//            ZStack {
//                RoundedRectangle(cornerRadius: 14).fill(soft).frame(width: 54, height: 54)
//                Image(systemName: icon).font(.title3.weight(.semibold)).foregroundColor(color)
//            }
//            Text(title).font(.caption.weight(.medium)).foregroundColor(AppTheme.textPrimary).lineLimit(1)
//        }
//        .frame(maxWidth: .infinity).padding(.vertical, 12).appCard()
//    }
//}


// Views/Supervisor/SupervisorDashboardView.swift
// IMPROVEMENTS:
// - DashStat: accessibilityElement(children:.combine) + meaningful label
// - QuickIcon: accessibilityLabel + accessibilityHint per destination
// - Loading state announced via UIAccessibility.post
// - Filter menus: accessibilityLabel + accessibilityHint
// - Recent request rows: combined single element
// - @Environment(\.accessibilityReduceMotion) respects system preference

import SwiftUI
import FirebaseCore
import FirebaseFirestore

//struct SupervisorDashboardView: View {
//    @ObservedObject var vm: SupervisorViewModel
//    @EnvironmentObject var authVM: AuthViewModel
//
//    @State private var selectedCompanyId    = ""
//    @State private var selectedContractId   = ""
//    @State private var workRequestCount     = 0
//    @State private var workOrderCount       = 0
//    @State private var assetCount           = 0
//    @State private var recentRequests: [WorkRequest] = []
//    @State private var showNotifications    = false
//    @State private var animateCards         = false
//    @State private var isLoadingRecent      = false
//    @State private var viewAppearCount = 0
//
//    @Environment(\.accessibilityReduceMotion) private var reduceMotion
//
//    private var filteredContracts: [Contract] {
//        guard !selectedCompanyId.isEmpty else { return [] }
//        return vm.contracts.filter { $0.companyId == selectedCompanyId }
//    }
//
//    var body: some View {
//        NavigationStack {
//            ScrollView {
//                VStack(spacing: 24) {
//                    welcomeSection
//                    if !selectedContractId.isEmpty {
//                        statsSection
//                        recentRequestsSection
//                    }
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
//                        notificationsButton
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
//            .onChange(of: selectedContractId) { newValue in
//                guard !newValue.isEmpty else { return }
//                Task { await loadContractData() }
//            }
//        }
//    }
struct SupervisorDashboardView: View {
    @ObservedObject var vm: SupervisorViewModel
    @EnvironmentObject var authVM: AuthViewModel

    @State private var selectedCompanyId    = ""
    @State private var selectedContractId   = ""
    @State private var workRequestCount     = 0
    @State private var workOrderCount       = 0
    @State private var assetCount           = 0
    @State private var recentRequests: [WorkRequest] = []
    @State private var showNotifications    = false
    @State private var animateCards         = false
    @State private var isLoadingRecent      = false
    @State private var viewAppearCount = 0  // Add this to track view appears

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var filteredContracts: [Contract] {
        guard !selectedCompanyId.isEmpty else { return [] }
        return vm.contracts.filter { $0.companyId == selectedCompanyId }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    welcomeSection
                    if !selectedContractId.isEmpty {
                        statsSection
                        recentRequestsSection
                    }
                    quickAccessSection
                }
                .padding(.bottom, 32)
            }
            .background(AppTheme.background)
            .navigationTitle("Dashboard")
            .navigationBarTitleDisplayMode(.inline)
            .navAppearance()
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack(spacing: 14) {
                        notificationsButton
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
            .onAppear {
                // Refresh data when view appears (after returning from work order creation)
                if !selectedContractId.isEmpty {
                    Task { await loadContractData() }
                }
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
    

    // MARK: - Notifications Button
    private var notificationsButton: some View {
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
            }
        }
        .accessibilityLabel("Notifications")
        .accessibilityHint("Opens your notification centre")
    }

    // MARK: - Welcome Section
    private var welcomeSection: some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Welcome back,")
                        .font(.subheadline)
                        .foregroundColor(AppTheme.textSecondary)
                    Text(authVM.currentUser?.fullName ?? "Supervisor")
                        .font(.title2.bold())
                        .foregroundColor(AppTheme.textPrimary)
                }
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)

            VStack(spacing: 12) {
                filterMenu(
                    icon:        "building.2.fill",
                    placeholder: "Select company…",
                    selection:   $selectedCompanyId,
                    items:       vm.companies.map { ($0.id ?? "", $0.companyName) },
                    hint:        "Choose a company to filter the dashboard"
                )
                filterMenu(
                    icon:        "doc.text.fill",
                    placeholder: "Select contract…",
                    selection:   $selectedContractId,
                    items:       filteredContracts.map { ($0.id ?? "", $0.contractName) },
                    hint:        "Choose a contract to see its statistics"
                )
                .disabled(selectedCompanyId.isEmpty)
                .opacity(selectedCompanyId.isEmpty ? 0.5 : 1)
            }
            .padding(.horizontal, 16)
        }
    }

    // MARK: - Filter Menu
    private func filterMenu(
        icon:        String,
        placeholder: String,
        selection:   Binding<String>,
        items:       [(String, String)],
        hint:        String = ""
    ) -> some View {
        let selectedName = items.first(where: { $0.0 == selection.wrappedValue })?.1 ?? placeholder

        return Menu {
            Button(placeholder) { selection.wrappedValue = "" }
            Divider()
            ForEach(items, id: \.0) { id, name in
                Button {
                    selection.wrappedValue = id
                } label: {
                    HStack {
                        Text(name)
                        if selection.wrappedValue == id {
                            Image(systemName: "checkmark")
                        }
                    }
                }
            }
        } label: {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .foregroundColor(AppTheme.primary)
                    .frame(width: 22)
                    .accessibilityHidden(true)
                Text(selectedName)
                    .foregroundColor(
                        selection.wrappedValue.isEmpty
                            ? AppTheme.textTertiary
                            : AppTheme.textPrimary
                    )
                    .lineLimit(1)
                Spacer()
                Image(systemName: "chevron.up.chevron.down")
                    .font(.caption)
                    .foregroundColor(AppTheme.textTertiary)
                    .accessibilityHidden(true)
            }
            .padding(14)
            .frame(minHeight: AppTheme.minTouchTarget)
            .background(
                AppTheme.surface,
                in: RoundedRectangle(cornerRadius: AppTheme.fieldRadius)
            )
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.fieldRadius)
                    .stroke(AppTheme.border, lineWidth: 1)
            )
        }
        .accessibilityLabel(selectedName)
        .accessibilityHint(hint)
    }

    // MARK: - Stats Section
    private var statsSection: some View {
        HStack(spacing: 12) {
            DashStat(
                title:   "Orders",
                value:   workOrderCount,
                icon:    "clipboard.fill",
                color:   AppTheme.primary,
                soft:    AppTheme.primarySoft,
                animate: animateCards
            )
            DashStat(
                title:   "Requests",
                value:   workRequestCount,
                icon:    "doc.text.fill",
                color:   AppTheme.warning,
                soft:    AppTheme.warningSoft,
                animate: animateCards
            )
            DashStat(
                title:   "Assets",
                value:   assetCount,
                icon:    "mappin.circle.fill",
                color:   AppTheme.success,
                soft:    AppTheme.successSoft,
                animate: animateCards
            )
        }
        .padding(.horizontal, 16)
    }

    // MARK: - Recent Requests
    private var recentRequestsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Recent Work Requests")
                    .font(.headline)
                    .foregroundColor(AppTheme.textPrimary)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                if isLoadingRecent {
                    ProgressView()
                        .scaleEffect(0.8)
                        .tint(AppTheme.primary)
                        .accessibilityLabel("Loading recent requests")
                }
            }
            .padding(.horizontal, 16)

            if isLoadingRecent {
                HStack {
                    Spacer()
                    ProgressView().tint(AppTheme.primary)
                    Spacer()
                }
                .padding(.vertical, 28)
                .appCard()
                .padding(.horizontal, 16)
            } else if recentRequests.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "doc.text")
                        .font(.title2)
                        .foregroundColor(AppTheme.textTertiary)
                        .accessibilityHidden(true)
                    Text("No work requests yet")
                        .font(.subheadline)
                        .foregroundColor(AppTheme.textSecondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 28)
                .appCard()
                .padding(.horizontal, 16)
                .accessibilityElement(children: .combine)
                .accessibilityLabel("No work requests yet")
            } else {
                VStack(spacing: 10) {
                    ForEach(recentRequests.prefix(3)) { request in
                        NavigationLink {
                            WorkRequestReviewDetailView(vm: vm, request: request)
                        } label: {
                            recentRequestRow(request)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(
                            "\(request.requestNumber), from \(request.tenantName), status \(request.status.rawValue.lowercased()), priority \(request.priority.rawValue.lowercased())"
                        )
                        .accessibilityHint("Double-tap to view request details")
                    }
                }
                .padding(.horizontal, 16)
            }
        }
    }

    private func recentRequestRow(_ request: WorkRequest) -> some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.priSoft(request.priority))
                    .frame(width: 44, height: 44)
                Image(systemName: "doc.text.fill")
                    .foregroundColor(Color.priColor(request.priority))
                    .accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(request.requestNumber)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(AppTheme.textPrimary)
                Text(request.tenantName)
                    .font(.caption)
                    .foregroundColor(AppTheme.textSecondary)
                    .lineLimit(1)
            }
            Spacer()
            StatusBadge.forRequestStatus(request.status)
            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundColor(AppTheme.textTertiary)
                .accessibilityHidden(true)
        }
        .padding(14)
        .appCard()
    }

    // MARK: - Quick Access
    private var quickAccessSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Quick Access")
                .font(.headline)
                .foregroundColor(AppTheme.textPrimary)
                .padding(.horizontal, 16)
                .accessibilityAddTraits(.isHeader)

            LazyVGrid(
                columns: [
                    GridItem(.flexible(), spacing: 12),
                    GridItem(.flexible(), spacing: 12),
                    GridItem(.flexible(), spacing: 12),
                    GridItem(.flexible(), spacing: 12)
                ],
                spacing: 12
            ) {
                NavigationLink { AssetManagementHubView(vm: vm) } label: {
                    QuickIcon(title: "Assets", icon: "mappin.circle.fill",
                              color: AppTheme.primary, soft: AppTheme.primarySoft)
                }
                .accessibilityLabel("Assets")
                .accessibilityHint("Opens asset management: boundaries, categories, QR codes, checklists")

                NavigationLink { WorkRequestReviewListView(vm: vm) } label: {
                    QuickIcon(title: "Requests", icon: "doc.text.fill",
                              color: AppTheme.warning, soft: AppTheme.warningSoft)
                }
                .accessibilityLabel("Work Requests")
                .accessibilityHint("Review and approve tenant work requests")

                NavigationLink { SupervisorWorkOrderListView(vm: vm) } label: {
                    QuickIcon(title: "Orders", icon: "clipboard.fill",
                              color: AppTheme.info, soft: AppTheme.infoSoft)
                }
                .accessibilityLabel("Work Orders")
                .accessibilityHint("View all active and completed work orders")

                NavigationLink { ApprovalManagementView(vm: vm) } label: {
                    QuickIcon(title: "Approvals", icon: "checkmark.seal.fill",
                              color: AppTheme.success, soft: AppTheme.successSoft)
                }
                .accessibilityLabel("Approvals")
                .accessibilityHint("Manage work request and spare parts approvals")

                NavigationLink { InventoryManagementView(vm: vm) } label: {
                    QuickIcon(title: "Inventory", icon: "shippingbox.fill",
                              color: AppTheme.purple, soft: AppTheme.purpleSoft)
                }
                .accessibilityLabel("Inventory")
                .accessibilityHint("Manage spare parts and inventory stock levels")

                NavigationLink { KPIManagementView(vm: vm) } label: {
                    QuickIcon(title: "KPI", icon: "chart.bar.fill",
                              color: AppTheme.danger, soft: AppTheme.dangerSoft)
                }
                .accessibilityLabel("KPI Dashboard")
                .accessibilityHint("View key performance indicators for work orders")

                NavigationLink { CreateTechnicianView(vm: vm) } label: {
                    QuickIcon(title: "Users", icon: "person.2.fill",
                              color: AppTheme.primary, soft: AppTheme.primarySoft)
                }
                .accessibilityLabel("User Management")
                .accessibilityHint("Register new technicians and tenants")

                NavigationLink {
                    NavigationStack { SupervisorMoreContentView(vm: vm) }
                } label: {
                    QuickIcon(title: "More", icon: "ellipsis.circle.fill",
                              color: AppTheme.textSecondary, soft: AppTheme.surfaceAlt)
                }
                .accessibilityLabel("More options")
                .accessibilityHint("Access companies, contracts, and additional settings")
            }
            .padding(.horizontal, 16)
        }
    }

    // MARK: - Data Loading
    private func loadContractData() async {
        animateCards     = false
        isLoadingRecent  = true

        UIAccessibility.post(notification: .announcement, argument: "Loading contract data")

        let stats        = await vm.loadContractStats(contractId: selectedContractId)
        workRequestCount = stats.workRequests
        workOrderCount   = stats.workOrders
        assetCount       = stats.assets
        recentRequests   = await vm.loadRecentWorkRequests(contractId: selectedContractId)
        isLoadingRecent  = false

        // Respect reduce motion preference for card entrance animation
        if reduceMotion {
            animateCards = true
        } else {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                animateCards = true
            }
        }

        UIAccessibility.post(
            notification: .announcement,
            argument: "Dashboard updated: \(workOrderCount) orders, \(workRequestCount) requests, \(assetCount) assets"
        )
    }

    private func resetStats() {
        workRequestCount = 0
        workOrderCount   = 0
        assetCount       = 0
        recentRequests   = []
        animateCards     = false
        isLoadingRecent  = false
    }
}

// MARK: - Stat Card
struct DashStat: View {
    let title:   String
    let value:   Int
    let icon:    String
    let color:   Color
    let soft:    Color
    var animate: Bool = false

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @ScaledMetric private var iconSize: CGFloat = 44   // scales with Dynamic Type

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
        // Single accessible element: "Orders: 5"
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title): \(value)")
        .scaleEffect(animate ? 1 : (reduceMotion ? 1 : 0.9))
        .opacity(animate ? 1 : (reduceMotion ? 1 : 0))
    }
}

// MARK: - Quick Access Icon
struct QuickIcon: View {
    let title: String
    let icon:  String
    let color: Color
    let soft:  Color

    @ScaledMetric private var iconFrameSize: CGFloat = 54  // scales with Dynamic Type

    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                RoundedRectangle(cornerRadius: 14)
                    .fill(soft)
                    .frame(width: iconFrameSize, height: iconFrameSize)
                Image(systemName: icon)
                    .font(.title3.weight(.semibold))
                    .foregroundColor(color)
                    .accessibilityHidden(true)
            }
            Text(title)
                .font(.caption.weight(.medium))
                .foregroundColor(AppTheme.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)  // prevents clipping at large Dynamic Type sizes
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .frame(minHeight: AppTheme.minTouchTarget)
        .appCard()
    }
}

