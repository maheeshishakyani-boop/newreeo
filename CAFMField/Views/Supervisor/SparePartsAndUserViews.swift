//
//import SwiftUI
//
//// MARK: - Spare Parts Review
//struct SparePartsReviewListView: View {
//    @ObservedObject var vm: SupervisorViewModel
//    @State private var reviewComment = ""
//
//    var body: some View {
//        List {
//            if vm.sparePartsRequests.isEmpty {
//                EmptyStateView(icon: "shippingbox", title: "No requests", subtitle: "Technician spare parts requests appear here")
//            }
//            ForEach(vm.sparePartsRequests) { req in
//                VStack(alignment: .leading, spacing: 10) {
//                    HStack {
//                        Text(req.orderNumber).font(.subheadline.weight(.semibold))
//                        Spacer()
//                        StatusBadge(req.status, color: req.status == "PENDING" ? .orange : req.status == "APPROVED" ? .green : .red)
//                    }
//                    LabeledContent("Item", value: req.itemName)
//                    LabeledContent("Quantity", value: "\(req.quantity)")
//                    LabeledContent("Technician", value: req.technicianName)
//                    if let notes = req.notes { Text(notes).font(.caption).foregroundStyle(.secondary) }
//
//                    if req.status == "PENDING" {
//                        HStack(spacing: 12) {
//                            Button {
//                                Task { await vm.reviewSparePart(req, approved: false, comment: "Rejected") }
//                            } label: { Text("Reject").frame(maxWidth: .infinity) }
//                                .buttonStyle(.bordered).tint(.red)
//                            Button {
//                                Task { await vm.reviewSparePart(req, approved: true, comment: "Approved") }
//                            } label: { Text("Approve").frame(maxWidth: .infinity) }
//                                .buttonStyle(.borderedProminent)
//                        }
//                        .padding(.top, 4)
//                    }
//                }
//                .padding(.vertical, 4)
//            }
//        }
//        .navigationTitle("Spare parts")
//        .task { await vm.loadSparePartsRequests() }
//        .refreshable { await vm.loadSparePartsRequests() }
//    }
//}
//
//// MARK: - Create Technician
//struct CreateTechnicianView: View {
//    @ObservedObject var vm: SupervisorViewModel
//    @Environment(\.dismiss) private var dismiss
//
//    @State private var firstName = ""
//    @State private var lastName = ""
//    @State private var email = ""
//    @State private var password = ""
//    @State private var phone = ""
//    @State private var specialization = "Electrical"
//
//    private let specializations = ["Electrical", "Plumbing", "HVAC", "Civil", "Carpentry", "General"]
//
//    var body: some View {
//        Form {
//            Section("Personal info") {
//                TextField("First name", text: $firstName)
//                TextField("Last name", text: $lastName)
//                TextField("Phone", text: $phone).keyboardType(.phonePad)
//            }
//            Section("Account") {
//                TextField("Email", text: $email)
//                    .keyboardType(.emailAddress).textInputAutocapitalization(.never)
//                SecureField("Password (min 6 chars)", text: $password)
//            }
//            Section("Specialization") {
//                Picker("Specialization", selection: $specialization) {
//                    ForEach(specializations, id: \.self) { Text($0) }
//                }
//            }
//            Section {
//                Button {
//                    Task {
//                        await vm.createTechnician(email: email, password: password, firstName: firstName, lastName: lastName, phone: phone, specialization: specialization)
//                    }
//                } label: {
//                    Text("Create technician").frame(maxWidth: .infinity)
//                }
//                .buttonStyle(.borderedProminent)
//                .disabled(firstName.isEmpty || email.isEmpty || password.count < 6)
//            }
//        }
//        .navigationTitle("Register technician")
//        .loadingOverlay(vm.isLoading)
//        .alert("Success", isPresented: $vm.showSuccess) { Button("OK") { dismiss() } } message: { Text(vm.successMessage ?? "") }
//        .alert("Error", isPresented: $vm.showError) { Button("OK") {} } message: { Text(vm.errorMessage ?? "") }
//    }
//}
//
//// MARK: - Create Tenant
//struct CreateTenantView: View {
//    @ObservedObject var vm: SupervisorViewModel
//    @Environment(\.dismiss) private var dismiss
//
//    @State private var firstName = ""
//    @State private var lastName = ""
//    @State private var email = ""
//    @State private var password = ""
//    @State private var phone = ""
//    @State private var selectedCompanyId = ""
//    @State private var selectedContractId = ""
//
//    var body: some View {
//        Form {
//            Section("Personal info") {
//                TextField("First name", text: $firstName)
//                TextField("Last name", text: $lastName)
//                TextField("Phone", text: $phone).keyboardType(.phonePad)
//            }
//            Section("Account") {
//                TextField("Email", text: $email)
//                    .keyboardType(.emailAddress).textInputAutocapitalization(.never)
//                SecureField("Password (min 6 chars)", text: $password)
//            }
//            Section("Assignment") {
//                Picker("Company", selection: $selectedCompanyId) {
//                    Text("Select...").tag("")
//                    ForEach(vm.companies) { c in
//                        Text(c.companyName).tag(c.id ?? "")
//                    }
//                }
//                Picker("Contract", selection: $selectedContractId) {
//                    Text("Select...").tag("")
//                    ForEach(vm.contracts.filter { $0.companyId == selectedCompanyId }) { c in
//                        Text(c.contractName).tag(c.id ?? "")
//                    }
//                }
//            }
//            Section {
//                Button {
//                    Task {
//                        await vm.createTenant(email: email, password: password, firstName: firstName, lastName: lastName, phone: phone, companyId: selectedCompanyId, contractId: selectedContractId)
//                    }
//                } label: { Text("Create tenant").frame(maxWidth: .infinity) }
//                    .buttonStyle(.borderedProminent)
//                    .disabled(firstName.isEmpty || email.isEmpty || password.count < 6 || selectedCompanyId.isEmpty)
//            }
//        }
//        .navigationTitle("Register tenant")
//        .task {
//            await vm.loadCompanies()
//            await vm.loadContracts()
//        }
//        .loadingOverlay(vm.isLoading)
//        .alert("Success", isPresented: $vm.showSuccess) { Button("OK") { dismiss() } } message: { Text(vm.successMessage ?? "") }
//        .alert("Error", isPresented: $vm.showError) { Button("OK") {} } message: { Text(vm.errorMessage ?? "") }
//    }
//}
//
//
//import SwiftUI
//
//// MARK: - Spare Parts Review
//struct SparePartsReviewListView: View {
//    @ObservedObject var vm: SupervisorViewModel
//
//    var body: some View {
//        ZStack {
//            AppBackground()
//            ScrollView {
//                LazyVStack(spacing: 12) {
//                    if vm.sparePartsRequests.isEmpty && !vm.isLoading {
//                        DarkEmptyState(icon: "shippingbox",
//                                       title: "No Requests",
//                                       subtitle: "Technician spare parts requests appear here")
//                            .padding(.top, 60)
//                    }
//                    ForEach(vm.sparePartsRequests) { req in
//                        sparePartCard(req)
//                    }
//                }
//                .padding(16)
//            }
//        }
//        .navigationTitle("Spare Parts")
//        .preferredColorScheme(.dark)
//        .toolbarBackground(AppTheme.bgTop, for: .navigationBar)
//        .toolbarBackground(.visible, for: .navigationBar)
//        .toolbarColorScheme(.dark, for: .navigationBar)
//        .task { await vm.loadSparePartsRequests() }
//        .refreshable { await vm.loadSparePartsRequests() }
//    }
//
//    private func sparePartCard(_ req: SparePartsRequest) -> some View {
//        VStack(alignment: .leading, spacing: 12) {
//            HStack {
//                Text(req.orderNumber).font(.subheadline.weight(.bold)).foregroundColor(.white)
//                Spacer()
//                ThemedChip(
//                    text: req.status,
//                    color: req.status == "APPROVED" ? AppTheme.success
//                        : req.status == "REJECTED" ? AppTheme.danger : .orange
//                )
//            }
//            detailRow("Item", req.itemName)
//            detailRow("Quantity", "\(req.quantity)")
//            detailRow("Technician", req.technicianName)
//            if let notes = req.notes {
//                Text(notes).font(.caption).foregroundColor(AppTheme.textSecondary)
//            }
//            if req.status == "PENDING" {
//                HStack(spacing: 10) {
//                    Button {
//                        Task { await vm.reviewSparePart(req, approved: false, comment: "Rejected") }
//                    } label: {
//                        Text("Reject")
//                            .font(.subheadline.weight(.semibold))
//                            .foregroundColor(AppTheme.danger)
//                            .frame(maxWidth: .infinity).frame(height: 40)
//                            .background(AppTheme.danger.opacity(0.15), in: RoundedRectangle(cornerRadius: 10))
//                    }
//                    .buttonStyle(.plain)
//
//                    Button {
//                        Task { await vm.reviewSparePart(req, approved: true, comment: "Approved") }
//                    } label: {
//                        Text("Approve")
//                            .font(.subheadline.weight(.semibold))
//                            .foregroundColor(.white)
//                            .frame(maxWidth: .infinity).frame(height: 40)
//                            .background(AppTheme.accent, in: RoundedRectangle(cornerRadius: 10))
//                    }
//                    .buttonStyle(.plain)
//                }
//            }
//        }
//        .padding(14)
//        .glassCard()
//    }
//
//    private func detailRow(_ label: String, _ value: String) -> some View {
//        HStack {
//            Text(label).font(.caption).foregroundColor(AppTheme.textSecondary)
//            Spacer()
//            Text(value).font(.caption.weight(.medium)).foregroundColor(.white)
//        }
//    }
//}
//
//// MARK: - Create Technician
//struct CreateTechnicianView: View {
//    @ObservedObject var vm: SupervisorViewModel
//    @Environment(\.dismiss) private var dismiss
//
//    @State private var firstName = ""
//    @State private var lastName = ""
//    @State private var email = ""
//    @State private var password = ""
//    @State private var phone = ""
//    @State private var specialization = "Electrical"
//
//    private let specializations = ["Electrical", "Plumbing", "HVAC", "Civil", "Carpentry", "General"]
//
//    var body: some View {
//        ZStack {
//            AppBackground()
//            ScrollView {
//                VStack(spacing: 16) {
//                    ThemedField(icon: "person.fill", placeholder: "First name", text: $firstName)
//                    ThemedField(icon: "person.fill", placeholder: "Last name", text: $lastName)
//                    ThemedField(icon: "phone.fill", placeholder: "Phone", text: $phone, keyboardType: .phonePad)
//                    ThemedField(icon: "envelope.fill", placeholder: "Email", text: $email,
//                                keyboardType: .emailAddress, autocapitalize: .never)
//                    ThemedField(icon: "lock.fill", placeholder: "Password (min 6 chars)",
//                                text: $password, isSecure: true)
//
//                    VStack(alignment: .leading, spacing: 8) {
//                        ThemedSectionHeader(title: "Specialization", icon: "wrench.fill")
//                        Menu {
//                            ForEach(specializations, id: \.self) { s in
//                                Button(s) { specialization = s }
//                            }
//                        } label: {
//                            HStack {
//                                Text(specialization).foregroundColor(.white)
//                                Spacer()
//                                Image(systemName: "chevron.up.chevron.down")
//                                    .foregroundColor(AppTheme.textTertiary)
//                            }
//                            .padding(14)
//                            .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: AppTheme.fieldRadius))
//                        }
//                    }
//
//                    ThemedPrimaryButton(
//                        title: "Create Technician",
//                        icon: "person.badge.plus",
//                        isLoading: vm.isLoading,
//                        isEnabled: !firstName.isEmpty && !email.isEmpty && password.count >= 6
//                    ) {
//                        Task {
//                            await vm.createTechnician(
//                                email: email, password: password,
//                                firstName: firstName, lastName: lastName,
//                                phone: phone, specialization: specialization
//                            )
//                        }
//                    }
//                }
//                .padding(16)
//            }
//        }
//        .navigationTitle("Register Technician")
//        .navigationBarTitleDisplayMode(.inline)
//        .preferredColorScheme(.dark)
//        .toolbarBackground(AppTheme.bgTop, for: .navigationBar)
//        .toolbarBackground(.visible, for: .navigationBar)
//        .toolbarColorScheme(.dark, for: .navigationBar)
//        .alert("Success", isPresented: $vm.showSuccess) {
//            Button("OK") { dismiss() }
//        } message: { Text(vm.successMessage ?? "") }
//        .alert("Error", isPresented: $vm.showError) {
//            Button("OK") {}
//        } message: { Text(vm.errorMessage ?? "") }
//    }
//}
//
//// MARK: - Create Tenant
//struct CreateTenantView: View {
//    @ObservedObject var vm: SupervisorViewModel
//    @Environment(\.dismiss) private var dismiss
//
//    @State private var firstName = ""
//    @State private var lastName = ""
//    @State private var email = ""
//    @State private var password = ""
//    @State private var phone = ""
//    @State private var selectedCompanyId = ""
//    @State private var selectedContractId = ""
//
//    var body: some View {
//        ZStack {
//            AppBackground()
//            ScrollView {
//                VStack(spacing: 16) {
//                    ThemedField(icon: "person.fill", placeholder: "First name", text: $firstName)
//                    ThemedField(icon: "person.fill", placeholder: "Last name", text: $lastName)
//                    ThemedField(icon: "phone.fill", placeholder: "Phone", text: $phone, keyboardType: .phonePad)
//                    ThemedField(icon: "envelope.fill", placeholder: "Email", text: $email,
//                                keyboardType: .emailAddress, autocapitalize: .never)
//                    ThemedField(icon: "lock.fill", placeholder: "Password (min 6 chars)",
//                                text: $password, isSecure: true)
//
//                    assignmentMenu(icon: "building.2.fill",
//                                   placeholder: "Select company",
//                                   selection: $selectedCompanyId,
//                                   items: vm.companies.map { ($0.id ?? "", $0.companyName) })
//
//                    assignmentMenu(icon: "doc.text.fill",
//                                   placeholder: "Select contract",
//                                   selection: $selectedContractId,
//                                   items: vm.contracts
//                                       .filter { $0.companyId == selectedCompanyId }
//                                       .map { ($0.id ?? "", $0.contractName) })
//
//                    ThemedPrimaryButton(
//                        title: "Create Tenant",
//                        icon: "person.crop.circle.badge.plus",
//                        isLoading: vm.isLoading,
//                        isEnabled: !firstName.isEmpty && !email.isEmpty
//                                   && password.count >= 6 && !selectedCompanyId.isEmpty
//                    ) {
//                        Task {
//                            await vm.createTenant(
//                                email: email, password: password,
//                                firstName: firstName, lastName: lastName,
//                                phone: phone,
//                                companyId: selectedCompanyId,
//                                contractId: selectedContractId
//                            )
//                        }
//                    }
//                }
//                .padding(16)
//            }
//        }
//        .navigationTitle("Register Tenant")
//        .navigationBarTitleDisplayMode(.inline)
//        .preferredColorScheme(.dark)
//        .toolbarBackground(AppTheme.bgTop, for: .navigationBar)
//        .toolbarBackground(.visible, for: .navigationBar)
//        .toolbarColorScheme(.dark, for: .navigationBar)
//        .task {
//            await vm.loadCompanies()
//            await vm.loadContracts()
//        }
//        .alert("Success", isPresented: $vm.showSuccess) {
//            Button("OK") { dismiss() }
//        } message: { Text(vm.successMessage ?? "") }
//        .alert("Error", isPresented: $vm.showError) {
//            Button("OK") {}
//        } message: { Text(vm.errorMessage ?? "") }
//    }
//
//    private func assignmentMenu(icon: String, placeholder: String, selection: Binding<String>, items: [(String, String)]) -> some View {
//        Menu {
//            ForEach(items, id: \.0) { id, name in
//                Button(name) { selection.wrappedValue = id }
//            }
//        } label: {
//            HStack(spacing: 12) {
//                Image(systemName: icon).foregroundColor(AppTheme.accent).frame(width: 22)
//                Text(items.first(where: { $0.0 == selection.wrappedValue })?.1 ?? placeholder)
//                    .foregroundColor(selection.wrappedValue.isEmpty ? AppTheme.textTertiary : .white)
//                Spacer()
//                Image(systemName: "chevron.up.chevron.down")
//                    .font(.caption)
//                    .foregroundColor(AppTheme.textTertiary)
//            }
//            .padding(14)
//            .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: AppTheme.fieldRadius))
//        }
//    }
//}


