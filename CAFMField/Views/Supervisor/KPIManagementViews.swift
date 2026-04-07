//
//  KPIManagementViews.swift
//  CAFMField
//
//  Location: Views/Supervisor/KPIManagementViews.swift
//
//  FIXED: 'if let hold' changed to direct access (totalHoldTimeMinutes is not Optional)
//         Added import FirebaseCore
//

import SwiftUI
import Charts
import FirebaseCore
import FirebaseFirestore

// MARK: - KPI Management View

struct KPIManagementView: View {
    @ObservedObject var vm: SupervisorViewModel
    @State private var kpiConfigs: [KPIConfig] = []
    @State private var completedOrders: [WorkOrder] = []
    @State private var selectedOrder: WorkOrder?
    @State private var showConfigEditor = false
    @State private var currentPage = 1
    private let pageSize = 10

    private var pagedOrders: [WorkOrder] {
        let start = (currentPage - 1) * pageSize
        let end = min(start + pageSize, completedOrders.count)
        guard start < completedOrders.count else { return [] }
        return Array(completedOrders[start..<end])
    }

    private var totalPages: Int {
        max(1, Int(ceil(Double(completedOrders.count) / Double(pageSize))))
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("KPI Targets").font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                    Text("\(kpiConfigs.count) priority levels configured").font(.caption2).foregroundStyle(.tertiary)
                }
                Spacer()
                Button { showConfigEditor = true } label: {
                    Label("Configure", systemImage: "slider.horizontal.3")
                        .font(.caption.weight(.medium))
                        .padding(.horizontal, 12).padding(.vertical, 6)
                        .background(Color(.tertiarySystemFill), in: Capsule())
                }
            }
            .padding(.horizontal, 16).padding(.vertical, 10)

            if !completedOrders.isEmpty {
                kpiOverviewChart.padding(.horizontal, 16).padding(.bottom, 12)
            }

            if completedOrders.isEmpty && !vm.isLoading {
                VStack(spacing: 16) {
                    Spacer()
                    Image(systemName: "chart.bar").font(.system(size: 48)).foregroundStyle(.tertiary)
                    Text("No Completed Orders").font(.title3.weight(.semibold))
                    Text("KPI data appears when work orders are completed").font(.subheadline).foregroundStyle(.secondary).multilineTextAlignment(.center)
                    Spacer()
                }
                .padding(.horizontal, 32)
            } else {
                List {
                    ForEach(pagedOrders) { order in
                        let result = vm.evaluateKPI(for: order, configs: kpiConfigs)
                        Button { selectedOrder = order } label: {
                            KPIOrderRow(order: order, result: result)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .listStyle(.insetGrouped)
            }

            PaginationView(currentPage: currentPage, totalPages: totalPages) { page in currentPage = page }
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

    private var kpiOverviewChart: some View {
        let metCount = completedOrders.filter { vm.evaluateKPI(for: $0, configs: kpiConfigs).overallMet }.count
        let notMetCount = completedOrders.count - metCount

        return VStack(alignment: .leading, spacing: 8) {
            Text("KPI Overview").font(.subheadline.weight(.semibold))
            Chart {
                BarMark(x: .value("Status", "Met"), y: .value("Count", metCount)).foregroundStyle(.green)
                BarMark(x: .value("Status", "Not Met"), y: .value("Count", notMetCount)).foregroundStyle(.red)
            }
            .frame(height: 120)
            .chartYAxis { AxisMarks(position: .leading) }
            HStack(spacing: 16) {
                HStack(spacing: 4) { Circle().fill(.green).frame(width: 8, height: 8); Text("Met: \(metCount)").font(.caption2) }
                HStack(spacing: 4) { Circle().fill(.red).frame(width: 8, height: 8); Text("Not Met: \(notMetCount)").font(.caption2) }
            }.foregroundStyle(.secondary)
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
    }

    private func reload() async {
        kpiConfigs = await vm.loadKPIConfigs()
        await vm.loadWorkOrders()
        completedOrders = vm.workOrders.filter { $0.status == .COMPLETED }
    }
}

// MARK: - KPI Order Row
struct KPIOrderRow: View {
    let order: WorkOrder; let result: KPIResult
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(order.orderNumber).font(.subheadline.weight(.medium))
                Spacer()
                Image(systemName: result.overallMet ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .foregroundStyle(result.overallMet ? .green : .red)
                Text(result.overallMet ? "KPI Met" : "KPI Not Met")
                    .font(.caption.weight(.semibold)).foregroundStyle(result.overallMet ? .green : .red)
            }
            HStack(spacing: 12) {
                Label(order.priority.rawValue, systemImage: order.priority.icon)
                    .font(.caption).foregroundStyle(Color.priorityColor(order.priority))
                Spacer()
                Image(systemName: "chevron.right").font(.caption.weight(.semibold)).foregroundStyle(.tertiary)
            }
        }.padding(.vertical, 4)
    }
}

// MARK: - KPI Detail View
struct KPIDetailView: View {
    let order: WorkOrder; let configs: [KPIConfig]; let vm: SupervisorViewModel
    @Environment(\.dismiss) private var dismiss

    private var result: KPIResult { vm.evaluateKPI(for: order, configs: configs) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    VStack(spacing: 8) {
                        Text(order.orderNumber).font(.title2.bold())
                        HStack(spacing: 8) {
                            Image(systemName: result.overallMet ? "checkmark.seal.fill" : "xmark.seal.fill").font(.title3)
                            Text(result.overallMet ? "KPI Satisfied" : "KPI Not Met").font(.headline)
                        }.foregroundStyle(result.overallMet ? .green : .red)
                    }.padding(.top, 8)

                    kpiBarChart(title: "Response Time", target: result.responseTimeTarget, actual: result.responseTimeActual, met: result.responseTimeMet).padding(.horizontal, 16)
                    kpiBarChart(title: "Resolution Time", target: result.resolutionTimeTarget, actual: result.resolutionTimeActual, met: result.resolutionTimeMet).padding(.horizontal, 16)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Order Details").font(.headline)
                        LabeledContent("Asset", value: order.assetName)
                        LabeledContent("Technician", value: order.technicianName)
                        LabeledContent("Priority", value: order.priority.rawValue)
                        // FIXED: totalHoldTimeMinutes is NOT optional
                        if order.totalHoldTimeMinutes > 0 {
                            LabeledContent("Hold Time", value: kpiFormatMinutes(order.totalHoldTimeMinutes))
                        }
                    }
                    .padding(16)
                    .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
                    .padding(.horizontal, 16)
                }
                .padding(.bottom, 24)
            }
            .navigationTitle("KPI Details").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
        }
    }

    private func kpiBarChart(title: String, target: Double, actual: Double, met: Bool) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title).font(.subheadline.weight(.semibold))
                Spacer()
                Image(systemName: met ? "checkmark.circle.fill" : "xmark.circle.fill").foregroundStyle(met ? .green : .red)
                Text(met ? "Met" : "Exceeded").font(.caption.weight(.semibold)).foregroundStyle(met ? .green : .red)
            }
            Chart {
                BarMark(x: .value("Type", "Target"), y: .value("Minutes", target)).foregroundStyle(.blue.opacity(0.6))
                BarMark(x: .value("Type", "Actual"), y: .value("Minutes", actual)).foregroundStyle(met ? .green : .red)
            }
            .frame(height: 140).chartYAxisLabel("Minutes")
            HStack(spacing: 16) {
                HStack(spacing: 4) { Circle().fill(.blue.opacity(0.6)).frame(width: 8, height: 8); Text("Target: \(kpiFormatMinutes(target))").font(.caption2) }
                HStack(spacing: 4) { Circle().fill(met ? .green : .red).frame(width: 8, height: 8); Text("Actual: \(kpiFormatMinutes(actual))").font(.caption2) }
            }.foregroundStyle(.secondary)
        }
        .padding(14).background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
    }

    private func kpiFormatMinutes(_ mins: Double) -> String {
        if mins < 1 { return "< 1 min" }
        if mins < 60 { return String(format: "%.0f min", mins) }
        let hours = Int(mins) / 60; let remaining = Int(mins) % 60
        return "\(hours)h \(remaining)m"
    }
}

