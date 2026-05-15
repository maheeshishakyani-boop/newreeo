////
////
////
////import SwiftUI
////import Charts
////import FirebaseCore
////import FirebaseFirestore
////
////struct KPIManagementView: View {
////    @ObservedObject var vm: SupervisorViewModel
////    @State private var kpiConfigs: [KPIConfig] = []
////    @State private var completedOrders: [WorkOrder] = []
////    @State private var selectedOrder: WorkOrder?
////    @State private var showConfigEditor = false
////    @State private var currentPage = 1
////    private let pageSize = 5
////
////    private var metOrders: [WorkOrder] {
////        completedOrders.filter { vm.evaluateKPI(for: $0, configs: kpiConfigs).overallMet }
////    }
////    private var notMetOrders: [WorkOrder] {
////        completedOrders.filter { !vm.evaluateKPI(for: $0, configs: kpiConfigs).overallMet }
////    }
////
////    private var paged: [WorkOrder] {
////        let s = (currentPage - 1) * pageSize
////        let e = min(s + pageSize, completedOrders.count)
////        guard s < completedOrders.count else { return [] }
////        return Array(completedOrders[s..<e])
////    }
////    private var totalPages: Int {
////        max(1, Int(ceil(Double(completedOrders.count) / Double(pageSize))))
////    }
////
////    var body: some View {
////        ZStack {
////            AppBackground()
////            VStack(spacing: 0) {
////                ScrollView {
////                    VStack(spacing: 18) {
////                        // Summary cards
////                        HStack(spacing: 12) {
////                            kpiSummary(title: "KPI Met", count: metOrders.count, total: completedOrders.count,
////                                       icon: "checkmark.circle.fill",
////                                       color: AppTheme.success, soft: AppTheme.successSoft)
////                            kpiSummary(title: "Not Met", count: notMetOrders.count, total: completedOrders.count,
////                                       icon: "xmark.circle.fill",
////                                       color: AppTheme.danger, soft: AppTheme.dangerSoft)
////                        }
////                        .padding(.horizontal, 16)
////
////                        // Configure button
////                        Button { showConfigEditor = true } label: {
////                            HStack {
////                                Image(systemName: "slider.horizontal.3")
////                                Text("Configure KPI Targets")
////                                    .font(.subheadline.weight(.semibold))
////                                Spacer()
////                                Image(systemName: "chevron.right")
////                                    .font(.caption.weight(.bold))
////                            }
////                            .foregroundColor(AppTheme.primary)
////                            .padding(14)
////                            .background(AppTheme.primarySoft, in: RoundedRectangle(cornerRadius: 12))
////                        }
////                        .padding(.horizontal, 16)
////
////                        if completedOrders.isEmpty && !vm.isLoading {
////                            AppEmptyState(icon: "chart.bar",
////                                          title: "No Completed Orders",
////                                          subtitle: "KPI data will appear once work orders are completed")
////                                .padding(.top, 24)
////                        } else {
////                            VStack(alignment: .leading, spacing: 10) {
////                                Text("Completed Work Orders")
////                                    .font(.headline)
////                                    .foregroundColor(AppTheme.textPrimary)
////                                    .padding(.horizontal, 16)
////
////                                ForEach(paged) { order in
////                                    let r = vm.evaluateKPI(for: order, configs: kpiConfigs)
////                                    Button { selectedOrder = order } label: {
////                                        kpiRow(order: order, result: r)
////                                    }
////                                    .buttonStyle(.plain)
////                                    .padding(.horizontal, 16)
////                                }
////                            }
////                        }
////                    }
////                    .padding(.vertical, 16)
////                }
////                PaginationView(currentPage: currentPage, totalPages: totalPages) { p in currentPage = p }
////            }
////        }
////        .navigationTitle("KPI Dashboard")
////        .navAppearance()
////        .task { await reload() }
////        .refreshable { await reload() }
////        .sheet(isPresented: $showConfigEditor) {
////            KPIConfigEditorView(vm: vm, configs: $kpiConfigs)
////        }
////        .sheet(item: $selectedOrder) { order in
////            KPIDetailView(order: order, configs: kpiConfigs, vm: vm)
////        }
////        .loadingOverlay(vm.isLoading)
////    }
////
////    private func kpiSummary(title: String, count: Int, total: Int, icon: String, color: Color, soft: Color) -> some View {
////        let percent = total > 0 ? Int((Double(count) / Double(total)) * 100) : 0
////        return VStack(spacing: 12) {
////            ZStack {
////                Circle().fill(soft).frame(width: 56, height: 56)
////                Image(systemName: icon)
////                    .font(.title2)
////                    .foregroundColor(color)
////            }
////            Text("\(count)")
////                .font(.system(size: 32, weight: .bold))
////                .foregroundColor(AppTheme.textPrimary)
////            Text(title)
////                .font(.caption.weight(.semibold))
////                .foregroundColor(AppTheme.textSecondary)
////            Text("\(percent)% of total")
////                .font(.caption2)
////                .foregroundColor(AppTheme.textTertiary)
////        }
////        .frame(maxWidth: .infinity)
////        .padding(.vertical, 18)
////        .appCard()
////    }
////
////    private func kpiRow(order: WorkOrder, result: KPIResult) -> some View {
////        HStack(spacing: 14) {
////            ZStack {
////                Circle()
////                    .fill(result.overallMet ? AppTheme.successSoft : AppTheme.dangerSoft)
////                    .frame(width: 44, height: 44)
////                Image(systemName: result.overallMet ? "checkmark" : "xmark")
////                    .font(.body.weight(.bold))
////                    .foregroundColor(result.overallMet ? AppTheme.success : AppTheme.danger)
////            }
////            VStack(alignment: .leading, spacing: 3) {
////                Text(order.orderNumber)
////                    .font(.subheadline.weight(.semibold))
////                    .foregroundColor(AppTheme.textPrimary)
////                Text(order.assetName)
////                    .font(.caption)
////                    .foregroundColor(AppTheme.textSecondary)
////                    .lineLimit(1)
////            }
////            Spacer()
////            VStack(alignment: .trailing, spacing: 4) {
////                PriorityBadge(priority: order.priority)
////                Text(result.overallMet ? "Target Met" : "Target Missed")
////                    .font(.caption2.weight(.bold))
////                    .foregroundColor(result.overallMet ? AppTheme.success : AppTheme.danger)
////            }
////            Image(systemName: "chevron.right")
////                .font(.caption.weight(.semibold))
////                .foregroundColor(AppTheme.textTertiary)
////        }
////        .padding(14)
////        .appCard()
////    }
////
////    private func reload() async {
////        kpiConfigs = await vm.loadKPIConfigs()
////        await vm.loadWorkOrders()
////        completedOrders = vm.workOrders.filter { $0.status == .COMPLETED }
////    }
////}
////
////// MARK: - KPI Detail (Redesigned: Clean, easy to scan)
////struct KPIDetailView: View {
////    let order: WorkOrder
////    let configs: [KPIConfig]
////    let vm: SupervisorViewModel
////    @Environment(\.dismiss) private var dismiss
////
////    private var result: KPIResult { vm.evaluateKPI(for: order, configs: configs) }
////
////    var body: some View {
////        NavigationStack {
////            ZStack {
////                AppBackground()
////                ScrollView {
////                    VStack(spacing: 18) {
////                        verdict
////                        timingCard(
////                            title: "Response Time",
////                            subtitle: "Time from creation to first action",
////                            icon: "bolt.fill",
////                            target: result.responseTimeTarget,
////                            actual: result.responseTimeActual,
////                            met: result.responseTimeMet
////                        )
////                        timingCard(
////                            title: "Resolution Time",
////                            subtitle: "Time from creation to completion",
////                            icon: "checkmark.circle.fill",
////                            target: result.resolutionTimeTarget,
////                            actual: result.resolutionTimeActual,
////                            met: result.resolutionTimeMet
////                        )
////                        orderInfo
////                    }
////                    .padding(16)
////                }
////            }
////            .navigationTitle("KPI Report")
////            .navigationBarTitleDisplayMode(.inline)
////            .navAppearance()
////            .toolbar {
////                ToolbarItem(placement: .confirmationAction) {
////                    Button("Done") { dismiss() }
////                        .foregroundColor(AppTheme.primary)
////                        .fontWeight(.semibold)
////                }
////            }
////        }
////    }
////
////    // MARK: - Verdict (top hero)
////    private var verdict: some View {
////        VStack(spacing: 14) {
////            ZStack {
////                Circle()
////                    .fill(result.overallMet ? AppTheme.successSoft : AppTheme.dangerSoft)
////                    .frame(width: 88, height: 88)
////                Image(systemName: result.overallMet ? "checkmark.seal.fill" : "exclamationmark.triangle.fill")
////                    .font(.system(size: 40))
////                    .foregroundColor(result.overallMet ? AppTheme.success : AppTheme.danger)
////            }
////
////            Text(order.orderNumber)
////                .font(.title2.bold())
////                .foregroundColor(AppTheme.textPrimary)
////
////            Text(result.overallMet ? "All KPI Targets Met" : "KPI Targets Not Met")
////                .font(.headline)
////                .foregroundColor(result.overallMet ? AppTheme.success : AppTheme.danger)
////
////            Text(result.overallMet
////                 ? "This work order was completed within both response and resolution time targets."
////                 : "One or more KPI targets were exceeded. See details below.")
////                .font(.subheadline)
////                .foregroundColor(AppTheme.textSecondary)
////                .multilineTextAlignment(.center)
////                .padding(.horizontal)
////        }
////        .frame(maxWidth: .infinity)
////        .padding(.vertical, 24)
////        .appCard()
////    }
////
////    // MARK: - Timing Card (clear, no confusing chart)
////    private func timingCard(title: String, subtitle: String, icon: String, target: Double, actual: Double, met: Bool) -> some View {
////        let color = met ? AppTheme.success : AppTheme.danger
////        let soft = met ? AppTheme.successSoft : AppTheme.dangerSoft
////        let percent = target > 0 ? min(actual / target, 2.0) : 1.0
////
////        return VStack(alignment: .leading, spacing: 16) {
////            // Header
////            HStack(spacing: 12) {
////                ZStack {
////                    Circle().fill(soft).frame(width: 44, height: 44)
////                    Image(systemName: icon).foregroundColor(color)
////                }
////                VStack(alignment: .leading, spacing: 2) {
////                    Text(title)
////                        .font(.subheadline.weight(.bold))
////                        .foregroundColor(AppTheme.textPrimary)
////                    Text(subtitle)
////                        .font(.caption)
////                        .foregroundColor(AppTheme.textSecondary)
////                }
////                Spacer()
////                StatusBadge(met ? "On Target" : "Exceeded", color: color, soft: soft)
////            }
////
////            // Comparison rows
////            HStack(spacing: 12) {
////                metricBox(label: "TARGET", value: fmtMins(target),
////                          color: AppTheme.textSecondary, soft: AppTheme.surfaceAlt)
////                metricBox(label: "ACTUAL", value: fmtMins(actual),
////                          color: color, soft: soft)
////            }
////
////            // Visual bar
////            VStack(alignment: .leading, spacing: 6) {
////                GeometryReader { geo in
////                    ZStack(alignment: .leading) {
////                        // Track
////                        RoundedRectangle(cornerRadius: 6)
////                            .fill(AppTheme.surfaceAlt)
////                            .frame(height: 12)
////                        // Target marker line at 100%
////                        Rectangle()
////                            .fill(AppTheme.textSecondary)
////                            .frame(width: 2, height: 18)
////                            .offset(x: geo.size.width / max(percent, 1.0) - 1, y: -3)
////                            .opacity(percent > 1 ? 1 : 0)
////                        // Filled portion
////                        RoundedRectangle(cornerRadius: 6)
////                            .fill(color)
////                            .frame(width: min(geo.size.width * percent / 2.0, geo.size.width), height: 12)
////                    }
////                }
////                .frame(height: 18)
////
////                HStack {
////                    Text(met ? "Within target" : "Over by \(fmtMins(actual - target))")
////                        .font(.caption.weight(.medium))
////                        .foregroundColor(color)
////                    Spacer()
////                    Text("\(Int((actual / max(target, 1)) * 100))% of target")
////                        .font(.caption)
////                        .foregroundColor(AppTheme.textTertiary)
////                }
////            }
////        }
////        .padding(16)
////        .appCard()
////    }
////
////    private func metricBox(label: String, value: String, color: Color, soft: Color) -> some View {
////        VStack(alignment: .leading, spacing: 6) {
////            Text(label)
////                .font(.caption2.weight(.bold))
////                .foregroundColor(AppTheme.textTertiary)
////                .tracking(0.5)
////            Text(value)
////                .font(.title3.weight(.bold))
////                .foregroundColor(color)
////        }
////        .frame(maxWidth: .infinity, alignment: .leading)
////        .padding(12)
////        .background(soft, in: RoundedRectangle(cornerRadius: 10))
////    }
////
////    // MARK: - Order info
////    private var orderInfo: some View {
////        VStack(alignment: .leading, spacing: 14) {
////            ThemedSectionHeader(title: "Work Order Details", icon: "info.circle.fill")
////            VStack(spacing: 0) {
////                infoRow("Asset", order.assetName)
////                divider()
////                infoRow("Asset Tag", order.assetTag)
////                divider()
////                infoRow("Technician", order.technicianName)
////                divider()
////                infoRow("Priority", order.priority.rawValue)
////                if let c = order.createdAt?.dateValue() {
////                    divider(); infoRow("Created", fmtDate(c))
////                }
////                if let s = order.startedAt {
////                    divider(); infoRow("Started", fmtDate(s))
////                }
////                if let e = order.completedAt {
////                    divider(); infoRow("Completed", fmtDate(e))
////                }
////                if order.totalHoldTimeMinutes > 0 {
////                    divider(); infoRow("Hold Time", fmtMins(order.totalHoldTimeMinutes))
////                }
////            }
////        }
////        .padding(16)
////        .appCard()
////    }
////
////    private func infoRow(_ label: String, _ value: String) -> some View {
////        HStack {
////            Text(label)
////                .font(.caption.weight(.medium))
////                .foregroundColor(AppTheme.textSecondary)
////            Spacer()
////            Text(value)
////                .font(.subheadline.weight(.medium))
////                .foregroundColor(AppTheme.textPrimary)
////                .multilineTextAlignment(.trailing)
////        }
////        .padding(.vertical, 10)
////    }
////
////    private func divider() -> some View { Divider().background(AppTheme.divider) }
////
////    private func fmtMins(_ m: Double) -> String {
////        if m < 1 { return "< 1 min" }
////        if m < 60 { return String(format: "%.0f min", m) }
////        let h = Int(m) / 60; let r = Int(m) % 60
////        return r == 0 ? "\(h)h" : "\(h)h \(r)m"
////    }
////    private func fmtDate(_ d: Date) -> String {
////        d.formatted(date: .abbreviated, time: .shortened)
////    }
////}
////
////extension WorkOrder: Hashable {
////    public static func == (lhs: WorkOrder, rhs: WorkOrder) -> Bool { lhs.id == rhs.id }
////    public func hash(into hasher: inout Hasher) { hasher.combine(id) }
////}
////
////// MARK: - KPI Config Editor
////struct KPIConfigEditorView: View {
////    @ObservedObject var vm: SupervisorViewModel
////    @Binding var configs: [KPIConfig]
////    @Environment(\.dismiss) private var dismiss
////
////    @State private var emResp: Double = 15
////    @State private var emRes: Double = 60
////    @State private var urResp: Double = 60
////    @State private var urRes: Double = 240
////    @State private var noResp: Double = 240
////    @State private var noRes: Double = 1440
////
////    var body: some View {
////        NavigationStack {
////            ZStack {
////                AppBackground()
////                ScrollView {
////                    VStack(spacing: 16) {
////                        Text("Set response and resolution time targets for each priority level.")
////                            .font(.subheadline)
////                            .foregroundColor(AppTheme.textSecondary)
////                            .multilineTextAlignment(.center)
////                            .padding(.horizontal)
////
////                        kpiSlider("Emergency", color: AppTheme.danger, soft: AppTheme.dangerSoft,
////                                  icon: "exclamationmark.triangle.fill", resp: $emResp, res: $emRes)
////                        kpiSlider("Urgent", color: AppTheme.warning, soft: AppTheme.warningSoft,
////                                  icon: "exclamationmark.circle.fill", resp: $urResp, res: $urRes)
////                        kpiSlider("Normal", color: AppTheme.success, soft: AppTheme.successSoft,
////                                  icon: "info.circle.fill", resp: $noResp, res: $noRes)
////                    }
////                    .padding(16)
////                }
////            }
////            .navigationTitle("KPI Targets")
////            .navigationBarTitleDisplayMode(.inline)
////            .navAppearance()
////            .toolbar {
////                ToolbarItem(placement: .cancellationAction) {
////                    Button("Cancel") { dismiss() }.foregroundColor(AppTheme.textSecondary)
////                }
////                ToolbarItem(placement: .confirmationAction) {
////                    Button("Save") { Task { await saveAll(); dismiss() } }
////                        .foregroundColor(AppTheme.primary).fontWeight(.semibold)
////                }
////            }
////            .onAppear { loadExisting() }
////        }
////    }
////
////    private func kpiSlider(_ p: String, color: Color, soft: Color, icon: String,
////                            resp: Binding<Double>, res: Binding<Double>) -> some View {
////        VStack(alignment: .leading, spacing: 14) {
////            HStack(spacing: 10) {
////                ZStack {
////                    Circle().fill(soft).frame(width: 36, height: 36)
////                    Image(systemName: icon).foregroundColor(color)
////                }
////                Text(p).font(.headline).foregroundColor(AppTheme.textPrimary)
////                Spacer()
////            }
////            VStack(alignment: .leading, spacing: 6) {
////                HStack {
////                    Text("Response Time").font(.caption.weight(.medium)).foregroundColor(AppTheme.textSecondary)
////                    Spacer()
////                    Text(fmtMin(resp.wrappedValue)).font(.caption.weight(.bold)).foregroundColor(color)
////                }
////                Slider(value: resp, in: 5...480, step: 5).tint(color)
////            }
////            VStack(alignment: .leading, spacing: 6) {
////                HStack {
////                    Text("Resolution Time").font(.caption.weight(.medium)).foregroundColor(AppTheme.textSecondary)
////                    Spacer()
////                    Text(fmtMin(res.wrappedValue)).font(.caption.weight(.bold)).foregroundColor(color)
////                }
////                Slider(value: res, in: 15...2880, step: 15).tint(color)
////            }
////        }
////        .padding(16)
////        .appCard()
////    }
////
////    private func loadExisting() {
////        for c in configs {
////            switch c.priority {
////            case "EMERGENCY": emResp = c.responseTimeMinutes; emRes = c.resolutionTimeMinutes
////            case "URGENT": urResp = c.responseTimeMinutes; urRes = c.resolutionTimeMinutes
////            case "NORMAL": noResp = c.responseTimeMinutes; noRes = c.resolutionTimeMinutes
////            default: break
////            }
////        }
////    }
////    private func saveAll() async {
////        for (p, r, s) in [("EMERGENCY", emResp, emRes), ("URGENT", urResp, urRes), ("NORMAL", noResp, noRes)] {
////            await vm.saveKPIConfig(KPIConfig(priority: p, responseTimeMinutes: r, resolutionTimeMinutes: s, createdBy: ""))
////        }
////        configs = await vm.loadKPIConfigs()
////    }
////    private func fmtMin(_ m: Double) -> String {
////        if m < 60 { return String(format: "%.0f min", m) }
////        let h = Int(m) / 60; let r = Int(m) % 60
////        return r == 0 ? "\(h)h" : "\(h)h \(r)m"
////    }
////}
//import SwiftUI
//import Charts
//import FirebaseCore
//import FirebaseFirestore
//
//// MARK: - KPI Management View
//struct KPIManagementView: View {
//    @ObservedObject var vm: SupervisorViewModel
//    @State private var kpiConfigs: [KPIConfig] = []
//    @State private var completedOrders: [WorkOrder] = []
//    @State private var selectedOrder: WorkOrder?
//    @State private var showConfigEditor = false
//    @State private var currentPage = 1
//    private let pageSize = 5
//
//    private var metOrders: [WorkOrder] {
//        completedOrders.filter { vm.evaluateKPI(for: $0, configs: kpiConfigs).overallMet }
//    }
//    
//    private var notMetOrders: [WorkOrder] {
//        completedOrders.filter { !vm.evaluateKPI(for: $0, configs: kpiConfigs).overallMet }
//    }
//
//    private var paged: [WorkOrder] {
//        let s = (currentPage - 1) * pageSize
//        let e = min(s + pageSize, completedOrders.count)
//        guard s < completedOrders.count else { return [] }
//        return Array(completedOrders[s..<e])
//    }
//    
//    private var totalPages: Int {
//        max(1, Int(ceil(Double(completedOrders.count) / Double(pageSize))))
//    }
//
//    var body: some View {
//        ZStack {
//            AppBackground()
//            VStack(spacing: 0) {
//                ScrollView {
//                    VStack(spacing: 18) {
//                        // Summary cards
//                        HStack(spacing: 12) {
//                            kpiSummary(title: "KPI Met", count: metOrders.count, total: completedOrders.count,
//                                       icon: "checkmark.circle.fill",
//                                       color: AppTheme.success, soft: AppTheme.successSoft)
//                            kpiSummary(title: "Not Met", count: notMetOrders.count, total: completedOrders.count,
//                                       icon: "xmark.circle.fill",
//                                       color: AppTheme.danger, soft: AppTheme.dangerSoft)
//                        }
//                        .padding(.horizontal, 16)
//
//                        // Configure button
//                        Button { showConfigEditor = true } label: {
//                            HStack {
//                                Image(systemName: "slider.horizontal.3")
//                                Text("Configure KPI Targets")
//                                    .font(.subheadline.weight(.semibold))
//                                Spacer()
//                                Image(systemName: "chevron.right")
//                                    .font(.caption.weight(.bold))
//                            }
//                            .foregroundColor(AppTheme.primary)
//                            .padding(14)
//                            .background(AppTheme.primarySoft, in: RoundedRectangle(cornerRadius: 12))
//                        }
//                        .padding(.horizontal, 16)
//
//                        if completedOrders.isEmpty && !vm.isLoading {
//                            AppEmptyState(icon: "chart.bar",
//                                          title: "No Completed Orders",
//                                          subtitle: "KPI data will appear once work orders are completed")
//                                .padding(.top, 24)
//                        } else {
//                            VStack(alignment: .leading, spacing: 10) {
//                                Text("Completed Work Orders")
//                                    .font(.headline)
//                                    .foregroundColor(AppTheme.textPrimary)
//                                    .padding(.horizontal, 16)
//
//                                ForEach(paged) { order in
//                                    let r = vm.evaluateKPI(for: order, configs: kpiConfigs)
//                                    Button { selectedOrder = order } label: {
//                                        kpiRow(order: order, result: r)
//                                    }
//                                    .buttonStyle(.plain)
//                                    .padding(.horizontal, 16)
//                                }
//                            }
//                        }
//                    }
//                    .padding(.vertical, 16)
//                }
//                PaginationView(currentPage: currentPage, totalPages: totalPages) { p in currentPage = p }
//            }
//        }
//        .navigationTitle("KPI Dashboard")
//        .navAppearance()
//        .task { await reload() }
//        .refreshable { await reload() }
//        .sheet(isPresented: $showConfigEditor) {
//            KPIConfigEditorView(vm: vm, configs: $kpiConfigs)
//        }
//        .sheet(item: $selectedOrder) { order in
//            KPIDetailView(order: order, configs: kpiConfigs, vm: vm)
//        }
//        .loadingOverlay(vm.isLoading)
//    }
//
//    private func kpiSummary(title: String, count: Int, total: Int, icon: String, color: Color, soft: Color) -> some View {
//        let percent = total > 0 ? Int((Double(count) / Double(total)) * 100) : 0
//        return VStack(spacing: 12) {
//            ZStack {
//                Circle().fill(soft).frame(width: 56, height: 56)
//                Image(systemName: icon)
//                    .font(.title2)
//                    .foregroundColor(color)
//            }
//            Text("\(count)")
//                .font(.system(size: 32, weight: .bold))
//                .foregroundColor(AppTheme.textPrimary)
//            Text(title)
//                .font(.caption.weight(.semibold))
//                .foregroundColor(AppTheme.textSecondary)
//            Text("\(percent)% of total")
//                .font(.caption2)
//                .foregroundColor(AppTheme.textTertiary)
//        }
//        .frame(maxWidth: .infinity)
//        .padding(.vertical, 18)
//        .appCard()
//    }
//
//    private func kpiRow(order: WorkOrder, result: KPIResult) -> some View {
//        HStack(spacing: 14) {
//            ZStack {
//                Circle()
//                    .fill(result.overallMet ? AppTheme.successSoft : AppTheme.dangerSoft)
//                    .frame(width: 44, height: 44)
//                Image(systemName: result.overallMet ? "checkmark" : "xmark")
//                    .font(.body.weight(.bold))
//                    .foregroundColor(result.overallMet ? AppTheme.success : AppTheme.danger)
//            }
//            VStack(alignment: .leading, spacing: 3) {
//                Text(order.orderNumber)
//                    .font(.subheadline.weight(.semibold))
//                    .foregroundColor(AppTheme.textPrimary)
//                Text(order.assetName)
//                    .font(.caption)
//                    .foregroundColor(AppTheme.textSecondary)
//                    .lineLimit(1)
//            }
//            Spacer()
//            VStack(alignment: .trailing, spacing: 4) {
//                PriorityBadge(priority: order.priority)
//                Text(result.overallMet ? "Target Met" : "Target Missed")
//                    .font(.caption2.weight(.bold))
//                    .foregroundColor(result.overallMet ? AppTheme.success : AppTheme.danger)
//            }
//            Image(systemName: "chevron.right")
//                .font(.caption.weight(.semibold))
//                .foregroundColor(AppTheme.textTertiary)
//        }
//        .padding(14)
//        .appCard()
//    }
//
//    private func reload() async {
//        kpiConfigs = await vm.loadKPIConfigs()
//        await vm.loadWorkOrders()
//        completedOrders = vm.workOrders.filter { $0.status == .COMPLETED }
//    }
//}
//
//// MARK: - KPI Detail View
//struct KPIDetailView: View {
//    let order: WorkOrder
//    let configs: [KPIConfig]
//    let vm: SupervisorViewModel
//    @Environment(\.dismiss) private var dismiss
//
//    private var result: KPIResult { vm.evaluateKPI(for: order, configs: configs) }
//    
//    // FIX: Extract message to separate computed property to help type checker
//    private var verdictMessage: String {
//        if result.overallMet {
//            return "This work order was completed within both response and resolution time targets."
//        } else {
//            return "One or more KPI targets were exceeded. See details below."
//        }
//    }
//
//    var body: some View {
//        NavigationStack {
//            ZStack {
//                AppBackground()
//                ScrollView {
//                    VStack(spacing: 18) {
//                        verdict
//                        timingCard(
//                            title: "Response Time",
//                            subtitle: "Time from creation to first action",
//                            icon: "bolt.fill",
//                            target: result.responseTimeTarget,
//                            actual: result.responseTimeActual,
//                            met: result.responseTimeMet
//                        )
//                        timingCard(
//                            title: "Resolution Time",
//                            subtitle: "Time from creation to completion",
//                            icon: "checkmark.circle.fill",
//                            target: result.resolutionTimeTarget,
//                            actual: result.resolutionTimeActual,
//                            met: result.resolutionTimeMet
//                        )
//                        orderInfo
//                    }
//                    .padding(16)
//                }
//            }
//            .navigationTitle("KPI Report")
//            .navigationBarTitleDisplayMode(.inline)
//            .navAppearance()
//            .toolbar {
//                ToolbarItem(placement: .confirmationAction) {
//                    Button("Done") { dismiss() }
//                        .foregroundColor(AppTheme.primary)
//                        .fontWeight(.semibold)
//                }
//            }
//        }
//    }
//
//    // MARK: - Verdict (top hero) - FIXED
//    private var verdict: some View {
//        VStack(spacing: 14) {
//            ZStack {
//                Circle()
//                    .fill(result.overallMet ? AppTheme.successSoft : AppTheme.dangerSoft)
//                    .frame(width: 88, height: 88)
//                Image(systemName: result.overallMet ? "checkmark.seal.fill" : "exclamationmark.triangle.fill")
//                    .font(.system(size: 40))
//                    .foregroundColor(result.overallMet ? AppTheme.success : AppTheme.danger)
//            }
//
//            Text(order.orderNumber)
//                .font(.title2.bold())
//                .foregroundColor(AppTheme.textPrimary)
//
//            Text(result.overallMet ? "All KPI Targets Met" : "KPI Targets Not Met")
//                .font(.headline)
//                .foregroundColor(result.overallMet ? AppTheme.success : AppTheme.danger)
//
//            // FIX: Using extracted variable instead of inline ternary
//            Text(verdictMessage)
//                .font(.subheadline)
//                .foregroundColor(AppTheme.textSecondary)
//                .multilineTextAlignment(.center)
//                .padding(.horizontal)
//        }
//        .frame(maxWidth: .infinity)
//        .padding(.vertical, 24)
//        .appCard()
//    }
//
//    // MARK: - Timing Card
//    private func timingCard(title: String, subtitle: String, icon: String, target: Double, actual: Double, met: Bool) -> some View {
//        let color = met ? AppTheme.success : AppTheme.danger
//        let soft = met ? AppTheme.successSoft : AppTheme.dangerSoft
//        let percent = target > 0 ? min(actual / target, 2.0) : 1.0
//
//        return VStack(alignment: .leading, spacing: 16) {
//            // Header
//            HStack(spacing: 12) {
//                ZStack {
//                    Circle().fill(soft).frame(width: 44, height: 44)
//                    Image(systemName: icon).foregroundColor(color)
//                }
//                VStack(alignment: .leading, spacing: 2) {
//                    Text(title)
//                        .font(.subheadline.weight(.bold))
//                        .foregroundColor(AppTheme.textPrimary)
//                    Text(subtitle)
//                        .font(.caption)
//                        .foregroundColor(AppTheme.textSecondary)
//                }
//                Spacer()
//                StatusBadge(met ? "On Target" : "Exceeded", color: color, soft: soft)
//            }
//
//            // Comparison rows
//            HStack(spacing: 12) {
//                metricBox(label: "TARGET", value: fmtMins(target),
//                          color: AppTheme.textSecondary, soft: AppTheme.surfaceAlt)
//                metricBox(label: "ACTUAL", value: fmtMins(actual),
//                          color: color, soft: soft)
//            }
//
//            // Visual bar
//            VStack(alignment: .leading, spacing: 6) {
//                GeometryReader { geo in
//                    ZStack(alignment: .leading) {
//                        RoundedRectangle(cornerRadius: 6)
//                            .fill(AppTheme.surfaceAlt)
//                            .frame(height: 12)
//                        Rectangle()
//                            .fill(AppTheme.textSecondary)
//                            .frame(width: 2, height: 18)
//                            .offset(x: geo.size.width / max(percent, 1.0) - 1, y: -3)
//                            .opacity(percent > 1 ? 1 : 0)
//                        RoundedRectangle(cornerRadius: 6)
//                            .fill(color)
//                            .frame(width: min(geo.size.width * percent / 2.0, geo.size.width), height: 12)
//                    }
//                }
//                .frame(height: 18)
//
//                HStack {
//                    Text(met ? "Within target" : "Over by \(fmtMins(actual - target))")
//                        .font(.caption.weight(.medium))
//                        .foregroundColor(color)
//                    Spacer()
//                    Text("\(Int((actual / max(target, 1)) * 100))% of target")
//                        .font(.caption)
//                        .foregroundColor(AppTheme.textTertiary)
//                }
//            }
//        }
//        .padding(16)
//        .appCard()
//    }
//
//    private func metricBox(label: String, value: String, color: Color, soft: Color) -> some View {
//        VStack(alignment: .leading, spacing: 6) {
//            Text(label)
//                .font(.caption2.weight(.bold))
//                .foregroundColor(AppTheme.textTertiary)
//                .tracking(0.5)
//            Text(value)
//                .font(.title3.weight(.bold))
//                .foregroundColor(color)
//        }
//        .frame(maxWidth: .infinity, alignment: .leading)
//        .padding(12)
//        .background(soft, in: RoundedRectangle(cornerRadius: 10))
//    }
//
//    // MARK: - Order info
//    private var orderInfo: some View {
//        VStack(alignment: .leading, spacing: 14) {
//            ThemedSectionHeader(title: "Work Order Details", icon: "info.circle.fill")
//            VStack(spacing: 0) {
//                infoRow("Asset", order.assetName)
//                divider()
//                infoRow("Asset Tag", order.assetTag)
//                divider()
//                infoRow("Technician", order.technicianName)
//                divider()
//                infoRow("Priority", order.priority.rawValue)
//                if let c = order.createdAt?.dateValue() {
//                    divider(); infoRow("Created", fmtDate(c))
//                }
//                if let s = order.startedAt {
//                    divider(); infoRow("Started", fmtDate(s))
//                }
//                if let e = order.completedAt {
//                    divider(); infoRow("Completed", fmtDate(e))
//                }
//                if order.totalHoldTimeMinutes > 0 {
//                    divider(); infoRow("Hold Time", fmtMins(order.totalHoldTimeMinutes))
//                }
//            }
//        }
//        .padding(16)
//        .appCard()
//    }
//
//    private func infoRow(_ label: String, _ value: String) -> some View {
//        HStack {
//            Text(label)
//                .font(.caption.weight(.medium))
//                .foregroundColor(AppTheme.textSecondary)
//            Spacer()
//            Text(value)
//                .font(.subheadline.weight(.medium))
//                .foregroundColor(AppTheme.textPrimary)
//                .multilineTextAlignment(.trailing)
//        }
//        .padding(.vertical, 10)
//    }
//
//    private func divider() -> some View { Divider().background(AppTheme.divider) }
//
//    private func fmtMins(_ m: Double) -> String {
//        if m < 1 { return "< 1 min" }
//        if m < 60 { return String(format: "%.0f min", m) }
//        let h = Int(m) / 60; let r = Int(m) % 60
//        return r == 0 ? "\(h)h" : "\(h)h \(r)m"
//    }
//    
//    private func fmtDate(_ d: Date) -> String {
//        d.formatted(date: .abbreviated, time: .shortened)
//    }
//}
//
//// MARK: - Hashable Extension
//extension WorkOrder: Hashable {
//    public static func == (lhs: WorkOrder, rhs: WorkOrder) -> Bool { lhs.id == rhs.id }
//    public func hash(into hasher: inout Hasher) { hasher.combine(id) }
//}
//
//// MARK: - KPI Config Editor
//struct KPIConfigEditorView: View {
//    @ObservedObject var vm: SupervisorViewModel
//    @Binding var configs: [KPIConfig]
//    @Environment(\.dismiss) private var dismiss
//
//    @State private var emResp: Double = 15
//    @State private var emRes: Double = 60
//    @State private var urResp: Double = 60
//    @State private var urRes: Double = 240
//    @State private var noResp: Double = 240
//    @State private var noRes: Double = 1440
//
//    var body: some View {
//        NavigationStack {
//            ZStack {
//                AppBackground()
//                ScrollView {
//                    VStack(spacing: 16) {
//                        Text("Set response and resolution time targets for each priority level.")
//                            .font(.subheadline)
//                            .foregroundColor(AppTheme.textSecondary)
//                            .multilineTextAlignment(.center)
//                            .padding(.horizontal)
//
//                        kpiSlider("Emergency", color: AppTheme.danger, soft: AppTheme.dangerSoft,
//                                  icon: "exclamationmark.triangle.fill", resp: $emResp, res: $emRes)
//                        kpiSlider("Urgent", color: AppTheme.warning, soft: AppTheme.warningSoft,
//                                  icon: "exclamationmark.circle.fill", resp: $urResp, res: $urRes)
//                        kpiSlider("Normal", color: AppTheme.success, soft: AppTheme.successSoft,
//                                  icon: "info.circle.fill", resp: $noResp, res: $noRes)
//                    }
//                    .padding(16)
//                }
//            }
//            .navigationTitle("KPI Targets")
//            .navigationBarTitleDisplayMode(.inline)
//            .navAppearance()
//            .toolbar {
//                ToolbarItem(placement: .cancellationAction) {
//                    Button("Cancel") { dismiss() }.foregroundColor(AppTheme.textSecondary)
//                }
//                ToolbarItem(placement: .confirmationAction) {
//                    Button("Save") { Task { await saveAll(); dismiss() } }
//                        .foregroundColor(AppTheme.primary).fontWeight(.semibold)
//                }
//            }
//            .onAppear { loadExisting() }
//        }
//    }
//
//    private func kpiSlider(_ p: String, color: Color, soft: Color, icon: String,
//                            resp: Binding<Double>, res: Binding<Double>) -> some View {
//        VStack(alignment: .leading, spacing: 14) {
//            HStack(spacing: 10) {
//                ZStack {
//                    Circle().fill(soft).frame(width: 36, height: 36)
//                    Image(systemName: icon).foregroundColor(color)
//                }
//                Text(p).font(.headline).foregroundColor(AppTheme.textPrimary)
//                Spacer()
//            }
//            VStack(alignment: .leading, spacing: 6) {
//                HStack {
//                    Text("Response Time").font(.caption.weight(.medium)).foregroundColor(AppTheme.textSecondary)
//                    Spacer()
//                    Text(fmtMin(resp.wrappedValue)).font(.caption.weight(.bold)).foregroundColor(color)
//                }
//                Slider(value: resp, in: 5...480, step: 5).tint(color)
//            }
//            VStack(alignment: .leading, spacing: 6) {
//                HStack {
//                    Text("Resolution Time").font(.caption.weight(.medium)).foregroundColor(AppTheme.textSecondary)
//                    Spacer()
//                    Text(fmtMin(res.wrappedValue)).font(.caption.weight(.bold)).foregroundColor(color)
//                }
//                Slider(value: res, in: 15...2880, step: 15).tint(color)
//            }
//        }
//        .padding(16)
//        .appCard()
//    }
//
//    private func loadExisting() {
//        for c in configs {
//            switch c.priority {
//            case "EMERGENCY": emResp = c.responseTimeMinutes; emRes = c.resolutionTimeMinutes
//            case "URGENT": urResp = c.responseTimeMinutes; urRes = c.resolutionTimeMinutes
//            case "NORMAL": noResp = c.responseTimeMinutes; noRes = c.resolutionTimeMinutes
//            default: break
//            }
//        }
//    }
//    
//    private func saveAll() async {
//        for (p, r, s) in [("EMERGENCY", emResp, emRes), ("URGENT", urResp, urRes), ("NORMAL", noResp, noRes)] {
//            await vm.saveKPIConfig(KPIConfig(priority: p, responseTimeMinutes: r, resolutionTimeMinutes: s, createdBy: ""))
//        }
//        configs = await vm.loadKPIConfigs()
//    }
//    
//    private func fmtMin(_ m: Double) -> String {
//        if m < 60 { return String(format: "%.0f min", m) }
//        let h = Int(m) / 60; let r = Int(m) % 60
//        return r == 0 ? "\(h)h" : "\(h)h \(r)m"
//    }
//}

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
    private let pageSize = 5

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
        ZStack {
            AppBackground()
            VStack(spacing: 0) {
                ScrollView {
                    VStack(spacing: 18) {
                        // Summary cards
                        HStack(spacing: 12) {
                            kpiSummary(
                                title: "KPI Met",
                                count: metOrders.count,
                                total: completedOrders.count,
                                icon: "checkmark.circle.fill",
                                color: AppTheme.success,
                                soft: AppTheme.successSoft
                            )
                            kpiSummary(
                                title: "Not Met",
                                count: notMetOrders.count,
                                total: completedOrders.count,
                                icon: "xmark.circle.fill",
                                color: AppTheme.danger,
                                soft: AppTheme.dangerSoft
                            )
                        }
                        .padding(.horizontal, 16)

                        // Configure button
                        Button { showConfigEditor = true } label: {
                            HStack {
                                Image(systemName: "slider.horizontal.3")
                                Text("Configure KPI Targets")
                                    .font(.subheadline.weight(.semibold))
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.caption.weight(.bold))
                            }
                            .foregroundColor(AppTheme.primary)
                            .padding(14)
                            .background(AppTheme.primarySoft, in: RoundedRectangle(cornerRadius: 12))
                        }
                        .padding(.horizontal, 16)

                        if completedOrders.isEmpty && !vm.isLoading {
                            AppEmptyState(
                                icon: "chart.bar",
                                title: "No Completed Orders",
                                subtitle: "KPI data will appear once work orders are completed"
                            )
                            .padding(.top, 24)
                        } else {
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Completed Work Orders")
                                    .font(.headline)
                                    .foregroundColor(AppTheme.textPrimary)
                                    .padding(.horizontal, 16)

                                ForEach(paged) { order in
                                    let r = vm.evaluateKPI(for: order, configs: kpiConfigs)
                                    Button { selectedOrder = order } label: {
                                        kpiRow(order: order, result: r)
                                    }
                                    .buttonStyle(.plain)
                                    .padding(.horizontal, 16)
                                }
                            }
                        }
                    }
                    .padding(.vertical, 16)
                }

                PaginationView(currentPage: currentPage, totalPages: totalPages) { p in
                    currentPage = p
                }
            }
        }
        .navigationTitle("KPI Dashboard")
        .navAppearance()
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

    // MARK: - Summary card

    private func kpiSummary(
        title: String,
        count: Int,
        total: Int,
        icon: String,
        color: Color,
        soft: Color
    ) -> some View {
        let percent = total > 0 ? Int((Double(count) / Double(total)) * 100) : 0
        return VStack(spacing: 12) {
            ZStack {
                Circle().fill(soft).frame(width: 56, height: 56)
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)
            }
            Text("\(count)")
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(AppTheme.textPrimary)
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundColor(AppTheme.textSecondary)
            Text("\(percent)% of total")
                .font(.caption2)
                .foregroundColor(AppTheme.textTertiary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
        .appCard()
    }

    // MARK: - KPI row  ← FIX: priority badge moved below the title so it
    //   never competes for horizontal space with the result chip on the right.
    //   The right column only holds one short string ("Met" / "Missed") which
    //   can never wrap.

    private func kpiRow(order: WorkOrder, result: KPIResult) -> some View {
        HStack(spacing: 14) {

            // ── Left: status circle ──────────────────────────────────
            ZStack {
                Circle()
                    .fill(result.overallMet ? AppTheme.successSoft : AppTheme.dangerSoft)
                    .frame(width: 44, height: 44)
                Image(systemName: result.overallMet ? "checkmark" : "xmark")
                    .font(.body.weight(.bold))
                    .foregroundColor(result.overallMet ? AppTheme.success : AppTheme.danger)
            }

            // ── Centre: order info + priority chip below ─────────────
            VStack(alignment: .leading, spacing: 5) {
                Text(order.orderNumber)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(AppTheme.textPrimary)
                Text(order.assetName)
                    .font(.caption)
                    .foregroundColor(AppTheme.textSecondary)
                    .lineLimit(1)

                // Priority chip sits on its own line — plenty of room,
                // will never be squeezed by the right-hand result chip.
                HStack(spacing: 4) {
                    Image(systemName: order.priority.icon)
                        .font(.caption2)
                        .accessibilityHidden(true)
                    Text(order.priority.rawValue)
                        .font(.caption2.weight(.bold))
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(Color.priSoft(order.priority), in: Capsule())
                .foregroundColor(Color.priColor(order.priority))
                // Prevent any wrapping just in case
                .fixedSize(horizontal: true, vertical: false)
                .lineLimit(1)
            }

            Spacer(minLength: 8)

            // ── Right: short result chip ─────────────────────────────
            // "Met" / "Missed" — both short enough to never wrap at any font size.
            Text(result.overallMet ? "Met" : "Missed")
                .font(.caption.weight(.bold))
                .foregroundColor(result.overallMet ? AppTheme.success : AppTheme.danger)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(
                    result.overallMet ? AppTheme.successSoft : AppTheme.dangerSoft,
                    in: RoundedRectangle(cornerRadius: 8)
                )
                .fixedSize(horizontal: true, vertical: false)

            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundColor(AppTheme.textTertiary)
        }
        .padding(14)
        .appCard()
    }

    private func reload() async {
        kpiConfigs = await vm.loadKPIConfigs()
        await vm.loadWorkOrders()
        completedOrders = vm.workOrders.filter { $0.status == .COMPLETED }
    }
}

// MARK: - KPI Detail View (unchanged)
struct KPIDetailView: View {
    let order: WorkOrder
    let configs: [KPIConfig]
    let vm: SupervisorViewModel
    @Environment(\.dismiss) private var dismiss

    private var result: KPIResult { vm.evaluateKPI(for: order, configs: configs) }

    private var verdictMessage: String {
        result.overallMet
            ? "This work order was completed within both response and resolution time targets."
            : "One or more KPI targets were exceeded. See details below."
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()
                ScrollView {
                    VStack(spacing: 18) {
                        verdict
                        timingCard(
                            title: "Response Time",
                            subtitle: "Time from creation to first action",
                            icon: "bolt.fill",
                            target: result.responseTimeTarget,
                            actual: result.responseTimeActual,
                            met: result.responseTimeMet
                        )
                        timingCard(
                            title: "Resolution Time",
                            subtitle: "Time from creation to completion",
                            icon: "checkmark.circle.fill",
                            target: result.resolutionTimeTarget,
                            actual: result.resolutionTimeActual,
                            met: result.resolutionTimeMet
                        )
                        orderInfo
                    }
                    .padding(16)
                }
            }
            .navigationTitle("KPI Report")
            .navigationBarTitleDisplayMode(.inline)
            .navAppearance()
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .foregroundColor(AppTheme.primary)
                        .fontWeight(.semibold)
                }
            }
        }
    }

    private var verdict: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(result.overallMet ? AppTheme.successSoft : AppTheme.dangerSoft)
                    .frame(width: 88, height: 88)
                Image(systemName: result.overallMet
                      ? "checkmark.seal.fill"
                      : "exclamationmark.triangle.fill")
                    .font(.system(size: 40))
                    .foregroundColor(result.overallMet ? AppTheme.success : AppTheme.danger)
            }
            Text(order.orderNumber)
                .font(.title2.bold())
                .foregroundColor(AppTheme.textPrimary)
            Text(result.overallMet ? "All KPI Targets Met" : "KPI Targets Not Met")
                .font(.headline)
                .foregroundColor(result.overallMet ? AppTheme.success : AppTheme.danger)
            Text(verdictMessage)
                .font(.subheadline)
                .foregroundColor(AppTheme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .appCard()
    }

    private func timingCard(
        title: String,
        subtitle: String,
        icon: String,
        target: Double,
        actual: Double,
        met: Bool
    ) -> some View {
        let color   = met ? AppTheme.success : AppTheme.danger
        let soft    = met ? AppTheme.successSoft : AppTheme.dangerSoft
        let percent = target > 0 ? min(actual / target, 2.0) : 1.0

        return VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 12) {
                ZStack {
                    Circle().fill(soft).frame(width: 44, height: 44)
                    Image(systemName: icon).foregroundColor(color)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.subheadline.weight(.bold))
                        .foregroundColor(AppTheme.textPrimary)
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(AppTheme.textSecondary)
                }
                Spacer()
                StatusBadge(met ? "On Target" : "Exceeded", color: color, soft: soft)
            }

            HStack(spacing: 12) {
                metricBox(label: "TARGET", value: fmtMins(target),
                          color: AppTheme.textSecondary, soft: AppTheme.surfaceAlt)
                metricBox(label: "ACTUAL", value: fmtMins(actual),
                          color: color, soft: soft)
            }

            VStack(alignment: .leading, spacing: 6) {
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(AppTheme.surfaceAlt).frame(height: 12)
                        Rectangle()
                            .fill(AppTheme.textSecondary)
                            .frame(width: 2, height: 18)
                            .offset(x: geo.size.width / max(percent, 1.0) - 1, y: -3)
                            .opacity(percent > 1 ? 1 : 0)
                        RoundedRectangle(cornerRadius: 6)
                            .fill(color)
                            .frame(
                                width: min(geo.size.width * percent / 2.0, geo.size.width),
                                height: 12
                            )
                    }
                }
                .frame(height: 18)

                HStack {
                    Text(met ? "Within target" : "Over by \(fmtMins(actual - target))")
                        .font(.caption.weight(.medium))
                        .foregroundColor(color)
                    Spacer()
                    Text("\(Int((actual / max(target, 1)) * 100))% of target")
                        .font(.caption)
                        .foregroundColor(AppTheme.textTertiary)
                }
            }
        }
        .padding(16)
        .appCard()
    }

    private func metricBox(label: String, value: String, color: Color, soft: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.caption2.weight(.bold))
                .foregroundColor(AppTheme.textTertiary)
                .tracking(0.5)
            Text(value)
                .font(.title3.weight(.bold))
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(soft, in: RoundedRectangle(cornerRadius: 10))
    }

    private var orderInfo: some View {
        VStack(alignment: .leading, spacing: 14) {
            ThemedSectionHeader(title: "Work Order Details", icon: "info.circle.fill")
            VStack(spacing: 0) {
                infoRow("Asset",      order.assetName)
                divider()
                infoRow("Asset Tag",  order.assetTag)
                divider()
                infoRow("Technician", order.technicianName)
                divider()
                infoRow("Priority",   order.priority.rawValue)
                if let c = order.createdAt?.dateValue() {
                    divider(); infoRow("Created",   fmtDate(c))
                }
                if let s = order.startedAt {
                    divider(); infoRow("Started",   fmtDate(s))
                }
                if let e = order.completedAt {
                    divider(); infoRow("Completed", fmtDate(e))
                }
                if order.totalHoldTimeMinutes > 0 {
                    divider(); infoRow("Hold Time", fmtMins(order.totalHoldTimeMinutes))
                }
            }
        }
        .padding(16)
        .appCard()
    }

    private func infoRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
                .font(.caption.weight(.medium))
                .foregroundColor(AppTheme.textSecondary)
            Spacer()
            Text(value)
                .font(.subheadline.weight(.medium))
                .foregroundColor(AppTheme.textPrimary)
                .multilineTextAlignment(.trailing)
        }
        .padding(.vertical, 10)
    }

    private func divider() -> some View { Divider().background(AppTheme.divider) }

    private func fmtMins(_ m: Double) -> String {
        if m < 1  { return "< 1 min" }
        if m < 60 { return String(format: "%.0f min", m) }
        let h = Int(m) / 60; let r = Int(m) % 60
        return r == 0 ? "\(h)h" : "\(h)h \(r)m"
    }

    private func fmtDate(_ d: Date) -> String {
        d.formatted(date: .abbreviated, time: .shortened)
    }
}

