//
//  SupervisorTabView.swift
//  CAFMField
//
//  Location: Views/Supervisor/SupervisorTabView.swift
//
//  UPDATED: Added Assets tab for boundary management.
//

import SwiftUI
import CoreLocation

// MARK: - Supervisor Tab View
struct SupervisorTabView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @StateObject private var vm = SupervisorViewModel()

    var body: some View {
        TabView {
            SupervisorDashboardView(vm: vm)
                .tabItem { Label("Dashboard", systemImage: "square.grid.2x2.fill") }

            SupervisorAssetListView(vm: vm)
                .tabItem { Label("Assets", systemImage: "mappin.and.ellipse") }

            WorkRequestReviewListView(vm: vm)
                .tabItem { Label("Requests", systemImage: "doc.text.fill") }

            WorkOrderListView(vm: vm)
                .tabItem { Label("Orders", systemImage: "clipboard.fill") }

            SupervisorMoreView(vm: vm)
                .tabItem { Label("More", systemImage: "ellipsis.circle.fill") }
        }
    }
}

// MARK: - More Tab
struct SupervisorMoreView: View {
    @ObservedObject var vm: SupervisorViewModel

    var body: some View {
        NavigationStack {
            List {
                Section("Management") {
                    NavigationLink {
                        ChecklistListView(vm: vm)
                    } label: {
                        Label("Checklists", systemImage: "checklist")
                    }
                    NavigationLink {
                        SparePartsReviewListView(vm: vm)
                    } label: {
                        Label("Spare parts requests", systemImage: "shippingbox.fill")
                    }
                }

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
                        Label("Register technician", systemImage: "person.badge.plus")
                    }
                    NavigationLink {
                        CreateTenantView(vm: vm)
                    } label: {
                        Label("Register tenant", systemImage: "person.crop.circle.badge.plus")
                    }
                }
            }
            .navigationTitle("More")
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
