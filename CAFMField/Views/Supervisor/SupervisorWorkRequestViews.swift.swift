//
//  SupervisorWorkRequestViews.swift.swift
//  CAFMField
//
//  Created by maheeshi on 18/01/1405 AP.
//

//
//  SupervisorWorkRequestViews.swift
//  CAFMField
//
//  Location: Views/Supervisor/SupervisorWorkRequestViews.swift
//
//  ⚠️  IMPORTANT: DELETE your old file that contains
//      WorkRequestReviewListView, WorkRequestReviewDetailView,
//      and CreateWorkOrderView. This file replaces ALL of them.
//      Having both files causes "Invalid redeclaration" errors.
//
//  FIXED: Added import FirebaseCore for dateValue()
//

import SwiftUI
import FirebaseCore
import FirebaseFirestore

// MARK: - Work Request Management View (Paginated)

struct WorkRequestReviewListView: View {
    @ObservedObject var vm: SupervisorViewModel
    @State private var filterStatus: RequestStatus?
    @State private var currentPage = 1
    @State private var viewMode: WRViewMode = .list
    private let pageSize = 10

    enum WRViewMode: String, CaseIterable {
        case list = "List"
        case table = "Table"
    }

    private var filteredRequests: [WorkRequest] {
        filterStatus == nil
            ? vm.workRequests
            : vm.workRequests.filter { $0.status == filterStatus }
    }

    private var pagedRequests: [WorkRequest] {
        let start = (currentPage - 1) * pageSize
        let end = min(start + pageSize, filteredRequests.count)
        guard start < filteredRequests.count else { return [] }
        return Array(filteredRequests[start..<end])
    }

    private var totalPages: Int {
        max(1, Int(ceil(Double(filteredRequests.count) / Double(pageSize))))
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Filter + view mode
                VStack(spacing: 8) {
                    Picker("Filter", selection: $filterStatus) {
                        Text("All").tag(nil as RequestStatus?)
                        ForEach(RequestStatus.allCases, id: \.self) { s in
                            Text(s.rawValue.capitalized).tag(s as RequestStatus?)
                        }
                    }
                    .pickerStyle(.segmented)

                    HStack {
                        Text("\(filteredRequests.count) request\(filteredRequests.count == 1 ? "" : "s")")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Spacer()
                        Picker("View", selection: $viewMode) {
                            Image(systemName: "list.bullet").tag(WRViewMode.list)
                            Image(systemName: "tablecells").tag(WRViewMode.table)
                        }
                        .pickerStyle(.segmented)
                        .frame(width: 100)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(Color(.systemGroupedBackground))

                if pagedRequests.isEmpty && !vm.isLoading {
                    VStack(spacing: 16) {
                        Spacer()
                        Image(systemName: "doc.text")
                            .font(.system(size: 48))
                            .foregroundStyle(.tertiary)
                        Text("No Work Requests")
                            .font(.title3.weight(.semibold))
                        Text("Requests from tenants will appear here")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Spacer()
                    }
                } else if viewMode == .table {
                    wrTableView
                } else {
                    wrListView
                }

                // Pagination
                PaginationView(currentPage: currentPage, totalPages: totalPages) { page in
                    currentPage = page
                }
            }
            .navigationTitle("Work Requests")
            .refreshable {
                await vm.loadWorkRequests()
                currentPage = 1
            }
            .task { await vm.loadWorkRequests() }
            .onChange(of: filterStatus) { _ in currentPage = 1 }
            .loadingOverlay(vm.isLoading)
        }
    }

    // MARK: - Table View

