//
//
//import SwiftUI
//import FirebaseCore
//import FirebaseFirestore
//
//// MARK: - Work Request List
//struct WorkRequestReviewListView: View {
//    @ObservedObject var vm: SupervisorViewModel
//    @State private var filterStatus: RequestStatus?
//    @State private var searchText = ""
//    @State private var currentPage = 1
//    private let pageSize = 5
//
//    private var filteredRequests: [WorkRequest] {
//        var r = filterStatus == nil ? vm.workRequests : vm.workRequests.filter { $0.status == filterStatus }
//        if !searchText.isEmpty {
//            r = r.filter {
//                $0.requestNumber.localizedCaseInsensitiveContains(searchText) ||
//                $0.tenantName.localizedCaseInsensitiveContains(searchText) ||
//                ($0.assetName ?? "").localizedCaseInsensitiveContains(searchText)
//            }
//        }
//        return r
//    }
//
//    private var paged: [WorkRequest] {
//        let s = (currentPage - 1) * pageSize
//        let e = min(s + pageSize, filteredRequests.count)
//        guard s < filteredRequests.count else { return [] }
//        return Array(filteredRequests[s..<e])
//    }
//
//    private var totalPages: Int {
//        max(1, Int(ceil(Double(filteredRequests.count) / Double(pageSize))))
//    }
//
//    var body: some View {
//        NavigationStack {
//            ZStack {
//                AppBackground()
//                VStack(spacing: 0) {
//                    VStack(spacing: 12) {
//                        ThemedSearchBar(text: $searchText, placeholder: "Search by ID, tenant, asset…")
//
//                        Picker("Filter", selection: $filterStatus) {
//                            Text("All").tag(nil as RequestStatus?)
//                            ForEach(RequestStatus.allCases, id: \.self) { s in
//                                Text(s.rawValue.capitalized).tag(s as RequestStatus?)
//                            }
//                        }
//                        .pickerStyle(.segmented)
//
//                        HStack {
//                            Text("\(filteredRequests.count) request\(filteredRequests.count == 1 ? "" : "s")")
//                                .font(.caption)
//                                .foregroundColor(AppTheme.textSecondary)
//                            Spacer()
//                        }
//                    }
//                    .padding(.horizontal, 16)
//                    .padding(.top, 12)
//                    .padding(.bottom, 8)
//
//                    if paged.isEmpty && !vm.isLoading {
//                        Spacer()
//                        AppEmptyState(
//                            icon: "doc.text",
//                            title: "No Work Requests",
//                            subtitle: "Requests will appear here when tenants submit them"
//                        )
//                        Spacer()
//                    } else {
//                        ScrollView {
//                            LazyVStack(spacing: 12) {
//                                ForEach(paged) { request in
//                                    NavigationLink {
//                                        WorkRequestReviewDetailView(vm: vm, request: request)
//                                    } label: {
//                                        WorkRequestCard(request: request)
//                                    }
//                                    .buttonStyle(.plain)
//                                }
//                            }
//                            .padding(16)
//                        }
//                    }
//
//                    PaginationView(currentPage: currentPage, totalPages: totalPages) { page in
//                        currentPage = page
//                    }
//                    .background(AppTheme.surface)
//                }
//            }
//            .navigationTitle("Work Requests")
//            .navigationBarTitleDisplayMode(.large)
//            .navAppearance()
//            .refreshable {
//                await vm.loadWorkRequests()
//                currentPage = 1
//            }
//            .task { await vm.loadWorkRequests() }
//            .onChange(of: filterStatus) { _ in currentPage = 1 }
//            .onChange(of: searchText) { _ in currentPage = 1 }
//        }
//    }
//}
//
//// MARK: - Work Request Card
//struct WorkRequestCard: View {
//    let request: WorkRequest
//
//    var body: some View {
//        VStack(alignment: .leading, spacing: 12) {
//            HStack {
//                HStack(spacing: 10) {
//                    ZStack {
//                        RoundedRectangle(cornerRadius: 8)
//                            .fill(Color.reqStatusSoft(request.status))
//                            .frame(width: 38, height: 38)
//                        Image(systemName: "doc.text.fill")
//                            .font(.caption.weight(.bold))
//                            .foregroundColor(Color.reqStatusColor(request.status))
//                    }
//                    VStack(alignment: .leading, spacing: 2) {
//                        Text(request.requestNumber)
//                            .font(.subheadline.weight(.bold))
//                            .foregroundColor(AppTheme.textPrimary)
//                        if let created = request.createdAt?.dateValue() {
//                            Text(created.formatted(date: .abbreviated, time: .shortened))
//                                .font(.caption2)
//                                .foregroundColor(AppTheme.textTertiary)
//                        }
//                    }
//                }
//                Spacer()
//                ThemedChip(text: request.status.rawValue.capitalized,
//                           color: Color.reqStatusColor(request.status),
//                           soft: Color.reqStatusSoft(request.status))
//            }
//
//            Divider().background(AppTheme.divider)
//
//            VStack(spacing: 10) {
//                infoRow(icon: "person.fill", label: "Tenant", value: request.tenantName)
//                if let asset = request.assetName {
//                    infoRow(icon: "wrench.and.screwdriver.fill", label: "Asset", value: asset)
//                }
//                HStack(spacing: 8) {
//                    Image(systemName: "flag.fill")
//                        .font(.caption2)
//                        .foregroundColor(AppTheme.textSecondary)
//                        .frame(width: 18)
//                    Text("Priority")
//                        .font(.caption)
//                        .foregroundColor(AppTheme.textSecondary)
//                    Spacer()
//                    ThemedChip(text: request.priority.rawValue,
//                               color: Color.priColor(request.priority),
//                               soft: Color.priSoft(request.priority))
//                }
//            }
//        }
//        .padding(16)
//        .appCard()
//    }
//
//    private func infoRow(icon: String, label: String, value: String) -> some View {
//        HStack(spacing: 8) {
//            Image(systemName: icon)
//                .font(.caption2)
//                .foregroundColor(AppTheme.textSecondary)
//                .frame(width: 18)
//            Text(label)
//                .font(.caption)
//                .foregroundColor(AppTheme.textSecondary)
//            Spacer()
//            Text(value)
//                .font(.caption.weight(.medium))
//                .foregroundColor(AppTheme.textPrimary)
//                .lineLimit(1)
//        }
//    }
//}
//
//// MARK: - Review Detail
//struct WorkRequestReviewDetailView: View {
//    @ObservedObject var vm: SupervisorViewModel
//    let request: WorkRequest
//    @State private var comment = ""
//    @State private var showCreateOrder = false
//    @Environment(\.dismiss) private var dismiss
//
//    var body: some View {
//        ZStack {
//            AppBackground()
//            ScrollView {
//                VStack(spacing: 20) {
//                    heroSection
//                    requestInfoCard
//                    descriptionCard
//                    if !request.imageUrls.isEmpty { imagesCard }
//                    if let c = request.reviewComment, !c.isEmpty { reviewCommentCard(c) }
//                    if request.status == .PENDING { pendingActionSection }
//                    else if request.status == .APPROVED { createOrderButton }
//                }
//                .padding(16)
//            }
//        }
//        .navigationTitle("Request Details")
//        .navigationBarTitleDisplayMode(.inline)
//        .navAppearance()
//        .sheet(isPresented: $showCreateOrder) {
//            CreateWorkOrderView(vm: vm, request: request)
//        }
//        .loadingOverlay(vm.isLoading)
//    }
//
//    private var heroSection: some View {
//        VStack(spacing: 14) {
//            ZStack {
//                Circle().fill(AppTheme.primarySoft).frame(width: 84, height: 84)
//                Image(systemName: "doc.text.fill")
//                    .font(.system(size: 36))
//                    .foregroundColor(AppTheme.primary)
//            }
//            Text(request.requestNumber)
//                .font(.title2.bold())
//                .foregroundColor(AppTheme.textPrimary)
//            HStack(spacing: 8) {
//                ThemedChip(text: request.status.rawValue.capitalized,
//                           color: Color.reqStatusColor(request.status),
//                           soft: Color.reqStatusSoft(request.status))
//                ThemedChip(text: request.priority.rawValue,
//                           color: Color.priColor(request.priority),
//                           soft: Color.priSoft(request.priority))
//            }
//        }
//        .frame(maxWidth: .infinity)
//        .padding(.vertical, 24)
//        .appCard()
//    }
//
//    private var requestInfoCard: some View {
//        VStack(alignment: .leading, spacing: 14) {
//            ThemedSectionHeader(title: "Request Information", icon: "info.circle.fill")
//            VStack(spacing: 0) {
//                detailRow(icon: "person.fill", label: "Tenant", value: request.tenantName)
//                if let a = request.assetName { detailDivider(); detailRow(icon: "wrench.and.screwdriver.fill", label: "Asset", value: a) }
//                if let t = request.assetTag { detailDivider(); detailRow(icon: "tag.fill", label: "Tag", value: t) }
//                if let d = request.createdAt?.dateValue() {
//                    detailDivider()
//                    detailRow(icon: "calendar", label: "Submitted",
//                              value: d.formatted(date: .abbreviated, time: .shortened))
//                }
//            }
//        }
//        .padding(16)
//        .appCard()
//    }
//
//    private var descriptionCard: some View {
//        VStack(alignment: .leading, spacing: 12) {
//            ThemedSectionHeader(title: "Description", icon: "text.alignleft")
//            Text(request.description)
//                .font(.body)
//                .foregroundColor(AppTheme.textPrimary)
//                .frame(maxWidth: .infinity, alignment: .leading)
//        }
//        .padding(16)
//        .appCard()
//    }
//
//    private var imagesCard: some View {
//        VStack(alignment: .leading, spacing: 12) {
//            ThemedSectionHeader(title: "Attached Photos (\(request.imageUrls.count))", icon: "photo.fill")
//            ScrollView(.horizontal, showsIndicators: false) {
//                HStack(spacing: 10) {
//                    ForEach(request.imageUrls, id: \.self) { url in
//                        RemoteImage(url: url)
//                            .frame(width: 160, height: 160)
//                            .clipShape(RoundedRectangle(cornerRadius: 12))
//                    }
//                }
//            }
//        }
//        .padding(16)
//        .appCard()
//    }
//
//    private func reviewCommentCard(_ text: String) -> some View {
//        VStack(alignment: .leading, spacing: 12) {
//            ThemedSectionHeader(title: "Review Comment", icon: "text.bubble.fill")
//            Text(text)
//                .font(.body)
//                .foregroundColor(AppTheme.textPrimary)
//                .frame(maxWidth: .infinity, alignment: .leading)
//        }
//        .padding(16)
//        .appCard()
//    }
//
//    private var pendingActionSection: some View {
//        VStack(alignment: .leading, spacing: 14) {
//            ThemedSectionHeader(title: "Review Action", icon: "checkmark.seal.fill")
//
//            TextField("", text: $comment,
//                      prompt: Text("Add a comment (optional)…").foregroundColor(AppTheme.textTertiary),
//                      axis: .vertical)
//                .foregroundColor(AppTheme.textPrimary)
//                .lineLimit(3...6)
//                .padding(14)
//                .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: AppTheme.fieldRadius))
//                .overlay(
//                    RoundedRectangle(cornerRadius: AppTheme.fieldRadius)
//                        .stroke(AppTheme.border, lineWidth: 1)
//                )
//
//            HStack(spacing: 12) {
//                Button {
//                    Task {
//                        await vm.reviewRequest(request, approved: false, comment: comment)
//                        dismiss()
//                    }
//                } label: {
//                    HStack(spacing: 6) {
//                        Image(systemName: "xmark.circle.fill")
//                        Text("Reject").fontWeight(.semibold)
//                    }
//                    .foregroundColor(AppTheme.danger)
//                    .frame(maxWidth: .infinity)
//                    .frame(height: 48)
//                    .background(AppTheme.dangerSoft,
//                                in: RoundedRectangle(cornerRadius: AppTheme.fieldRadius))
//                    .overlay(RoundedRectangle(cornerRadius: AppTheme.fieldRadius)
//                        .stroke(AppTheme.danger.opacity(0.3), lineWidth: 1))
//                }
//                .buttonStyle(.plain)
//
//                ThemedPrimaryButton(title: "Approve", icon: "checkmark.circle.fill") {
//                    Task {
//                        await vm.reviewRequest(request, approved: true, comment: comment)
//                        showCreateOrder = true
//                    }
//                }
//            }
//        }
//        .padding(16)
//        .appCard()
//    }
//
//    private var createOrderButton: some View {
//        ThemedPrimaryButton(title: "Create Work Order", icon: "plus.rectangle.fill") {
//            showCreateOrder = true
//        }
//    }
//
//    private func detailRow(icon: String, label: String, value: String) -> some View {
//        HStack(spacing: 12) {
//            Image(systemName: icon)
//                .font(.caption)
//                .foregroundColor(AppTheme.primary)
//                .frame(width: 22)
//            Text(label)
//                .font(.caption)
//                .foregroundColor(AppTheme.textSecondary)
//            Spacer()
//            Text(value)
//                .font(.subheadline.weight(.medium))
//                .foregroundColor(AppTheme.textPrimary)
//                .lineLimit(1)
//        }
//        .padding(.vertical, 10)
//    }
//
//    private func detailDivider() -> some View {
//        Divider().background(AppTheme.divider).padding(.leading, 34)
//    }
//}
//
//// MARK: - Create Work Order
//struct CreateWorkOrderView: View {
//    @ObservedObject var vm: SupervisorViewModel
//    let request: WorkRequest
//    @Environment(\.dismiss) private var dismiss
//
//    @State private var selectedTechId: String?
//    @State private var selectedChecklistId: String?
//    @State private var techSearch = ""
//    @State private var clSearch = ""
//
//    private var filteredTechs: [AppUser] {
//        if techSearch.isEmpty { return vm.technicians }
//        return vm.technicians.filter {
//            $0.fullName.localizedCaseInsensitiveContains(techSearch) ||
//            ($0.specialization ?? "").localizedCaseInsensitiveContains(techSearch)
//        }
//    }
//
//    private var filteredCLs: [Checklist] {
//        if clSearch.isEmpty { return vm.checklists }
//        return vm.checklists.filter { $0.name.localizedCaseInsensitiveContains(clSearch) }
//    }
//
//    var body: some View {
//        NavigationStack {
//            ZStack {
//                AppBackground()
//                ScrollView {
//                    VStack(spacing: 20) {
//                        requestHeader
//                        techSection
//                        checklistSection
//                    }
//                    .padding(16)
//                }
//            }
//            .navigationTitle("Create Work Order")
//            .navigationBarTitleDisplayMode(.inline)
//            .navAppearance()
//            .toolbar {
//                ToolbarItem(placement: .cancellationAction) {
//                    Button("Cancel") { dismiss() }.foregroundColor(AppTheme.textSecondary)
//                }
//                ToolbarItem(placement: .confirmationAction) {
//                    Button("Create") { createOrder() }
//                        .foregroundColor(AppTheme.primary)
//                        .fontWeight(.semibold)
//                        .disabled(selectedTechId == nil || selectedChecklistId == nil)
//                }
//            }
//            .task {
//                await vm.loadTechnicians()
//                await vm.loadChecklists()
//            }
//        }
//    }
//
//    private var requestHeader: some View {
//        VStack(alignment: .leading, spacing: 12) {
//            HStack(spacing: 12) {
//                ZStack {
//                    Circle().fill(AppTheme.primarySoft).frame(width: 44, height: 44)
//                    Image(systemName: "doc.text.fill").foregroundColor(AppTheme.primary)
//                }
//                VStack(alignment: .leading, spacing: 2) {
//                    Text(request.requestNumber)
//                        .font(.subheadline.weight(.bold))
//                        .foregroundColor(AppTheme.textPrimary)
//                    Text(request.priority.rawValue)
//                        .font(.caption)
//                        .foregroundColor(Color.priColor(request.priority))
//                }
//                Spacer()
//            }
//            if let name = request.assetName {
//                Divider().background(AppTheme.divider)
//                HStack {
//                    Image(systemName: "wrench.and.screwdriver.fill")
//                        .font(.caption)
//                        .foregroundColor(AppTheme.textSecondary)
//                    Text(name)
//                        .font(.caption)
//                        .foregroundColor(AppTheme.textSecondary)
//                    Spacer()
//                }
//            }
//        }
//        .padding(16)
//        .appCard()
//    }
//
//    private var techSection: some View {
//        VStack(alignment: .leading, spacing: 12) {
//            HStack {
//                ThemedSectionHeader(title: "Assign Technician", icon: "person.fill")
//                if let t = vm.technicians.first(where: { $0.id == selectedTechId }) {
//                    Text(t.fullName)
//                        .font(.caption.weight(.medium))
//                        .foregroundColor(AppTheme.primary)
//                }
//            }
//            ThemedSearchBar(text: $techSearch, placeholder: "Search technician by name…")
//
//            if filteredTechs.isEmpty {
//                Text(techSearch.isEmpty ? "No technicians available" : "No matching technicians")
//                    .font(.caption)
//                    .foregroundColor(AppTheme.textSecondary)
//                    .frame(maxWidth: .infinity)
//                    .padding(.vertical, 24)
//                    .appCard()
//            } else {
//                VStack(spacing: 8) {
//                    ForEach(filteredTechs.prefix(8)) { tech in
//                        techRow(tech)
//                    }
//                    if filteredTechs.count > 8 {
//                        Text("Showing 8 of \(filteredTechs.count). Refine your search.")
//                            .font(.caption2)
//                            .foregroundColor(AppTheme.textTertiary)
//                    }
//                }
//            }
//        }
//    }
//
//    private func techRow(_ tech: AppUser) -> some View {
//        Button {
//            if tech.isAvailable {
//                selectedTechId = tech.id
//                UIImpactFeedbackGenerator(style: .light).impactOccurred()
//            }
//        } label: {
//            HStack(spacing: 12) {
//                ZStack {
//                    Circle()
//                        .fill(tech.isAvailable ? AppTheme.primarySoft : AppTheme.warningSoft)
//                        .frame(width: 40, height: 40)
//                    Text(String(tech.firstName.prefix(1) + tech.lastName.prefix(1)))
//                        .font(.caption.weight(.bold))
//                        .foregroundColor(tech.isAvailable ? AppTheme.primary : AppTheme.warning)
//                }
//                VStack(alignment: .leading, spacing: 2) {
//                    Text(tech.fullName)
//                        .font(.subheadline.weight(.medium))
//                        .foregroundColor(AppTheme.textPrimary)
//                    Text(tech.specialization ?? "General")
//                        .font(.caption)
//                        .foregroundColor(AppTheme.textSecondary)
//                }
//                Spacer()
//                if !tech.isAvailable {
//                    ThemedChip(text: "Busy", color: AppTheme.warning, soft: AppTheme.warningSoft)
//                }
//                if selectedTechId == tech.id {
//                    Image(systemName: "checkmark.circle.fill")
//                        .foregroundColor(AppTheme.primary)
//                }
//            }
//            .padding(12)
//            .background(
//                selectedTechId == tech.id ? AppTheme.primarySoft : AppTheme.surface,
//                in: RoundedRectangle(cornerRadius: AppTheme.chipRadius)
//            )
//            .overlay(
//                RoundedRectangle(cornerRadius: AppTheme.chipRadius)
//                    .stroke(selectedTechId == tech.id ? AppTheme.primary.opacity(0.4) : AppTheme.border, lineWidth: 1)
//            )
//        }
//        .buttonStyle(.plain)
//        .disabled(!tech.isAvailable)
//        .opacity(tech.isAvailable ? 1 : 0.55)
//    }
//
//    private var checklistSection: some View {
//        VStack(alignment: .leading, spacing: 12) {
//            HStack {
//                ThemedSectionHeader(title: "Assign Checklist", icon: "checklist")
//                if let c = vm.checklists.first(where: { $0.id == selectedChecklistId }) {
//                    Text(c.name)
//                        .font(.caption.weight(.medium))
//                        .foregroundColor(AppTheme.primary)
//                        .lineLimit(1)
//                }
//            }
//            ThemedSearchBar(text: $clSearch, placeholder: "Search checklist by name…")
//
//            if filteredCLs.isEmpty {
//                Text(clSearch.isEmpty ? "No checklists available" : "No matching checklists")
//                    .font(.caption)
//                    .foregroundColor(AppTheme.textSecondary)
//                    .frame(maxWidth: .infinity)
//                    .padding(.vertical, 24)
//                    .appCard()
//            } else {
//                VStack(spacing: 8) {
//                    ForEach(filteredCLs.prefix(8)) { cl in
//                        clRow(cl)
//                    }
//                    if filteredCLs.count > 8 {
//                        Text("Showing 8 of \(filteredCLs.count). Refine your search.")
//                            .font(.caption2)
//                            .foregroundColor(AppTheme.textTertiary)
//                    }
//                }
//            }
//        }
//    }
//
//    private func clRow(_ cl: Checklist) -> some View {
//        Button {
//            selectedChecklistId = cl.id
//            UIImpactFeedbackGenerator(style: .light).impactOccurred()
//        } label: {
//            HStack(spacing: 12) {
//                ZStack {
//                    RoundedRectangle(cornerRadius: 10)
//                        .fill(AppTheme.primarySoft)
//                        .frame(width: 40, height: 40)
//                    Image(systemName: "checklist")
//                        .foregroundColor(AppTheme.primary)
//                }
//                VStack(alignment: .leading, spacing: 2) {
//                    Text(cl.name)
//                        .font(.subheadline.weight(.medium))
//                        .foregroundColor(AppTheme.textPrimary)
//                    Text("\(cl.tasks.count) task\(cl.tasks.count == 1 ? "" : "s")")
//                        .font(.caption)
//                        .foregroundColor(AppTheme.textSecondary)
//                }
//                Spacer()
//                if selectedChecklistId == cl.id {
//                    Image(systemName: "checkmark.circle.fill").foregroundColor(AppTheme.primary)
//                }
//            }
//            .padding(12)
//            .background(
//                selectedChecklistId == cl.id ? AppTheme.primarySoft : AppTheme.surface,
//                in: RoundedRectangle(cornerRadius: AppTheme.chipRadius)
//            )
//            .overlay(
//                RoundedRectangle(cornerRadius: AppTheme.chipRadius)
//                    .stroke(selectedChecklistId == cl.id ? AppTheme.primary.opacity(0.4) : AppTheme.border, lineWidth: 1)
//            )
//        }
//        .buttonStyle(.plain)
//    }
//
//    private func createOrder() {
//        guard let techId = selectedTechId,
//              let clId = selectedChecklistId,
//              let tech = vm.technicians.first(where: { $0.id == techId }),
//              let cl = vm.checklists.first(where: { $0.id == clId }) else { return }
//        Task {
//            await vm.createWorkOrder(
//                request: request,
//                technicianId: techId,
//                technicianName: tech.fullName,
//                checklistId: clId,
//                checklistName: cl.name,
//                checklist: cl
//            )
//            dismiss()
//        }
//    }
//}

