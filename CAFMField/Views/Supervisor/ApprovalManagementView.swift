
import SwiftUI

struct ApprovalManagementView: View {
    @ObservedObject var vm: SupervisorViewModel
    @State private var selectedTab = 0

    var body: some View {
        VStack(spacing: 0) {
            Picker("Approval Type", selection: $selectedTab) {
                Text("Work Requests").tag(0)
                Text("Spare Parts").tag(1)
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .accessibilityLabel("Approval type selector")
            .accessibilityHint("Choose between Work Requests and Spare Parts approvals")

            if selectedTab == 0 { workRequestApprovalList }
            else { sparePartsApprovalList }
        }
        .navigationTitle("Approvals")
        .navAppearance()
        .task {
            await vm.loadWorkRequests()
            await vm.loadSparePartsRequests()
        }
        .refreshable {
            await vm.loadWorkRequests()
            await vm.loadSparePartsRequests()
        }
    }

    // MARK: - Work Request Approvals
    private var workRequestApprovalList: some View {
        let pending  = vm.workRequests.filter { $0.status == .PENDING }
        let approved = vm.workRequests.filter { $0.status == .APPROVED }
        let rejected = vm.workRequests.filter { $0.status == .REJECTED }

        return List {
            if !pending.isEmpty {
                Section("Pending Approval (\(pending.count))") {
                    ForEach(pending) { req in
                        NavigationLink {
                            WorkRequestReviewDetailView(vm: vm, request: req)
                        } label: {
                            approvalRow(
                                title:    req.requestNumber,
                                subtitle: req.tenantName,
                                detail:   req.description,
                                status:   "PENDING",
                                color:    AppTheme.warning,
                                priority: req.priority
                            )
                        }
                        .accessibilityLabel(
                            "\(req.requestNumber), from \(req.tenantName), pending approval, priority \(req.priority.rawValue)"
                        )
                        .accessibilityHint("Double-tap to review this request")
                    }
                }
            }
            if !approved.isEmpty {
                Section("Approved (\(approved.count))") {
                    ForEach(approved) { req in
                        approvalRow(
                            title:    req.requestNumber,
                            subtitle: req.tenantName,
                            detail:   req.description,
                            status:   "APPROVED",
                            color:    AppTheme.success,
                            priority: req.priority
                        )
                        .accessibilityElement(children: .combine)
                        .accessibilityLabel(
                            "\(req.requestNumber), from \(req.tenantName), approved, priority \(req.priority.rawValue)"
                        )
                    }
                }
            }
            if !rejected.isEmpty {
                Section("Rejected (\(rejected.count))") {
                    ForEach(rejected) { req in
                        approvalRow(
                            title:    req.requestNumber,
                            subtitle: req.tenantName,
                            detail:   req.description,
                            status:   "REJECTED",
                            color:    AppTheme.danger,
                            priority: req.priority
                        )
                        .accessibilityElement(children: .combine)
                        .accessibilityLabel(
                            "\(req.requestNumber), from \(req.tenantName), rejected, priority \(req.priority.rawValue)"
                        )
                    }
                }
            }
            if pending.isEmpty && approved.isEmpty && rejected.isEmpty {
                EmptyStateView(
                    icon:     "checkmark.seal",
                    title:    "No Requests",
                    subtitle: "Work request approvals will appear here"
                )
            }
        }
        .listStyle(.insetGrouped)
    }

    // MARK: - Spare Parts Approvals
    private var sparePartsApprovalList: some View {
        let pending  = vm.sparePartsRequests.filter { $0.status == "PENDING" }
        let reviewed = vm.sparePartsRequests.filter { $0.status != "PENDING" }

        return List {
            if !pending.isEmpty {
                Section("Pending (\(pending.count))") {
                    ForEach(pending) { req in
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text(req.orderNumber)
                                    .font(.subheadline.weight(.semibold))
                                Spacer()
                                StatusBadge("PENDING", color: AppTheme.warning, soft: AppTheme.warningSoft)
                            }
                            LabeledContent("Item",       value: req.itemName)
                            LabeledContent("Qty",        value: "\(req.quantity)")
                            LabeledContent("Technician", value: req.technicianName)

                            HStack(spacing: 12) {
                                Button {
                                    Task { await vm.reviewSparePart(req, approved: false, comment: "Rejected") }
                                } label: {
                                    Text("Reject").frame(maxWidth: .infinity)
                                }
                                .buttonStyle(.bordered)
                                .tint(AppTheme.danger)
                                .frame(minHeight: AppTheme.minTouchTarget)
                                .accessibilityLabel("Reject spare parts request")
                                .accessibilityHint("Rejects \(req.itemName) requested by \(req.technicianName)")

                                Button {
                                    Task { await vm.reviewSparePart(req, approved: true, comment: "Approved") }
                                } label: {
                                    Text("Approve").frame(maxWidth: .infinity)
                                }
                                .buttonStyle(.borderedProminent)
                                .frame(minHeight: AppTheme.minTouchTarget)
                                .accessibilityLabel("Approve spare parts request")
                                .accessibilityHint("Approves \(req.itemName) requested by \(req.technicianName)")
                            }
                            .padding(.top, 4)
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            if !reviewed.isEmpty {
                Section("Reviewed (\(reviewed.count))") {
                    ForEach(reviewed) { req in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(req.itemName).font(.subheadline.weight(.medium))
                                Text("\(req.orderNumber) — \(req.technicianName)")
                                    .font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            StatusBadge(
                                req.status,
                                color: req.status == "APPROVED" ? AppTheme.success : AppTheme.danger,
                                soft:  req.status == "APPROVED" ? AppTheme.successSoft : AppTheme.dangerSoft
                            )
                        }
                        .padding(.vertical, 2)
                        .accessibilityElement(children: .combine)
                        .accessibilityLabel(
                            "\(req.itemName), order \(req.orderNumber), technician \(req.technicianName), status \(req.status.lowercased())"
                        )
                    }
                }
            }
            if pending.isEmpty && reviewed.isEmpty {
                EmptyStateView(
                    icon:     "shippingbox",
                    title:    "No Requests",
                    subtitle: "Spare parts requests will appear here"
                )
            }
        }
        .listStyle(.insetGrouped)
    }

    // MARK: - Row Helper
    private func approvalRow(
        title:    String,
        subtitle: String,
        detail:   String,
        status:   String,
        color:    Color,
        priority: RequestPriority
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(title).font(.subheadline.weight(.medium))
                Spacer()
                PriorityBadge(priority: priority)
            }
            Text(subtitle).font(.caption).foregroundStyle(.secondary)
            Text(detail).font(.caption).foregroundStyle(.tertiary).lineLimit(1)
            StatusBadge(status, color: color)
        }
        .padding(.vertical, 4)
    }
}
