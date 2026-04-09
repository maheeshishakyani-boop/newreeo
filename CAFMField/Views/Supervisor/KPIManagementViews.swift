//
//  KPIManagementViews.swift
//  CAFMField
//
//  IMPROVED: Two summary cards (KPI Met / Not Met), work order list below,
//  detail view with clear charts showing timing + info
//

import SwiftUI
import Charts
import FirebaseCore
import FirebaseFirestore

struct KPIManagementView: View {
    @ObservedObject var vm: SupervisorViewModel
    @State private var kpiConfigs: [KPIConfig] = []
    @State private var completedOrders: [WorkOrder] = []
    @State private var selectedOrder: WorkOrder?
    @State private var showConfigEditor = false
    @State private var currentPage = 1
    private let pageSize = 10

    private var metOrders: [WorkOrder] {
        completedOrders.filter { vm.evaluateKPI(for: $0, configs: kpiConfigs).overallMet }
    }
    private var notMetOrders: [WorkOrder] {
        completedOrders.filter { !vm.evaluateKPI(for: $0, configs: kpiConfigs).overallMet }
    }

    private var paged: [WorkOrder] {
        let s = (currentPage - 1) * pageSize
        let e = min(s + pageSize, completedOrders.count)
        guard s < completedOrders.count else { return [] }
        return Array(completedOrders[s..<e])
    }
    private var totalPages: Int {
        max(1, Int(ceil(Double(completedOrders.count) / Double(pageSize))))
    }

    var body: some View {
        VStack(spacing: 0) {
            // Config button
            HStack {
                Text("KPI Dashboard").font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                Spacer()
                Button { showConfigEditor = true } label: {
                    Label("Configure", systemImage: "slider.horizontal.3")
                        .font(.caption.weight(.medium))
                        .padding(.horizontal, 12).padding(.vertical, 6)
                        .background(Color(.tertiarySystemFill), in: Capsule())
                }
            }
            .padding(.horizontal, 16).padding(.vertical, 10)

            ScrollView {
                VStack(spacing: 16) {
                    // Two summary cards
                    HStack(spacing: 12) {
                        kpiSummaryCard(
                            title: "KPI Met",
                            count: metOrders.count,
                            icon: "checkmark.circle.fill",
                            color: .green
                        )
                        kpiSummaryCard(
                            title: "KPI Not Met",
                            count: notMetOrders.count,
                            icon: "xmark.circle.fill",
                            color: .red
                        )
                    }
                    .padding(.horizontal, 16)

                    // Work orders list
                    if completedOrders.isEmpty && !vm.isLoading {
                        VStack(spacing: 16) {
                            Image(systemName: "chart.bar").font(.system(size: 48)).foregroundStyle(.tertiary)
                            Text("No Completed Orders").font(.title3.weight(.semibold))
                            Text("KPI data appears when work orders are completed")
                                .font(.subheadline).foregroundStyle(.secondary).multilineTextAlignment(.center)
                        }
                        .padding(.vertical, 40)
                    } else {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Completed Work Orders")
                                .font(.subheadline.weight(.semibold))
                                .padding(.horizontal, 16)

                            ForEach(paged) { order in
                                let result = vm.evaluateKPI(for: order, configs: kpiConfigs)
                                Button { selectedOrder = order } label: {
                                    HStack(spacing: 12) {
                                        Image(systemName: result.overallMet ? "checkmark.circle.fill" : "xmark.circle.fill")
                                            .font(.title3)
                                            .foregroundStyle(result.overallMet ? .green : .red)

                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(order.orderNumber)
                                                .font(.subheadline.weight(.medium))
                                                .foregroundStyle(.primary)
                                            Text(order.assetName)
                                                .font(.caption).foregroundStyle(.secondary).lineLimit(1)
                                        }

                                        Spacer()

                                        VStack(alignment: .trailing, spacing: 2) {
                                            PriorityBadge(priority: order.priority)
                                            Text(result.overallMet ? "Met" : "Not Met")
                                                .font(.caption2.weight(.bold))
                                                .foregroundStyle(result.overallMet ? .green : .red)
                                        }

                                        Image(systemName: "chevron.right")
                                            .font(.caption.weight(.semibold)).foregroundStyle(.tertiary)
                                    }
                                    .padding(14)
                                    .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12))
                                }
                                .buttonStyle(.plain)
                                .padding(.horizontal, 16)
                            }
                        }
                    }
                }
                .padding(.bottom, 16)
            }

            PaginationView(currentPage: currentPage, totalPages: totalPages) { page in
                currentPage = page
            }
        }
        .navigationTitle("KPI Management")
        .task { await reload() }
        .refreshable { await reload() }
        .sheet(isPresented: $showConfigEditor) {
            KPIConfigEditorView(vm: vm, configs: $kpiConfigs)
        }
        .sheet(item: $selectedOrder) { order in
            KPIDetailView(order: order, configs: kpiConfigs, vm: vm)
        }
        .loadingOverlay(vm.isLoading)
    }

    private func kpiSummaryCard(title: String, count: Int, icon: String, color: Color) -> some View {
        VStack(spacing: 10) {
            Image(systemName: icon)
                .font(.title.weight(.semibold))
                .foregroundStyle(color)
            Text("\(count)")
                .font(.title.bold())
            Text(title)
                .font(.caption.weight(.medium))
                .foregroundStyle(.secondary)
            Text("work order\(count == 1 ? "" : "s")")
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(color.opacity(0.06), in: RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(color.opacity(0.2), lineWidth: 1)
        )
    }

    private func reload() async {
        kpiConfigs = await vm.loadKPIConfigs()
        await vm.loadWorkOrders()
        completedOrders = vm.workOrders.filter { $0.status == .COMPLETED }
    }
}