import SwiftUI
import FirebaseCore
import FirebaseFirestore

// MARK: - Work Request List
struct WorkRequestReviewListView: View {
    @ObservedObject var vm: SupervisorViewModel
    @State private var filterStatus: RequestStatus?
    @State private var searchText   = ""
    @State private var currentPage  = 1
    private let pageSize = 5

    private var filteredRequests: [WorkRequest] {
        var r = filterStatus == nil ? vm.workRequests : vm.workRequests.filter { $0.status == filterStatus }
        if !searchText.isEmpty {
            r = r.filter {
                $0.requestNumber.localizedCaseInsensitiveContains(searchText) ||
                $0.tenantName.localizedCaseInsensitiveContains(searchText) ||
                ($0.assetName ?? "").localizedCaseInsensitiveContains(searchText)
            }
        }
        return r
    }
    private var paged: [WorkRequest] {
        let s = (currentPage - 1) * pageSize
        let e = min(s + pageSize, filteredRequests.count)
        guard s < filteredRequests.count else { return [] }
        return Array(filteredRequests[s..<e])
    }
    private var totalPages: Int { max(1, Int(ceil(Double(filteredRequests.count) / Double(pageSize)))) }

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()
                VStack(spacing: 0) {
                    VStack(spacing: 12) {
                        ThemedSearchBar(text: $searchText, placeholder: "Search by ID, tenant, asset…")
                        Picker("Filter", selection: $filterStatus) {
                            Text("All").tag(nil as RequestStatus?)
                            ForEach(RequestStatus.allCases, id: \.self) { s in
                                Text(s.rawValue.capitalized).tag(s as RequestStatus?)
                            }
                        }
                        .pickerStyle(.segmented)
                        .accessibilityLabel("Filter by status")
                        .accessibilityHint("Select a status to filter the request list")

                        HStack {
                            Text("\(filteredRequests.count) request\(filteredRequests.count == 1 ? "" : "s")")
                                .font(.caption).foregroundColor(AppTheme.textSecondary)
                            Spacer()
                        }
                    }
                    .padding(.horizontal, 16).padding(.top, 12).padding(.bottom, 8)

                    if paged.isEmpty && !vm.isLoading {
                        Spacer()
                        AppEmptyState(
                            icon:     "doc.text",
                            title:    "No Work Requests",
                            subtitle: "Requests will appear here when tenants submit them"
                        )
                        Spacer()
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 12) {
                                ForEach(paged) { request in
                                    NavigationLink {
                                        WorkRequestReviewDetailView(vm: vm, request: request)
                                    } label: {
                                        WorkRequestCard(request: request)
                                    }
                                    .buttonStyle(.plain)
                                    .accessibilityLabel(
                                        "\(request.requestNumber), from \(request.tenantName), status \(request.status.rawValue.lowercased()), priority \(request.priority.rawValue.lowercased())"
                                    )
                                    .accessibilityHint("Double-tap to review this request")
                                }
                            }
                            .padding(16)
                        }
                    }
                    PaginationView(currentPage: currentPage, totalPages: totalPages) { page in
                        currentPage = page
                    }
                    .background(AppTheme.surface)
                }
            }
            .navigationTitle("Work Requests")
            .navigationBarTitleDisplayMode(.large)
            .navAppearance()
            .refreshable { await vm.loadWorkRequests(); currentPage = 1 }
            .task { await vm.loadWorkRequests() }
            .onChange(of: filterStatus) { _ in currentPage = 1 }
            .onChange(of: searchText)   { _ in currentPage = 1 }
        }
    }
}

