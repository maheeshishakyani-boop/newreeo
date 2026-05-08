//
//
//
//import SwiftUI
//
//struct ContractListView: View {
//    @ObservedObject var vm: SupervisorViewModel
//    let company: Company
//    @State private var showForm = false
//    @State private var editingContract: Contract?
//
//    var body: some View {
//        ZStack {
//            AppBackground()
//            ScrollView {
//                LazyVStack(spacing: 12) {
//                    if vm.contracts.isEmpty && !vm.isLoading {
//                        AppEmptyState(icon: "doc.text",
//                                      title: "No Contracts",
//                                      subtitle: "Tap + to create a contract")
//                            .padding(.top, 60)
//                    }
//
//                    ForEach(vm.contracts) { contract in
//                        NavigationLink {
//                            AssetListView(vm: vm, contract: contract)
//                        } label: {
//                            contractCard(contract)
//                        }
//                        .buttonStyle(.plain)
//                    }
//                }
//                .padding(16)
//            }
//        }
//        .navigationTitle(company.companyName)
//        .navigationBarTitleDisplayMode(.inline)
//        .navAppearance()
//        .toolbar {
//            ToolbarItem(placement: .primaryAction) {
//                Button {
//                    editingContract = nil
//                    showForm = true
//                } label: {
//                    Image(systemName: "plus").foregroundColor(AppTheme.primary)
//                }
//            }
//        }
//        .sheet(isPresented: $showForm) {
//            ContractFormView(vm: vm, company: company, existing: editingContract)
//        }
//        .task { await vm.loadContracts(companyId: company.id) }
//        .refreshable { await vm.loadContracts(companyId: company.id) }
//    }
//
//    private func contractCard(_ contract: Contract) -> some View {
//        VStack(alignment: .leading, spacing: 12) {
//            HStack {
//                ZStack {
//                    RoundedRectangle(cornerRadius: 10)
//                        .fill(AppTheme.primarySoft)
//                        .frame(width: 40, height: 40)
//                    Image(systemName: "doc.text.fill")
//                        .foregroundColor(AppTheme.primary)
//                }
//                VStack(alignment: .leading, spacing: 2) {
//                    Text(contract.contractName)
//                        .font(.subheadline.weight(.semibold))
//                        .foregroundColor(AppTheme.textPrimary)
//                    HStack(spacing: 4) {
//                        Text(contract.startDate.formatted(date: .abbreviated, time: .omitted))
//                        Image(systemName: "arrow.right").font(.caption2)
//                        Text(contract.endDate.formatted(date: .abbreviated, time: .omitted))
//                    }
//                    .font(.caption2)
//                    .foregroundColor(AppTheme.textSecondary)
//                }
//                Spacer()
//                Menu {
//                    Button {
//                        editingContract = contract
//                        showForm = true
//                    } label: { Label("Edit", systemImage: "pencil") }
//                    Button(role: .destructive) {
//                        Task { await vm.deleteContract(contract) }
//                    } label: { Label("Delete", systemImage: "trash") }
//                } label: {
//                    Image(systemName: "ellipsis").foregroundColor(AppTheme.textSecondary).padding(8)
//                }
//            }
//
//            if !contract.services.isEmpty {
//                ScrollView(.horizontal, showsIndicators: false) {
//                    HStack(spacing: 6) {
//                        ForEach(contract.services, id: \.self) { svc in
//                            Text(svc)
//                                .font(.caption2.weight(.medium))
//                                .padding(.horizontal, 8)
//                                .padding(.vertical, 4)
//                                .background(AppTheme.primarySoft, in: Capsule())
//                                .foregroundColor(AppTheme.primary)
//                        }
//                    }
//                }
//            }
//        }
//        .padding(14)
//        .appCard()
//    }
//}
//
//struct ContractFormView: View {
//    @ObservedObject var vm: SupervisorViewModel
//    let company: Company
//    var existing: Contract?
//    @Environment(\.dismiss) private var dismiss
//
//    @State private var name = ""
//    @State private var startDate = Date()
//    @State private var endDate = Calendar.current.date(byAdding: .year, value: 1, to: Date())!
//    @State private var selectedServices: Set<String> = []
//
//    private let availableServices = [
//        "Electrical Systems", "Plumbing Systems", "HVAC & Mechanical",
//        "Civil & Masonry", "Carpentry & Joinery", "Elevator Maintenance",
//        "Roofing Systems", "Automation Systems", "Lighting Systems"
//    ]
//
//    var body: some View {
//        NavigationStack {
//            ZStack {
//                AppBackground()
//                ScrollView {
//                    VStack(spacing: 16) {
//                        ThemedField(icon: "doc.text.fill", placeholder: "Contract name", text: $name)
//
//                        VStack(alignment: .leading, spacing: 8) {
//                            ThemedSectionHeader(title: "Duration", icon: "calendar")
//                            datePickerRow(label: "Start", date: $startDate)
//                            datePickerRow(label: "End", date: $endDate)
//                        }
//                        .padding(14)
//                        .appCard()
//
//                        VStack(alignment: .leading, spacing: 10) {
//                            ThemedSectionHeader(title: "Services", icon: "wrench.fill")
//                            ForEach(availableServices, id: \.self) { svc in
//                                Button {
//                                    if selectedServices.contains(svc) { selectedServices.remove(svc) }
//                                    else { selectedServices.insert(svc) }
//                                } label: {
//                                    HStack {
//                                        Text(svc).foregroundColor(AppTheme.textPrimary).font(.subheadline)
//                                        Spacer()
//                                        Image(systemName: selectedServices.contains(svc) ? "checkmark.circle.fill" : "circle")
//                                            .foregroundColor(selectedServices.contains(svc) ? AppTheme.primary : AppTheme.textTertiary)
//                                    }
//                                    .padding(.vertical, 8)
//                                }
//                                .buttonStyle(.plain)
//                                if svc != availableServices.last {
//                                    Divider().background(AppTheme.divider)
//                                }
//                            }
//                        }
//                        .padding(14)
//                        .appCard()
//
//                        ThemedPrimaryButton(title: existing == nil ? "Create Contract" : "Update",
//                                            isEnabled: !name.isEmpty && !selectedServices.isEmpty) {
//                            Task {
//                                await vm.saveContract(
//                                    name: name,
//                                    companyId: company.id ?? "",
//                                    companyName: company.companyName,
//                                    start: startDate, end: endDate,
//                                    services: Array(selectedServices),
//                                    existing: existing
//                                )
//                                dismiss()
//                            }
//                        }
//                    }
//                    .padding(16)
//                }
//            }
//            .navigationTitle(existing == nil ? "New Contract" : "Edit Contract")
//            .navigationBarTitleDisplayMode(.inline)
//            .navAppearance()
//            .toolbar {
//                ToolbarItem(placement: .cancellationAction) {
//                    Button("Cancel") { dismiss() }.foregroundColor(AppTheme.textSecondary)
//                }
//            }
//            .onAppear {
//                if let c = existing {
//                    name = c.contractName
//                    startDate = c.startDate
//                    endDate = c.endDate
//                    selectedServices = Set(c.services)
//                }
//            }
//        }
//    }
//
//    private func datePickerRow(label: String, date: Binding<Date>) -> some View {
//        HStack {
//            Text(label).foregroundColor(AppTheme.textSecondary).font(.subheadline)
//            Spacer()
//            DatePicker("", selection: date, displayedComponents: .date)
//                .labelsHidden()
//        }
//    }
//}
//
//// MARK: - All Contracts List
//struct AllContractsListView: View {
//    @ObservedObject var vm: SupervisorViewModel
//    @State private var showForm = false
//    @State private var editingContract: Contract?
//    @State private var selectedCompanyId: String?
//
//    var body: some View {
//        ZStack {
//            AppBackground()
//            VStack(spacing: 0) {
//                Menu {
//                    Button("All Contracts") { selectedCompanyId = nil }
//                    Divider()
//                    ForEach(vm.companies) { c in
//                        Button(c.companyName) { selectedCompanyId = c.id }
//                    }
//                } label: {
//                    HStack {
//                        Image(systemName: "line.3.horizontal.decrease.circle.fill")
//                            .foregroundColor(AppTheme.primary)
//                        Text(vm.companies.first(where: { $0.id == selectedCompanyId })?.companyName ?? "All Contracts")
//                            .foregroundColor(AppTheme.textPrimary)
//                        Spacer()
//                        Image(systemName: "chevron.up.chevron.down")
//                            .font(.caption)
//                            .foregroundColor(AppTheme.textTertiary)
//                    }
//                    .padding(14)
//                    .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: AppTheme.fieldRadius))
//                    .overlay(
//                        RoundedRectangle(cornerRadius: AppTheme.fieldRadius)
//                            .stroke(AppTheme.border, lineWidth: 1)
//                    )
//                }
//                .padding(.horizontal, 16)
//                .padding(.top, 12)
//
//                ScrollView {
//                    let filtered = selectedCompanyId == nil
//                        ? vm.contracts
//                        : vm.contracts.filter { $0.companyId == selectedCompanyId }
//
//                    LazyVStack(spacing: 12) {
//                        if filtered.isEmpty {
//                            AppEmptyState(icon: "doc.text",
//                                          title: "No Contracts",
//                                          subtitle: "Tap + to create a contract")
//                                .padding(.top, 60)
//                        }
//                        ForEach(filtered) { contract in
//                            VStack(alignment: .leading, spacing: 8) {
//                                Text(contract.contractName)
//                                    .font(.subheadline.weight(.semibold))
//                                    .foregroundColor(AppTheme.textPrimary)
//                                Text(contract.companyName)
//                                    .font(.caption)
//                                    .foregroundColor(AppTheme.textSecondary)
//                                HStack(spacing: 4) {
//                                    Text(contract.startDate.formatted(date: .abbreviated, time: .omitted))
//                                    Image(systemName: "arrow.right").font(.caption2)
//                                    Text(contract.endDate.formatted(date: .abbreviated, time: .omitted))
//                                }
//                                .font(.caption2)
//                                .foregroundColor(AppTheme.textTertiary)
//                            }
//                            .frame(maxWidth: .infinity, alignment: .leading)
//                            .padding(14)
//                            .appCard()
//                            .contextMenu {
//                                Button { editingContract = contract; showForm = true }
//                                    label: { Label("Edit", systemImage: "pencil") }
//                                Button(role: .destructive) {
//                                    Task { await vm.deleteContract(contract) }
//                                } label: { Label("Delete", systemImage: "trash") }
//                            }
//                        }
//                    }
//                    .padding(16)
//                }
//            }
//        }
//        .navigationTitle("All Contracts")
//        .navAppearance()
//        .toolbar {
//            ToolbarItem(placement: .primaryAction) {
//                Button {
//                    editingContract = nil
//                    showForm = true
//                } label: {
//                    Image(systemName: "plus").foregroundColor(AppTheme.primary)
//                }
//            }
//        }
//        .sheet(isPresented: $showForm) {
//            if let companyId = editingContract?.companyId,
//               let company = vm.companies.first(where: { $0.id == companyId }) {
//                ContractFormView(vm: vm, company: company, existing: editingContract)
//            } else if let firstCompany = vm.companies.first {
//                ContractFormView(vm: vm, company: firstCompany, existing: nil)
//            }
//        }
//        .task {
//            await vm.loadCompanies()
//            await vm.loadContracts()
//        }
//        .refreshable { await vm.loadContracts() }
//    }
//}

