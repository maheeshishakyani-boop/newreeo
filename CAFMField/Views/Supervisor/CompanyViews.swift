//
//
//
//import SwiftUI
//
//struct CompanyListView: View {
//    @ObservedObject var vm: SupervisorViewModel
//    @State private var showForm = false
//    @State private var editingCompany: Company?
//    @State private var searchText = ""
//
//    private var filtered: [Company] {
//        if searchText.isEmpty { return vm.companies }
//        return vm.companies.filter {
//            $0.companyName.localizedCaseInsensitiveContains(searchText) ||
//            $0.contactEmail.localizedCaseInsensitiveContains(searchText)
//        }
//    }
//
//    var body: some View {
//        NavigationStack {
//            ZStack {
//                AppBackground()
//                VStack(spacing: 0) {
//                    ThemedSearchBar(text: $searchText, placeholder: "Search companies…")
//                        .padding(.horizontal, 16)
//                        .padding(.top, 12)
//                        .padding(.bottom, 10)
//
//                    if filtered.isEmpty && !vm.isLoading {
//                        Spacer()
//                        AppEmptyState(icon: "building.2",
//                                      title: "No Companies",
//                                      subtitle: "Tap + to add your first company")
//                        Spacer()
//                    } else {
//                        ScrollView {
//                            LazyVStack(spacing: 12) {
//                                ForEach(filtered) { company in
//                                    NavigationLink {
//                                        ContractListView(vm: vm, company: company)
//                                    } label: {
//                                        companyCard(company)
//                                    }
//                                    .buttonStyle(.plain)
//                                }
//                            }
//                            .padding(16)
//                        }
//                    }
//                }
//            }
//            .navigationTitle("Companies")
//            .navAppearance()
//            .toolbar {
//                ToolbarItem(placement: .primaryAction) {
//                    Button {
//                        editingCompany = nil
//                        showForm = true
//                    } label: {
//                        Image(systemName: "plus").foregroundColor(AppTheme.primary)
//                    }
//                }
//            }
//            .sheet(isPresented: $showForm) {
//                CompanyFormView(vm: vm, existing: editingCompany)
//            }
//            .refreshable { await vm.loadCompanies() }
//            .task { await vm.loadCompanies() }
//            .loadingOverlay(vm.isLoading)
//        }
//    }
//
//    private func companyCard(_ company: Company) -> some View {
//        HStack(spacing: 14) {
//            ZStack {
//                RoundedRectangle(cornerRadius: 10)
//                    .fill(AppTheme.primarySoft)
//                    .frame(width: 44, height: 44)
//                Image(systemName: "building.2.fill")
//                    .foregroundColor(AppTheme.primary)
//            }
//            VStack(alignment: .leading, spacing: 4) {
//                Text(company.companyName)
//                    .font(.subheadline.weight(.semibold))
//                    .foregroundColor(AppTheme.textPrimary)
//                Text(company.contactEmail)
//                    .font(.caption)
//                    .foregroundColor(AppTheme.textSecondary)
//                    .lineLimit(1)
//                Text(company.address)
//                    .font(.caption2)
//                    .foregroundColor(AppTheme.textTertiary)
//                    .lineLimit(1)
//            }
//            Spacer()
//            Menu {
//                Button {
//                    editingCompany = company
//                    showForm = true
//                } label: {
//                    Label("Edit", systemImage: "pencil")
//                }
//                Button(role: .destructive) {
//                    Task { await vm.deleteCompany(company) }
//                } label: {
//                    Label("Delete", systemImage: "trash")
//                }
//            } label: {
//                Image(systemName: "ellipsis")
//                    .foregroundColor(AppTheme.textSecondary)
//                    .padding(8)
//            }
//            Image(systemName: "chevron.right")
//                .font(.caption.weight(.semibold))
//                .foregroundColor(AppTheme.textTertiary)
//        }
//        .padding(14)
//        .appCard()
//    }
//}
//
//struct CompanyFormView: View {
//    @ObservedObject var vm: SupervisorViewModel
//    var existing: Company?
//    @Environment(\.dismiss) private var dismiss
//
//    @State private var name = ""
//    @State private var email = ""
//    @State private var phone = ""
//    @State private var address = ""
//
//    var isEdit: Bool { existing != nil }
//
//    var body: some View {
//        NavigationStack {
//            ZStack {
//                AppBackground()
//                ScrollView {
//                    VStack(spacing: 16) {
//                        ThemedField(icon: "building.2.fill", placeholder: "Company name", text: $name)
//                        ThemedField(icon: "envelope.fill", placeholder: "Contact email", text: $email,
//                                    keyboardType: .emailAddress, autocapitalize: .never)
//                        ThemedField(icon: "phone.fill", placeholder: "Contact phone", text: $phone,
//                                    keyboardType: .phonePad)
//                        ThemedField(icon: "mappin", placeholder: "Address", text: $address)
//
//                        ThemedPrimaryButton(title: isEdit ? "Update Company" : "Create Company",
//                                            isEnabled: !name.isEmpty) {
//                            Task {
//                                await vm.saveCompany(name: name, email: email, phone: phone,
//                                                     address: address, existing: existing)
//                                dismiss()
//                            }
//                        }
//                        .padding(.top, 8)
//                    }
//                    .padding(16)
//                }
//            }
//            .navigationTitle(isEdit ? "Edit Company" : "New Company")
//            .navigationBarTitleDisplayMode(.inline)
//            .navAppearance()
//            .toolbar {
//                ToolbarItem(placement: .cancellationAction) {
//                    Button("Cancel") { dismiss() }.foregroundColor(AppTheme.textSecondary)
//                }
//            }
//            .onAppear {
//                if let c = existing {
//                    name = c.companyName; email = c.contactEmail
//                    phone = c.contactPhone; address = c.address
//                }
//            }
//        }
//    }
//}