// MARK: - Work Request Card
struct WorkRequestCard: View {
    let request: WorkRequest

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                HStack(spacing: 10) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.reqStatusSoft(request.status))
                            .frame(width: 38, height: 38)
                        Image(systemName: "doc.text.fill")
                            .font(.caption.weight(.bold))
                            .foregroundColor(Color.reqStatusColor(request.status))
                            .accessibilityHidden(true)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(request.requestNumber)
                            .font(.subheadline.weight(.bold)).foregroundColor(AppTheme.textPrimary)
                        if let created = request.createdAt?.dateValue() {
                            Text(created.formatted(date: .abbreviated, time: .shortened))
                                .font(.caption2).foregroundColor(AppTheme.textTertiary)
                        }
                    }
                }
                Spacer()
                ThemedChip(
                    text:  request.status.rawValue.capitalized,
                    color: Color.reqStatusColor(request.status),
                    soft:  Color.reqStatusSoft(request.status)
                )
            }
            Divider().background(AppTheme.divider)
            VStack(spacing: 10) {
                infoRow(icon: "person.fill",                 label: "Tenant",   value: request.tenantName)
                if let asset = request.assetName {
                    infoRow(icon: "wrench.and.screwdriver.fill", label: "Asset", value: asset)
                }
                HStack(spacing: 8) {
                    Image(systemName: "flag.fill").font(.caption2).foregroundColor(AppTheme.textSecondary).frame(width: 18)
                        .accessibilityHidden(true)
                    Text("Priority").font(.caption).foregroundColor(AppTheme.textSecondary)
                    Spacer()
                    ThemedChip(
                        text:  request.priority.rawValue,
                        color: Color.priColor(request.priority),
                        soft:  Color.priSoft(request.priority)
                    )
                }
            }
        }
        .padding(16)
        .appCard()
    }

    private func infoRow(icon: String, label: String, value: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon).font(.caption2).foregroundColor(AppTheme.textSecondary).frame(width: 18)
                .accessibilityHidden(true)
            Text(label).font(.caption).foregroundColor(AppTheme.textSecondary)
            Spacer()
            Text(value).font(.caption.weight(.medium)).foregroundColor(AppTheme.textPrimary).lineLimit(1)
        }
    }
}