import SwiftUI

struct ContractListView: View {
    @ObservedObject var vm: SupervisorViewModel
    let company: Company
    @State private var showForm         = false
    @State private var editingContract: Contract?

    var body: some View {
        ZStack {
            AppBackground()
            ScrollView {
                LazyVStack(spacing: 12) {
                    if vm.contracts.isEmpty && !vm.isLoading {
                        AppEmptyState(
                            icon:     "doc.text",
                            title:    "No Contracts",
                            subtitle: "Tap + to create a contract"
                        )
                        .padding(.top, 60)
                    }
                    ForEach(vm.contracts) { contract in
                        NavigationLink {
                            AssetListView(vm: vm, contract: contract)
                        } label: {
                            contractCard(contract)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(
                            "\(contract.contractName), \(contract.startDate.formatted(date: .abbreviated, time: .omitted)) to \(contract.endDate.formatted(date: .abbreviated, time: .omitted))"
                        )
                        .accessibilityHint("Double-tap to view assets under this contract")
                    }
                }
                .padding(16)
            }
        }
        .navigationTitle(company.companyName)
        .navigationBarTitleDisplayMode(.inline)
        .navAppearance()
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    editingContract = nil
                    showForm = true
                } label: {
                    Image(systemName: "plus").foregroundColor(AppTheme.primary)
                }
                .accessibilityLabel("Add contract")
                .accessibilityHint("Creates a new contract for \(company.companyName)")
            }
        }
        .sheet(isPresented: $showForm) {
            ContractFormView(vm: vm, company: company, existing: editingContract)
        }
        .task { await vm.loadContracts(companyId: company.id) }
        .refreshable { await vm.loadContracts(companyId: company.id) }
    }

    private func contractCard(_ contract: Contract) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                ZStack {
                    RoundedRectangle(cornerRadius: 10).fill(AppTheme.primarySoft).frame(width: 40, height: 40)
                    Image(systemName: "doc.text.fill").foregroundColor(AppTheme.primary)
                        .accessibilityHidden(true)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(contract.contractName)
                        .font(.subheadline.weight(.semibold)).foregroundColor(AppTheme.textPrimary)
                    HStack(spacing: 4) {
                        Text(contract.startDate.formatted(date: .abbreviated, time: .omitted))
                        Image(systemName: "arrow.right").font(.caption2).accessibilityHidden(true)
                        Text(contract.endDate.formatted(date: .abbreviated, time: .omitted))
                    }
                    .font(.caption2).foregroundColor(AppTheme.textSecondary)
                }
                Spacer()
                Menu {
                    Button {
                        editingContract = contract
                        showForm = true
                    } label: { Label("Edit", systemImage: "pencil") }
                    .accessibilityLabel("Edit \(contract.contractName)")

                    Button(role: .destructive) {
                        Task { await vm.deleteContract(contract) }
                    } label: { Label("Delete", systemImage: "trash") }
                    .accessibilityLabel("Delete \(contract.contractName)")
                } label: {
                    Image(systemName: "ellipsis")
                        .foregroundColor(AppTheme.textSecondary)
                        .frame(width: AppTheme.minTouchTarget, height: AppTheme.minTouchTarget)
                }
                .accessibilityLabel("Options for \(contract.contractName)")
            }
            if !contract.services.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(contract.services, id: \.self) { svc in
                            Text(svc)
                                .font(.caption2.weight(.medium))
                                .padding(.horizontal, 8).padding(.vertical, 4)
                                .background(AppTheme.primarySoft, in: Capsule())
                                .foregroundColor(AppTheme.primary)
                        }
                    }
                }
                .accessibilityElement(children: .combine)
                .accessibilityLabel("Services: \(contract.services.joined(separator: ", "))")
            }
        }
        .padding(14)
        .appCard()
    }
}