import SwiftUI

struct CompanyListView: View {
    @ObservedObject var vm: SupervisorViewModel
    @State private var showForm       = false
    @State private var editingCompany: Company?
    @State private var searchText     = ""

    private var filtered: [Company] {
        searchText.isEmpty ? vm.companies
            : vm.companies.filter {
                $0.companyName.localizedCaseInsensitiveContains(searchText) ||
                $0.contactEmail.localizedCaseInsensitiveContains(searchText)
            }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()
                VStack(spacing: 0) {
                    ThemedSearchBar(text: $searchText, placeholder: "Search companies…")
                        .padding(.horizontal, 16).padding(.top, 12).padding(.bottom, 10)

                    if filtered.isEmpty && !vm.isLoading {
                        Spacer()
                        AppEmptyState(
                            icon:     "building.2",
                            title:    "No Companies",
                            subtitle: "Tap + to add your first company"
                        )
                        Spacer()
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 12) {
                                ForEach(filtered) { company in
                                    NavigationLink {
                                        ContractListView(vm: vm, company: company)
                                    } label: {
                                        companyCard(company)
                                    }
                                    .buttonStyle(.plain)
                                    .accessibilityLabel(
                                        "\(company.companyName), \(company.contactEmail), \(company.address)"
                                    )
                                    .accessibilityHint("Double-tap to view contracts for this company")
                                }
                            }
                            .padding(16)
                        }
                    }
                }
            }
            .navigationTitle("Companies")
            .navAppearance()
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        editingCompany = nil
                        showForm = true
                    } label: {
                        Image(systemName: "plus").foregroundColor(AppTheme.primary)
                    }
                    .accessibilityLabel("Add company")
                    .accessibilityHint("Creates a new company record")
                }
            }
            .sheet(isPresented: $showForm) {
                CompanyFormView(vm: vm, existing: editingCompany)
            }
            .refreshable { await vm.loadCompanies() }
            .task { await vm.loadCompanies() }
            .loadingOverlay(vm.isLoading)
        }
    }

    private func companyCard(_ company: Company) -> some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 10).fill(AppTheme.primarySoft).frame(width: 44, height: 44)
                Image(systemName: "building.2.fill").foregroundColor(AppTheme.primary)
                    .accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(company.companyName)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(AppTheme.textPrimary)
                Text(company.contactEmail)
                    .font(.caption).foregroundColor(AppTheme.textSecondary).lineLimit(1)
                Text(company.address)
                    .font(.caption2).foregroundColor(AppTheme.textTertiary).lineLimit(1)
            }
            Spacer()
            Menu {
                Button {
                    editingCompany = company
                    showForm = true
                } label: {
                    Label("Edit", systemImage: "pencil")
                }
                .accessibilityLabel("Edit \(company.companyName)")

                Button(role: .destructive) {
                    Task { await vm.deleteCompany(company) }
                } label: {
                    Label("Delete", systemImage: "trash")
                }
                .accessibilityLabel("Delete \(company.companyName)")
            } label: {
                Image(systemName: "ellipsis")
                    .foregroundColor(AppTheme.textSecondary)
                    .frame(width: AppTheme.minTouchTarget, height: AppTheme.minTouchTarget)
            }
            .accessibilityLabel("Options for \(company.companyName)")

            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundColor(AppTheme.textTertiary)
                .accessibilityHidden(true)
        }
        .padding(14)
        .appCard()
    }
}

// MARK: - Company Form
struct CompanyFormView: View {
    @ObservedObject var vm: SupervisorViewModel
    var existing: Company?
    @Environment(\.dismiss) private var dismiss

    @State private var name    = ""
    @State private var email   = ""
    @State private var phone   = ""
    @State private var address = ""

    var isEdit: Bool { existing != nil }

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()
                ScrollView {
                    VStack(spacing: 16) {
                        ThemedField(icon: "building.2.fill", placeholder: "Company name", text: $name)
                            .accessibilityHint("Enter the full company name")
                        ThemedField(
                            icon:          "envelope.fill",
                            placeholder:   "Contact email",
                            text:          $email,
                            keyboardType:  .emailAddress,
                            autocapitalize: .never
                        )
                        .accessibilityHint("Enter the company's primary contact email address")
                        ThemedField(
                            icon:         "phone.fill",
                            placeholder:  "Contact phone",
                            text:         $phone,
                            keyboardType: .phonePad
                        )
                        .accessibilityHint("Enter the contact phone number")
                        ThemedField(icon: "mappin", placeholder: "Address", text: $address)
                            .accessibilityHint("Enter the company's physical address")

                        ThemedPrimaryButton(
                            title:     isEdit ? "Update Company" : "Create Company",
                            isEnabled: !name.isEmpty
                        ) {
                            Task {
                                await vm.saveCompany(
                                    name: name, email: email, phone: phone,
                                    address: address, existing: existing
                                )
                                dismiss()
                            }
                        }
                        .padding(.top, 8)
                    }
                    .padding(16)
                }
            }
            .navigationTitle(isEdit ? "Edit Company" : "New Company")
            .navigationBarTitleDisplayMode(.inline)
            .navAppearance()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }.foregroundColor(AppTheme.textSecondary)
                }
            }
            .onAppear {
                if let c = existing {
                    name = c.companyName; email = c.contactEmail
                    phone = c.contactPhone; address = c.address
                }
            }
        }
    }
}