import SwiftUI

// MARK: - Spare Parts Review
struct SparePartsReviewListView: View {
    @ObservedObject var vm: SupervisorViewModel

    var body: some View {
        ZStack {
            AppBackground()
            ScrollView {
                LazyVStack(spacing: 12) {
                    if vm.sparePartsRequests.isEmpty && !vm.isLoading {
                        AppEmptyState(icon: "shippingbox",
                                      title: "No Requests",
                                      subtitle: "Technician spare parts requests appear here")
                            .padding(.top, 60)
                    }
                    ForEach(vm.sparePartsRequests) { req in
                        sparePartCard(req)
                    }
                }
                .padding(16)
            }
        }
        .navigationTitle("Spare Parts")
        .navAppearance()
        .task { await vm.loadSparePartsRequests() }
        .refreshable { await vm.loadSparePartsRequests() }
    }

    private func sparePartCard(_ req: SparePartsRequest) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(req.orderNumber).font(.subheadline.weight(.bold)).foregroundColor(AppTheme.textPrimary)
                Spacer()
                ThemedChip(
                    text: req.status,
                    color: req.status == "APPROVED" ? AppTheme.success
                        : req.status == "REJECTED" ? AppTheme.danger : AppTheme.warning
                )
            }
            detailRow("Item", req.itemName)
            detailRow("Quantity", "\(req.quantity)")
            detailRow("Technician", req.technicianName)
            if let notes = req.notes {
                Text(notes).font(.caption).foregroundColor(AppTheme.textSecondary)
            }
            if req.status == "PENDING" {
                HStack(spacing: 10) {
                    Button {
                        Task { await vm.reviewSparePart(req, approved: false, comment: "Rejected") }
                    } label: {
                        Text("Reject")
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(AppTheme.danger)
                            .frame(maxWidth: .infinity).frame(height: 40)
                            .background(AppTheme.danger.opacity(0.10), in: RoundedRectangle(cornerRadius: 10))
                            .overlay(RoundedRectangle(cornerRadius: 10).stroke(AppTheme.danger.opacity(0.3), lineWidth: 1))
                    }
                    .buttonStyle(.plain)

                    Button {
                        Task { await vm.reviewSparePart(req, approved: true, comment: "Approved") }
                    } label: {
                        Text("Approve")
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity).frame(height: 40)
                            .background(AppTheme.primary, in: RoundedRectangle(cornerRadius: 10))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(14)
        .appCard()
    }

    private func detailRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label).font(.caption).foregroundColor(AppTheme.textSecondary)
            Spacer()
            Text(value).font(.caption.weight(.medium)).foregroundColor(AppTheme.textPrimary)
        }
    }
}