// MARK: - Review Detail
//struct WorkRequestReviewDetailView: View {
//    @ObservedObject var vm: SupervisorViewModel
//    let request: WorkRequest
//    @State private var comment        = ""
//    @State private var showCreateOrder = false
//    @Environment(\.dismiss) private var dismiss
//
//    var body: some View {
//        ZStack {
//            AppBackground()
//            ScrollView {
//                VStack(spacing: 20) {
//                    heroSection
//                    requestInfoCard
//                    descriptionCard
//                    if !request.imageUrls.isEmpty { imagesCard }
//                    if let c = request.reviewComment, !c.isEmpty { reviewCommentCard(c) }
//                    if request.status == .PENDING { pendingActionSection }
//                    else if request.status == .APPROVED { createOrderButton }
//                }
//                .padding(16)
//            }
//        }
//        .navigationTitle("Request Details")
//        .navigationBarTitleDisplayMode(.inline)
//        .navAppearance()
//        .sheet(isPresented: $showCreateOrder) { CreateWorkOrderView(vm: vm, request: request) }
//        .loadingOverlay(vm.isLoading)
//    }
//
//    private var heroSection: some View {
//        VStack(spacing: 14) {
//            ZStack {
//                Circle().fill(AppTheme.primarySoft).frame(width: 84, height: 84)
//                Image(systemName: "doc.text.fill").font(.system(size: 36)).foregroundColor(AppTheme.primary)
//                    .accessibilityHidden(true)
//            }
//            Text(request.requestNumber).font(.title2.bold()).foregroundColor(AppTheme.textPrimary)
//            HStack(spacing: 8) {
//                ThemedChip(
//                    text:  request.status.rawValue.capitalized,
//                    color: Color.reqStatusColor(request.status),
//                    soft:  Color.reqStatusSoft(request.status)
//                )
//                ThemedChip(
//                    text:  request.priority.rawValue,
//                    color: Color.priColor(request.priority),
//                    soft:  Color.priSoft(request.priority)
//                )
//            }
//        }
//        .frame(maxWidth: .infinity)
//        .padding(.vertical, 24)
//        .appCard()
//        .accessibilityElement(children: .combine)
//        .accessibilityLabel(
//            "\(request.requestNumber), status \(request.status.rawValue.lowercased()), priority \(request.priority.rawValue.lowercased())"
//        )
//    }
//
//    private var requestInfoCard: some View {
//        VStack(alignment: .leading, spacing: 14) {
//            ThemedSectionHeader(title: "Request Information", icon: "info.circle.fill")
//            VStack(spacing: 0) {
//                detailRow(icon: "person.fill",                 label: "Tenant",    value: request.tenantName)
//                if let a = request.assetName {
//                    detailDivider()
//                    detailRow(icon: "wrench.and.screwdriver.fill", label: "Asset", value: a)
//                }
//                if let t = request.assetTag {
//                    detailDivider()
//                    detailRow(icon: "tag.fill",                label: "Tag",       value: t)
//                }
//                if let d = request.createdAt?.dateValue() {
//                    detailDivider()
//                    detailRow(icon: "calendar",                label: "Submitted", value: d.formatted(date: .abbreviated, time: .shortened))
//                }
//            }
//        }
//        .padding(16).appCard()
//    }
//
//    private var descriptionCard: some View {
//        VStack(alignment: .leading, spacing: 12) {
//            ThemedSectionHeader(title: "Description", icon: "text.alignleft")
//            Text(request.description)
//                .font(.body).foregroundColor(AppTheme.textPrimary).frame(maxWidth: .infinity, alignment: .leading)
//        }
//        .padding(16).appCard()
//    }
//
//    private var imagesCard: some View {
//        VStack(alignment: .leading, spacing: 12) {
//            ThemedSectionHeader(title: "Attached Photos (\(request.imageUrls.count))", icon: "photo.fill")
//            ScrollView(.horizontal, showsIndicators: false) {
//                HStack(spacing: 10) {
//                    ForEach(Array(request.imageUrls.enumerated()), id: \.offset) { idx, url in
//                        RemoteImage(url: url, altText: "Attached photo \(idx + 1) of \(request.imageUrls.count)")
//                            .frame(width: 160, height: 160)
//                            .clipShape(RoundedRectangle(cornerRadius: 12))
//                    }
//                }
//            }
//        }
//        .padding(16).appCard()
//    }
//
//    private func reviewCommentCard(_ text: String) -> some View {
//        VStack(alignment: .leading, spacing: 12) {
//            ThemedSectionHeader(title: "Review Comment", icon: "text.bubble.fill")
//            Text(text).font(.body).foregroundColor(AppTheme.textPrimary).frame(maxWidth: .infinity, alignment: .leading)
//        }
//        .padding(16).appCard()
//    }
//
//    private var pendingActionSection: some View {
//        VStack(alignment: .leading, spacing: 14) {
//            ThemedSectionHeader(title: "Review Action", icon: "checkmark.seal.fill")
//            TextField(
//                "",
//                text:   $comment,
//                prompt: Text("Add a comment (optional)…").foregroundColor(AppTheme.textTertiary),
//                axis:   .vertical
//            )
//            .foregroundColor(AppTheme.textPrimary)
//            .lineLimit(3...6)
//            .padding(14)
//            .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: AppTheme.fieldRadius))
//            .overlay(RoundedRectangle(cornerRadius: AppTheme.fieldRadius).stroke(AppTheme.border, lineWidth: 1))
//            .accessibilityLabel("Review comment")
//            .accessibilityHint("Optional comment to include with your approval or rejection")
//
//            HStack(spacing: 12) {
//                Button {
//                    Task { await vm.reviewRequest(request, approved: false, comment: comment); dismiss() }
//                } label: {
//                    HStack(spacing: 6) {
//                        Image(systemName: "xmark.circle.fill").accessibilityHidden(true)
//                        Text("Reject").fontWeight(.semibold)
//                    }
//                    .foregroundColor(AppTheme.danger)
//                    .frame(maxWidth: .infinity).frame(height: 48)
//                    .background(AppTheme.dangerSoft, in: RoundedRectangle(cornerRadius: AppTheme.fieldRadius))
//                    .overlay(RoundedRectangle(cornerRadius: AppTheme.fieldRadius).stroke(AppTheme.danger.opacity(0.3), lineWidth: 1))
//                }
//                .buttonStyle(.plain)
//                .accessibilityLabel("Reject request")
//                .accessibilityHint("Rejects \(request.requestNumber) and notifies the tenant")
//
//                ThemedPrimaryButton(title: "Approve", icon: "checkmark.circle.fill") {
//                    Task { await vm.reviewRequest(request, approved: true, comment: comment); showCreateOrder = true }
//                }
//                .accessibilityHint("Approves \(request.requestNumber) and opens work order creation")
//            }
//        }
//        .padding(16).appCard()
//    }
//
//    private var createOrderButton: some View {
//        ThemedPrimaryButton(title: "Create Work Order", icon: "plus.rectangle.fill") {
//            showCreateOrder = true
//        }
//        .accessibilityHint("Opens the form to create a work order for this approved request")
//    }
//
//    private func detailRow(icon: String, label: String, value: String) -> some View {
//        HStack(spacing: 12) {
//            Image(systemName: icon).font(.caption).foregroundColor(AppTheme.primary).frame(width: 22)
//                .accessibilityHidden(true)
//            Text(label).font(.caption).foregroundColor(AppTheme.textSecondary)
//            Spacer()
//            Text(value).font(.subheadline.weight(.medium)).foregroundColor(AppTheme.textPrimary).lineLimit(1)
//        }
//        .padding(.vertical, 10)
//    }
//    private func detailDivider() -> some View {
//        Divider().background(AppTheme.divider).padding(.leading, 34)
//    }
//}