// WorkOrder Hashable conformance for .sheet(item:)
extension WorkOrder: Hashable {
    static func == (lhs: WorkOrder, rhs: WorkOrder) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

// MARK: - KPI Config Editor
struct KPIConfigEditorView: View {
    @ObservedObject var vm: SupervisorViewModel
    @Binding var configs: [KPIConfig]
    @Environment(\.dismiss) private var dismiss

    @State private var emergencyResponse: Double = 15
    @State private var emergencyResolution: Double = 60
    @State private var urgentResponse: Double = 60
    @State private var urgentResolution: Double = 240
    @State private var normalResponse: Double = 240
    @State private var normalResolution: Double = 1440

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Text("Set target response and resolution times for each urgency level.")
                        .font(.caption).foregroundStyle(.secondary)
                }
                kpiSection("EMERGENCY", color: .red, icon: "exclamationmark.triangle.fill", response: $emergencyResponse, resolution: $emergencyResolution)
                kpiSection("URGENT", color: .orange, icon: "exclamationmark.circle.fill", response: $urgentResponse, resolution: $urgentResolution)
                kpiSection("NORMAL", color: .green, icon: "info.circle.fill", response: $normalResponse, resolution: $normalResolution)
            }
            .navigationTitle("KPI Targets").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("Save") { Task { await saveAll(); dismiss() } } }
            }
            .onAppear { loadExisting() }
        }
    }

    private func kpiSection(_ priority: String, color: Color, icon: String, response: Binding<Double>, resolution: Binding<Double>) -> some View {
        Section {
            HStack(spacing: 8) { Image(systemName: icon).foregroundStyle(color); Text(priority).font(.subheadline.weight(.semibold)) }
            VStack(alignment: .leading, spacing: 4) {
                Text("Response Time: \(cfgFormatMinutes(response.wrappedValue))").font(.caption.weight(.medium))
                Slider(value: response, in: 5...480, step: 5).tint(color)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text("Resolution Time: \(cfgFormatMinutes(resolution.wrappedValue))").font(.caption.weight(.medium))
                Slider(value: resolution, in: 15...2880, step: 15).tint(color)
            }
        }
    }

    private func loadExisting() {
        for c in configs {
            switch c.priority {
            case "EMERGENCY": emergencyResponse = c.responseTimeMinutes; emergencyResolution = c.resolutionTimeMinutes
            case "URGENT": urgentResponse = c.responseTimeMinutes; urgentResolution = c.resolutionTimeMinutes
            case "NORMAL": normalResponse = c.responseTimeMinutes; normalResolution = c.resolutionTimeMinutes
            default: break
            }
        }
    }

    private func saveAll() async {
        for (priority, resp, res) in [("EMERGENCY", emergencyResponse, emergencyResolution), ("URGENT", urgentResponse, urgentResolution), ("NORMAL", normalResponse, normalResolution)] {
            await vm.saveKPIConfig(KPIConfig(priority: priority, responseTimeMinutes: resp, resolutionTimeMinutes: res, createdBy: ""))
        }
        configs = await vm.loadKPIConfigs()
    }

    private func cfgFormatMinutes(_ mins: Double) -> String {
        if mins < 60 { return String(format: "%.0f min", mins) }
        let hours = Int(mins) / 60; let remaining = Int(mins) % 60
        if remaining == 0 { return "\(hours)h" }
        return "\(hours)h \(remaining)m"
    }
}
