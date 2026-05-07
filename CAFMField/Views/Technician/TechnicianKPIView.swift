//////
//////  TechnicianKPIView.swift
//////  CAFMField
//////
//////  Created by maheeshi on 18/01/1405 AP.
//////
////
//////
//////  TechnicianKPIView.swift
//////  CAFMField
//////
//////  Location: Views/Technician/TechnicianKPIView.swift
//////
////
////import SwiftUI
////
////struct TechnicianKPIView: View {
////    @ObservedObject var vm: TechnicianViewModel
////    @State private var animate = false
////
////    // Computed KPIs
////    private var completedOrders: [WorkOrder] {
////        vm.workOrders.filter { $0.status == .COMPLETED }
////    }
////
////    private var avgResponseTime: Double {
////        let times = completedOrders.compactMap { $0.responseTimeMinutes }
////        guard !times.isEmpty else { return 0 }
////        return times.reduce(0, +) / Double(times.count)
////    }
////
////    private var avgResolutionTime: Double {
////        let times = completedOrders.compactMap { $0.resolutionTimeMinutes }
////        guard !times.isEmpty else { return 0 }
////        return times.reduce(0, +) / Double(times.count)
////    }
////
////    private var completionRate: Double {
////        let total = vm.workOrders.count
////        guard total > 0 else { return 0 }
////        return Double(completedOrders.count) / Double(total) * 100
////    }
////
////    private var avgHoldTime: Double {
////        let times = completedOrders.map { $0.totalHoldTimeMinutes }
////        guard !times.isEmpty else { return 0 }
////        return times.reduce(0, +) / Double(times.count)
////    }
////
////    var body: some View {
////        ScrollView {
////            VStack(spacing: 16) {
////                // Overview header
////                HStack {
////                    VStack(alignment: .leading, spacing: 4) {
////                        Text("Performance")
////                            .font(.title2.bold())
////                        Text("\(completedOrders.count) completed out of \(vm.workOrders.count) total orders")
////                            .font(.subheadline)
////                            .foregroundStyle(.secondary)
////                    }
////                    Spacer()
////                }
////                .padding(.horizontal, 16)
////                .padding(.top, 8)
////
////                // Completion Ring
////                completionRingCard
////                    .padding(.horizontal, 16)
////
////                // KPI Cards
////                LazyVGrid(columns: [
////                    GridItem(.flexible(), spacing: 12),
////                    GridItem(.flexible(), spacing: 12)
////                ], spacing: 12) {
////                    KPICard(
////                        title: "Avg Response",
////                        value: formatMinutes(avgResponseTime),
////                        subtitle: "Time to start work",
////                        icon: "clock.arrow.circlepath",
////                        color: .blue,
////                        animate: animate
////                    )
////                    KPICard(
////                        title: "Avg Resolution",
////                        value: formatMinutes(avgResolutionTime),
////                        subtitle: "Working time",
////                        icon: "wrench.fill",
////                        color: .green,
////                        animate: animate
////                    )
////                    KPICard(
////                        title: "Avg Hold Time",
////                        value: formatMinutes(avgHoldTime),
////                        subtitle: "Time on hold",
////                        icon: "pause.circle.fill",
////                        color: .purple,
////                        animate: animate
////                    )
////                    KPICard(
////                        title: "Total Orders",
////                        value: "\(vm.workOrders.count)",
////                        subtitle: "All time",
////                        icon: "clipboard.fill",
////                        color: .orange,
////                        animate: animate
////                    )
////                }
////                .padding(.horizontal, 16)
////
////                // Status Breakdown
////                statusBreakdown
////                    .padding(.horizontal, 16)
////                    .padding(.bottom, 24)
////            }
////        }
////        .background(Color(.systemGroupedBackground))
////        .navigationTitle("KPI Dashboard")
////        .task {
////            await vm.loadWorkOrders()
////            await vm.loadDashboard()
////            withAnimation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.15)) {
////                animate = true
////            }
////        }
////        .refreshable {
////            await vm.loadWorkOrders()
////            await vm.loadDashboard()
////        }
////    }
////
////    // ── Completion Ring ──
////    private var completionRingCard: some View {
////        HStack(spacing: 20) {
////            // Ring
////            ZStack {
////                Circle()
////                    .stroke(Color(.systemGray5), lineWidth: 10)
////                    .frame(width: 90, height: 90)
////                Circle()
////                    .trim(from: 0, to: animate ? completionRate / 100 : 0)
////                    .stroke(
////                        completionRate >= 80 ? Color.green : completionRate >= 50 ? Color.orange : Color.red,
////                        style: StrokeStyle(lineWidth: 10, lineCap: .round)
////                    )
////                    .frame(width: 90, height: 90)
////                    .rotationEffect(.degrees(-90))
////                    .animation(.spring(response: 1.0, dampingFraction: 0.7).delay(0.3), value: animate)
////                Text("\(Int(completionRate))%")
////                    .font(.title3.bold())
////            }
////
////            VStack(alignment: .leading, spacing: 6) {
////                Text("Completion Rate")
////                    .font(.headline)
////                Text("\(completedOrders.count) of \(vm.workOrders.count) orders completed")
////                    .font(.caption)
////                    .foregroundStyle(.secondary)
////
////                HStack(spacing: 12) {
////                    HStack(spacing: 4) {
////                        Circle().fill(.green).frame(width: 8, height: 8)
////                        Text("Completed: \(completedOrders.count)").font(.caption2)
////                    }
////                    HStack(spacing: 4) {
////                        Circle().fill(.orange).frame(width: 8, height: 8)
////                        Text("Active: \(vm.inProgressCount)").font(.caption2)
////                    }
////                }
////                .foregroundStyle(.secondary)
////            }
////
////            Spacer()
////        }
////        .padding(16)
////        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
////    }
////
////    // ── Status Breakdown ──
////    private var statusBreakdown: some View {
////        VStack(alignment: .leading, spacing: 12) {
////            Text("Order Breakdown")
////                .font(.headline)
////
////            VStack(spacing: 8) {
////                statusRow("Assigned", count: vm.assignedCount, color: .blue, total: vm.workOrders.count)
////                statusRow("In Progress", count: vm.inProgressCount, color: .orange, total: vm.workOrders.count)
////                statusRow("Completed", count: vm.completedCount, color: .green, total: vm.workOrders.count)
////                let onHold = vm.workOrders.filter { $0.status == .ON_HOLD }.count
////                statusRow("On Hold", count: onHold, color: .purple, total: vm.workOrders.count)
////            }
////            .padding(14)
////            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
////        }
////    }
////
////    private func statusRow(_ label: String, count: Int, color: Color, total: Int) -> some View {
////        HStack(spacing: 10) {
////            Circle().fill(color).frame(width: 10, height: 10)
////            Text(label).font(.subheadline)
////            Spacer()
////            Text("\(count)")
////                .font(.subheadline.weight(.semibold))
////            // Progress bar
////            GeometryReader { geo in
////                ZStack(alignment: .leading) {
////                    Capsule().fill(Color(.tertiarySystemFill))
////                    Capsule().fill(color)
////                        .frame(width: total > 0 ? geo.size.width * CGFloat(count) / CGFloat(total) : 0)
////                        .animation(.easeOut(duration: 0.6), value: animate)
////                }
////            }
////            .frame(width: 60, height: 6)
////        }
////    }
////
////    private func formatMinutes(_ mins: Double) -> String {
////        if mins < 1 { return "< 1 min" }
////        if mins < 60 { return String(format: "%.0f min", mins) }
////        let hours = Int(mins) / 60
////        let remaining = Int(mins) % 60
////        return "\(hours)h \(remaining)m"
////    }
////}
////
////// ═══════════════════════════════════════════════════════════════
////// MARK: - KPI Card
////// ═══════════════════════════════════════════════════════════════
////
////struct KPICard: View {
////    let title: String
////    let value: String
////    let subtitle: String
////    let icon: String
////    let color: Color
////    var animate: Bool = false
////
////    var body: some View {
////        VStack(alignment: .leading, spacing: 10) {
////            HStack {
////                ZStack {
////                    RoundedRectangle(cornerRadius: 8)
////                        .fill(color.opacity(0.12))
////                        .frame(width: 32, height: 32)
////                    Image(systemName: icon)
////                        .font(.caption.weight(.semibold))
////                        .foregroundStyle(color)
////                }
////                Spacer()
////            }
////
////            Text(value)
////                .font(.title3.bold())
////                .lineLimit(1)
////                .minimumScaleFactor(0.8)
////
////            VStack(alignment: .leading, spacing: 2) {
////                Text(title).font(.caption.weight(.medium))
////                Text(subtitle).font(.caption2).foregroundStyle(.secondary)
////            }
////        }
////        .padding(14)
////        .frame(maxWidth: .infinity, alignment: .leading)
////        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
////        .scaleEffect(animate ? 1 : 0.92)
////        .opacity(animate ? 1 : 0)
////    }
////}
//
//
//import SwiftUI
//
//struct TechnicianKPIView: View {
//    @ObservedObject var vm: TechnicianViewModel
//    @State private var animate = false
//
//    private var completedOrders: [WorkOrder] { vm.workOrders.filter { $0.status == .COMPLETED } }
//
//    private var avgResponseTime: Double {
//        let times = completedOrders.compactMap { $0.responseTimeMinutes }
//        guard !times.isEmpty else { return 0 }
//        return times.reduce(0, +) / Double(times.count)
//    }
//
//    private var avgResolutionTime: Double {
//        let times = completedOrders.compactMap { $0.resolutionTimeMinutes }
//        guard !times.isEmpty else { return 0 }
//        return times.reduce(0, +) / Double(times.count)
//    }
//
//    private var completionRate: Double {
//        let total = vm.workOrders.count
//        guard total > 0 else { return 0 }
//        return Double(completedOrders.count) / Double(total) * 100
//    }
//
//    private var avgHoldTime: Double {
//        let times = completedOrders.map { $0.totalHoldTimeMinutes }
//        guard !times.isEmpty else { return 0 }
//        return times.reduce(0, +) / Double(times.count)
//    }
//
//    var body: some View {
//        ScrollView {
//            VStack(spacing: 16) {
//                HStack {
//                    VStack(alignment: .leading, spacing: 4) {
//                        Text("Performance")
//                            .font(.title2.bold())
//                        Text("\(completedOrders.count) completed out of \(vm.workOrders.count) total orders")
//                            .font(.subheadline)
//                            .foregroundStyle(.secondary)
//                    }
//                    Spacer()
//                }
//                .padding(.horizontal, 16)
//                .padding(.top, 8)
//
//                completionRingCard.padding(.horizontal, 16)
//
//                LazyVGrid(columns: [
//                    GridItem(.flexible(), spacing: 12),
//                    GridItem(.flexible(), spacing: 12)
//                ], spacing: 12) {
//                    KPICard(title: "Avg Response",   value: formatMinutes(avgResponseTime),   subtitle: "Time to start work",  icon: "clock.arrow.circlepath", color: .blue,   animate: animate)
//                    KPICard(title: "Avg Resolution", value: formatMinutes(avgResolutionTime), subtitle: "Working time",         icon: "wrench.fill",            color: .green,  animate: animate)
//                    KPICard(title: "Avg Hold Time",  value: formatMinutes(avgHoldTime),       subtitle: "Time on hold",         icon: "pause.circle.fill",      color: .purple, animate: animate)
//                    KPICard(title: "Total Orders",   value: "\(vm.workOrders.count)",         subtitle: "All time",             icon: "clipboard.fill",         color: .orange, animate: animate)
//                }
//                .padding(.horizontal, 16)
//
//                statusBreakdown.padding(.horizontal, 16).padding(.bottom, 24)
//            }
//        }
//        .background(Color(.systemGroupedBackground))
//        .navigationTitle("KPI Dashboard")
//        .navigationBarTitleDisplayMode(.large)
//        .task {
//            await vm.loadWorkOrders()
//            await vm.loadDashboard()
//            withAnimation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.15)) { animate = true }
//        }
//        .refreshable {
//            await vm.loadWorkOrders()
//            await vm.loadDashboard()
//        }
//    }
//
//    // ── Completion Ring ──
//    private var completionRingCard: some View {
//        HStack(spacing: 20) {
//            ZStack {
//                Circle().stroke(Color(.systemGray5), lineWidth: 10).frame(width: 90, height: 90)
//                Circle()
//                    .trim(from: 0, to: animate ? completionRate / 100 : 0)
//                    .stroke(
//                        completionRate >= 80 ? Color.green : completionRate >= 50 ? Color.orange : Color.red,
//                        style: StrokeStyle(lineWidth: 10, lineCap: .round)
//                    )
//                    .frame(width: 90, height: 90)
//                    .rotationEffect(.degrees(-90))
//                    .animation(.spring(response: 1.0, dampingFraction: 0.7).delay(0.3), value: animate)
//                Text("\(Int(completionRate))%").font(.title3.bold())
//            }
//            VStack(alignment: .leading, spacing: 6) {
//                Text("Completion Rate").font(.headline)
//                Text("\(completedOrders.count) of \(vm.workOrders.count) orders completed")
//                    .font(.caption).foregroundStyle(.secondary)
//                HStack(spacing: 12) {
//                    HStack(spacing: 4) { Circle().fill(.green).frame(width: 8, height: 8); Text("Completed: \(completedOrders.count)").font(.caption2) }
//                    HStack(spacing: 4) { Circle().fill(.orange).frame(width: 8, height: 8); Text("Active: \(vm.inProgressCount)").font(.caption2) }
//                }
//                .foregroundStyle(.secondary)
//            }
//            Spacer()
//        }
//        .padding(16)
//        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
//    }
//
//    // ── Status Breakdown ──
//    private var statusBreakdown: some View {
//        VStack(alignment: .leading, spacing: 12) {
//            Text("Order Breakdown").font(.headline)
//            VStack(spacing: 8) {
//                statusRow("Assigned",    count: vm.assignedCount,  color: .blue,   total: vm.workOrders.count)
//                statusRow("In Progress", count: vm.inProgressCount,color: .orange, total: vm.workOrders.count)
//                statusRow("Completed",   count: vm.completedCount, color: .green,  total: vm.workOrders.count)
//                let onHold = vm.workOrders.filter { $0.status == .ON_HOLD }.count
//                statusRow("On Hold",     count: onHold,            color: .purple, total: vm.workOrders.count)
//            }
//            .padding(14)
//            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
//        }
//    }
//
//    private func statusRow(_ label: String, count: Int, color: Color, total: Int) -> some View {
//        HStack(spacing: 10) {
//            Circle().fill(color).frame(width: 10, height: 10)
//            Text(label).font(.subheadline)
//            Spacer()
//            Text("\(count)").font(.subheadline.weight(.semibold))
//            GeometryReader { geo in
//                ZStack(alignment: .leading) {
//                    Capsule().fill(Color(.tertiarySystemFill))
//                    Capsule().fill(color)
//                        .frame(width: total > 0 ? geo.size.width * CGFloat(count) / CGFloat(total) : 0)
//                        .animation(.easeOut(duration: 0.6), value: animate)
//                }
//            }
//            .frame(width: 60, height: 6)
//        }
//    }
//
//    private func formatMinutes(_ mins: Double) -> String {
//        if mins < 1   { return "< 1 min" }
//        if mins < 60  { return String(format: "%.0f min", mins) }
//        let hours = Int(mins) / 60; let remaining = Int(mins) % 60
//        return "\(hours)h \(remaining)m"
//    }
//}
//
//// MARK: - KPI Card
//struct KPICard: View {
//    let title: String; let value: String; let subtitle: String
//    let icon: String; let color: Color; var animate: Bool = false
//
//    var body: some View {
//        VStack(alignment: .leading, spacing: 10) {
//            HStack {
//                ZStack {
//                    RoundedRectangle(cornerRadius: 8).fill(color.opacity(0.12)).frame(width: 32, height: 32)
//                    Image(systemName: icon).font(.caption.weight(.semibold)).foregroundStyle(color)
//                }
//                Spacer()
//            }
//            Text(value).font(.title3.bold()).lineLimit(1).minimumScaleFactor(0.8)
//            VStack(alignment: .leading, spacing: 2) {
//                Text(title).font(.caption.weight(.medium))
//                Text(subtitle).font(.caption2).foregroundStyle(.secondary)
//            }
//        }
//        .padding(14)
//        .frame(maxWidth: .infinity, alignment: .leading)
//        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
//        .scaleEffect(animate ? 1 : 0.92).opacity(animate ? 1 : 0)
//    }
//}


