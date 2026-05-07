////
////  ApprovalManagementView.swift
////  CAFMField
////
////  Created by maheeshi on 18/01/1405 AP.
////
//
////
////  ApprovalManagementView.swift
////  CAFMField
////
////  Location: Views/Supervisor/ApprovalManagementView.swift
////
//
//import SwiftUI
//
//struct ApprovalManagementView: View {
//    @ObservedObject var vm: SupervisorViewModel
//    @State private var selectedTab = 0
//
//    var body: some View {
//        VStack(spacing: 0) {
//            // Segmented control
//            Picker("Approval Type", selection: $selectedTab) {
//                Text("Work Requests").tag(0)
//                Text("Spare Parts").tag(1)
//            }
//            .pickerStyle(.segmented)
//            .padding(.horizontal, 16)
//            .padding(.vertical, 10)
//
//            if selectedTab == 0 {
//                workRequestApprovalList
//            } else {
//                sparePartsApprovalList
//            }
//        }
//        .navigationTitle("Approvals")
//        .task {
//            await vm.loadWorkRequests()
//            await vm.loadSparePartsRequests()
//        }
//        .refreshable {
//            await vm.loadWorkRequests()
//            await vm.loadSparePartsRequests()
//        }
//    }
//
//    // MARK: - Work Request Approvals
//
//    private var workRequestApprovalList: some View {
//        let pending = vm.workRequests.filter { $0.status == .PENDING }
//        let approved = vm.workRequests.filter { $0.status == .APPROVED }
//        let rejected = vm.workRequests.filter { $0.status == .REJECTED }
//
//        return List {
//            if !pending.isEmpty {
//                Section("Pending Approval (\(pending.count))") {
//                    ForEach(pending) { req in
//                        NavigationLink {
//                            WorkRequestReviewDetailView(vm: vm, request: req)
//                        } label: {
//                            approvalRow(
//                                title: req.requestNumber,
//                                subtitle: req.tenantName,
//                                detail: req.description,
//                                status: "PENDING",
//                                color: .orange,
//                                priority: req.priority
//                            )
//                        }
//                    }
//                }
//            }
//
//            if !approved.isEmpty {
//                Section("Approved (\(approved.count))") {
//                    ForEach(approved) { req in
//                        approvalRow(
//                            title: req.requestNumber,
//                            subtitle: req.tenantName,
//                            detail: req.description,
//                            status: "APPROVED",
//                            color: .green,
//                            priority: req.priority
//                        )
//                    }
//                }
//            }
//
//            if !rejected.isEmpty {
//                Section("Rejected (\(rejected.count))") {
//                    ForEach(rejected) { req in
//                        approvalRow(
//                            title: req.requestNumber,
//                            subtitle: req.tenantName,
//                            detail: req.description,
//                            status: "REJECTED",
//                            color: .red,
//                            priority: req.priority
//                        )
//                    }
//                }
//            }
//
//            if pending.isEmpty && approved.isEmpty && rejected.isEmpty {
//                EmptyStateView(
//                    icon: "checkmark.seal",
//                    title: "No Requests",
//                    subtitle: "Work request approvals will appear here"
//                )
//            }
//        }
//        .listStyle(.insetGrouped)
//    }
//
//    // MARK: - Spare Parts Approvals
//
//    private var sparePartsApprovalList: some View {
//        let pending = vm.sparePartsRequests.filter { $0.status == "PENDING" }
//        let reviewed = vm.sparePartsRequests.filter { $0.status != "PENDING" }
//
//        return List {
//            if !pending.isEmpty {
//                Section("Pending (\(pending.count))") {
//                    ForEach(pending) { req in
//                        VStack(alignment: .leading, spacing: 8) {
//                            HStack {
//                                Text(req.orderNumber)
//                                    .font(.subheadline.weight(.semibold))
//                                Spacer()
//                                StatusBadge("PENDING", color: .orange)
//                            }
//                            LabeledContent("Item", value: req.itemName)
//                            LabeledContent("Qty", value: "\(req.quantity)")
//                            LabeledContent("Technician", value: req.technicianName)
//
//                            HStack(spacing: 12) {
//                                Button {
//                                    Task { await vm.reviewSparePart(req, approved: false, comment: "Rejected") }
//                                } label: {
//                                    Text("Reject").frame(maxWidth: .infinity)
//                                }
//                                .buttonStyle(.bordered).tint(.red)
//
//                                Button {
//                                    Task { await vm.reviewSparePart(req, approved: true, comment: "Approved") }
//                                } label: {
//                                    Text("Approve").frame(maxWidth: .infinity)
//                                }
//                                .buttonStyle(.borderedProminent)
//                            }
//                            .padding(.top, 4)
//                        }
//                        .padding(.vertical, 4)
//                    }
//                }
//            }
//
//            if !reviewed.isEmpty {
//                Section("Reviewed (\(reviewed.count))") {
//                    ForEach(reviewed) { req in
//                        HStack {
//                            VStack(alignment: .leading, spacing: 2) {
//                                Text(req.itemName).font(.subheadline.weight(.medium))
//                                Text("\(req.orderNumber) — \(req.technicianName)")
//                                    .font(.caption).foregroundStyle(.secondary)
//                            }
//                            Spacer()
//                            StatusBadge(req.status, color: req.status == "APPROVED" ? .green : .red)
//                        }
//                        .padding(.vertical, 2)
//                    }
//                }
//            }
//
//            if pending.isEmpty && reviewed.isEmpty {
//                EmptyStateView(
//                    icon: "shippingbox",
//                    title: "No Requests",
//                    subtitle: "Spare parts requests will appear here"
//                )
//            }
//        }
//        .listStyle(.insetGrouped)
//    }
//
//    // MARK: - Row Helper
//
//    private func approvalRow(title: String, subtitle: String, detail: String,
//                              status: String, color: Color, priority: RequestPriority) -> some View {
//        VStack(alignment: .leading, spacing: 6) {
//            HStack {
//                Text(title).font(.subheadline.weight(.medium))
//                Spacer()
//                PriorityBadge(priority: priority)
//            }
//            Text(subtitle).font(.caption).foregroundStyle(.secondary)
//            Text(detail).font(.caption).foregroundStyle(.tertiary).lineLimit(1)
//            StatusBadge(status, color: color)
//        }
//        .padding(.vertical, 4)
//    }
//}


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

            if selectedTab == 0 {
                workRequestApprovalList
            } else {
                sparePartsApprovalList
            }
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
        let pending = vm.workRequests.filter { $0.status == .PENDING }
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
                                title: req.requestNumber,
                                subtitle: req.tenantName,
                                detail: req.description,
                                status: "PENDING",
                                color: AppTheme.warning,
                                priority: req.priority
                            )
                        }
                    }
                }
            }

            if !approved.isEmpty {
                Section("Approved (\(approved.count))") {
                    ForEach(approved) { req in
                        approvalRow(
                            title: req.requestNumber,
                            subtitle: req.tenantName,
                            detail: req.description,
                            status: "APPROVED",
                            color: AppTheme.success,
                            priority: req.priority
                        )
                    }
                }
            }

            if !rejected.isEmpty {
                Section("Rejected (\(rejected.count))") {
                    ForEach(rejected) { req in
                        approvalRow(
                            title: req.requestNumber,
                            subtitle: req.tenantName,
                            detail: req.description,
                            status: "REJECTED",
                            color: AppTheme.danger,
                            priority: req.priority
                        )
                    }
                }
            }

            if pending.isEmpty && approved.isEmpty && rejected.isEmpty {
                EmptyStateView(
                    icon: "checkmark.seal",
                    title: "No Requests",
                    subtitle: "Work request approvals will appear here"
                )
            }
        }
        .listStyle(.insetGrouped)
    }

    // MARK: - Spare Parts Approvals

    private var sparePartsApprovalList: some View {
        let pending = vm.sparePartsRequests.filter { $0.status == "PENDING" }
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
                            LabeledContent("Item", value: req.itemName)
                            LabeledContent("Qty", value: "\(req.quantity)")
                            LabeledContent("Technician", value: req.technicianName)

                            HStack(spacing: 12) {
                                Button {
                                    Task { await vm.reviewSparePart(req, approved: false, comment: "Rejected") }
                                } label: {
                                    Text("Reject").frame(maxWidth: .infinity)
                                }
                                .buttonStyle(.bordered).tint(AppTheme.danger)

                                Button {
                                    Task { await vm.reviewSparePart(req, approved: true, comment: "Approved") }
                                } label: {
                                    Text("Approve").frame(maxWidth: .infinity)
                                }
                                .buttonStyle(.borderedProminent)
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
                                soft: req.status == "APPROVED" ? AppTheme.successSoft : AppTheme.dangerSoft
                            )
                        }
                        .padding(.vertical, 2)
                    }
                }
            }

            if pending.isEmpty && reviewed.isEmpty {
                EmptyStateView(
                    icon: "shippingbox",
                    title: "No Requests",
                    subtitle: "Spare parts requests will appear here"
                )
            }
        }
        .listStyle(.insetGrouped)
    }

    // MARK: - Row Helper

    private func approvalRow(title: String, subtitle: String, detail: String,
                              status: String, color: Color, priority: RequestPriority) -> some View {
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
