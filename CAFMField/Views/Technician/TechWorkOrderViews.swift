//
//  TechWorkOrderViews.swift
//  CAFMField
//
//  Location: Views/Technician/TechWorkOrderViews.swift
//
//  Contains TechWorkOrderListView and TechWorkOrderDetailView
//  referenced by TechnicianDashboardView.
//

import SwiftUI
import CoreLocation
import FirebaseFirestore

// ═══════════════════════════════════════════════════════════════
// MARK: - Tech Work Order List View
// ═══════════════════════════════════════════════════════════════

struct TechWorkOrderListView: View {
    @ObservedObject var vm: TechnicianViewModel
    @State private var selectedStatus: OrderStatus? = nil
    @State private var animateList = false

    private var filteredOrders: [WorkOrder] {
        guard let status = selectedStatus else { return vm.workOrders }
        return vm.workOrders.filter { $0.status == status }
    }

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground).ignoresSafeArea()

            VStack(spacing: 0) {
                // Filter chips
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        WOFilterChip(title: "All", isSelected: selectedStatus == nil) {
                            withAnimation { selectedStatus = nil }
                        }
                        WOFilterChip(title: "Assigned", isSelected: selectedStatus == .ASSIGNED) {
                            withAnimation { selectedStatus = .ASSIGNED }
                        }
                        WOFilterChip(title: "In Progress", isSelected: selectedStatus == .IN_PROGRESS) {
                            withAnimation { selectedStatus = .IN_PROGRESS }
                        }
                        WOFilterChip(title: "On Hold", isSelected: selectedStatus == .ON_HOLD) {
                            withAnimation { selectedStatus = .ON_HOLD }
                        }
                        WOFilterChip(title: "Completed", isSelected: selectedStatus == .COMPLETED) {
                            withAnimation { selectedStatus = .COMPLETED }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                }
                .background(Color(.systemGroupedBackground))

                if filteredOrders.isEmpty && !vm.isLoading {
                    VStack(spacing: 16) {
                        Spacer()
                        Image(systemName: "clipboard")
                            .font(.system(size: 40, weight: .light))
                            .foregroundStyle(.tertiary)
                        Text("No Work Orders")
                            .font(.title3.weight(.semibold))
                        Text("No orders match the selected filter")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Spacer()
                    }
                } else {
                    ScrollView {
                        LazyVStack(spacing: 10) {
                            ForEach(Array(filteredOrders.enumerated()), id: \.element.id) { index, order in
                                NavigationLink {
                                    TechWorkOrderDetailView(vm: vm, order: order)
                                } label: {
                                    TechWorkOrderRow(order: order)
                                }
                                .buttonStyle(.plain)
                                .padding(.horizontal, 16)
                                .offset(y: animateList ? 0 : 20)
                                .opacity(animateList ? 1 : 0)
                                .animation(
                                    .spring(response: 0.4, dampingFraction: 0.8).delay(Double(index) * 0.04),
                                    value: animateList
                                )
                            }
                        }
                        .padding(.vertical, 12)
                    }
                }
            }
        }
        .navigationTitle("Work Orders")
        .task {
            await vm.loadWorkOrders()
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8).delay(0.1)) {
                animateList = true
            }
        }
        .refreshable {
            await vm.loadWorkOrders()
        }
        .loadingOverlay(vm.isLoading)
    }
}


// ═══════════════════════════════════════════════════════════════
// MARK: - Work Order Row
// ═══════════════════════════════════════════════════════════════

struct TechWorkOrderRow: View {
    let order: WorkOrder

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(order.orderNumber)
                        .font(.headline)
                    Text(order.assetName)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                Spacer()
                woStatusBadge(order.status)
            }

            if !order.description.isEmpty {
                Text(order.description)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }

            HStack(spacing: 12) {
                if let created = order.createdAt {
                    Label(created.dateValue().formatted(date: .abbreviated, time: .shortened), systemImage: "calendar")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
    }

    private func woStatusBadge(_ status: OrderStatus) -> some View {
        Text(woStatusLabel(status))
            .font(.caption2.weight(.bold))
            .textCase(.uppercase)
            .padding(.horizontal, 8).padding(.vertical, 4)
            .background(woStatusColor(status).opacity(0.12), in: Capsule())
            .foregroundStyle(woStatusColor(status))
    }

    private func woStatusLabel(_ s: OrderStatus) -> String {
        switch s {
        case .ASSIGNED: return "Assigned"
        case .IN_PROGRESS: return "In Progress"
        case .ON_HOLD: return "On Hold"
        case .COMPLETED: return "Completed"
        case .CANCELLED: return "Cancelled"
        }
    }

    private func woStatusColor(_ s: OrderStatus) -> Color {
        switch s {
        case .ASSIGNED: return .blue
        case .IN_PROGRESS: return .orange
        case .ON_HOLD: return .purple
        case .COMPLETED: return .green
        case .CANCELLED: return .red
        }
    }
}


