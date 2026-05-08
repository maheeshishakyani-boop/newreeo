//
//
//import SwiftUI
//import FirebaseFirestore
//
//// MARK: - Technician Spare Parts List View
//// Shows all spare parts requests submitted by the logged-in technician.
//// Accessible from the Quick Access "Spare Parts" card on the dashboard.
//
//struct TechSparePartsListView: View {
//    @ObservedObject var vm: TechnicianViewModel
//
//    var body: some View {
//        ZStack {
//            Color(.systemGroupedBackground).ignoresSafeArea()
//
//            if vm.sparePartsRequests.isEmpty && !vm.isLoading {
//                emptyStateView
//            } else {
//                List {
//                    ForEach(vm.sparePartsRequests) { req in
//                        SparePartsRowView(request: req)
//                            .listRowSeparator(.hidden)
//                            .listRowBackground(Color.clear)
//                            .listRowInsets(
//                                EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16)
//                            )
//                    }
//                }
//                .listStyle(.plain)
//            }
//        }
//        .navigationTitle("My Spare Parts")
//        .navigationBarTitleDisplayMode(.inline)
//        .task {
//            await vm.loadAllMySparePartsRequests()
//        }
//        .refreshable {
//            await vm.loadAllMySparePartsRequests()
//        }
//        .overlay {
//            if vm.isLoading {
//                ZStack {
//                    Color.black.opacity(0.2).ignoresSafeArea()
//                    ProgressView()
//                        .tint(.white)
//                        .padding(20)
//                        .background(
//                            Color.black.opacity(0.6),
//                            in: RoundedRectangle(cornerRadius: 12)
//                        )
//                }
//            }
//        }
//        .alert("Error", isPresented: $vm.showError) {
//            Button("OK") {}
//        } message: {
//            Text(vm.errorMessage ?? "")
//        }
//    }
//
//    // MARK: - Empty State
//
//    private var emptyStateView: some View {
//        VStack(spacing: 20) {
//            Spacer()
//            ZStack {
//                Circle()
//                    .fill(Color.orange.opacity(0.1))
//                    .frame(width: 100, height: 100)
//                Image(systemName: "shippingbox")
//                    .font(.system(size: 40, weight: .light))
//                    .foregroundStyle(.orange.opacity(0.6))
//            }
//            Text("No Spare Parts Requests")
//                .font(.title3.weight(.semibold))
//                .foregroundStyle(.primary)
//            Text("Requests you submit from\nwork orders will appear here")
//                .font(.subheadline)
//                .foregroundStyle(.secondary)
//                .multilineTextAlignment(.center)
//                .padding(.horizontal, 40)
//            Spacer()
//        }
//    }
//}
//
//// MARK: - Spare Parts Row View
//
//struct SparePartsRowView: View {
//    let request: SparePartsRequest
//
//    private var statusColor: Color {
//        switch request.status {
//        case "APPROVED": return .green
//        case "REJECTED": return .red
//        default:         return .orange
//        }
//    }
//
//    private var statusIcon: String {
//        switch request.status {
//        case "APPROVED": return "checkmark.circle.fill"
//        case "REJECTED": return "xmark.circle.fill"
//        default:         return "clock.fill"
//        }
//    }
//
//    var body: some View {
//        VStack(alignment: .leading, spacing: 10) {
//
//            // MARK: Header row
//            HStack(alignment: .top) {
//                VStack(alignment: .leading, spacing: 2) {
//                    Text(request.orderNumber)
//                        .font(.subheadline.weight(.bold))
//                        .foregroundStyle(.primary)
//                    if let date = request.requestedAt?.dateValue() {
//                        Text(date.formatted(date: .abbreviated, time: .shortened))
//                            .font(.caption2)
//                            .foregroundStyle(.tertiary)
//                    }
//                }
//                Spacer()
//                HStack(spacing: 4) {
//                    Image(systemName: statusIcon)
//                        .font(.caption)
//                        .foregroundStyle(statusColor)
//                    Text(request.status)
//                        .font(.caption2.weight(.bold))
//                        .textCase(.uppercase)
//                }
//                .padding(.horizontal, 8).padding(.vertical, 4)
//                .background(statusColor.opacity(0.12), in: Capsule())
//                .foregroundStyle(statusColor)
//            }
//
//            // MARK: Item details
//            HStack(spacing: 16) {
//                Label(request.itemName, systemImage: "shippingbox.fill")
//                    .font(.caption)
//                    .foregroundStyle(.primary)
//                    .lineLimit(1)
//                Spacer()
//                Label("Qty: \(request.quantity)", systemImage: "number.circle")
//                    .font(.caption)
//                    .foregroundStyle(.secondary)
//            }
//
//            // MARK: Notes (optional)
//            if let notes = request.notes, !notes.isEmpty {
//                Text(notes)
//                    .font(.caption)
//                    .foregroundStyle(.secondary)
//                    .lineLimit(2)
//            }
//
//            // MARK: Review comment (if reviewed)
//            if let reviewComment = request.reviewComment, !reviewComment.isEmpty {
//                HStack(spacing: 6) {
//                    Image(systemName: statusIcon)
//                        .font(.caption2)
//                        .foregroundStyle(statusColor)
//                    Text(reviewComment)
//                        .font(.caption)
//                        .foregroundStyle(.secondary)
//                        .lineLimit(2)
//                }
//                .padding(.horizontal, 10).padding(.vertical, 6)
//                .background(statusColor.opacity(0.06), in: RoundedRectangle(cornerRadius: 8))
//            }
//        }
//        .padding(14)
//        .background(
//            Color(.secondarySystemGroupedBackground),
//            in: RoundedRectangle(cornerRadius: 14)
//        )
//    }
//}