struct WorkRequestReviewDetailView: View {
    @ObservedObject var vm: SupervisorViewModel
    let request: WorkRequest
    @State private var comment        = ""
    @State private var showCreateOrder = false
    @State private var workOrderCreated = false
    @State private var navigateBack = false
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            AppBackground()
            ScrollView {
                VStack(spacing: 20) {
                    heroSection
                    requestInfoCard
                    descriptionCard
                    if !request.imageUrls.isEmpty { imagesCard }
                    if let c = request.reviewComment, !c.isEmpty { reviewCommentCard(c) }
                    if request.status == .PENDING { pendingActionSection }
                    else if request.status == .APPROVED && !workOrderCreated { createOrderButton }
                    else if request.status == .APPROVED && workOrderCreated {
                        successSection
                    }
                }
                .padding(16)
            }
        }
        .navigationTitle("Request Details")
        .navigationBarTitleDisplayMode(.inline)
        .navAppearance()
        .sheet(isPresented: $showCreateOrder) {
            CreateWorkOrderView(vm: vm, request: request) {
                // This closure runs when work order is created
                Task {
                    await vm.refreshWorkRequest(request)
                    workOrderCreated = true
                    
                    UIAccessibility.post(
                        notification: .announcement,
                        argument: "Work order created successfully. Returning to dashboard."
                    )
                    
                    // Wait 1.5 seconds to show success message then dismiss
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                        dismiss()
                    }
                }
            }
        }
        .loadingOverlay(vm.isLoading)
    }

    private var heroSection: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle().fill(AppTheme.primarySoft).frame(width: 84, height: 84)
                Image(systemName: "doc.text.fill").font(.system(size: 36)).foregroundColor(AppTheme.primary)
                    .accessibilityHidden(true)
            }
            Text(request.requestNumber).font(.title2.bold()).foregroundColor(AppTheme.textPrimary)
            HStack(spacing: 8) {
                ThemedChip(
                    text:  request.status.rawValue.capitalized,
                    color: Color.reqStatusColor(request.status),
                    soft:  Color.reqStatusSoft(request.status)
                )
                ThemedChip(
                    text:  request.priority.rawValue,
                    color: Color.priColor(request.priority),
                    soft:  Color.priSoft(request.priority)
                )
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .appCard()
        .accessibilityElement(children: .combine)
        .accessibilityLabel(
            "\(request.requestNumber), status \(request.status.rawValue.lowercased()), priority \(request.priority.rawValue.lowercased())"
        )
    }

    private var requestInfoCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            ThemedSectionHeader(title: "Request Information", icon: "info.circle.fill")
            VStack(spacing: 0) {
                detailRow(icon: "person.fill",                 label: "Tenant",    value: request.tenantName)
                if let a = request.assetName {
                    detailDivider()
                    detailRow(icon: "wrench.and.screwdriver.fill", label: "Asset", value: a)
                }
                if let t = request.assetTag {
                    detailDivider()
                    detailRow(icon: "tag.fill",                label: "Tag",       value: t)
                }
                if let d = request.createdAt?.dateValue() {
                    detailDivider()
                    detailRow(icon: "calendar",                label: "Submitted", value: d.formatted(date: .abbreviated, time: .shortened))
                }
            }
        }
        .padding(16).appCard()
    }

    private var descriptionCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            ThemedSectionHeader(title: "Description", icon: "text.alignleft")
            Text(request.description)
                .font(.body).foregroundColor(AppTheme.textPrimary).frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(16).appCard()
    }

    private var imagesCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            ThemedSectionHeader(title: "Attached Photos (\(request.imageUrls.count))", icon: "photo.fill")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(Array(request.imageUrls.enumerated()), id: \.offset) { idx, url in
                        RemoteImage(url: url, altText: "Attached photo \(idx + 1) of \(request.imageUrls.count)")
                            .frame(width: 160, height: 160)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
            }
        }
        .padding(16).appCard()
    }

    private func reviewCommentCard(_ text: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            ThemedSectionHeader(title: "Review Comment", icon: "text.bubble.fill")
            Text(text).font(.body).foregroundColor(AppTheme.textPrimary).frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(16).appCard()
    }

    private var pendingActionSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            ThemedSectionHeader(title: "Review Action", icon: "checkmark.seal.fill")
            TextField(
                "",
                text:   $comment,
                prompt: Text("Add a comment (optional)…").foregroundColor(AppTheme.textTertiary),
                axis:   .vertical
            )
            .foregroundColor(AppTheme.textPrimary)
            .lineLimit(3...6)
            .padding(14)
            .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: AppTheme.fieldRadius))
            .overlay(RoundedRectangle(cornerRadius: AppTheme.fieldRadius).stroke(AppTheme.border, lineWidth: 1))
            .accessibilityLabel("Review comment")
            .accessibilityHint("Optional comment to include with your approval or rejection")

            HStack(spacing: 12) {
                Button {
                    Task { await vm.reviewRequest(request, approved: false, comment: comment); dismiss() }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "xmark.circle.fill").accessibilityHidden(true)
                        Text("Reject").fontWeight(.semibold)
                    }
                    .foregroundColor(AppTheme.danger)
                    .frame(maxWidth: .infinity).frame(height: 48)
                    .background(AppTheme.dangerSoft, in: RoundedRectangle(cornerRadius: AppTheme.fieldRadius))
                    .overlay(RoundedRectangle(cornerRadius: AppTheme.fieldRadius).stroke(AppTheme.danger.opacity(0.3), lineWidth: 1))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Reject request")
                .accessibilityHint("Rejects \(request.requestNumber) and notifies the tenant")

                ThemedPrimaryButton(title: "Approve", icon: "checkmark.circle.fill") {
                    Task {
                        await vm.reviewRequest(request, approved: true, comment: comment)
                        showCreateOrder = true
                    }
                }
                .accessibilityHint("Approves \(request.requestNumber) and opens work order creation")
            }
        }
        .padding(16).appCard()
    }

    private var createOrderButton: some View {
        ThemedPrimaryButton(title: "Create Work Order", icon: "plus.rectangle.fill") {
            showCreateOrder = true
        }
        .accessibilityHint("Opens the form to create a work order for this approved request")
    }
    
    private var successSection: some View {
        VStack(spacing: 12) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 50))
                .foregroundColor(AppTheme.success)
                .accessibilityHidden(true)
            Text("Work Order Created Successfully!")
                .font(.headline)
                .foregroundColor(AppTheme.success)
            Text("Returning to dashboard...")
                .font(.caption)
                .foregroundColor(AppTheme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .appCard()
    }

    private func detailRow(icon: String, label: String, value: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon).font(.caption).foregroundColor(AppTheme.primary).frame(width: 22)
                .accessibilityHidden(true)
            Text(label).font(.caption).foregroundColor(AppTheme.textSecondary)
            Spacer()
            Text(value).font(.subheadline.weight(.medium)).foregroundColor(AppTheme.textPrimary).lineLimit(1)
        }
        .padding(.vertical, 10)
    }
    
    private func detailDivider() -> some View {
        Divider().background(AppTheme.divider).padding(.leading, 34)
    }
}