// MARK: - KPI Detail View

struct KPIDetailView: View {
    let order: WorkOrder
    let configs: [KPIConfig]
    let vm: SupervisorViewModel
    @Environment(\.dismiss) private var dismiss

    private var result: KPIResult { vm.evaluateKPI(for: order, configs: configs) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Header
                    VStack(spacing: 8) {
                        Text(order.orderNumber).font(.title2.bold())
                        HStack(spacing: 8) {
                            Image(systemName: result.overallMet ? "checkmark.seal.fill" : "xmark.seal.fill")
                                .font(.title3)
                            Text(result.overallMet ? "KPI Satisfied" : "KPI Not Met")
                                .font(.headline)
                        }
                        .foregroundStyle(result.overallMet ? .green : .red)
                        .padding(.horizontal, 16).padding(.vertical, 8)
                        .background(
                            (result.overallMet ? Color.green : Color.red).opacity(0.08),
                            in: Capsule()
                        )
                    }
                    .padding(.top, 8)

                    // Response Time Chart
                    timeChart(
                        title: "Response Time",
                        subtitle: "Did technician start before target?",
                        target: result.responseTimeTarget,
                        actual: result.responseTimeActual,
                        met: result.responseTimeMet
                    )
                    .padding(.horizontal, 16)

                    // Resolution Time Chart
                    timeChart(
                        title: "Resolution Time",
                        subtitle: "Did technician finish before target?",
                        target: result.resolutionTimeTarget,
                        actual: result.resolutionTimeActual,
                        met: result.resolutionTimeMet
                    )
                    .padding(.horizontal, 16)

                    // Order Info
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Work Order Details").font(.headline)
                        Divider()
                        infoRow("Order", order.orderNumber)
                        infoRow("Asset", order.assetName)
                        infoRow("Asset Tag", order.assetTag)
                        infoRow("Technician", order.technicianName)
                        infoRow("Priority", order.priority.rawValue)
                        if let created = order.createdAt?.dateValue() {
                            infoRow("Created", fmtDate(created))
                        }
                        if let started = order.startedAt {
                            infoRow("Started", fmtDate(started))
                        }
                        if let completed = order.completedAt {
                            infoRow("Completed", fmtDate(completed))
                        }
                        if order.totalHoldTimeMinutes > 0 {
                            infoRow("Hold Time", fmtMins(order.totalHoldTimeMinutes))
                        }
                    }
                    .padding(16)
                    .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
                    .padding(.horizontal, 16)
                }
                .padding(.bottom, 24)
            }
            .navigationTitle("KPI Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(content: {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
            })
        }
    }

    private func timeChart(title: String, subtitle: String, target: Double, actual: Double, met: Bool) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.subheadline.weight(.bold))
                    Text(subtitle).font(.caption2).foregroundStyle(.secondary)
                }
                Spacer()
                HStack(spacing: 4) {
                    Image(systemName: met ? "checkmark.circle.fill" : "xmark.circle.fill")
                    Text(met ? "Met" : "Exceeded")
                }
                .font(.caption.weight(.bold))
                .foregroundStyle(met ? .green : .red)
                .padding(.horizontal, 10).padding(.vertical, 4)
                .background((met ? Color.green : Color.red).opacity(0.1), in: Capsule())
            }

            Chart {
                BarMark(x: .value("Type", "Target"), y: .value("Min", target))
                    .foregroundStyle(.blue.opacity(0.5))
                    .annotation(position: .top) { Text(fmtMins(target)).font(.caption2).foregroundStyle(.blue) }
                BarMark(x: .value("Type", "Actual"), y: .value("Min", actual))
                    .foregroundStyle(met ? .green : .red)
                    .annotation(position: .top) { Text(fmtMins(actual)).font(.caption2).foregroundStyle(met ? .green : .red) }
            }
            .frame(height: 160)
            .chartYAxisLabel("Minutes")
            .chartXAxis {
                AxisMarks { _ in
                    AxisValueLabel()
                }
            }

            HStack(spacing: 20) {
                HStack(spacing: 4) {
                    Circle().fill(.blue.opacity(0.5)).frame(width: 8, height: 8)
                    Text("Target: \(fmtMins(target))").font(.caption2)
                }
                HStack(spacing: 4) {
                    Circle().fill(met ? .green : .red).frame(width: 8, height: 8)
                    Text("Actual: \(fmtMins(actual))").font(.caption2)
                }
                Spacer()
                Text(met ? "Within target" : "Over by \(fmtMins(actual - target))")
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(met ? .green : .red)
            }
            .foregroundStyle(.secondary)
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
    }

    private func infoRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label).font(.caption.weight(.medium)).foregroundStyle(.secondary).frame(width: 100, alignment: .leading)
            Text(value).font(.subheadline)
            Spacer()
        }
    }

    private func fmtMins(_ m: Double) -> String {
        if m < 1 { return "< 1 min" }
        if m < 60 { return String(format: "%.0f min", m) }
        let h = Int(m) / 60; let r = Int(m) % 60
        return "\(h)h \(r)m"
    }
    private func fmtDate(_ d: Date) -> String {
        d.formatted(date: .abbreviated, time: .shortened)
    }
}