import SwiftUI
import FirebaseFirestore

struct TechSparePartsListView: View {
    @ObservedObject var vm: TechnicianViewModel

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground).ignoresSafeArea()

            if vm.sparePartsRequests.isEmpty && !vm.isLoading {
                emptyStateView
            } else {
                List {
                    ForEach(vm.sparePartsRequests) { req in
                        SparePartsRowView(request: req)
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                            .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                            .accessibilityElement(children: .combine)
                            .accessibilityLabel(
                                "\(req.orderNumber), \(req.itemName), quantity \(req.quantity), " +
                                "status \(req.status.lowercased())" +
                                (req.reviewComment.map { ". Comment: \($0)" } ?? "")
                            )
                    }
                }
                .listStyle(.plain)
            }
        }
        .navigationTitle("My Spare Parts")
        .navigationBarTitleDisplayMode(.inline)
        .task { await vm.loadAllMySparePartsRequests() }
        .refreshable { await vm.loadAllMySparePartsRequests() }
        .overlay {
            if vm.isLoading {
                ZStack {
                    Color.black.opacity(0.2).ignoresSafeArea()
                    ProgressView()
                        .tint(.white)
                        .padding(20)
                        .background(Color.black.opacity(0.6), in: RoundedRectangle(cornerRadius: 12))
                }
                .accessibilityLabel("Loading spare parts requests")
            }
        }
        .alert("Error", isPresented: $vm.showError) {
            Button("OK") {}
        } message: {
            Text(vm.errorMessage ?? "")
        }
    }

    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Spacer()
            ZStack {
                Circle()
                    .fill(Color.orange.opacity(0.1))
                    .frame(width: 100, height: 100)
                Image(systemName: "shippingbox")
                    .font(.system(size: 40, weight: .light))
                    .foregroundStyle(.orange.opacity(0.6))
                    .accessibilityHidden(true)
            }
            Text("No Spare Parts Requests")
                .font(.title3.weight(.semibold))
                .foregroundStyle(.primary)
            Text("Requests you submit from\nwork orders will appear here")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            Spacer()
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("No spare parts requests. Requests you submit from work orders will appear here.")
    }
}

// MARK: - Spare Parts Row
struct SparePartsRowView: View {
    let request: SparePartsRequest

    private var statusColor: Color {
        switch request.status {
        case "APPROVED": return .green
        case "REJECTED": return .red
        default:         return .orange
        }
    }
    private var statusIcon: String {
        switch request.status {
        case "APPROVED": return "checkmark.circle.fill"
        case "REJECTED": return "xmark.circle.fill"
        default:         return "clock.fill"
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Header row
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(request.orderNumber)
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.primary)
                    if let date = request.requestedAt?.dateValue() {
                        Text(date.formatted(date: .abbreviated, time: .shortened))
                            .font(.caption2)
                            .foregroundStyle(.tertiary)
                    }
                }
                Spacer()
                HStack(spacing: 4) {
                    Image(systemName: statusIcon)
                        .font(.caption)
                        .foregroundStyle(statusColor)
                        .accessibilityHidden(true)
                    Text(request.status)
                        .font(.caption2.weight(.bold))
                        .textCase(.uppercase)
                }
                .padding(.horizontal, 8).padding(.vertical, 4)
                .background(statusColor.opacity(0.12), in: Capsule())
                .foregroundStyle(statusColor)
            }

            // Item details
            HStack(spacing: 16) {
                Label(request.itemName, systemImage: "shippingbox.fill")
                    .font(.caption)
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                Spacer()
                Label("Qty: \(request.quantity)", systemImage: "number.circle")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            // Notes
            if let notes = request.notes, !notes.isEmpty {
                Text(notes)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }

            // Review comment
            if let reviewComment = request.reviewComment, !reviewComment.isEmpty {
                HStack(spacing: 6) {
                    Image(systemName: statusIcon)
                        .font(.caption2)
                        .foregroundStyle(statusColor)
                        .accessibilityHidden(true)
                    Text(reviewComment)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
                .padding(.horizontal, 10).padding(.vertical, 6)
                .background(statusColor.opacity(0.06), in: RoundedRectangle(cornerRadius: 8))
            }
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
    }
}
