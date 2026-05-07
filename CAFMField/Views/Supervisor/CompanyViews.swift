////
////import SwiftUI
////
////struct CompanyListView: View {
////    @ObservedObject var vm: SupervisorViewModel
////    @State private var showForm = false
////    @State private var editingCompany: Company?
////
////    var body: some View {
////        NavigationStack {
////            List {
////                if vm.companies.isEmpty && !vm.isLoading {
////                    EmptyStateView(icon: "building.2", title: "No companies", subtitle: "Tap + to add your first company")
////                }
////                ForEach(vm.companies) { company in
////                    NavigationLink {
////                        ContractListView(vm: vm, company: company)
////                    } label: {
////                        VStack(alignment: .leading, spacing: 6) {
////                            Text(company.companyName).font(.headline)
////                            Text(company.contactEmail).font(.caption).foregroundStyle(.secondary)
////                            Text(company.address).font(.caption).foregroundStyle(.tertiary)
////                        }
////                        .padding(.vertical, 4)
////                    }
////                    .swipeActions(edge: .trailing) {
////                        Button(role: .destructive) {
////                            Task { await vm.deleteCompany(company) }
////                        } label: { Label("Delete", systemImage: "trash") }
////
////                        Button {
////                            editingCompany = company
////                            showForm = true
////                        } label: { Label("Edit", systemImage: "pencil") }
////                            .tint(.orange)
////                    }
////                }
////            }
////            .navigationTitle("Companies")
////            .toolbar {
////                ToolbarItem(placement: .primaryAction) {
////                    Button { editingCompany = nil; showForm = true } label: {
////                        Image(systemName: "plus")
////                    }
////                }
////            }
////            .sheet(isPresented: $showForm) {
////                CompanyFormView(vm: vm, existing: editingCompany)
////            }
////            .refreshable { await vm.loadCompanies() }
////            .task { await vm.loadCompanies() }
////            .loadingOverlay(vm.isLoading)
////        }
////    }
////}
////
////struct CompanyFormView: View {
////    @ObservedObject var vm: SupervisorViewModel
////    var existing: Company?
////    @Environment(\.dismiss) private var dismiss
////
////    @State private var name = ""
////    @State private var email = ""
////    @State private var phone = ""
////    @State private var address = ""
////
////    var isEdit: Bool { existing != nil }
////
////    var body: some View {
////        NavigationStack {
////            Form {
////                Section("Company details") {
////                    TextField("Company name", text: $name)
////                    TextField("Contact email", text: $email)
////                        .keyboardType(.emailAddress)
////                        .textInputAutocapitalization(.never)
////                    TextField("Contact phone", text: $phone)
////                        .keyboardType(.phonePad)
////                    TextField("Address", text: $address)
////                }
////            }
////            .navigationTitle(isEdit ? "Edit company" : "New company")
////            .navigationBarTitleDisplayMode(.inline)
////            .toolbar {
////                ToolbarItem(placement: .cancellationAction) {
////                    Button("Cancel") { dismiss() }
////                }
////                ToolbarItem(placement: .confirmationAction) {
////                    Button("Save") {
////                        Task {
////                            await vm.saveCompany(name: name, email: email, phone: phone, address: address, existing: existing)
////                            dismiss()
////                        }
////                    }
////                    .disabled(name.isEmpty)
////                }
////            }
////            .onAppear {
////                if let c = existing {
////                    name = c.companyName; email = c.contactEmail
////                    phone = c.contactPhone; address = c.address
////                }
////            }
////        }
////    }
////}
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
//                        DarkEmptyState(icon: "building.2",
//                                       title: "No Companies",
//                                       subtitle: "Tap + to add your first company")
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
//            .preferredColorScheme(.dark)
//            .toolbarBackground(AppTheme.bgTop, for: .navigationBar)
//            .toolbarBackground(.visible, for: .navigationBar)
//            .toolbarColorScheme(.dark, for: .navigationBar)
//            .toolbar {
//                ToolbarItem(placement: .primaryAction) {
//                    Button {
//                        editingCompany = nil
//                        showForm = true
//                    } label: {
//                        Image(systemName: "plus").foregroundColor(AppTheme.accent)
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
//                    .fill(AppTheme.accentMuted)
//                    .frame(width: 44, height: 44)
//                Image(systemName: "building.2.fill")
//                    .foregroundColor(AppTheme.accent)
//            }
//            VStack(alignment: .leading, spacing: 4) {
//                Text(company.companyName)
//                    .font(.subheadline.weight(.semibold))
//                    .foregroundColor(.white)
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
//        .glassCard()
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
//            .preferredColorScheme(.dark)
//            .toolbarBackground(AppTheme.bgTop, for: .navigationBar)
//            .toolbarBackground(.visible, for: .navigationBar)
//            .toolbarColorScheme(.dark, for: .navigationBar)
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
    @State private var showForm = false
    @State private var editingCompany: Company?
    @State private var searchText = ""

    private var filtered: [Company] {
        if searchText.isEmpty { return vm.companies }
        return vm.companies.filter {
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
                        .padding(.horizontal, 16)
                        .padding(.top, 12)
                        .padding(.bottom, 10)

                    if filtered.isEmpty && !vm.isLoading {
                        Spacer()
                        AppEmptyState(icon: "building.2",
                                      title: "No Companies",
                                      subtitle: "Tap + to add your first company")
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
                RoundedRectangle(cornerRadius: 10)
                    .fill(AppTheme.primarySoft)
                    .frame(width: 44, height: 44)
                Image(systemName: "building.2.fill")
                    .foregroundColor(AppTheme.primary)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(company.companyName)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(AppTheme.textPrimary)
                Text(company.contactEmail)
                    .font(.caption)
                    .foregroundColor(AppTheme.textSecondary)
                    .lineLimit(1)
                Text(company.address)
                    .font(.caption2)
                    .foregroundColor(AppTheme.textTertiary)
                    .lineLimit(1)
            }
            Spacer()
            Menu {
                Button {
                    editingCompany = company
                    showForm = true
                } label: {
                    Label("Edit", systemImage: "pencil")
                }
                Button(role: .destructive) {
                    Task { await vm.deleteCompany(company) }
                } label: {
                    Label("Delete", systemImage: "trash")
                }
            } label: {
                Image(systemName: "ellipsis")
                    .foregroundColor(AppTheme.textSecondary)
                    .padding(8)
            }
            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundColor(AppTheme.textTertiary)
        }
        .padding(14)
        .appCard()
    }
}

struct CompanyFormView: View {
    @ObservedObject var vm: SupervisorViewModel
    var existing: Company?
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var email = ""
    @State private var phone = ""
    @State private var address = ""

    var isEdit: Bool { existing != nil }

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()
                ScrollView {
                    VStack(spacing: 16) {
                        ThemedField(icon: "building.2.fill", placeholder: "Company name", text: $name)
                        ThemedField(icon: "envelope.fill", placeholder: "Contact email", text: $email,
                                    keyboardType: .emailAddress, autocapitalize: .never)
                        ThemedField(icon: "phone.fill", placeholder: "Contact phone", text: $phone,
                                    keyboardType: .phonePad)
                        ThemedField(icon: "mappin", placeholder: "Address", text: $address)

                        ThemedPrimaryButton(title: isEdit ? "Update Company" : "Create Company",
                                            isEnabled: !name.isEmpty) {
                            Task {
                                await vm.saveCompany(name: name, email: email, phone: phone,
                                                     address: address, existing: existing)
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