// MARK: - Contract Form
struct ContractFormView: View {
    @ObservedObject var vm: SupervisorViewModel
    let company: Company
    var existing: Contract?
    @Environment(\.dismiss) private var dismiss

    @State private var name             = ""
    @State private var startDate        = Date()
    @State private var endDate          = Calendar.current.date(byAdding: .year, value: 1, to: Date())!
    @State private var selectedServices: Set<String> = []

    private let availableServices = [
        "Electrical Systems", "Plumbing Systems", "HVAC & Mechanical",
        "Civil & Masonry", "Carpentry & Joinery", "Elevator Maintenance",
        "Roofing Systems", "Automation Systems", "Lighting Systems"
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()
                ScrollView {
                    VStack(spacing: 16) {
                        ThemedField(icon: "doc.text.fill", placeholder: "Contract name", text: $name)
                            .accessibilityHint("Enter a descriptive name for this contract")

                        VStack(alignment: .leading, spacing: 8) {
                            ThemedSectionHeader(title: "Duration", icon: "calendar")
                            datePickerRow(label: "Start", date: $startDate)
                            datePickerRow(label: "End",   date: $endDate)
                        }
                        .padding(14).appCard()

                        VStack(alignment: .leading, spacing: 10) {
                            ThemedSectionHeader(title: "Services", icon: "wrench.fill")
                            ForEach(availableServices, id: \.self) { svc in
                                Button {
                                    if selectedServices.contains(svc) { selectedServices.remove(svc) }
                                    else { selectedServices.insert(svc) }
                                } label: {
                                    HStack {
                                        Text(svc).foregroundColor(AppTheme.textPrimary).font(.subheadline)
                                        Spacer()
                                        Image(
                                            systemName: selectedServices.contains(svc)
                                                ? "checkmark.circle.fill" : "circle"
                                        )
                                        .foregroundColor(
                                            selectedServices.contains(svc) ? AppTheme.primary : AppTheme.textTertiary
                                        )
                                        .accessibilityHidden(true)
                                    }
                                    .padding(.vertical, 8)
                                }
                                .buttonStyle(.plain)
                                .frame(minHeight: AppTheme.minTouchTarget)
                                .accessibilityLabel(svc)
                                .accessibilityValue(selectedServices.contains(svc) ? "Selected" : "Not selected")
                                .accessibilityHint("Double-tap to toggle this service")

                                if svc != availableServices.last {
                                    Divider().background(AppTheme.divider)
                                }
                            }
                        }
                        .padding(14).appCard()

                        ThemedPrimaryButton(
                            title:     existing == nil ? "Create Contract" : "Update",
                            isEnabled: !name.isEmpty && !selectedServices.isEmpty
                        ) {
                            Task {
                                await vm.saveContract(
                                    name:        name,
                                    companyId:   company.id ?? "",
                                    companyName: company.companyName,
                                    start:       startDate,
                                    end:         endDate,
                                    services:    Array(selectedServices),
                                    existing:    existing
                                )
                                dismiss()
                            }
                        }
                    }
                    .padding(16)
                }
            }
            .navigationTitle(existing == nil ? "New Contract" : "Edit Contract")
            .navigationBarTitleDisplayMode(.inline)
            .navAppearance()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }.foregroundColor(AppTheme.textSecondary)
                }
            }
            .onAppear {
                if let c = existing {
                    name             = c.contractName
                    startDate        = c.startDate
                    endDate          = c.endDate
                    selectedServices = Set(c.services)
                }
            }
        }
    }

    private func datePickerRow(label: String, date: Binding<Date>) -> some View {
        HStack {
            Text(label).foregroundColor(AppTheme.textSecondary).font(.subheadline)
            Spacer()
            DatePicker("", selection: date, displayedComponents: .date)
                .labelsHidden()
                .accessibilityLabel("\(label) date")
        }
    }
}