    private var wrTableView: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                Text("ID")
                    .frame(width: 80, alignment: .leading)
                Text("Tenant")
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text("Urgency")
                    .frame(width: 80, alignment: .center)
                Text("Status")
                    .frame(width: 80, alignment: .center)
                Image(systemName: "chevron.right")
                    .opacity(0)
                    .frame(width: 20)
            }
            .font(.caption2.weight(.bold))
            .foregroundStyle(.secondary)
            .textCase(.uppercase)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(Color(.tertiarySystemFill))

            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(Array(pagedRequests.enumerated()), id: \.element.id) { index, request in
                        NavigationLink {
                            WorkRequestReviewDetailView(vm: vm, request: request)
                        } label: {
                            HStack(spacing: 0) {
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(request.requestNumber)
                                        .font(.caption.weight(.medium))
                                        .foregroundStyle(.primary)
                                    if let created = request.createdAt?.dateValue() {
                                        Text(created.formatted(date: .abbreviated, time: .shortened))
                                            .font(.caption2)
                                            .foregroundStyle(.tertiary)
                                    }
                                }
                                .frame(width: 80, alignment: .leading)

                                VStack(alignment: .leading, spacing: 1) {
                                    Text(request.tenantName)
                                        .font(.caption.weight(.medium))
                                        .foregroundStyle(.primary)
                                        .lineLimit(1)
                                    if let assetName = request.assetName {
                                        Text(assetName)
                                            .font(.caption2)
                                            .foregroundStyle(.secondary)
                                            .lineLimit(1)
                                    }
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)

                                wrPriorityDot(request.priority)
                                    .frame(width: 80)

                                wrStatusDot(request.status)
                                    .frame(width: 80)

                                Image(systemName: "chevron.right")
                                    .font(.caption2.weight(.semibold))
                                    .foregroundStyle(.tertiary)
                                    .frame(width: 20)
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 12)
                        }

                        if index < pagedRequests.count - 1 {
                            Divider().padding(.leading, 14)
                        }
                    }
                }
                .background(Color(.secondarySystemGroupedBackground))
            }
        }
    }

    // MARK: - List View

    private var wrListView: some View {
        ScrollView {
            LazyVStack(spacing: 8) {
                ForEach(pagedRequests) { request in
                    NavigationLink {
                        WorkRequestReviewDetailView(vm: vm, request: request)
                    } label: {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text(request.requestNumber)
                                    .font(.subheadline.weight(.semibold))
                                Spacer()
                                PriorityBadge(priority: request.priority)
                            }

                            HStack(spacing: 16) {
                                Label(request.tenantName, systemImage: "person.fill")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                                if let created = request.createdAt?.dateValue() {
                                    Label(
                                        created.formatted(date: .abbreviated, time: .shortened),
                                        systemImage: "clock"
                                    )
                                    .font(.caption)
                                    .foregroundStyle(.tertiary)
                                }
                            }

                            Text(request.description)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .lineLimit(2)

                            HStack {
                                if let name = request.assetName {
                                    Label(name, systemImage: "wrench.fill")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                StatusBadge.forRequestStatus(request.status)
                            }
                        }
                        .padding(14)
                        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
    }

    // MARK: - Helpers

    private func wrPriorityDot(_ priority: RequestPriority) -> some View {
        HStack(spacing: 4) {
            Circle()
                .fill(Color.priorityColor(priority))
                .frame(width: 8, height: 8)
            Text(priority.rawValue)
                .font(.caption2.weight(.medium))
                .foregroundStyle(Color.priorityColor(priority))
        }
    }

    private func wrStatusDot(_ status: RequestStatus) -> some View {
        Text(status.rawValue.prefix(3).uppercased())
            .font(.caption2.weight(.bold))
            .padding(.horizontal, 6)
            .padding(.vertical, 3)
            .background(Color.requestStatusColor(status).opacity(0.12), in: Capsule())
            .foregroundStyle(Color.requestStatusColor(status))
    }
}

// MARK: - Work Request Review Detail

struct WorkRequestReviewDetailView: View {
    @ObservedObject var vm: SupervisorViewModel
    let request: WorkRequest
    @State private var comment = ""
    @State private var showCreateOrder = false
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header card
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text(request.requestNumber)
                            .font(.title2.bold())
                        Spacer()
                        PriorityBadge(priority: request.priority)
                    }

                    StatusBadge.forRequestStatus(request.status)

                    Divider()

                    wrDetailRow(icon: "person.fill", label: "Tenant", value: request.tenantName)

                    if let asset = request.assetName {
                        wrDetailRow(icon: "wrench.fill", label: "Asset", value: asset)
                    }
                    if let tag = request.assetTag {
                        wrDetailRow(icon: "tag.fill", label: "Asset Tag", value: tag)
                    }

                    if let created = request.createdAt?.dateValue() {
                        wrDetailRow(
                            icon: "calendar",
                            label: "Submitted",
                            value: created.formatted(date: .long, time: .shortened)
                        )
                    }

                    Divider()

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Description")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                        Text(request.description)
                            .font(.body)
                    }
                }
                .padding(16)
                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))

                // Images
                if !request.imageUrls.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Attached Photos")
                            .font(.subheadline.weight(.semibold))
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(request.imageUrls, id: \.self) { url in
                                    RemoteImage(url: url)
                                        .frame(width: 160, height: 160)
                                        .clipShape(RoundedRectangle(cornerRadius: 12))
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                }

                // Review comment (if already reviewed)
                if let reviewComment = request.reviewComment, !reviewComment.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Review Comment")
                            .font(.subheadline.weight(.semibold))
                        Text(reviewComment)
                            .font(.body)
                            .padding(12)
                            .background(Color(.tertiarySystemFill), in: RoundedRectangle(cornerRadius: 10))
                    }
                    .padding(.horizontal, 16)
                }

                // Actions for PENDING
                if request.status == .PENDING {
                    VStack(spacing: 12) {
                        Text("Review Action")
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity, alignment: .leading)

                        TextField("Add a comment…", text: $comment, axis: .vertical)
                            .lineLimit(3...6)
                            .padding(12)
                            .background(Color(.tertiarySystemFill), in: RoundedRectangle(cornerRadius: 10))

                        HStack(spacing: 12) {
                            Button {
                                Task {
                                    await vm.reviewRequest(request, approved: false, comment: comment)
                                    dismiss()
                                }
                            } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: "xmark.circle.fill")
                                    Text("Reject")
                                }
                                .font(.subheadline.weight(.semibold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(Color.red, in: RoundedRectangle(cornerRadius: 12))
                                .foregroundStyle(.white)
                            }
                            .buttonStyle(.plain)

                            Button {
                                Task {
                                    await vm.reviewRequest(request, approved: true, comment: comment)
                                    showCreateOrder = true
                                }
                            } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: "checkmark.circle.fill")
                                    Text("Approve")
                                }
                                .font(.subheadline.weight(.semibold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(Color.green, in: RoundedRectangle(cornerRadius: 12))
                                .foregroundStyle(.white)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 16)
                }

                // Create work order (for APPROVED)
                if request.status == .APPROVED {
                    Button {
                        showCreateOrder = true
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "plus.rectangle.fill")
                            Text("Create Work Order")
                                .font(.headline)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color.blue, in: RoundedRectangle(cornerRadius: 14))
                        .foregroundStyle(.white)
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 16)
                }
            }
            .padding(.vertical, 16)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Review Request")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showCreateOrder) {
            CreateWorkOrderView(vm: vm, request: request)
        }
        .loadingOverlay(vm.isLoading)
    }

    private func wrDetailRow(icon: String, label: String, value: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(width: 20)
            Text(label)
                .font(.caption.weight(.medium))
                .foregroundStyle(.secondary)
                .frame(width: 80, alignment: .leading)
            Text(value)
                .font(.subheadline)
                .lineLimit(1)
            Spacer()
        }
    }
}