// MARK: - Create Technician
struct CreateTechnicianView: View {
    @ObservedObject var vm: SupervisorViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var firstName = ""
    @State private var lastName = ""
    @State private var email = ""
    @State private var password = ""
    @State private var phone = ""
    @State private var specialization = "Electrical"

    private let specializations = ["Electrical", "Plumbing", "HVAC", "Civil", "Carpentry", "General"]

    var body: some View {
        ZStack {
            AppBackground()
            ScrollView {
                VStack(spacing: 16) {
                    ThemedField(icon: "person.fill", placeholder: "First name", text: $firstName)
                    ThemedField(icon: "person.fill", placeholder: "Last name", text: $lastName)
                    ThemedField(icon: "phone.fill", placeholder: "Phone", text: $phone, keyboardType: .phonePad)
                    ThemedField(icon: "envelope.fill", placeholder: "Email", text: $email,
                                keyboardType: .emailAddress, autocapitalize: .never)
                    ThemedField(icon: "lock.fill", placeholder: "Password (min 6 chars)",
                                text: $password, isSecure: true)

                    VStack(alignment: .leading, spacing: 8) {
                        ThemedSectionHeader(title: "Specialization", icon: "wrench.fill")
                        Menu {
                            ForEach(specializations, id: \.self) { s in
                                Button(s) { specialization = s }
                            }
                        } label: {
                            HStack {
                                Text(specialization).foregroundColor(AppTheme.textPrimary)
                                Spacer()
                                Image(systemName: "chevron.up.chevron.down")
                                    .foregroundColor(AppTheme.textTertiary)
                            }
                            .padding(14)
                            .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: AppTheme.fieldRadius))
                            .overlay(
                                RoundedRectangle(cornerRadius: AppTheme.fieldRadius)
                                    .stroke(AppTheme.border, lineWidth: 1)
                            )
                        }
                    }

                    ThemedPrimaryButton(
                        title: "Create Technician",
                        icon: "person.badge.plus",
                        isLoading: vm.isLoading,
                        isEnabled: !firstName.isEmpty && !email.isEmpty && password.count >= 6
                    ) {
                        Task {
                            await vm.createTechnician(
                                email: email, password: password,
                                firstName: firstName, lastName: lastName,
                                phone: phone, specialization: specialization
                            )
                        }
                    }
                }
                .padding(16)
            }
        }
        .navigationTitle("Register Technician")
        .navigationBarTitleDisplayMode(.inline)
        .navAppearance()
        .alert("Success", isPresented: $vm.showSuccess) {
            Button("OK") { dismiss() }
        } message: { Text(vm.successMessage ?? "") }
        .alert("Error", isPresented: $vm.showError) {
            Button("OK") {}
        } message: { Text(vm.errorMessage ?? "") }
    }
}