// ═══════════════════════════════════════════════════════════════
// MARK: - Filter Chip
// ═══════════════════════════════════════════════════════════════

struct WOFilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption.weight(.semibold))
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(
                    isSelected ? Color.blue : Color(.tertiarySystemFill),
                    in: Capsule()
                )
                .foregroundStyle(isSelected ? .white : .primary)
        }
        .buttonStyle(.plain)
    }
}


// ═══════════════════════════════════════════════════════════════
// MARK: - Tech Work Order Detail View
// ═══════════════════════════════════════════════════════════════

struct TechWorkOrderDetailView: View {
    @ObservedObject var vm: TechnicianViewModel
    let order: WorkOrder

    @State private var showBeforeCamera = false
    @State private var showAfterCamera = false
    @State private var showSignature = false
    @State private var showSparePartsRequest = false
    @State private var showHoldSheet = false
    @State private var holdNote = ""
    @State private var showCompleteConfirm = false

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // ── Order Info Card ──
                orderInfoCard
                    .padding(.horizontal, 16)

                // ── Task Checklist ──
                if !order.taskCompletions.isEmpty {
                    taskChecklistCard
                        .padding(.horizontal, 16)
                }

                // ── Action Buttons ──
                actionButtons
                    .padding(.horizontal, 16)
                    .padding(.bottom, 24)
            }
            .padding(.top, 12)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(order.orderNumber)
        .navigationBarTitleDisplayMode(.inline)
        .alert("Error", isPresented: $vm.showError) {
            Button("OK") {}
        } message: {
            Text(vm.errorMessage ?? "")
        }
        .alert("Success", isPresented: $vm.showSuccess) {
            Button("OK") {}
        } message: {
            Text(vm.successMessage ?? "")
        }
        .confirmationDialog("Complete Work Order?", isPresented: $showCompleteConfirm, titleVisibility: .visible) {
            Button("Complete") {
                Task { await vm.completeWorkOrder(order) }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This will mark the work order as completed and notify the supervisor.")
        }
        .sheet(isPresented: $showHoldSheet) {
            holdSheet
        }
        .loadingOverlay(vm.isLoading)
    }

    // ════════════════════════════════
    // MARK: - Order Info Card
    // ════════════════════════════════

    private var orderInfoCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(order.orderNumber)
                    .font(.headline)
                Spacer()
                detailStatusBadge(order.status)
            }

            Divider()

            detailInfoRow(icon: "mappin.circle.fill", label: "Asset", value: order.assetName)
            // Contract row removed
            detailInfoRow(icon: "person.fill", label: "Technician", value: order.technicianName)

            if !order.description.isEmpty {
                Divider()
                VStack(alignment: .leading, spacing: 4) {
                    Text("Description")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                    Text(order.description)
                        .font(.subheadline)
                }
            }

            if let created = order.createdAt {
                Divider()
                detailInfoRow(icon: "calendar", label: "Created", value: created.dateValue().formatted(date: .abbreviated, time: .shortened))
            }

            if let started = order.startedAt {
                detailInfoRow(icon: "play.circle", label: "Started", value: started.formatted(date: .abbreviated, time: .shortened))
            }

            if let completed = order.completedAt {
                detailInfoRow(icon: "checkmark.circle", label: "Completed", value: completed.formatted(date: .abbreviated, time: .shortened))
            }

            if let responseTime = order.responseTimeMinutes, responseTime > 0 {
                detailInfoRow(icon: "clock", label: "Response Time", value: detailFormatMinutes(responseTime))
            }

            if let resolutionTime = order.resolutionTimeMinutes, resolutionTime > 0 {
                detailInfoRow(icon: "wrench", label: "Resolution Time", value: detailFormatMinutes(resolutionTime))
            }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    // ════════════════════════════════
    // MARK: - Task Checklist
    // ════════════════════════════════

    private var taskChecklistCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Tasks")
                .font(.headline)

            ForEach(order.taskCompletions, id: \.id) { task in
                HStack(spacing: 10) {
                    Button {
                        Task { await vm.toggleTaskCompletion(order: order, taskId: task.id) }
                    } label: {
                        Image(systemName: task.completed ? "checkmark.circle.fill" : "circle")
                            .font(.title3)
                            .foregroundStyle(task.completed ? .green : .secondary)
                    }
                    .buttonStyle(.plain)
                    .disabled(order.status != .IN_PROGRESS)

                    Text(task.title)
                        .font(.subheadline)
                        .strikethrough(task.completed)
                        .foregroundStyle(task.completed ? .secondary : .primary)

                    Spacer()
                }
                .padding(.vertical, 4)

                if task.id != order.taskCompletions.last?.id {
                    Divider()
                }
            }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    // ════════════════════════════════
    // MARK: - Action Buttons
    // ════════════════════════════════

    private var actionButtons: some View {
        VStack(spacing: 10) {
            switch order.status {
            case .ASSIGNED:
                detailActionButton(title: "Begin Work", icon: "play.fill", color: .blue) {
                    Task {
                        if let loc = LocationManagerService.shared.currentLocation {
                            let _ = await vm.beginWork(order: order, currentLocation: loc)
                        } else {
                            let loc = await LocationManagerService.shared.getCurrentLocation()
                            if let loc = loc {
                                let _ = await vm.beginWork(order: order, currentLocation: loc)
                            }
                        }
                    }
                }

            case .IN_PROGRESS:
                detailActionButton(title: "Put On Hold", icon: "pause.fill", color: .purple) {
                    showHoldSheet = true
                }

                detailActionButton(title: "Request Spare Parts", icon: "shippingbox.fill", color: .orange) {
                    showSparePartsRequest = true
                }

                detailActionButton(title: "Complete Work Order", icon: "checkmark.circle.fill", color: .green) {
                    showCompleteConfirm = true
                }

            case .ON_HOLD:
                if let holdNote = order.holdNote, !holdNote.isEmpty {
                    HStack(spacing: 8) {
                        Image(systemName: "note.text")
                            .foregroundStyle(.purple)
                        Text("Hold reason: \(holdNote)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.purple.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
                }

                detailActionButton(title: "Resume Work", icon: "play.fill", color: .blue) {
                    Task { await vm.resumeWork(order: order) }
                }

            case .COMPLETED:
                HStack(spacing: 8) {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                    Text("This work order has been completed")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(14)
                .frame(maxWidth: .infinity)
                .background(Color.green.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))

            case .CANCELLED:
                HStack(spacing: 8) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.red)
                    Text("This work order has been cancelled")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(14)
                .frame(maxWidth: .infinity)
                .background(Color.red.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
            }
        }
    }

    // ════════════════════════════════
    // MARK: - Hold Sheet
    // ════════════════════════════════

    private var holdSheet: some View {
        NavigationStack {
            Form {
                Section("Reason for Hold") {
                    TextField("Enter reason…", text: $holdNote, axis: .vertical)
                        .lineLimit(3...6)
                }

                Section {
                    Button {
                        guard let orderId = order.id else { return }
                        Task {
                            await vm.holdWork(orderId: orderId, note: holdNote)
                            showHoldSheet = false
                            holdNote = ""
                        }
                    } label: {
                        HStack {
                            Spacer()
                            Text("Put On Hold")
                                .font(.headline)
                            Spacer()
                        }
                    }
                    .disabled(holdNote.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .listRowBackground(Color.purple)
                    .foregroundStyle(.white)
                }
            }
            .navigationTitle("Hold Work Order")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { showHoldSheet = false }
                }
            }
        }
        .presentationDetents([.medium])
    }

    // ════════════════════════════════
    // MARK: - Helpers
    // ════════════════════════════════

    private func detailActionButton(title: String, icon: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: {
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            action()
        }) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                Text(title).font(.subheadline.weight(.semibold))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(color, in: RoundedRectangle(cornerRadius: 14))
            .foregroundStyle(.white)
        }
        .buttonStyle(.plain)
    }

    private func detailInfoRow(icon: String, label: String, value: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(width: 20)
            Text(label)
                .font(.caption.weight(.medium))
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.subheadline)
                .lineLimit(1)
        }
    }

    private func detailStatusBadge(_ status: OrderStatus) -> some View {
        Text(detailStatusLabel(status))
            .font(.caption2.weight(.bold))
            .textCase(.uppercase)
            .padding(.horizontal, 8).padding(.vertical, 4)
            .background(detailStatusColor(status).opacity(0.12), in: Capsule())
            .foregroundStyle(detailStatusColor(status))
    }

    private func detailStatusLabel(_ s: OrderStatus) -> String {
        switch s {
        case .ASSIGNED: return "Assigned"
        case .IN_PROGRESS: return "In Progress"
        case .ON_HOLD: return "On Hold"
        case .COMPLETED: return "Completed"
        case .CANCELLED: return "Cancelled"
        }
    }

    private func detailStatusColor(_ s: OrderStatus) -> Color {
        switch s {
        case .ASSIGNED: return .blue
        case .IN_PROGRESS: return .orange
        case .ON_HOLD: return .purple
        case .COMPLETED: return .green
        case .CANCELLED: return .red
        }
    }

    private func detailFormatMinutes(_ mins: Double) -> String {
        if mins < 1 { return "< 1 min" }
        if mins < 60 { return String(format: "%.0f min", mins) }
        let hours = Int(mins) / 60
        let remaining = Int(mins) % 60
        return "\(hours)h \(remaining)m"
    }
}