// MARK: - Create Work Order

struct CreateWorkOrderView: View {
    @ObservedObject var vm: SupervisorViewModel
    let request: WorkRequest
    @Environment(\.dismiss) private var dismiss

    @State private var selectedTechId: String?
    @State private var selectedChecklistId: String?

    var body: some View {
        NavigationStack {
            Form {
                Section("Request Info") {
                    LabeledContent("Request", value: request.requestNumber)
                    LabeledContent("Priority", value: request.priority.rawValue)
                    if let name = request.assetName {
                        LabeledContent("Asset", value: name)
                    }
                }

                Section("Assign Technician") {
                    if vm.technicians.isEmpty {
                        Text("No technicians available")
                            .foregroundStyle(.secondary)
                    }
                    ForEach(vm.technicians) { tech in
                        Button {
                            selectedTechId = tech.id
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(tech.fullName).foregroundStyle(.primary)
                                    Text(tech.specialization ?? "General")
                                        .font(.caption).foregroundStyle(.secondary)
                                }
                                Spacer()
                                if !tech.isAvailable {
                                    Text("Busy")
                                        .font(.caption)
                                        .foregroundStyle(.orange)
                                }
                                if selectedTechId == tech.id {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(.blue)
                                }
                            }
                        }
                        .disabled(!tech.isAvailable)
                    }
                }

                Section("Assign Checklist") {
                    if vm.checklists.isEmpty {
                        Text("No checklists available. Create one first.")
                            .foregroundStyle(.secondary)
                    }
                    ForEach(vm.checklists) { cl in
                        Button {
                            selectedChecklistId = cl.id
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(cl.name).foregroundStyle(.primary)
                                    Text("\(cl.tasks.count) tasks")
                                        .font(.caption).foregroundStyle(.secondary)
                                }
                                Spacer()
                                if selectedChecklistId == cl.id {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(.blue)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Create Work Order")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        guard let techId = selectedTechId,
                              let clId = selectedChecklistId,
                              let tech = vm.technicians.first(where: { $0.id == techId }),
                              let cl = vm.checklists.first(where: { $0.id == clId }) else { return }
                        Task {
                            await vm.createWorkOrder(
                                request: request,
                                technicianId: techId,
                                technicianName: tech.fullName,
                                checklistId: clId,
                                checklistName: cl.name,
                                checklist: cl
                            )
                            dismiss()
                        }
                    }
                    .disabled(selectedTechId == nil || selectedChecklistId == nil)
                }
            }
            .task {
                await vm.loadTechnicians()
                await vm.loadChecklists()
            }
        }
    }
}