// MARK: - Hashable extension
extension WorkOrder: Hashable {
    public static func == (lhs: WorkOrder, rhs: WorkOrder) -> Bool { lhs.id == rhs.id }
    public func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

// MARK: - KPI Config Editor (unchanged)
struct KPIConfigEditorView: View {
    @ObservedObject var vm: SupervisorViewModel
    @Binding var configs: [KPIConfig]
    @Environment(\.dismiss) private var dismiss

    @State private var emResp: Double = 15
    @State private var emRes:  Double = 60
    @State private var urResp: Double = 60
    @State private var urRes:  Double = 240
    @State private var noResp: Double = 240
    @State private var noRes:  Double = 1440

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()
                ScrollView {
                    VStack(spacing: 16) {
                        Text("Set response and resolution time targets for each priority level.")
                            .font(.subheadline)
                            .foregroundColor(AppTheme.textSecondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)

                        kpiSlider("Emergency",
                                  color: AppTheme.danger,   soft: AppTheme.dangerSoft,
                                  icon: "exclamationmark.triangle.fill",
                                  resp: $emResp, res: $emRes)
                        kpiSlider("Urgent",
                                  color: AppTheme.warning,  soft: AppTheme.warningSoft,
                                  icon: "exclamationmark.circle.fill",
                                  resp: $urResp, res: $urRes)
                        kpiSlider("Normal",
                                  color: AppTheme.success,  soft: AppTheme.successSoft,
                                  icon: "info.circle.fill",
                                  resp: $noResp, res: $noRes)
                    }
                    .padding(16)
                }
            }
            .navigationTitle("KPI Targets")
            .navigationBarTitleDisplayMode(.inline)
            .navAppearance()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(AppTheme.textSecondary)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { Task { await saveAll(); dismiss() } }
                        .foregroundColor(AppTheme.primary)
                        .fontWeight(.semibold)
                }
            }
            .onAppear { loadExisting() }
        }
    }

    private func kpiSlider(
        _ p: String,
        color: Color,
        soft: Color,
        icon: String,
        resp: Binding<Double>,
        res: Binding<Double>
    ) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                ZStack {
                    Circle().fill(soft).frame(width: 36, height: 36)
                    Image(systemName: icon).foregroundColor(color)
                }
                Text(p).font(.headline).foregroundColor(AppTheme.textPrimary)
                Spacer()
            }
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Response Time")
                        .font(.caption.weight(.medium)).foregroundColor(AppTheme.textSecondary)
                    Spacer()
                    Text(fmtMin(resp.wrappedValue))
                        .font(.caption.weight(.bold)).foregroundColor(color)
                }
                Slider(value: resp, in: 5...480, step: 5).tint(color)
            }
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Resolution Time")
                        .font(.caption.weight(.medium)).foregroundColor(AppTheme.textSecondary)
                    Spacer()
                    Text(fmtMin(res.wrappedValue))
                        .font(.caption.weight(.bold)).foregroundColor(color)
                }
                Slider(value: res, in: 15...2880, step: 15).tint(color)
            }
        }
        .padding(16)
        .appCard()
    }

    private func loadExisting() {
        for c in configs {
            switch c.priority {
            case "EMERGENCY": emResp = c.responseTimeMinutes; emRes = c.resolutionTimeMinutes
            case "URGENT":    urResp = c.responseTimeMinutes; urRes = c.resolutionTimeMinutes
            case "NORMAL":    noResp = c.responseTimeMinutes; noRes = c.resolutionTimeMinutes
            default: break
            }
        }
    }

    private func saveAll() async {
        for (p, r, s) in [
            ("EMERGENCY", emResp, emRes),
            ("URGENT",    urResp, urRes),
            ("NORMAL",    noResp, noRes)
        ] {
            await vm.saveKPIConfig(
                KPIConfig(priority: p,
                          responseTimeMinutes: r,
                          resolutionTimeMinutes: s,
                          createdBy: "")
            )
        }
        configs = await vm.loadKPIConfigs()
    }

    private func fmtMin(_ m: Double) -> String {
        if m < 60 { return String(format: "%.0f min", m) }
        let h = Int(m) / 60; let r = Int(m) % 60
        return r == 0 ? "\(h)h" : "\(h)h \(r)m"
    }
}