// MARK: - Create Work Order
//struct CreateWorkOrderView: View {
//    @ObservedObject var vm: SupervisorViewModel
//    let request: WorkRequest
//    @Environment(\.dismiss) private var dismiss
//
//    @State private var selectedTechId:       String?
//    @State private var selectedChecklistId:  String?
//    @State private var techSearch            = ""
//    @State private var clSearch              = ""
//
//    private var filteredTechs: [AppUser] {
//        techSearch.isEmpty ? vm.technicians
//            : vm.technicians.filter {
//                $0.fullName.localizedCaseInsensitiveContains(techSearch) ||
//                ($0.specialization ?? "").localizedCaseInsensitiveContains(techSearch)
//            }
//    }
//    private var filteredCLs: [Checklist] {
//        clSearch.isEmpty ? vm.checklists
//            : vm.checklists.filter { $0.name.localizedCaseInsensitiveContains(clSearch) }
//    }
//
//    var body: some View {
//        NavigationStack {
//            ZStack {
//                AppBackground()
//                ScrollView {
//                    VStack(spacing: 20) {
//                        requestHeader
//                        techSection
//                        checklistSection
//                    }
//                    .padding(16)
//                }
//            }
//            .navigationTitle("Create Work Order")
//            .navigationBarTitleDisplayMode(.inline)
//            .navAppearance()
//            .toolbar {
//                ToolbarItem(placement: .cancellationAction) {
//                    Button("Cancel") { dismiss() }.foregroundColor(AppTheme.textSecondary)
//                }
//                ToolbarItem(placement: .confirmationAction) {
//                    Button("Create") { createOrder() }
//                        .foregroundColor(AppTheme.primary).fontWeight(.semibold)
//                        .disabled(selectedTechId == nil || selectedChecklistId == nil)
//                        .accessibilityLabel("Create work order")
//                        .accessibilityHint(
//                            selectedTechId == nil ? "Select a technician first"
//                            : selectedChecklistId == nil ? "Select a checklist first"
//                            : "Creates the work order and assigns it"
//                        )
//                }
//            }
//            .task { await vm.loadTechnicians(); await vm.loadChecklists() }
//        }
//    }
//
//    private var requestHeader: some View {
//        VStack(alignment: .leading, spacing: 12) {
//            HStack(spacing: 12) {
//                ZStack {
//                    Circle().fill(AppTheme.primarySoft).frame(width: 44, height: 44)
//                    Image(systemName: "doc.text.fill").foregroundColor(AppTheme.primary)
//                        .accessibilityHidden(true)
//                }
//                VStack(alignment: .leading, spacing: 2) {
//                    Text(request.requestNumber).font(.subheadline.weight(.bold)).foregroundColor(AppTheme.textPrimary)
//                    Text(request.priority.rawValue).font(.caption).foregroundColor(Color.priColor(request.priority))
//                }
//                Spacer()
//            }
//            if let name = request.assetName {
//                Divider().background(AppTheme.divider)
//                HStack {
//                    Image(systemName: "wrench.and.screwdriver.fill").font(.caption).foregroundColor(AppTheme.textSecondary)
//                        .accessibilityHidden(true)
//                    Text(name).font(.caption).foregroundColor(AppTheme.textSecondary)
//                    Spacer()
//                }
//            }
//        }
//        .padding(16).appCard()
//        .accessibilityElement(children: .combine)
//        .accessibilityLabel(
//            "Request \(request.requestNumber), priority \(request.priority.rawValue)\(request.assetName.map { ", asset \($0)" } ?? "")"
//        )
//    }
//
//    private var techSection: some View {
//        VStack(alignment: .leading, spacing: 12) {
//            HStack {
//                ThemedSectionHeader(title: "Assign Technician", icon: "person.fill")
//                if let t = vm.technicians.first(where: { $0.id == selectedTechId }) {
//                    Text(t.fullName).font(.caption.weight(.medium)).foregroundColor(AppTheme.primary)
//                }
//            }
//            ThemedSearchBar(text: $techSearch, placeholder: "Search technician by name…")
//
//            if filteredTechs.isEmpty {
//                Text(techSearch.isEmpty ? "No technicians available" : "No matching technicians")
//                    .font(.caption).foregroundColor(AppTheme.textSecondary)
//                    .frame(maxWidth: .infinity).padding(.vertical, 24).appCard()
//            } else {
//                VStack(spacing: 8) {
//                    ForEach(filteredTechs.prefix(8)) { tech in techRow(tech) }
//                    if filteredTechs.count > 8 {
//                        Text("Showing 8 of \(filteredTechs.count). Refine your search.")
//                            .font(.caption2).foregroundColor(AppTheme.textTertiary)
//                    }
//                }
//            }
//        }
//    }
//
//    private func techRow(_ tech: AppUser) -> some View {
//        Button {
//            if tech.isAvailable {
//                selectedTechId = tech.id
//                UIImpactFeedbackGenerator(style: .light).impactOccurred()
//            }
//        } label: {
//            HStack(spacing: 12) {
//                ZStack {
//                    Circle()
//                        .fill(tech.isAvailable ? AppTheme.primarySoft : AppTheme.warningSoft)
//                        .frame(width: 40, height: 40)
//                    Text(String(tech.firstName.prefix(1) + tech.lastName.prefix(1)))
//                        .font(.caption.weight(.bold))
//                        .foregroundColor(tech.isAvailable ? AppTheme.primary : AppTheme.warning)
//                }
//                .accessibilityHidden(true)
//                VStack(alignment: .leading, spacing: 2) {
//                    Text(tech.fullName).font(.subheadline.weight(.medium)).foregroundColor(AppTheme.textPrimary)
//                    Text(tech.specialization ?? "General").font(.caption).foregroundColor(AppTheme.textSecondary)
//                }
//                Spacer()
//                if !tech.isAvailable {
//                    ThemedChip(text: "Busy", color: AppTheme.warning, soft: AppTheme.warningSoft)
//                }
//                if selectedTechId == tech.id {
//                    Image(systemName: "checkmark.circle.fill").foregroundColor(AppTheme.primary)
//                        .accessibilityHidden(true)
//                }
//            }
//            .padding(12)
//            .frame(minHeight: AppTheme.minTouchTarget)
//            .background(
//                selectedTechId == tech.id ? AppTheme.primarySoft : AppTheme.surface,
//                in: RoundedRectangle(cornerRadius: AppTheme.chipRadius)
//            )
//            .overlay(
//                RoundedRectangle(cornerRadius: AppTheme.chipRadius)
//                    .stroke(selectedTechId == tech.id ? AppTheme.primary.opacity(0.4) : AppTheme.border, lineWidth: 1)
//            )
//        }
//        .buttonStyle(.plain)
//        .disabled(!tech.isAvailable)
//        .opacity(tech.isAvailable ? 1 : 0.55)
//        .accessibilityLabel("\(tech.fullName), \(tech.specialization ?? "General")\(tech.isAvailable ? "" : ", unavailable")")
//        .accessibilityValue(selectedTechId == tech.id ? "Selected" : "")
//        .accessibilityHint(tech.isAvailable ? "Double-tap to assign this technician" : "This technician is currently busy")
//        .accessibilityAddTraits(selectedTechId == tech.id ? [.isSelected] : [])
//    }
//
//    private var checklistSection: some View {
//        VStack(alignment: .leading, spacing: 12) {
//            HStack {
//                ThemedSectionHeader(title: "Assign Checklist", icon: "checklist")
//                if let c = vm.checklists.first(where: { $0.id == selectedChecklistId }) {
//                    Text(c.name).font(.caption.weight(.medium)).foregroundColor(AppTheme.primary).lineLimit(1)
//                }
//            }
//            ThemedSearchBar(text: $clSearch, placeholder: "Search checklist by name…")
//
//            if filteredCLs.isEmpty {
//                Text(clSearch.isEmpty ? "No checklists available" : "No matching checklists")
//                    .font(.caption).foregroundColor(AppTheme.textSecondary)
//                    .frame(maxWidth: .infinity).padding(.vertical, 24).appCard()
//            } else {
//                VStack(spacing: 8) {
//                    ForEach(filteredCLs.prefix(8)) { cl in clRow(cl) }
//                    if filteredCLs.count > 8 {
//                        Text("Showing 8 of \(filteredCLs.count). Refine your search.")
//                            .font(.caption2).foregroundColor(AppTheme.textTertiary)
//                    }
//                }
//            }
//        }
//    }
//
//    private func clRow(_ cl: Checklist) -> some View {
//        Button {
//            selectedChecklistId = cl.id
//            UIImpactFeedbackGenerator(style: .light).impactOccurred()
//        } label: {
//            HStack(spacing: 12) {
//                ZStack {
//                    RoundedRectangle(cornerRadius: 10).fill(AppTheme.primarySoft).frame(width: 40, height: 40)
//                    Image(systemName: "checklist").foregroundColor(AppTheme.primary)
//                        .accessibilityHidden(true)
//                }
//                VStack(alignment: .leading, spacing: 2) {
//                    Text(cl.name).font(.subheadline.weight(.medium)).foregroundColor(AppTheme.textPrimary)
//                    Text("\(cl.tasks.count) task\(cl.tasks.count == 1 ? "" : "s")").font(.caption).foregroundColor(AppTheme.textSecondary)
//                }
//                Spacer()
//                if selectedChecklistId == cl.id {
//                    Image(systemName: "checkmark.circle.fill").foregroundColor(AppTheme.primary)
//                        .accessibilityHidden(true)
//                }
//            }
//            .padding(12)
//            .frame(minHeight: AppTheme.minTouchTarget)
//            .background(
//                selectedChecklistId == cl.id ? AppTheme.primarySoft : AppTheme.surface,
//                in: RoundedRectangle(cornerRadius: AppTheme.chipRadius)
//            )
//            .overlay(
//                RoundedRectangle(cornerRadius: AppTheme.chipRadius)
//                    .stroke(selectedChecklistId == cl.id ? AppTheme.primary.opacity(0.4) : AppTheme.border, lineWidth: 1)
//            )
//        }
//        .buttonStyle(.plain)
//        .accessibilityLabel("\(cl.name), \(cl.tasks.count) tasks")
//        .accessibilityValue(selectedChecklistId == cl.id ? "Selected" : "")
//        .accessibilityHint("Double-tap to assign this checklist")
//        .accessibilityAddTraits(selectedChecklistId == cl.id ? [.isSelected] : [])
//    }
//
//    private func createOrder() {
//        guard let techId = selectedTechId, let clId = selectedChecklistId,
//              let tech = vm.technicians.first(where: { $0.id == techId }),
//              let cl   = vm.checklists.first(where: { $0.id == clId }) else { return }
//        Task {
//            await vm.createWorkOrder(
//                request: request, technicianId: techId, technicianName: tech.fullName,
//                checklistId: clId, checklistName: cl.name, checklist: cl
//            )
//            UIAccessibility.post(notification: .announcement, argument: "Work order created and assigned to \(tech.fullName)")
//            dismiss()
//        }
//    }
//}


