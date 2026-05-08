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
//                        AppEmptyState(icon: "shippingbox",
//                                      title: "No Requests",
//                                      subtitle: "Technician spare parts requests appear here")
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
//        .navAppearance()
//        .task { await vm.loadSparePartsRequests() }
//        .refreshable { await vm.loadSparePartsRequests() }
//    }
//
//    private func sparePartCard(_ req: SparePartsRequest) -> some View {
//        VStack(alignment: .leading, spacing: 12) {
//            HStack {
//                Text(req.orderNumber).font(.subheadline.weight(.bold)).foregroundColor(AppTheme.textPrimary)
//                Spacer()
//                ThemedChip(
//                    text: req.status,
//                    color: req.status == "APPROVED" ? AppTheme.success
//                        : req.status == "REJECTED" ? AppTheme.danger : AppTheme.warning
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
//                            .background(AppTheme.danger.opacity(0.10), in: RoundedRectangle(cornerRadius: 10))
//                            .overlay(RoundedRectangle(cornerRadius: 10).stroke(AppTheme.danger.opacity(0.3), lineWidth: 1))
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
//                            .background(AppTheme.primary, in: RoundedRectangle(cornerRadius: 10))
//                    }
//                    .buttonStyle(.plain)
//                }
//            }
//        }
//        .padding(14)
//        .appCard()
//    }
//
//    private func detailRow(_ label: String, _ value: String) -> some View {
//        HStack {
//            Text(label).font(.caption).foregroundColor(AppTheme.textSecondary)
//            Spacer()
//            Text(value).font(.caption.weight(.medium)).foregroundColor(AppTheme.textPrimary)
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
//                                Text(specialization).foregroundColor(AppTheme.textPrimary)
//                                Spacer()
//                                Image(systemName: "chevron.up.chevron.down")
//                                    .foregroundColor(AppTheme.textTertiary)
//                            }
//                            .padding(14)
//                            .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: AppTheme.fieldRadius))
//                            .overlay(
//                                RoundedRectangle(cornerRadius: AppTheme.fieldRadius)
//                                    .stroke(AppTheme.border, lineWidth: 1)
//                            )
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
//        .navAppearance()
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
//        .navAppearance()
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
//                Image(systemName: icon).foregroundColor(AppTheme.primary).frame(width: 22)
//                Text(items.first(where: { $0.0 == selection.wrappedValue })?.1 ?? placeholder)
//                    .foregroundColor(selection.wrappedValue.isEmpty ? AppTheme.textTertiary : AppTheme.textPrimary)
//                Spacer()
//                Image(systemName: "chevron.up.chevron.down")
//                    .font(.caption)
//                    .foregroundColor(AppTheme.textTertiary)
//            }
//            .padding(14)
//            .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: AppTheme.fieldRadius))
//            .overlay(
//                RoundedRectangle(cornerRadius: AppTheme.fieldRadius)
//                    .stroke(AppTheme.border, lineWidth: 1)
//            )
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
                        AppEmptyState(
                            icon:     "shippingbox",
                            title:    "No Requests",
                            subtitle: "Technician spare parts requests appear here"
                        )
                        .padding(.top, 60)
                    }
                    ForEach(vm.sparePartsRequests) { req in
                        sparePartCard(req)
                            .accessibilityElement(children: .combine)
                            .accessibilityLabel(
                                "\(req.orderNumber), \(req.itemName), quantity \(req.quantity), requested by \(req.technicianName), status \(req.status.lowercased())"
                            )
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
                    text:  req.status,
                    color: req.status == "APPROVED" ? AppTheme.success
                         : req.status == "REJECTED" ? AppTheme.danger
                         : AppTheme.warning
                )
            }
            detailRow("Item",       req.itemName)
            detailRow("Quantity",   "\(req.quantity)")
            detailRow("Technician", req.technicianName)
            if let notes = req.notes { Text(notes).font(.caption).foregroundColor(AppTheme.textSecondary) }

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
                    .accessibilityLabel("Reject \(req.itemName)")
                    .accessibilityHint("Rejects this spare parts request from \(req.technicianName)")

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
                    .accessibilityLabel("Approve \(req.itemName)")
                    .accessibilityHint("Approves this spare parts request from \(req.technicianName)")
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

    @State private var firstName      = ""
    @State private var lastName       = ""
    @State private var email          = ""
    @State private var password       = ""
    @State private var phone          = ""
    @State private var specialization = "Electrical"

    private let specializations = ["Electrical", "Plumbing", "HVAC", "Civil", "Carpentry", "General"]

    var body: some View {
        ZStack {
            AppBackground()
            ScrollView {
                VStack(spacing: 16) {
                    ThemedField(icon: "person.fill",    placeholder: "First name",   text: $firstName)
                        .accessibilityHint("Enter the technician's first name")
                    ThemedField(icon: "person.fill",    placeholder: "Last name",    text: $lastName)
                        .accessibilityHint("Enter the technician's last name")
                    ThemedField(icon: "phone.fill",     placeholder: "Phone",        text: $phone,    keyboardType: .phonePad)
                        .accessibilityHint("Enter the technician's phone number")
                    ThemedField(icon: "envelope.fill",  placeholder: "Email",        text: $email,    keyboardType: .emailAddress, autocapitalize: .never)
                        .accessibilityHint("Enter the email address used to sign in")
                    ThemedField(icon: "lock.fill",      placeholder: "Password (min 6 chars)", text: $password, isSecure: true)
                        .accessibilityHint("Enter a password of at least 6 characters")

                    VStack(alignment: .leading, spacing: 8) {
                        ThemedSectionHeader(title: "Specialization", icon: "wrench.fill")
                        Menu {
                            ForEach(specializations, id: \.self) { s in Button(s) { specialization = s } }
                        } label: {
                            HStack {
                                Text(specialization).foregroundColor(AppTheme.textPrimary)
                                Spacer()
                                Image(systemName: "chevron.up.chevron.down").foregroundColor(AppTheme.textTertiary)
                            }
                            .padding(14)
                            .frame(minHeight: AppTheme.minTouchTarget)
                            .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: AppTheme.fieldRadius))
                            .overlay(RoundedRectangle(cornerRadius: AppTheme.fieldRadius).stroke(AppTheme.border, lineWidth: 1))
                        }
                        .accessibilityLabel("Specialization: \(specialization)")
                        .accessibilityHint("Select the technician's trade specialization")
                    }

                    ThemedPrimaryButton(
                        title:     "Create Technician",
                        icon:      "person.badge.plus",
                        isLoading: vm.isLoading,
                        isEnabled: !firstName.isEmpty && !email.isEmpty && password.count >= 6
                    ) {
                        Task {
                            await vm.createTechnician(
                                email: email, password: password, firstName: firstName,
                                lastName: lastName, phone: phone, specialization: specialization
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
        .onChange(of: vm.showError) { showing in
            if showing, let msg = vm.errorMessage {
                UIAccessibility.post(notification: .announcement, argument: msg)
            }
        }
    }
}

// MARK: - Create Tenant
struct CreateTenantView: View {
    @ObservedObject var vm: SupervisorViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var firstName         = ""
    @State private var lastName          = ""
    @State private var email             = ""
    @State private var password          = ""
    @State private var phone             = ""
    @State private var selectedCompanyId = ""
    @State private var selectedContractId = ""

    var body: some View {
        ZStack {
            AppBackground()
            ScrollView {
                VStack(spacing: 16) {
                    ThemedField(icon: "person.fill",   placeholder: "First name", text: $firstName)
                        .accessibilityHint("Enter the tenant's first name")
                    ThemedField(icon: "person.fill",   placeholder: "Last name",  text: $lastName)
                        .accessibilityHint("Enter the tenant's last name")
                    ThemedField(icon: "phone.fill",    placeholder: "Phone",      text: $phone, keyboardType: .phonePad)
                        .accessibilityHint("Enter the tenant's phone number")
                    ThemedField(icon: "envelope.fill", placeholder: "Email",      text: $email, keyboardType: .emailAddress, autocapitalize: .never)
                        .accessibilityHint("Enter the email address used to sign in")
                    ThemedField(icon: "lock.fill",     placeholder: "Password (min 6 chars)", text: $password, isSecure: true)
                        .accessibilityHint("Enter a password of at least 6 characters")

                    assignmentMenu(
                        icon:        "building.2.fill",
                        placeholder: "Select company",
                        selection:   $selectedCompanyId,
                        items:       vm.companies.map { ($0.id ?? "", $0.companyName) }
                    )
                    assignmentMenu(
                        icon:        "doc.text.fill",
                        placeholder: "Select contract",
                        selection:   $selectedContractId,
                        items:       vm.contracts
                            .filter { $0.companyId == selectedCompanyId }
                            .map { ($0.id ?? "", $0.contractName) }
                    )

                    ThemedPrimaryButton(
                        title:     "Create Tenant",
                        icon:      "person.crop.circle.badge.plus",
                        isLoading: vm.isLoading,
                        isEnabled: !firstName.isEmpty && !email.isEmpty && password.count >= 6 && !selectedCompanyId.isEmpty
                    ) {
                        Task {
                            await vm.createTenant(
                                email: email, password: password, firstName: firstName,
                                lastName: lastName, phone: phone,
                                companyId: selectedCompanyId, contractId: selectedContractId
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
        .task { await vm.loadCompanies(); await vm.loadContracts() }
        .alert("Success", isPresented: $vm.showSuccess) { Button("OK") { dismiss() } }
            message: { Text(vm.successMessage ?? "") }
        .alert("Error", isPresented: $vm.showError) { Button("OK") {} }
            message: { Text(vm.errorMessage ?? "") }
    }

    private func assignmentMenu(icon: String, placeholder: String, selection: Binding<String>, items: [(String, String)]) -> some View {
        Menu {
            ForEach(items, id: \.0) { id, name in Button(name) { selection.wrappedValue = id } }
        } label: {
            HStack(spacing: 12) {
                Image(systemName: icon).foregroundColor(AppTheme.primary).frame(width: 22)
                    .accessibilityHidden(true)
                Text(items.first(where: { $0.0 == selection.wrappedValue })?.1 ?? placeholder)
                    .foregroundColor(selection.wrappedValue.isEmpty ? AppTheme.textTertiary : AppTheme.textPrimary)
                Spacer()
                Image(systemName: "chevron.up.chevron.down").font(.caption).foregroundColor(AppTheme.textTertiary)
                    .accessibilityHidden(true)
            }
            .padding(14)
            .frame(minHeight: AppTheme.minTouchTarget)
            .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: AppTheme.fieldRadius))
            .overlay(RoundedRectangle(cornerRadius: AppTheme.fieldRadius).stroke(AppTheme.border, lineWidth: 1))
        }
        .accessibilityLabel(items.first(where: { $0.0 == selection.wrappedValue })?.1 ?? placeholder)
        .accessibilityHint("Select from the dropdown")
    }
}