extension WorkOrder: Hashable {
    static func == (lhs: WorkOrder, rhs: WorkOrder) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

// MARK: - KPI Config Editor

struct KPIConfigEditorView: View {
    @ObservedObject var vm: SupervisorViewModel
    @Binding var configs: [KPIConfig]
    @Environment(\.dismiss) private var dismiss

    @State private var emResp: Double = 15
    @State private var emRes: Double = 60
    @State private var urResp: Double = 60
    @State private var urRes: Double = 240
    @State private var noResp: Double = 240
    @State private var noRes: Double = 1440

    var body: some View {
        NavigationStack {
            Form {
                Section { Text("Set target times for each urgency level.").font(.caption).foregroundStyle(.secondary) }
                kpiSliderSection("EMERGENCY", color: .red, icon: "exclamationmark.triangle.fill", resp: $emResp, res: $emRes)
                kpiSliderSection("URGENT", color: .orange, icon: "exclamationmark.circle.fill", resp: $urResp, res: $urRes)
                kpiSliderSection("NORMAL", color: .green, icon: "info.circle.fill", resp: $noResp, res: $noRes)
            }
            .navigationTitle("KPI Targets").navigationBarTitleDisplayMode(.inline)
            .toolbar(content: {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("Save") { Task { await saveAll(); dismiss() } } }
            })
            .onAppear { loadExisting() }
        }
    }

    private func kpiSliderSection(_ p: String, color: Color, icon: String, resp: Binding<Double>, res: Binding<Double>) -> some View {
        Section {
            HStack(spacing: 8) { Image(systemName: icon).foregroundStyle(color); Text(p).font(.subheadline.weight(.semibold)) }
            VStack(alignment: .leading, spacing: 4) {
                Text("Response: \(fmtMin(resp.wrappedValue))").font(.caption.weight(.medium))
                Slider(value: resp, in: 5...480, step: 5).tint(color)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text("Resolution: \(fmtMin(res.wrappedValue))").font(.caption.weight(.medium))
                Slider(value: res, in: 15...2880, step: 15).tint(color)
            }
        }
    }

    private func loadExisting() {
        for c in configs {
            switch c.priority {
            case "EMERGENCY": emResp = c.responseTimeMinutes; emRes = c.resolutionTimeMinutes
            case "URGENT": urResp = c.responseTimeMinutes; urRes = c.resolutionTimeMinutes
            case "NORMAL": noResp = c.responseTimeMinutes; noRes = c.resolutionTimeMinutes
            default: break
            }
        }
    }
    private func saveAll() async {
        for (p, r, s) in [("EMERGENCY", emResp, emRes), ("URGENT", urResp, urRes), ("NORMAL", noResp, noRes)] {
            await vm.saveKPIConfig(KPIConfig(priority: p, responseTimeMinutes: r, resolutionTimeMinutes: s, createdBy: ""))
        }
        configs = await vm.loadKPIConfigs()
    }
    private func fmtMin(_ m: Double) -> String {
        if m < 60 { return String(format: "%.0f min", m) }
        let h = Int(m) / 60; let r = Int(m) % 60
        return r == 0 ? "\(h)h" : "\(h)h \(r)m"
    }
}