struct CreateWorkOrderView: View {
    @ObservedObject var vm: SupervisorViewModel
    let request: WorkRequest
    let onWorkOrderCreated: (() -> Void)?  // Add this callback parameter
    @Environment(\.dismiss) private var dismiss

    @State private var selectedTechId:       String?
    @State private var selectedChecklistId:  String?
    @State private var techSearch            = ""
    @State private var clSearch              = ""

    private var filteredTechs: [AppUser] {
        techSearch.isEmpty ? vm.technicians
            : vm.technicians.filter {
                $0.fullName.localizedCaseInsensitiveContains(techSearch) ||
                ($0.specialization ?? "").localizedCaseInsensitiveContains(techSearch)
            }
    }
    private var filteredCLs: [Checklist] {
        clSearch.isEmpty ? vm.checklists
            : vm.checklists.filter { $0.name.localizedCaseInsensitiveContains(clSearch) }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()
                ScrollView {
                    VStack(spacing: 20) {
                        requestHeader
                        techSection
                        checklistSection
                    }
                    .padding(16)
                }
            }
            .navigationTitle("Create Work Order")
            .navigationBarTitleDisplayMode(.inline)
            .navAppearance()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }.foregroundColor(AppTheme.textSecondary)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") { createOrder() }
                        .foregroundColor(AppTheme.primary).fontWeight(.semibold)
                        .disabled(selectedTechId == nil || selectedChecklistId == nil)
                        .accessibilityLabel("Create work order")
                        .accessibilityHint(
                            selectedTechId == nil ? "Select a technician first"
                            : selectedChecklistId == nil ? "Select a checklist first"
                            : "Creates the work order and assigns it"
                        )
                }
            }
            .task { await vm.loadTechnicians(); await vm.loadChecklists() }
        }
    }

    private var requestHeader: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                ZStack {
                    Circle().fill(AppTheme.primarySoft).frame(width: 44, height: 44)
                    Image(systemName: "doc.text.fill").foregroundColor(AppTheme.primary)
                        .accessibilityHidden(true)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(request.requestNumber).font(.subheadline.weight(.bold)).foregroundColor(AppTheme.textPrimary)
                    Text(request.priority.rawValue).font(.caption).foregroundColor(Color.priColor(request.priority))
                }
                Spacer()
            }
            if let name = request.assetName {
                Divider().background(AppTheme.divider)
                HStack {
                    Image(systemName: "wrench.and.screwdriver.fill").font(.caption).foregroundColor(AppTheme.textSecondary)
                        .accessibilityHidden(true)
                    Text(name).font(.caption).foregroundColor(AppTheme.textSecondary)
                    Spacer()
                }
            }
        }
        .padding(16).appCard()
        .accessibilityElement(children: .combine)
        .accessibilityLabel(
            "Request \(request.requestNumber), priority \(request.priority.rawValue)\(request.assetName.map { ", asset \($0)" } ?? "")"
        )
    }

    private var techSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                ThemedSectionHeader(title: "Assign Technician", icon: "person.fill")
                if let t = vm.technicians.first(where: { $0.id == selectedTechId }) {
                    Text(t.fullName).font(.caption.weight(.medium)).foregroundColor(AppTheme.primary)
                }
            }
            ThemedSearchBar(text: $techSearch, placeholder: "Search technician by name…")

            if filteredTechs.isEmpty {
                Text(techSearch.isEmpty ? "No technicians available" : "No matching technicians")
                    .font(.caption).foregroundColor(AppTheme.textSecondary)
                    .frame(maxWidth: .infinity).padding(.vertical, 24).appCard()
            } else {
                VStack(spacing: 8) {
                    ForEach(filteredTechs.prefix(8)) { tech in techRow(tech) }
                    if filteredTechs.count > 8 {
                        Text("Showing 8 of \(filteredTechs.count). Refine your search.")
                            .font(.caption2).foregroundColor(AppTheme.textTertiary)
                    }
                }
            }
        }
    }

    private func techRow(_ tech: AppUser) -> some View {
        Button {
            if tech.isAvailable {
                selectedTechId = tech.id
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
            }
        } label: {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(tech.isAvailable ? AppTheme.primarySoft : AppTheme.warningSoft)
                        .frame(width: 40, height: 40)
                    Text(String(tech.firstName.prefix(1) + tech.lastName.prefix(1)))
                        .font(.caption.weight(.bold))
                        .foregroundColor(tech.isAvailable ? AppTheme.primary : AppTheme.warning)
                }
                .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(tech.fullName).font(.subheadline.weight(.medium)).foregroundColor(AppTheme.textPrimary)
                    Text(tech.specialization ?? "General").font(.caption).foregroundColor(AppTheme.textSecondary)
                }
                Spacer()
                if !tech.isAvailable {
                    ThemedChip(text: "Busy", color: AppTheme.warning, soft: AppTheme.warningSoft)
                }
                if selectedTechId == tech.id {
                    Image(systemName: "checkmark.circle.fill").foregroundColor(AppTheme.primary)
                        .accessibilityHidden(true)
                }
            }
            .padding(12)
            .frame(minHeight: AppTheme.minTouchTarget)
            .background(
                selectedTechId == tech.id ? AppTheme.primarySoft : AppTheme.surface,
                in: RoundedRectangle(cornerRadius: AppTheme.chipRadius)
            )
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.chipRadius)
                    .stroke(selectedTechId == tech.id ? AppTheme.primary.opacity(0.4) : AppTheme.border, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .disabled(!tech.isAvailable)
        .opacity(tech.isAvailable ? 1 : 0.55)
        .accessibilityLabel("\(tech.fullName), \(tech.specialization ?? "General")\(tech.isAvailable ? "" : ", unavailable")")
        .accessibilityValue(selectedTechId == tech.id ? "Selected" : "")
        .accessibilityHint(tech.isAvailable ? "Double-tap to assign this technician" : "This technician is currently busy")
        .accessibilityAddTraits(selectedTechId == tech.id ? [.isSelected] : [])
    }

    private var checklistSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                ThemedSectionHeader(title: "Assign Checklist", icon: "checklist")
                if let c = vm.checklists.first(where: { $0.id == selectedChecklistId }) {
                    Text(c.name).font(.caption.weight(.medium)).foregroundColor(AppTheme.primary).lineLimit(1)
                }
            }
            ThemedSearchBar(text: $clSearch, placeholder: "Search checklist by name…")

            if filteredCLs.isEmpty {
                Text(clSearch.isEmpty ? "No checklists available" : "No matching checklists")
                    .font(.caption).foregroundColor(AppTheme.textSecondary)
                    .frame(maxWidth: .infinity).padding(.vertical, 24).appCard()
            } else {
                VStack(spacing: 8) {
                    ForEach(filteredCLs.prefix(8)) { cl in clRow(cl) }
                    if filteredCLs.count > 8 {
                        Text("Showing 8 of \(filteredCLs.count). Refine your search.")
                            .font(.caption2).foregroundColor(AppTheme.textTertiary)
                    }
                }
            }
        }
    }

    private func clRow(_ cl: Checklist) -> some View {
        Button {
            selectedChecklistId = cl.id
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        } label: {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10).fill(AppTheme.primarySoft).frame(width: 40, height: 40)
                    Image(systemName: "checklist").foregroundColor(AppTheme.primary)
                        .accessibilityHidden(true)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(cl.name).font(.subheadline.weight(.medium)).foregroundColor(AppTheme.textPrimary)
                    Text("\(cl.tasks.count) task\(cl.tasks.count == 1 ? "" : "s")").font(.caption).foregroundColor(AppTheme.textSecondary)
                }
                Spacer()
                if selectedChecklistId == cl.id {
                    Image(systemName: "checkmark.circle.fill").foregroundColor(AppTheme.primary)
                        .accessibilityHidden(true)
                }
            }
            .padding(12)
            .frame(minHeight: AppTheme.minTouchTarget)
            .background(
                selectedChecklistId == cl.id ? AppTheme.primarySoft : AppTheme.surface,
                in: RoundedRectangle(cornerRadius: AppTheme.chipRadius)
            )
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.chipRadius)
                    .stroke(selectedChecklistId == cl.id ? AppTheme.primary.opacity(0.4) : AppTheme.border, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(cl.name), \(cl.tasks.count) tasks")
        .accessibilityValue(selectedChecklistId == cl.id ? "Selected" : "")
        .accessibilityHint("Double-tap to assign this checklist")
        .accessibilityAddTraits(selectedChecklistId == cl.id ? [.isSelected] : [])
    }

    private func createOrder() {
        guard let techId = selectedTechId, let clId = selectedChecklistId,
              let tech = vm.technicians.first(where: { $0.id == techId }),
              let cl   = vm.checklists.first(where: { $0.id == clId }) else { return }
        Task {
            await vm.createWorkOrder(
                request: request, technicianId: techId, technicianName: tech.fullName,
                checklistId: clId, checklistName: cl.name, checklist: cl
            )
            UIAccessibility.post(notification: .announcement, argument: "Work order created and assigned to \(tech.fullName)")
            
            // Call the callback before dismissing
            onWorkOrderCreated?()
            dismiss()
        }
    }
}