// MARK: - All Contracts List
struct AllContractsListView: View {
    @ObservedObject var vm: SupervisorViewModel
    @State private var showForm         = false
    @State private var editingContract: Contract?
    @State private var selectedCompanyId: String?

    var body: some View {
        ZStack {
            AppBackground()
            VStack(spacing: 0) {
                Menu {
                    Button("All Contracts") { selectedCompanyId = nil }
                    Divider()
                    ForEach(vm.companies) { c in
                        Button(c.companyName) { selectedCompanyId = c.id }
                    }
                } label: {
                    HStack {
                        Image(systemName: "line.3.horizontal.decrease.circle.fill")
                            .foregroundColor(AppTheme.primary)
                            .accessibilityHidden(true)
                        Text(vm.companies.first(where: { $0.id == selectedCompanyId })?.companyName ?? "All Contracts")
                            .foregroundColor(AppTheme.textPrimary)
                        Spacer()
                        Image(systemName: "chevron.up.chevron.down")
                            .font(.caption).foregroundColor(AppTheme.textTertiary)
                            .accessibilityHidden(true)
                    }
                    .padding(14)
                    .frame(minHeight: AppTheme.minTouchTarget)
                    .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: AppTheme.fieldRadius))
                    .overlay(
                        RoundedRectangle(cornerRadius: AppTheme.fieldRadius).stroke(AppTheme.border, lineWidth: 1)
                    )
                }
                .padding(.horizontal, 16).padding(.top, 12)
                .accessibilityLabel(vm.companies.first(where: { $0.id == selectedCompanyId })?.companyName ?? "All Contracts")
                .accessibilityHint("Filter contracts by company")

                ScrollView {
                    let filtered = selectedCompanyId == nil
                        ? vm.contracts
                        : vm.contracts.filter { $0.companyId == selectedCompanyId }

                    LazyVStack(spacing: 12) {
                        if filtered.isEmpty {
                            AppEmptyState(
                                icon:     "doc.text",
                                title:    "No Contracts",
                                subtitle: "Tap + to create a contract"
                            )
                            .padding(.top, 60)
                        }
                        ForEach(filtered) { contract in
                            VStack(alignment: .leading, spacing: 8) {
                                Text(contract.contractName)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundColor(AppTheme.textPrimary)
                                Text(contract.companyName)
                                    .font(.caption).foregroundColor(AppTheme.textSecondary)
                                HStack(spacing: 4) {
                                    Text(contract.startDate.formatted(date: .abbreviated, time: .omitted))
                                    Image(systemName: "arrow.right").font(.caption2)
                                        .accessibilityHidden(true)
                                    Text(contract.endDate.formatted(date: .abbreviated, time: .omitted))
                                }
                                .font(.caption2).foregroundColor(AppTheme.textTertiary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(14)
                            .appCard()
                            .accessibilityElement(children: .combine)
                            .accessibilityLabel(
                                "\(contract.contractName), \(contract.companyName)"
                            )
                            .contextMenu {
                                Button { editingContract = contract; showForm = true } label: {
                                    Label("Edit", systemImage: "pencil")
                                }
                                Button(role: .destructive) {
                                    Task { await vm.deleteContract(contract) }
                                } label: { Label("Delete", systemImage: "trash") }
                            }
                        }
                    }
                    .padding(16)
                }
            }
        }
        .navigationTitle("All Contracts")
        .navAppearance()
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    editingContract = nil; showForm = true
                } label: {
                    Image(systemName: "plus").foregroundColor(AppTheme.primary)
                }
                .accessibilityLabel("Add contract")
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