// MARK: - Create Tenant
struct CreateTenantView: View {
    @ObservedObject var vm: SupervisorViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var firstName = ""
    @State private var lastName = ""
    @State private var email = ""
    @State private var password = ""
    @State private var phone = ""
    @State private var selectedCompanyId = ""
    @State private var selectedContractId = ""

    var body: some View {
        ZStack {
            AppBackground()
            ScrollView {
                VStack(spacing: 16) {
                    ThemedField(icon: "person.fill", placeholder: "First name", text: $firstName)
                    ThemedField(icon: "person.fill", placeholder: "Last name", text: $lastName)
                    ThemedField(icon: "phone.fill", placeholder: "Phone", text: $phone, keyboardType: .phonePad)
                    ThemedField(icon: "envelope.fill", placeholder: "Email", text: $email,
                                keyboardType: .emailAddress, autocapitalize: .never)
                    ThemedField(icon: "lock.fill", placeholder: "Password (min 6 chars)",
                                text: $password, isSecure: true)

                    assignmentMenu(icon: "building.2.fill",
                                   placeholder: "Select company",
                                   selection: $selectedCompanyId,
                                   items: vm.companies.map { ($0.id ?? "", $0.companyName) })

                    assignmentMenu(icon: "doc.text.fill",
                                   placeholder: "Select contract",
                                   selection: $selectedContractId,
                                   items: vm.contracts
                                       .filter { $0.companyId == selectedCompanyId }
                                       .map { ($0.id ?? "", $0.contractName) })

                    ThemedPrimaryButton(
                        title: "Create Tenant",
                        icon: "person.crop.circle.badge.plus",
                        isLoading: vm.isLoading,
                        isEnabled: !firstName.isEmpty && !email.isEmpty
                                   && password.count >= 6 && !selectedCompanyId.isEmpty
                    ) {
                        Task {
                            await vm.createTenant(
                                email: email, password: password,
                                firstName: firstName, lastName: lastName,
                                phone: phone,
                                companyId: selectedCompanyId,
                                contractId: selectedContractId
                            )
                        }
                    }
                }
                .padding(16)
            }
        }
        .navigationTitle("Register Tenant")
        .navigationBarTitleDisplayMode(.inline)
        .navAppearance()
        .task {
            await vm.loadCompanies()
            await vm.loadContracts()
        }
        .alert("Success", isPresented: $vm.showSuccess) {
            Button("OK") { dismiss() }
        } message: { Text(vm.successMessage ?? "") }
        .alert("Error", isPresented: $vm.showError) {
            Button("OK") {}
        } message: { Text(vm.errorMessage ?? "") }
    }

    private func assignmentMenu(icon: String, placeholder: String, selection: Binding<String>, items: [(String, String)]) -> some View {
        Menu {
            ForEach(items, id: \.0) { id, name in
                Button(name) { selection.wrappedValue = id }
            }
        } label: {
            HStack(spacing: 12) {
                Image(systemName: icon).foregroundColor(AppTheme.primary).frame(width: 22)
                Text(items.first(where: { $0.0 == selection.wrappedValue })?.1 ?? placeholder)
                    .foregroundColor(selection.wrappedValue.isEmpty ? AppTheme.textTertiary : AppTheme.textPrimary)
                Spacer()
                Image(systemName: "chevron.up.chevron.down")
                    .font(.caption)
                    .foregroundColor(AppTheme.textTertiary)
            }
            .padding(14)
            .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: AppTheme.fieldRadius))
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.fieldRadius)
                    .stroke(AppTheme.border, lineWidth: 1)
            )
        }
    }
}