// MARK: - Work Order List (Supervisor)
struct SupervisorWorkOrderListView: View {
    @ObservedObject var vm: SupervisorViewModel
    @State private var kpiConfigs:          [KPIConfig] = []
    @State private var selectedOrderForPDF: WorkOrder?
    @State private var searchText           = ""
    @State private var currentPage          = 1
    private let pageSize = 5

    private var filtered: [WorkOrder] {
        searchText.isEmpty ? vm.workOrders
            : vm.workOrders.filter {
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
                        AppEmptyState(
                            icon:     "clipboard",
                            title:    "No Work Orders",
                            subtitle: "Create work orders from approved requests"
                        )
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
            .task { await vm.loadWorkOrders(); kpiConfigs = await vm.loadKPIConfigs() }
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
                            .fill(Color.ordStatusSoft(order.status)).frame(width: 40, height: 40)
                        Image(systemName: "clipboard.fill")
                            .foregroundColor(Color.ordStatusColor(order.status))
                            .accessibilityHidden(true)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(order.orderNumber).font(.subheadline.weight(.bold)).foregroundColor(AppTheme.textPrimary)
                        Text(order.assetName).font(.caption).foregroundColor(AppTheme.textSecondary).lineLimit(1)
                    }
                }
                Spacer()
                StatusBadge.forOrderStatus(order.status)
            }
            Text(order.description).font(.caption).foregroundColor(AppTheme.textSecondary).lineLimit(2)
            Divider().background(AppTheme.divider)
            HStack {
                Label(order.technicianName, systemImage: "person.fill")
                    .font(.caption).foregroundColor(AppTheme.textSecondary)
                Spacer()
                PriorityBadge(priority: order.priority)
            }
            if order.status == .COMPLETED {
                Button {
                    selectedOrderForPDF = order
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "doc.richtext").accessibilityHidden(true)
                        Text("Generate PDF")
                    }
                    .font(.caption.weight(.semibold))
                    .foregroundColor(AppTheme.primary)
                    .padding(.horizontal, 14).padding(.vertical, 8)
                    .background(AppTheme.primarySoft, in: Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Generate PDF report for \(order.orderNumber)")
                .accessibilityHint("Creates a downloadable PDF report for this completed work order")
            }
        }
        .padding(16)
        .appCard()
        .accessibilityElement(children: .combine)
        .accessibilityLabel(
            "\(order.orderNumber), \(order.assetName), assigned to \(order.technicianName), status \(order.status.rawValue.lowercased()), priority \(order.priority.rawValue.lowercased())"
        )
    }
}