// ═══════════════════════════════════════════════════════════
// TechnicianKPIView.swift
// All titles .inline — no large scrolling title
// ═══════════════════════════════════════════════════════════

import SwiftUI

struct TechnicianKPIView: View {
    @ObservedObject var vm: TechnicianViewModel
    @State private var animate = false

    private var completedOrders: [WorkOrder] { vm.workOrders.filter { $0.status == .COMPLETED } }

    private var avgResponseTime: Double {
        let times = completedOrders.compactMap { $0.responseTimeMinutes }
        guard !times.isEmpty else { return 0 }
        return times.reduce(0, +) / Double(times.count)
    }

    private var avgResolutionTime: Double {
        let times = completedOrders.compactMap { $0.resolutionTimeMinutes }
        guard !times.isEmpty else { return 0 }
        return times.reduce(0, +) / Double(times.count)
    }

    private var completionRate: Double {
        guard vm.workOrders.count > 0 else { return 0 }
        return Double(completedOrders.count) / Double(vm.workOrders.count) * 100
    }

    private var avgHoldTime: Double {
        let times = completedOrders.map { $0.totalHoldTimeMinutes }
        guard !times.isEmpty else { return 0 }
        return times.reduce(0, +) / Double(times.count)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Performance").font(.title2.bold())
                        Text("\(completedOrders.count) completed out of \(vm.workOrders.count) total orders")
                            .font(.subheadline).foregroundStyle(.secondary)
                    }
                    Spacer()
                }
                .padding(.horizontal, 16).padding(.top, 8)

                completionRingCard.padding(.horizontal, 16)

                LazyVGrid(columns: [
                    GridItem(.flexible(), spacing: 12),
                    GridItem(.flexible(), spacing: 12)
                ], spacing: 12) {
                    KPICard(title: "Avg Response",   value: formatMinutes(avgResponseTime),   subtitle: "Time to start work",  icon: "clock.arrow.circlepath", color: .blue,   animate: animate)
                    KPICard(title: "Avg Resolution", value: formatMinutes(avgResolutionTime), subtitle: "Working time",         icon: "wrench.fill",            color: .green,  animate: animate)
                    KPICard(title: "Avg Hold Time",  value: formatMinutes(avgHoldTime),       subtitle: "Time on hold",         icon: "pause.circle.fill",      color: .purple, animate: animate)
                    KPICard(title: "Total Orders",   value: "\(vm.workOrders.count)",         subtitle: "All time",             icon: "clipboard.fill",         color: .orange, animate: animate)
                }
                .padding(.horizontal, 16)

                statusBreakdown.padding(.horizontal, 16).padding(.bottom, 24)
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("KPI Dashboard")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await vm.loadWorkOrders()
            await vm.loadDashboard()
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.15)) { animate = true }
        }
        .refreshable { await vm.loadWorkOrders(); await vm.loadDashboard() }
    }

    private var completionRingCard: some View {
        HStack(spacing: 20) {
            ZStack {
                Circle().stroke(Color(.systemGray5), lineWidth: 10).frame(width: 90, height: 90)
                Circle()
                    .trim(from: 0, to: animate ? completionRate / 100 : 0)
                    .stroke(
                        completionRate >= 80 ? Color.green : completionRate >= 50 ? Color.orange : Color.red,
                        style: StrokeStyle(lineWidth: 10, lineCap: .round)
                    )
                    .frame(width: 90, height: 90).rotationEffect(.degrees(-90))
                    .animation(.spring(response: 1.0, dampingFraction: 0.7).delay(0.3), value: animate)
                Text("\(Int(completionRate))%").font(.title3.bold())
            }
            VStack(alignment: .leading, spacing: 6) {
                Text("Completion Rate").font(.headline)
                Text("\(completedOrders.count) of \(vm.workOrders.count) orders completed")
                    .font(.caption).foregroundStyle(.secondary)
                HStack(spacing: 12) {
                    HStack(spacing: 4) { Circle().fill(.green).frame(width: 8, height: 8); Text("Completed: \(completedOrders.count)").font(.caption2) }
                    HStack(spacing: 4) { Circle().fill(.orange).frame(width: 8, height: 8); Text("Active: \(vm.inProgressCount)").font(.caption2) }
                }
                .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    private var statusBreakdown: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Order Breakdown").font(.headline)
            VStack(spacing: 8) {
                statusRow("Assigned",    count: vm.assignedCount,                                             color: .blue,   total: vm.workOrders.count)
                statusRow("In Progress", count: vm.inProgressCount,                                          color: .orange, total: vm.workOrders.count)
                statusRow("Completed",   count: vm.completedCount,                                           color: .green,  total: vm.workOrders.count)
                statusRow("On Hold",     count: vm.workOrders.filter { $0.status == .ON_HOLD }.count,        color: .purple, total: vm.workOrders.count)
            }
            .padding(14)
            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
        }
    }

    private func statusRow(_ label: String, count: Int, color: Color, total: Int) -> some View {
        HStack(spacing: 10) {
            Circle().fill(color).frame(width: 10, height: 10)
            Text(label).font(.subheadline)
            Spacer()
            Text("\(count)").font(.subheadline.weight(.semibold))
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color(.tertiarySystemFill))
                    Capsule().fill(color)
                        .frame(width: total > 0 ? geo.size.width * CGFloat(count) / CGFloat(total) : 0)
                        .animation(.easeOut(duration: 0.6), value: animate)
                }
            }
            .frame(width: 60, height: 6)
        }
    }

    private func formatMinutes(_ mins: Double) -> String {
        if mins < 1   { return "< 1 min" }
        if mins < 60  { return String(format: "%.0f min", mins) }
        let h = Int(mins) / 60; let r = Int(mins) % 60
        return "\(h)h \(r)m"
    }
}

// MARK: - KPI Card
struct KPICard: View {
    let title: String; let value: String; let subtitle: String
    let icon: String; let color: Color; var animate: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                ZStack {
                    RoundedRectangle(cornerRadius: 8).fill(color.opacity(0.12)).frame(width: 32, height: 32)
                    Image(systemName: icon).font(.caption.weight(.semibold)).foregroundStyle(color)
                }
                Spacer()
            }
            Text(value).font(.title3.bold()).lineLimit(1).minimumScaleFactor(0.8)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.caption.weight(.medium))
                Text(subtitle).font(.caption2).foregroundStyle(.secondary)
            }
        }
        .padding(14).frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
        .scaleEffect(animate ? 1 : 0.92).opacity(animate ? 1 : 0)
    }
}
