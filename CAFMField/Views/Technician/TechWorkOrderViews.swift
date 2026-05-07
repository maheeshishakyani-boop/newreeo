//
//import SwiftUI
//import MapKit
//import CoreLocation
//import FirebaseFirestore
//import PencilKit
//
//// MARK: - Tech Work Order List View
//struct TechWorkOrderListView: View {
//    @ObservedObject var vm: TechnicianViewModel
//    @State private var selectedStatus: OrderStatus? = nil
//    @State private var animateList = false
//
//    private var filteredOrders: [WorkOrder] {
//        guard let status = selectedStatus else { return vm.workOrders }
//        return vm.workOrders.filter { $0.status == status }
//    }
//
//    var body: some View {
//        ZStack {
//            Color(.systemGroupedBackground).ignoresSafeArea()
//            VStack(spacing: 0) {
//                filterScrollView
//                contentView
//            }
//        }
//        .navigationTitle("Work Orders")
//        .task {
//            await vm.loadWorkOrders()
//            withAnimation(.spring(response: 0.4, dampingFraction: 0.8).delay(0.1)) {
//                animateList = true
//            }
//        }
//        .refreshable { await vm.loadWorkOrders() }
//        .overlay { if vm.isLoading { TechLoadingOverlay() } }
//    }
//
//    private var filterScrollView: some View {
//        ScrollView(.horizontal, showsIndicators: false) {
//            HStack(spacing: 8) {
//                WOFilterChip(title: "All", isSelected: selectedStatus == nil) {
//                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) { selectedStatus = nil }
//                }
//                ForEach([OrderStatus.ASSIGNED, .IN_PROGRESS, .ON_HOLD, .COMPLETED], id: \.self) { status in
//                    WOFilterChip(
//                        title: status.rawValue.replacingOccurrences(of: "_", with: " ").capitalized,
//                        isSelected: selectedStatus == status
//                    ) {
//                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) { selectedStatus = status }
//                    }
//                }
//            }
//            .padding(.horizontal, 16).padding(.vertical, 10)
//        }
//    }
//
//    @ViewBuilder
//    private var contentView: some View {
//        if filteredOrders.isEmpty && !vm.isLoading {
//            Spacer()
//            EmptyStateView(icon: "clipboard", title: "No Work Orders", subtitle: "No orders match the selected filter")
//            Spacer()
//        } else {
//            ScrollView {
//                LazyVStack(spacing: 10) {
//                    ForEach(Array(filteredOrders.enumerated()), id: \.element.id) { index, order in
//                        NavigationLink {
//                            TechWorkOrderDetailView(vm: vm, order: order)
//                        } label: {
//                            TechWorkOrderRow(order: order)
//                        }
//                        .buttonStyle(.plain)
//                        .padding(.horizontal, 16)
//                        .offset(y: animateList ? 0 : 20)
//                        .opacity(animateList ? 1 : 0)
//                        .animation(
//                            .spring(response: 0.4, dampingFraction: 0.8).delay(Double(index) * 0.04),
//                            value: animateList
//                        )
//                    }
//                }
//                .padding(.vertical, 12)
//            }
//        }
//    }
//}
//
//struct TechWorkOrderRow: View {
//    let order: WorkOrder
//
//    var body: some View {
//        VStack(alignment: .leading, spacing: 10) {
//            HStack(alignment: .top) {
//                VStack(alignment: .leading, spacing: 3) {
//                    Text(order.orderNumber).font(.headline)
//                    Text(order.assetName).font(.caption).foregroundStyle(.secondary).lineLimit(1)
//                }
//                Spacer()
//                StatusPill(order.status)
//            }
//
//            if !order.description.isEmpty {
//                Text(order.description).font(.caption).foregroundStyle(.secondary).lineLimit(2)
//            }
//
//            HStack {
//                if let created = order.createdAt {
//                    Label(
//                        created.dateValue().formatted(date: .abbreviated, time: .shortened),
//                        systemImage: "calendar"
//                    )
//                    .font(.caption2).foregroundStyle(.tertiary)
//                }
//                Spacer()
//                // Progress indicator for in-progress orders
//                if order.status == .IN_PROGRESS, !order.taskCompletions.isEmpty {
//                    let done = order.taskCompletions.filter { $0.completed }.count
//                    let total = order.taskCompletions.count
//                    HStack(spacing: 4) {
//                        ProgressView(value: Double(done), total: Double(total))
//                            .frame(width: 40)
//                            .tint(done == total ? .green : .orange)
//                        Text("\(done)/\(total)").font(.caption2).foregroundStyle(.secondary)
//                    }
//                }
//                Image(systemName: "chevron.right").font(.caption.weight(.semibold)).foregroundStyle(.tertiary)
//            }
//        }
//        .padding(14)
//        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
//    }
//}
//
//private struct StatusPill: View {
//    let status: OrderStatus
//    init(_ status: OrderStatus) { self.status = status }
//    var body: some View {
//        Text(status.rawValue.replacingOccurrences(of: "_", with: " "))
//            .font(.caption2.weight(.bold)).textCase(.uppercase)
//            .padding(.horizontal, 8).padding(.vertical, 4)
//            .background(Color.statusColor(status).opacity(0.12), in: Capsule())
//            .foregroundStyle(Color.statusColor(status))
//    }
//}
//
//struct WOFilterChip: View {
//    let title: String
//    let isSelected: Bool
//    let action: () -> Void
//
//    var body: some View {
//        Button(action: action) {
//            Text(title)
//                .font(.caption.weight(.semibold))
//                .padding(.horizontal, 14).padding(.vertical, 8)
//                .background(isSelected ? Color.blue : Color(.tertiarySystemFill), in: Capsule())
//                .foregroundStyle(isSelected ? .white : .primary)
//        }
//        .buttonStyle(.plain)
//    }
//}
//
//// MARK: - Tech Work Order Detail View
//struct TechWorkOrderDetailView: View {
//    @ObservedObject var vm: TechnicianViewModel
//    let order: WorkOrder
//
//    @State private var currentOrder: WorkOrder
//    @State private var showNavigationMap = false
//    @State private var showBeforeCamera = false
//    @State private var showAfterCamera = false
//    @State private var showSignature = false
//    @State private var showSparePartsRequest = false
//    @State private var showCompleteConfirm = false
//    @State private var pickedImage: UIImage?
//
//    init(vm: TechnicianViewModel, order: WorkOrder) {
//        self.vm = vm
//        self.order = order
//        _currentOrder = State(initialValue: order)
//    }
//
//    // Always use the latest version from vm.workOrders
//    private var liveOrder: WorkOrder {
//        vm.workOrders.first(where: { $0.id == order.id }) ?? currentOrder
//    }
//
//    var body: some View {
//        ScrollView {
//            VStack(spacing: 16) {
//                // Status banner
//                statusBanner
//                    .padding(.horizontal, 16)
//
//                orderInfoCard
//                    .padding(.horizontal, 16)
//
//                // Checklist
//                if !liveOrder.taskCompletions.isEmpty {
//                    taskChecklistCard
//                        .padding(.horizontal, 16)
//                }
//
//                // Before/After photos
//                imagesSection
//                    .padding(.horizontal, 16)
//
//                // Signature
//                signatureSection
//                    .padding(.horizontal, 16)
//
//                // Spare parts (only when in progress)
//                if liveOrder.status == .IN_PROGRESS {
//                    sparePartsButton
//                        .padding(.horizontal, 16)
//                }
//
//                // Navigate / Map button — always visible unless completed/cancelled
//                if liveOrder.status != .COMPLETED && liveOrder.status != .CANCELLED {
//                    navigateButton
//                        .padding(.horizontal, 16)
//                        .padding(.bottom, 32)
//                }
//            }
//            .padding(.top, 12)
//        }
//        .background(Color(.systemGroupedBackground))
//        .navigationTitle(liveOrder.orderNumber)
//        .navigationBarTitleDisplayMode(.inline)
//        .alert("Error", isPresented: $vm.showError) { Button("OK") {} } message: { Text(vm.errorMessage ?? "") }
//        .alert("Success", isPresented: $vm.showSuccess) { Button("OK") {} } message: { Text(vm.successMessage ?? "") }
//        .confirmationDialog("Complete Work Order?", isPresented: $showCompleteConfirm, titleVisibility: .visible) {
//            Button("Complete") { Task { await vm.completeWorkOrder(liveOrder) } }
//            Button("Cancel", role: .cancel) {}
//        } message: {
//            Text("This will mark the work order as completed.")
//        }
//        .fullScreenCover(isPresented: $showNavigationMap) {
//            TechMapView(vm: vm, order: liveOrder)
//        }
//        .sheet(isPresented: $showBeforeCamera) {
//            ImagePicker(image: $pickedImage) { img in
//                Task { await vm.captureBeforeImage(orderId: liveOrder.id ?? "", image: img) }
//            }
//        }
//        .sheet(isPresented: $showAfterCamera) {
//            ImagePicker(image: $pickedImage) { img in
//                Task { await vm.addAfterImage(orderId: liveOrder.id ?? "", image: img, existingUrls: liveOrder.afterImageUrls) }
//            }
//        }
//        .sheet(isPresented: $showSignature) {
//            FixedSignatureCaptureView { image, clientName, notes in
//                Task { await vm.saveSignature(orderId: liveOrder.id ?? "", signatureImage: image, clientName: clientName, notes: notes) }
//            }
//        }
//        .sheet(isPresented: $showSparePartsRequest) {
//            SparePartRequestFormView(vm: vm, order: liveOrder)
//        }
//        .overlay { if vm.isLoading { TechLoadingOverlay() } }
//        .onReceive(vm.$workOrders) { orders in
//            if let updated = orders.first(where: { $0.id == order.id }) {
//                currentOrder = updated
//            }
//        }
//    }
//
//    // MARK: - Status Banner
//    private var statusBanner: some View {
//        HStack(spacing: 12) {
//            Image(systemName: statusIcon(liveOrder.status))
//                .font(.title3)
//                .foregroundStyle(Color.statusColor(liveOrder.status))
//            VStack(alignment: .leading, spacing: 2) {
//                Text(statusTitle(liveOrder.status))
//                    .font(.subheadline.weight(.semibold))
//                    .foregroundStyle(Color.statusColor(liveOrder.status))
//                Text(statusSubtitle(liveOrder.status))
//                    .font(.caption).foregroundStyle(.secondary)
//            }
//            Spacer()
//            StatusPill(liveOrder.status)
//        }
//        .padding(14)
//        .background(Color.statusColor(liveOrder.status).opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
//        .overlay(
//            RoundedRectangle(cornerRadius: 14)
//                .stroke(Color.statusColor(liveOrder.status).opacity(0.2), lineWidth: 1)
//        )
//    }
//
//    private func statusIcon(_ s: OrderStatus) -> String {
//        switch s {
//        case .ASSIGNED: return "clipboard"
//        case .IN_PROGRESS: return "wrench.and.screwdriver.fill"
//        case .ON_HOLD: return "pause.circle.fill"
//        case .COMPLETED: return "checkmark.circle.fill"
//        case .CANCELLED: return "xmark.circle.fill"
//        }
//    }
//
//    private func statusTitle(_ s: OrderStatus) -> String {
//        switch s {
//        case .ASSIGNED: return "Awaiting Start"
//        case .IN_PROGRESS: return "Work In Progress"
//        case .ON_HOLD: return "On Hold"
//        case .COMPLETED: return "Completed"
//        case .CANCELLED: return "Cancelled"
//        }
//    }
//
//    private func statusSubtitle(_ s: OrderStatus) -> String {
//        switch s {
//        case .ASSIGNED: return "Navigate to asset & begin work"
//        case .IN_PROGRESS: return "Complete checklist & capture photos"
//        case .ON_HOLD: return liveOrder.holdNote ?? "Work paused"
//        case .COMPLETED: return "Work order finished"
//        case .CANCELLED: return "Order was cancelled"
//        }
//    }
//
//    // MARK: - Order Info Card
//    private var orderInfoCard: some View {
//        VStack(alignment: .leading, spacing: 12) {
//            HStack {
//                Text("Order Details").font(.headline)
//                Spacer()
//                Text(liveOrder.orderNumber)
//                    .font(.caption.monospaced())
//                    .foregroundStyle(.secondary)
//            }
//            Divider()
//            infoRow("Asset", liveOrder.assetName, icon: "mappin.circle.fill", color: .red)
//            infoRow("Tag", liveOrder.assetTag, icon: "tag.fill", color: .orange)
//            infoRow("Priority", liveOrder.priority.rawValue, icon: "exclamationmark.circle", color: priorityColor(liveOrder.priority.rawValue))
//            if !liveOrder.description.isEmpty {
//                Divider()
//                Text(liveOrder.description).font(.subheadline).foregroundStyle(.secondary)
//            }
//            if let created = liveOrder.createdAt {
//                Divider()
//                infoRow("Created", created.dateValue().formatted(date: .abbreviated, time: .shortened), icon: "calendar", color: .blue)
//            }
//            if let started = liveOrder.startedAt {
//                infoRow("Started", started.formatted(date: .abbreviated, time: .shortened), icon: "play.circle", color: .green)
//            }
//            if let completed = liveOrder.completedAt {
//                infoRow("Completed", completed.formatted(date: .abbreviated, time: .shortened), icon: "checkmark.circle", color: .green)
//            }
//        }
//        .padding(16)
//        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
//    }
//
//    private func priorityColor(_ rawValue: String) -> Color {
//        switch rawValue.uppercased() {
//        case "LOW":      return .green
//        case "MEDIUM":   return .orange
//        case "HIGH":     return .red
//        case "CRITICAL": return .red
//        default:         return .secondary
//        }
//    }
//
//    // MARK: - Checklist Card
//    private var taskChecklistCard: some View {
//        VStack(alignment: .leading, spacing: 12) {
//            HStack {
//                Text("Checklist").font(.headline)
//                Spacer()
//                let done = liveOrder.taskCompletions.filter { $0.completed }.count
//                let total = liveOrder.taskCompletions.count
//                HStack(spacing: 6) {
//                    ProgressView(value: Double(done), total: Double(total))
//                        .frame(width: 60)
//                        .tint(done == total ? .green : .orange)
//                    Text("\(done)/\(total)")
//                        .font(.caption.weight(.bold))
//                        .foregroundStyle(done == total ? .green : .orange)
//                }
//            }
//
//            if !liveOrder.checklistName.isEmpty {
//                Text(liveOrder.checklistName)
//                    .font(.caption).foregroundStyle(.secondary)
//            }
//
//            Divider()
//
//            let isEditable = liveOrder.status == .IN_PROGRESS
//            ForEach(liveOrder.taskCompletions, id: \.id) { task in
//                TaskRow(task: task, isEditable: isEditable) {
//                    Task { await vm.toggleTaskCompletion(order: liveOrder, taskId: task.id) }
//                }
//                if task.id != liveOrder.taskCompletions.last?.id {
//                    Divider().padding(.leading, 36)
//                }
//            }
//
//            if !isEditable && liveOrder.status == .ASSIGNED {
//                HStack(spacing: 6) {
//                    Image(systemName: "info.circle").font(.caption).foregroundStyle(.blue)
//                    Text("Begin work to enable checklist").font(.caption).foregroundStyle(.secondary)
//                }
//                .padding(.top, 4)
//            }
//        }
//        .padding(16)
//        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
//    }
//
//    // MARK: - Images Section
//    private var imagesSection: some View {
//        VStack(alignment: .leading, spacing: 12) {
//            Text("Photos").font(.headline)
//
//            if let beforeUrl = liveOrder.beforeImageUrl {
//                VStack(alignment: .leading, spacing: 6) {
//                    Label("Before", systemImage: "camera").font(.caption.weight(.semibold)).foregroundStyle(.secondary)
//                    RemoteImage(url: beforeUrl)
//                        .frame(height: 150).frame(maxWidth: .infinity)
//                        .clipShape(RoundedRectangle(cornerRadius: 10))
//                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.green.opacity(0.3), lineWidth: 1))
//                }
//            }
//
//            if !liveOrder.afterImageUrls.isEmpty {
//                VStack(alignment: .leading, spacing: 6) {
//                    Label("After (\(liveOrder.afterImageUrls.count))", systemImage: "camera.fill")
//                        .font(.caption.weight(.semibold)).foregroundStyle(.secondary)
//                    ScrollView(.horizontal, showsIndicators: false) {
//                        HStack(spacing: 8) {
//                            ForEach(liveOrder.afterImageUrls, id: \.self) { url in
//                                RemoteImage(url: url)
//                                    .frame(width: 120, height: 120)
//                                    .clipShape(RoundedRectangle(cornerRadius: 10))
//                            }
//                        }
//                    }
//                }
//            }
//
//            if liveOrder.status == .IN_PROGRESS {
//                HStack(spacing: 10) {
//                    if liveOrder.beforeImageUrl == nil {
//                        Button { showBeforeCamera = true } label: {
//                            Label("Before Photo", systemImage: "camera")
//                                .font(.caption.weight(.semibold))
//                                .frame(maxWidth: .infinity).padding(.vertical, 12)
//                                .background(Color.blue.opacity(0.1), in: RoundedRectangle(cornerRadius: 10))
//                                .foregroundStyle(.blue)
//                        }
//                        .buttonStyle(.plain)
//                    }
//                    Button { showAfterCamera = true } label: {
//                        Label("After Photo", systemImage: "camera.fill")
//                            .font(.caption.weight(.semibold))
//                            .frame(maxWidth: .infinity).padding(.vertical, 12)
//                            .background(Color.green.opacity(0.1), in: RoundedRectangle(cornerRadius: 10))
//                            .foregroundStyle(.green)
//                    }
//                    .buttonStyle(.plain)
//                }
//            } else if liveOrder.beforeImageUrl == nil && liveOrder.afterImageUrls.isEmpty {
//                HStack(spacing: 6) {
//                    Image(systemName: "photo.on.rectangle").foregroundStyle(.tertiary)
//                    Text("No photos captured").font(.caption).foregroundStyle(.tertiary)
//                }
//            }
//        }
//        .padding(16)
//        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
//    }
//
//    // MARK: - Signature Section
//    private var signatureSection: some View {
//        VStack(alignment: .leading, spacing: 12) {
//            Text("Client Signature").font(.headline)
//
//            if let sigUrl = liveOrder.signatureImageUrl {
//                RemoteImage(url: sigUrl)
//                    .frame(height: 100).frame(maxWidth: .infinity)
//                    .background(Color.white)
//                    .clipShape(RoundedRectangle(cornerRadius: 10))
//                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.green.opacity(0.4), lineWidth: 1))
//                if let name = liveOrder.clientName {
//                    Label("Signed by \(name)", systemImage: "checkmark.seal.fill")
//                        .font(.caption.weight(.medium)).foregroundStyle(.green)
//                }
//                // signatureNotes — only show if the property exists on your WorkOrder model.
//                // If it doesn't compile, delete the 3 lines below.
//                if let sigNotes = liveOrder.signatureNotes, !sigNotes.isEmpty {
//                    Text(sigNotes).font(.caption).foregroundStyle(.secondary)
//                }
//            } else if liveOrder.status == .IN_PROGRESS {
//                Button { showSignature = true } label: {
//                    Label("Capture Signature", systemImage: "signature")
//                        .font(.subheadline.weight(.semibold))
//                        .frame(maxWidth: .infinity).padding(.vertical, 14)
//                        .background(Color.purple.opacity(0.1), in: RoundedRectangle(cornerRadius: 12))
//                        .foregroundStyle(.purple)
//                }
//                .buttonStyle(.plain)
//            } else {
//                HStack(spacing: 6) {
//                    Image(systemName: "signature").foregroundStyle(.tertiary)
//                    Text("No signature captured").font(.caption).foregroundStyle(.tertiary)
//                }
//            }
//        }
//        .padding(16)
//        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
//    }
//
//    // MARK: - Spare Parts Button
//    private var sparePartsButton: some View {
//        Button { showSparePartsRequest = true } label: {
//            HStack(spacing: 10) {
//                Image(systemName: "shippingbox.fill").foregroundStyle(.orange)
//                Text("Request Spare Parts").font(.subheadline.weight(.semibold)).foregroundStyle(.primary)
//                Spacer()
//                Image(systemName: "chevron.right").font(.caption).foregroundStyle(.tertiary)
//            }
//            .padding(16)
//            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
//        }
//        .buttonStyle(.plain)
//    }
//
//    // MARK: - Navigate Button (opens map with all status controls)
//    private var navigateButton: some View {
//        Button { showNavigationMap = true } label: {
//            HStack(spacing: 12) {
//                ZStack {
//                    Circle().fill(Color.blue.opacity(0.15)).frame(width: 44, height: 44)
//                    Image(systemName: mapButtonIcon(liveOrder.status))
//                        .font(.title3).foregroundStyle(.blue)
//                }
//                VStack(alignment: .leading, spacing: 2) {
//                    Text(mapButtonTitle(liveOrder.status)).font(.subheadline.weight(.semibold))
//                    Text("Tap to open navigation map").font(.caption).foregroundStyle(.secondary)
//                }
//                Spacer()
//                Image(systemName: "chevron.right").foregroundStyle(.tertiary)
//            }
//            .padding(16)
//            .background(Color.blue.opacity(0.06), in: RoundedRectangle(cornerRadius: 16))
//            .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.blue.opacity(0.2), lineWidth: 1))
//        }
//        .buttonStyle(.plain)
//    }
//
//    private func mapButtonIcon(_ s: OrderStatus) -> String {
//        switch s {
//        case .ASSIGNED: return "map.fill"
//        case .IN_PROGRESS: return "pause.circle"
//        case .ON_HOLD: return "play.circle"
//        default: return "map.fill"
//        }
//    }
//
//    private func mapButtonTitle(_ s: OrderStatus) -> String {
//        switch s {
//        case .ASSIGNED: return "Navigate & Begin Work"
//        case .IN_PROGRESS: return "Navigate & Manage Work"
//        case .ON_HOLD: return "Navigate & Resume Work"
//        default: return "Open Map"
//        }
//    }
//
//    // MARK: - Helpers
//    private func infoRow(_ label: String, _ value: String, icon: String, color: Color) -> some View {
//        HStack(spacing: 10) {
//            Image(systemName: icon).font(.caption).foregroundStyle(color).frame(width: 20)
//            Text(label).font(.caption.weight(.medium)).foregroundStyle(.secondary)
//            Spacer()
//            Text(value).font(.subheadline).lineLimit(1)
//        }
//    }
//}
//
//// MARK: - Task Row (extracted for clean animation)
//private struct TaskRow: View {
//    let task: TaskCompletion
//    let isEditable: Bool
//    let onToggle: () -> Void
//
//    @State private var isAnimating = false
//
//    var body: some View {
//        HStack(spacing: 12) {
//            Button {
//                guard isEditable else { return }
//                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
//                    isAnimating = true
//                }
//                DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
//                    isAnimating = false
//                    onToggle()
//                }
//                UIImpactFeedbackGenerator(style: .light).impactOccurred()
//            } label: {
//                ZStack {
//                    Circle()
//                        .stroke(task.completed ? Color.green : Color(.systemGray4), lineWidth: 2)
//                        .frame(width: 26, height: 26)
//                    if task.completed {
//                        Circle().fill(Color.green).frame(width: 20, height: 20)
//                        Image(systemName: "checkmark").font(.system(size: 11, weight: .bold)).foregroundStyle(.white)
//                    }
//                }
//                .scaleEffect(isAnimating ? 0.85 : 1.0)
//            }
//            .buttonStyle(.plain)
//            .disabled(!isEditable)
//
//            VStack(alignment: .leading, spacing: 2) {
//                Text(task.title)
//                    .font(.subheadline)
//                    .strikethrough(task.completed, color: .secondary)
//                    .foregroundStyle(task.completed ? .secondary : .primary)
//                if let completedAt = task.completedAt {
//                    Text(completedAt.formatted(date: .omitted, time: .shortened))
//                        .font(.caption2).foregroundStyle(.tertiary)
//                }
//            }
//
//            Spacer()
//        }
//        .padding(.vertical, 4)
//        .contentShape(Rectangle())
//        .onTapGesture {
//            guard isEditable else { return }
//            UIImpactFeedbackGenerator(style: .light).impactOccurred()
//            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) { isAnimating = true }
//            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
//                isAnimating = false
//                onToggle()
//            }
//        }
//    }
//}
//
//// MARK: - ═══════════════════════════════════════════════════════════
//// MARK: - TechMapView — Navigation + Status Controls (ALL-IN-ONE)
//// MARK: - ═══════════════════════════════════════════════════════════
//struct TechMapView: View {
//    @ObservedObject var vm: TechnicianViewModel
//    let order: WorkOrder
//
//    @Environment(\.dismiss) private var dismiss
//    @StateObject private var locationManager = LocationManagerService.shared
//
//    @State private var region: MKCoordinateRegion
//    @State private var route: MKRoute?
//    @State private var boundaryCoords: [CLLocationCoordinate2D] = []
//    @State private var isInsideBoundary = false
//    @State private var distanceToAsset: Double = 0
//    @State private var isLoadingRoute = false
//    @State private var zoomTrigger: Int = 0
//    @State private var transportType: Int = 1 // 0=walk, 1=drive
//
//    // Status action sheets
//    @State private var showHoldSheet = false
//    @State private var holdNote = ""
//    @State private var showBeginConfirm = false
//    @State private var showCompleteConfirm = false
//    @State private var boundaryError: String?
//    @State private var showBoundaryError = false
//
//    // Cached technician location (persists through the session)
//    @State private var lastKnownLocation: CLLocationCoordinate2D?
//
//    private var assetCoord: CLLocationCoordinate2D {
//        CLLocationCoordinate2D(latitude: order.assetLatitude, longitude: order.assetLongitude)
//    }
//
//    private var liveOrder: WorkOrder {
//        vm.workOrders.first(where: { $0.id == order.id }) ?? order
//    }
//
//    private var techLocation: CLLocationCoordinate2D? {
//        locationManager.currentLocation ?? lastKnownLocation
//    }
//
//    init(vm: TechnicianViewModel, order: WorkOrder) {
//        self.vm = vm
//        self.order = order
//        _region = State(initialValue: MKCoordinateRegion(
//            center: CLLocationCoordinate2D(latitude: order.assetLatitude, longitude: order.assetLongitude),
//            span: MKCoordinateSpan(latitudeDelta: 0.02, longitudeDelta: 0.02)
//        ))
//    }
//
//    var body: some View {
//        ZStack {
//            // Map
//            TechMapViewRepresentable(
//                region: $region,
//                zoomTrigger: zoomTrigger,
//                assetCoordinate: assetCoord,
//                assetName: order.assetName,
//                route: route,
//                boundaryCoords: boundaryCoords,
//                technicianLocation: techLocation
//            )
//            .ignoresSafeArea()
//
//            // Top bar
//            VStack(spacing: 0) {
//                topBar
//                Spacer()
//            }
//
//            // Right side zoom controls
//            VStack {
//                Spacer().frame(height: 130)
//                HStack {
//                    Spacer()
//                    VStack(spacing: 10) {
//                        zoomControls
//                        recenterButton
//                        transportToggle
//                    }
//                    .padding(.trailing, 14)
//                }
//                Spacer()
//            }
//
//            // Bottom panel with distance info + action buttons
//            VStack(spacing: 0) {
//                Spacer()
//                bottomPanel
//            }
//        }
//        .overlay { if vm.isLoading { TechLoadingOverlay() } }
//        .alert("Boundary Violation", isPresented: $showBoundaryError) {
//            Button("OK") {}
//        } message: {
//            Text(boundaryError ?? "You must be within the asset boundary.")
//        }
//        .sheet(isPresented: $showHoldSheet) { holdSheet }
//        .confirmationDialog("Begin Work?", isPresented: $showBeginConfirm, titleVisibility: .visible) {
//            Button("Begin Work") {
//                Task { await performBeginWork() }
//            }
//            Button("Cancel", role: .cancel) {}
//        } message: {
//            Text("This will mark the work order as In Progress.")
//        }
//        .confirmationDialog("Complete Work Order?", isPresented: $showCompleteConfirm, titleVisibility: .visible) {
//            Button("Complete Work Order") {
//                Task { await performCompleteWork() }
//            }
//            Button("Cancel", role: .cancel) {}
//        } message: {
//            Text("This will mark the work order as completed.")
//        }
//        .task {
//            await loadBoundary()
//            calculateRoute()
//            startLocationUpdates()
//        }
//        .onReceive(locationManager.$currentLocation) { loc in
//            guard let loc = loc else { return }
//            // Cache the location
//            lastKnownLocation = loc
//            updateDistanceAndBoundary(loc)
//        }
//    }
//
//    // MARK: - Top Bar
//    private var topBar: some View {
//        HStack(spacing: 12) {
//            Button { dismiss() } label: {
//                Image(systemName: "xmark")
//                    .font(.subheadline.weight(.bold))
//                    .foregroundStyle(.white)
//                    .frame(width: 40, height: 40)
//                    .background(Color.black.opacity(0.65), in: Circle())
//            }
//
//            Spacer()
//
//            VStack(spacing: 2) {
//                Text(order.assetName)
//                    .font(.subheadline.weight(.semibold))
//                    .foregroundStyle(.white)
//                    .lineLimit(1)
//                Text(order.orderNumber)
//                    .font(.caption2)
//                    .foregroundStyle(.white.opacity(0.7))
//            }
//            .padding(.horizontal, 14).padding(.vertical, 8)
//            .background(Color.black.opacity(0.65), in: Capsule())
//
//            Spacer()
//
//            // Boundary status indicator
//            HStack(spacing: 6) {
//                Circle()
//                    .fill(boundaryCoords.isEmpty ? Color.gray : (isInsideBoundary ? Color.green : Color.red))
//                    .frame(width: 8, height: 8)
//                Text(boundaryCoords.isEmpty ? "No boundary" : (isInsideBoundary ? "In zone" : "Out of zone"))
//                    .font(.caption2.weight(.medium))
//                    .foregroundStyle(.white)
//            }
//            .padding(.horizontal, 10).padding(.vertical, 6)
//            .background(Color.black.opacity(0.65), in: Capsule())
//        }
//        .padding(.horizontal, 16)
//        .padding(.top, 56)
//    }
//
//    // MARK: - Zoom Controls
//    private var zoomControls: some View {
//        VStack(spacing: 0) {
//            Button {
//                UIImpactFeedbackGenerator(style: .light).impactOccurred()
//                region.span.latitudeDelta = max(region.span.latitudeDelta * 0.5, 0.0001)
//                region.span.longitudeDelta = max(region.span.longitudeDelta * 0.5, 0.0001)
//                zoomTrigger += 1
//            } label: {
//                Image(systemName: "plus").font(.body.weight(.bold)).frame(width: 44, height: 44)
//            }
//            Divider().frame(width: 34)
//            Button {
//                UIImpactFeedbackGenerator(style: .light).impactOccurred()
//                region.span.latitudeDelta = min(region.span.latitudeDelta * 2, 0.5)
//                region.span.longitudeDelta = min(region.span.longitudeDelta * 2, 0.5)
//                zoomTrigger += 1
//            } label: {
//                Image(systemName: "minus").font(.body.weight(.bold)).frame(width: 44, height: 44)
//            }
//        }
//        .foregroundStyle(.white)
//        .background(Color.black.opacity(0.65), in: RoundedRectangle(cornerRadius: 12))
//    }
//
//    private var recenterButton: some View {
//        Button {
//            UIImpactFeedbackGenerator(style: .light).impactOccurred()
//            if let techLoc = techLocation, let route = route {
//                let rect = route.polyline.boundingMapRect
//                if !rect.isNull {
//                    region = MKCoordinateRegion(rect.insetBy(dx: -rect.width * 0.2, dy: -rect.height * 0.2))
//                    zoomTrigger += 1
//                }
//            } else {
//                region = MKCoordinateRegion(
//                    center: assetCoord,
//                    span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
//                )
//                zoomTrigger += 1
//            }
//        } label: {
//            Image(systemName: "location.fill")
//                .font(.body.weight(.semibold))
//                .foregroundStyle(.blue)
//                .frame(width: 44, height: 44)
//                .background(Color.black.opacity(0.65), in: RoundedRectangle(cornerRadius: 12))
//        }
//    }
//
//    private var transportToggle: some View {
//        VStack(spacing: 0) {
//            Button {
//                UIImpactFeedbackGenerator(style: .light).impactOccurred()
//                transportType = 0
//                calculateRoute()
//            } label: {
//                Image(systemName: "figure.walk")
//                    .font(.body)
//                    .foregroundStyle(transportType == 0 ? .blue : .white)
//                    .frame(width: 44, height: 44)
//            }
//            Divider().frame(width: 34)
//            Button {
//                UIImpactFeedbackGenerator(style: .light).impactOccurred()
//                transportType = 1
//                calculateRoute()
//            } label: {
//                Image(systemName: "car.fill")
//                    .font(.body)
//                    .foregroundStyle(transportType == 1 ? .blue : .white)
//                    .frame(width: 44, height: 44)
//            }
//        }
//        .background(Color.black.opacity(0.65), in: RoundedRectangle(cornerRadius: 12))
//    }
//
//    // MARK: - Bottom Panel
//    private var bottomPanel: some View {
//        VStack(spacing: 0) {
//            // Distance + ETA bar
//            if let techLoc = techLocation {
//                HStack(spacing: 20) {
//                    HStack(spacing: 6) {
//                        Image(systemName: "location.fill").foregroundStyle(.blue).font(.caption)
//                        Text(formatDistance(distanceToAsset)).font(.subheadline.weight(.semibold))
//                        Text("away").font(.caption).foregroundStyle(.secondary)
//                    }
//                    if let route = route {
//                        HStack(spacing: 6) {
//                            Image(systemName: "clock").foregroundStyle(.orange).font(.caption)
//                            Text("\(Int(route.expectedTravelTime / 60)) min").font(.subheadline.weight(.semibold))
//                            Text("ETA").font(.caption).foregroundStyle(.secondary)
//                        }
//                    }
//                    Spacer()
//                    // Route refresh
//                    Button {
//                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
//                        calculateRoute()
//                    } label: {
//                        Image(systemName: isLoadingRoute ? "arrow.clockwise" : "arrow.clockwise")
//                            .font(.caption.weight(.semibold))
//                            .foregroundStyle(.secondary)
//                    }
//                    .disabled(isLoadingRoute)
//                }
//                .padding(.horizontal, 20)
//                .padding(.vertical, 12)
//                .background(Color(.systemBackground).opacity(0.95))
//                Divider()
//            }
//
//            // Action buttons based on current status
//            actionButtonsPanel
//                .padding(.horizontal, 16)
//                .padding(.vertical, 14)
//                .padding(.bottom, max(safeBottomInset(), 12))
//                .background(Color(.systemBackground).opacity(0.97))
//        }
//        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
//        .shadow(color: .black.opacity(0.15), radius: 20, y: -8)
//        .padding(.horizontal, 8)
//        .padding(.bottom, 4)
//    }
//
//    @ViewBuilder
//    private var actionButtonsPanel: some View {
//        let status = liveOrder.status
//        switch status {
//        case .ASSIGNED:
//            mapActionButton(
//                "Begin Work",
//                icon: "play.fill",
//                color: .blue,
//                subtitle: isInsideBoundary || boundaryCoords.isEmpty ? "Tap to start" : "Must be in boundary"
//            ) {
//                guard checkBoundaryForAction() else { return }
//                showBeginConfirm = true
//            }
//
//        case .IN_PROGRESS:
//            HStack(spacing: 10) {
//                mapActionButton("Hold", icon: "pause.fill", color: .purple, subtitle: "Pause work", compact: true) {
//                    guard checkBoundaryForAction() else { return }
//                    showHoldSheet = true
//                }
//                mapActionButton("Finish", icon: "checkmark.circle.fill", color: .green, subtitle: "Complete order", compact: true) {
//                    guard checkBoundaryForAction() else { return }
//                    showCompleteConfirm = true
//                }
//            }
//
//        case .ON_HOLD:
//            mapActionButton(
//                "Resume Work",
//                icon: "play.fill",
//                color: .blue,
//                subtitle: isInsideBoundary || boundaryCoords.isEmpty ? "Continue where you left off" : "Must be in boundary"
//            ) {
//                guard checkBoundaryForAction() else { return }
//                Task { await vm.resumeWork(order: liveOrder) }
//            }
//
//        case .COMPLETED:
//            HStack(spacing: 8) {
//                Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
//                Text("Work order completed").font(.subheadline.weight(.medium)).foregroundStyle(.secondary)
//            }
//            .frame(maxWidth: .infinity)
//            .padding(.vertical, 12)
//
//        case .CANCELLED:
//            HStack(spacing: 8) {
//                Image(systemName: "xmark.circle.fill").foregroundStyle(.red)
//                Text("Work order cancelled").font(.subheadline.weight(.medium)).foregroundStyle(.secondary)
//            }
//            .frame(maxWidth: .infinity)
//            .padding(.vertical, 12)
//        }
//    }
//
//    private func mapActionButton(
//        _ title: String,
//        icon: String,
//        color: Color,
//        subtitle: String,
//        compact: Bool = false,
//        action: @escaping () -> Void
//    ) -> some View {
//        Button {
//            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
//            action()
//        } label: {
//            HStack(spacing: 10) {
//                Image(systemName: icon)
//                    .font(compact ? .subheadline : .body)
//                    .frame(width: compact ? 20 : 24)
//                VStack(alignment: .leading, spacing: 1) {
//                    Text(title).font(.subheadline.weight(.bold))
//                    Text(subtitle).font(.caption).opacity(0.85)
//                }
//                if !compact { Spacer() }
//            }
//            .foregroundStyle(.white)
//            .frame(maxWidth: .infinity)
//            .padding(.vertical, compact ? 12 : 16)
//            .padding(.horizontal, 16)
//            .background(color, in: RoundedRectangle(cornerRadius: 14))
//        }
//        .buttonStyle(.plain)
//    }
//
//    // MARK: - Hold Sheet
//    private var holdSheet: some View {
//        NavigationStack {
//            VStack(spacing: 20) {
//                VStack(alignment: .leading, spacing: 8) {
//                    Text("Reason for hold").font(.subheadline.weight(.medium))
//                    TextField("Describe why work is being paused…", text: $holdNote, axis: .vertical)
//                        .lineLimit(3...6)
//                        .padding(12)
//                        .background(Color(.tertiarySystemFill), in: RoundedRectangle(cornerRadius: 10))
//                }
//                .padding(.horizontal)
//
//                Button {
//                    guard let orderId = liveOrder.id else { return }
//                    Task {
//                        await vm.holdWork(orderId: orderId, note: holdNote)
//                        holdNote = ""
//                        showHoldSheet = false
//                    }
//                } label: {
//                    Text("Put On Hold")
//                        .font(.headline)
//                        .frame(maxWidth: .infinity)
//                        .padding(.vertical, 16)
//                        .background(holdNote.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? Color(.systemGray4) : Color.purple, in: RoundedRectangle(cornerRadius: 14))
//                        .foregroundStyle(holdNote.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? Color(.systemGray) : .white)
//                }
//                .buttonStyle(.plain)
//                .disabled(holdNote.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
//                .padding(.horizontal)
//
//                Spacer()
//            }
//            .padding(.top, 20)
//            .navigationTitle("Hold Work Order")
//            .navigationBarTitleDisplayMode(.inline)
//            .toolbar {
//                ToolbarItem(placement: .cancellationAction) {
//                    Button("Cancel") { showHoldSheet = false }
//                }
//            }
//        }
//        .presentationDetents([.medium])
//    }
//
//    // MARK: - Actions
//    private func performBeginWork() async {
//        guard let loc = techLocation else {
//            boundaryError = "Unable to get your current location. Please enable GPS."
//            showBoundaryError = true
//            return
//        }
//
//        let success = await vm.beginWork(order: liveOrder, currentLocation: loc)
//        if !success {
//            // The vm already set the error message
//        }
//    }
//
//    private func performCompleteWork() async {
//        guard let loc = techLocation else {
//            boundaryError = "Unable to get your current location."
//            showBoundaryError = true
//            return
//        }
//
//        if !boundaryCoords.isEmpty {
//            let inside = GeofenceHelper.isPointInside(loc, polygon: boundaryCoords)
//            if !inside {
//                await sendBoundaryViolationNotification()
//                boundaryError = "You must be within the asset boundary to complete the work order."
//                showBoundaryError = true
//                return
//            }
//        }
//
//        await vm.completeWorkOrder(liveOrder)
//    }
//
//    private func checkBoundaryForAction() -> Bool {
//        guard !boundaryCoords.isEmpty else { return true } // No boundary = no restriction
//        guard let loc = techLocation else {
//            boundaryError = "Unable to determine your location. Please enable GPS."
//            showBoundaryError = true
//            return false
//        }
//        let inside = GeofenceHelper.isPointInside(loc, polygon: boundaryCoords)
//        if !inside {
//            let dist = Int(distanceToAsset)
//            boundaryError = "You are approximately \(dist < 1000 ? "\(dist)m" : String(format: "%.1fkm", Double(dist)/1000)) from the asset boundary. Please move inside the boundary to perform this action."
//            showBoundaryError = true
//            return false
//        }
//        return true
//    }
//
//    private func sendBoundaryViolationNotification() async {
//        let notif = AppNotification(
//            userId: liveOrder.supervisorId,
//            title: "Boundary Violation",
//            message: "\(liveOrder.technicianName) attempted action on \(liveOrder.orderNumber) outside asset boundary",
//            type: "BOUNDARY_VIOLATION",
//            relatedId: liveOrder.id,
//            isRead: false
//        )
//        try? await FirestoreService.shared.createNotification(notif)
//    }
//
//    // MARK: - Location & Route
//    private func startLocationUpdates() {
//        LocationManagerService.shared.startUpdating()
//        if let loc = LocationManagerService.shared.currentLocation {
//            lastKnownLocation = loc
//            updateDistanceAndBoundary(loc)
//        }
//    }
//
//    private func updateDistanceAndBoundary(_ loc: CLLocationCoordinate2D) {
//        distanceToAsset = LocationManagerService.distance(from: loc, to: assetCoord)
//        if !boundaryCoords.isEmpty {
//            isInsideBoundary = GeofenceHelper.isPointInside(loc, polygon: boundaryCoords)
//        }
//    }
//
//    private func loadBoundary() async {
//        if let asset = try? await FirestoreService.shared.getAsset(id: order.assetId),
//           let coords = asset.polygonCoordinates, !coords.isEmpty {
//            boundaryCoords = coords
//            if let loc = techLocation {
//                isInsideBoundary = GeofenceHelper.isPointInside(loc, polygon: boundaryCoords)
//            }
//        }
//    }
//
//    private func calculateRoute() {
//        guard let techLoc = techLocation else { return }
//        isLoadingRoute = true
//
//        let request = MKDirections.Request()
//        request.source = MKMapItem(placemark: MKPlacemark(coordinate: techLoc))
//        request.destination = MKMapItem(placemark: MKPlacemark(coordinate: assetCoord))
//        request.transportType = transportType == 0 ? .walking : .automobile
//        request.requestsAlternateRoutes = false
//
//        MKDirections(request: request).calculate { response, error in
//            DispatchQueue.main.async {
//                self.isLoadingRoute = false
//                if let route = response?.routes.first {
//                    self.route = route
//                    let rect = route.polyline.boundingMapRect
//                    if !rect.isNull && rect.size.width > 0 {
//                        self.region = MKCoordinateRegion(rect.insetBy(dx: -rect.width * 0.25, dy: -rect.height * 0.25))
//                        self.zoomTrigger += 1
//                    }
//                }
//            }
//        }
//    }
//
//    private func formatDistance(_ meters: Double) -> String {
//        if meters < 1000 {
//            return "\(Int(meters))m"
//        } else {
//            return String(format: "%.1f km", meters / 1000)
//        }
//    }
//
//    private func safeBottomInset() -> CGFloat {
//        guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
//              let window = scene.windows.first else { return 0 }
//        return window.safeAreaInsets.bottom
//    }
//}
//
//// MARK: - Tech Map UIViewRepresentable
//struct TechMapViewRepresentable: UIViewRepresentable {
//    @Binding var region: MKCoordinateRegion
//    var zoomTrigger: Int
//    let assetCoordinate: CLLocationCoordinate2D
//    let assetName: String
//    let route: MKRoute?
//    let boundaryCoords: [CLLocationCoordinate2D]
//    let technicianLocation: CLLocationCoordinate2D?
//
//    func makeUIView(context: Context) -> MKMapView {
//        let map = MKMapView()
//        map.delegate = context.coordinator
//        map.showsUserLocation = true
//        map.mapType = .mutedStandard
//        map.isRotateEnabled = true
//        map.isPitchEnabled = false
//        map.showsCompass = false
//        map.showsScale = true
//        map.pointOfInterestFilter = .excludingAll
//        map.setRegion(region, animated: false)
//        context.coordinator.mapView = map
//        return map
//    }
//
//    func updateUIView(_ map: MKMapView, context: Context) {
//        let coord = context.coordinator
//        if coord.lastZoomTrigger != zoomTrigger {
//            coord.lastZoomTrigger = zoomTrigger
//            map.setRegion(region, animated: true)
//        }
//
//        map.removeOverlays(map.overlays)
//        let existing = map.annotations.filter { !($0 is MKUserLocation) }
//        map.removeAnnotations(existing)
//
//        // Asset pin
//        let assetPin = AssetPinAnnotation()
//        assetPin.coordinate = assetCoordinate
//        assetPin.title = assetName
//        map.addAnnotation(assetPin)
//
//        // Boundary polygon
//        if boundaryCoords.count >= 3 {
//            map.addOverlay(MKPolygon(coordinates: boundaryCoords, count: boundaryCoords.count), level: .aboveRoads)
//        }
//
//        // Route polyline
//        if let route = route {
//            map.addOverlay(route.polyline, level: .aboveRoads)
//        }
//    }
//
//    func makeCoordinator() -> Coordinator { Coordinator(self) }
//
//    class Coordinator: NSObject, MKMapViewDelegate {
//        var parent: TechMapViewRepresentable
//        var lastZoomTrigger: Int = 0
//        weak var mapView: MKMapView?
//
//        init(_ parent: TechMapViewRepresentable) { self.parent = parent }
//
//        func mapView(_ map: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
//            if let polygon = overlay as? MKPolygon {
//                let r = MKPolygonRenderer(polygon: polygon)
//                r.fillColor = UIColor.systemBlue.withAlphaComponent(0.12)
//                r.strokeColor = UIColor.systemBlue
//                r.lineWidth = 2.5
//                r.lineDashPattern = [6, 3]
//                return r
//            }
//            if let polyline = overlay as? MKPolyline {
//                let r = MKPolylineRenderer(polyline: polyline)
//                r.strokeColor = UIColor.systemBlue
//                r.lineWidth = 5
//                r.lineJoin = .round
//                r.lineCap = .round
//                return r
//            }
//            return MKOverlayRenderer(overlay: overlay)
//        }
//
//        func mapView(_ map: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
//            if annotation is MKUserLocation { return nil }
//            if annotation is AssetPinAnnotation {
//                let id = "AssetPin"
//                let v = (map.dequeueReusableAnnotationView(withIdentifier: id) as? MKMarkerAnnotationView)
//                    ?? MKMarkerAnnotationView(annotation: annotation, reuseIdentifier: id)
//                v.annotation = annotation
//                v.markerTintColor = .systemRed
//                v.glyphImage = UIImage(systemName: "mappin.circle.fill")
//                v.displayPriority = .required
//                v.titleVisibility = .visible
//                v.canShowCallout = true
//                return v
//            }
//            return nil
//        }
//
//        func mapView(_ map: MKMapView, regionDidChangeAnimated animated: Bool) {
//            DispatchQueue.main.async { self.parent.region = map.region }
//        }
//    }
//}
//
//// MARK: - Tech Loading Overlay (scoped to this file — avoids conflict with SharedComponents)
//private struct TechLoadingOverlay: View {
//    var body: some View {
//        ZStack {
//            Color.black.opacity(0.25).ignoresSafeArea()
//            ProgressView()
//                .tint(.white)
//                .scaleEffect(1.2)
//                .padding(20)
//                .background(Color.black.opacity(0.6), in: RoundedRectangle(cornerRadius: 12))
//        }
//    }
//}


import SwiftUI
import MapKit
import CoreLocation
import FirebaseFirestore
import PencilKit

// MARK: - Tech Work Order List
struct TechWorkOrderListView: View {
    @ObservedObject var vm: TechnicianViewModel
    @State private var selectedStatus: OrderStatus? = nil
    @State private var animateList = false

    private var filteredOrders: [WorkOrder] {
        guard let status = selectedStatus else { return vm.workOrders }
        return vm.workOrders.filter { $0.status == status }
    }

    var body: some View {
        Group {
            VStack(spacing: 0) {
                filterScrollView
                if filteredOrders.isEmpty && !vm.isLoading {
                    Spacer()
                    EmptyStateView(icon: "clipboard", title: "No Work Orders", subtitle: "No orders match the selected filter")
                    Spacer()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 10) {
                            ForEach(Array(filteredOrders.enumerated()), id: \.element.id) { index, order in
                                NavigationLink { TechWorkOrderDetailView(vm: vm, order: order) } label: {
                                    TechWorkOrderRow(order: order)
                                }
                                .buttonStyle(.plain).padding(.horizontal, 16)
                                .offset(y: animateList ? 0 : 20).opacity(animateList ? 1 : 0)
                                .animation(.spring(response: 0.4, dampingFraction: 0.8).delay(Double(index) * 0.04), value: animateList)
                            }
                        }
                        .padding(.vertical, 12)
                    }
                }
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Work Orders")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await vm.loadWorkOrders()
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8).delay(0.1)) { animateList = true }
        }
        .refreshable { await vm.loadWorkOrders() }
        .overlay { if vm.isLoading { TechLoadingOverlay() } }
    }

    private var filterScrollView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                WOFilterChip(title: "All", isSelected: selectedStatus == nil) {
                    withAnimation { selectedStatus = nil }
                }
                ForEach([OrderStatus.ASSIGNED, .IN_PROGRESS, .ON_HOLD, .COMPLETED], id: \.self) { status in
                    WOFilterChip(
                        title: status.rawValue.replacingOccurrences(of: "_", with: " ").capitalized,
                        isSelected: selectedStatus == status
                    ) {
                        withAnimation { selectedStatus = status }
                    }
                }
            }
            .padding(.horizontal, 16).padding(.vertical, 10)
        }
    }
}

struct TechWorkOrderRow: View {
    let order: WorkOrder

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(order.orderNumber).font(.headline)
                    Text(order.assetName).font(.caption).foregroundStyle(.secondary).lineLimit(1)
                }
                Spacer()
                StatusPill(order.status)
            }
            if !order.description.isEmpty {
                Text(order.description).font(.caption).foregroundStyle(.secondary).lineLimit(2)
            }
            HStack {
                if let created = order.createdAt {
                    Label(created.dateValue().formatted(date: .abbreviated, time: .shortened), systemImage: "calendar")
                        .font(.caption2).foregroundStyle(.tertiary)
                }
                Spacer()
                if order.status == .IN_PROGRESS, !order.taskCompletions.isEmpty {
                    let done = order.taskCompletions.filter { $0.completed }.count
                    let total = order.taskCompletions.count
                    HStack(spacing: 4) {
                        ProgressView(value: Double(done), total: Double(total)).frame(width: 40).tint(done == total ? .green : .orange)
                        Text("\(done)/\(total)").font(.caption2).foregroundStyle(.secondary)
                    }
                }
                Image(systemName: "chevron.right").font(.caption.weight(.semibold)).foregroundStyle(.tertiary)
            }
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
    }
}

private struct StatusPill: View {
    let status: OrderStatus
    init(_ status: OrderStatus) { self.status = status }
    var body: some View {
        Text(status.rawValue.replacingOccurrences(of: "_", with: " "))
            .font(.caption2.weight(.bold)).textCase(.uppercase)
            .padding(.horizontal, 8).padding(.vertical, 4)
            .background(Color.statusColor(status).opacity(0.12), in: Capsule())
            .foregroundStyle(Color.statusColor(status))
    }
}

struct WOFilterChip: View {
    let title: String; let isSelected: Bool; let action: () -> Void
    var body: some View {
        Button(action: action) {
            Text(title).font(.caption.weight(.semibold))
                .padding(.horizontal, 14).padding(.vertical, 8)
                .background(isSelected ? Color.blue : Color(.tertiarySystemFill), in: Capsule())
                .foregroundStyle(isSelected ? .white : .primary)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Tech Work Order Detail
struct TechWorkOrderDetailView: View {
    @ObservedObject var vm: TechnicianViewModel
    let order: WorkOrder

    @State private var currentOrder: WorkOrder
    @State private var showNavigationMap = false
    @State private var showBeforeCamera = false
    @State private var showAfterCamera = false
    @State private var showSignature = false
    @State private var showSparePartsRequest = false
    @State private var showCompleteConfirm = false
    @State private var pickedImage: UIImage?

    init(vm: TechnicianViewModel, order: WorkOrder) {
        self.vm = vm; self.order = order
        _currentOrder = State(initialValue: order)
    }

    private var liveOrder: WorkOrder {
        vm.workOrders.first(where: { $0.id == order.id }) ?? currentOrder
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                statusBanner.padding(.horizontal, 16)
                orderInfoCard.padding(.horizontal, 16)
                if !liveOrder.taskCompletions.isEmpty {
                    taskChecklistCard.padding(.horizontal, 16)
                }
                imagesSection.padding(.horizontal, 16)
                signatureSection.padding(.horizontal, 16)
                if liveOrder.status == .IN_PROGRESS {
                    sparePartsButton.padding(.horizontal, 16)
                }
                if liveOrder.status != .COMPLETED && liveOrder.status != .CANCELLED {
                    navigateButton.padding(.horizontal, 16).padding(.bottom, 32)
                }
            }
            .padding(.top, 12)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(liveOrder.orderNumber)
        .navigationBarTitleDisplayMode(.inline)
        .alert("Error",   isPresented: $vm.showError)   { Button("OK") {} } message: { Text(vm.errorMessage  ?? "") }
        .alert("Success", isPresented: $vm.showSuccess) { Button("OK") {} } message: { Text(vm.successMessage ?? "") }
        .confirmationDialog("Complete Work Order?", isPresented: $showCompleteConfirm, titleVisibility: .visible) {
            Button("Complete") { Task { await vm.completeWorkOrder(liveOrder) } }
            Button("Cancel", role: .cancel) {}
        } message: { Text("This will mark the work order as completed.") }
        .fullScreenCover(isPresented: $showNavigationMap) { TechMapView(vm: vm, order: liveOrder) }
        .sheet(isPresented: $showBeforeCamera) {
            ImagePicker(image: $pickedImage) { img in
                Task { await vm.captureBeforeImage(orderId: liveOrder.id ?? "", image: img) }
            }
        }
        .sheet(isPresented: $showAfterCamera) {
            ImagePicker(image: $pickedImage) { img in
                Task { await vm.addAfterImage(orderId: liveOrder.id ?? "", image: img, existingUrls: liveOrder.afterImageUrls) }
            }
        }
        .sheet(isPresented: $showSignature) {
            FixedSignatureCaptureView { image, clientName, notes in
                Task { await vm.saveSignature(orderId: liveOrder.id ?? "", signatureImage: image, clientName: clientName, notes: notes) }
            }
        }
        .sheet(isPresented: $showSparePartsRequest) {
            SparePartRequestFormView(vm: vm, order: liveOrder)
        }
        .overlay { if vm.isLoading { TechLoadingOverlay() } }
        .onReceive(vm.$workOrders) { orders in
            if let updated = orders.first(where: { $0.id == order.id }) { currentOrder = updated }
        }
    }

    // MARK: Status Banner
    private var statusBanner: some View {
        HStack(spacing: 12) {
            Image(systemName: statusIcon(liveOrder.status)).font(.title3).foregroundStyle(Color.statusColor(liveOrder.status))
            VStack(alignment: .leading, spacing: 2) {
                Text(statusTitle(liveOrder.status)).font(.subheadline.weight(.semibold)).foregroundStyle(Color.statusColor(liveOrder.status))
                Text(statusSubtitle(liveOrder.status)).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            StatusPill(liveOrder.status)
        }
        .padding(14)
        .background(Color.statusColor(liveOrder.status).opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.statusColor(liveOrder.status).opacity(0.2), lineWidth: 1))
    }

    private func statusIcon(_ s: OrderStatus) -> String {
        switch s { case .ASSIGNED: return "clipboard"; case .IN_PROGRESS: return "wrench.and.screwdriver.fill"
            case .ON_HOLD: return "pause.circle.fill"; case .COMPLETED: return "checkmark.circle.fill"; case .CANCELLED: return "xmark.circle.fill" }
    }
    private func statusTitle(_ s: OrderStatus) -> String {
        switch s { case .ASSIGNED: return "Awaiting Start"; case .IN_PROGRESS: return "Work In Progress"
            case .ON_HOLD: return "On Hold"; case .COMPLETED: return "Completed"; case .CANCELLED: return "Cancelled" }
    }
    private func statusSubtitle(_ s: OrderStatus) -> String {
        switch s { case .ASSIGNED: return "Navigate to asset & begin work"; case .IN_PROGRESS: return "Complete checklist & capture photos"
            case .ON_HOLD: return liveOrder.holdNote ?? "Work paused"; case .COMPLETED: return "Work order finished"; case .CANCELLED: return "Order was cancelled" }
    }

    // MARK: Order Info Card
    private var orderInfoCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Order Details").font(.headline)
                Spacer()
                Text(liveOrder.orderNumber).font(.caption.monospaced()).foregroundStyle(.secondary)
            }
            Divider()
            infoRow("Asset",    liveOrder.assetName,          icon: "mappin.circle.fill", color: .red)
            infoRow("Tag",      liveOrder.assetTag,           icon: "tag.fill",           color: .orange)
            infoRow("Priority", liveOrder.priority.rawValue,  icon: "exclamationmark.circle", color: .secondary)
            if !liveOrder.description.isEmpty { Divider(); Text(liveOrder.description).font(.subheadline).foregroundStyle(.secondary) }
            if let c = liveOrder.createdAt  { Divider(); infoRow("Created",   c.dateValue().formatted(date: .abbreviated, time: .shortened),   icon: "calendar",        color: .blue) }
            if let s = liveOrder.startedAt  {            infoRow("Started",   s.formatted(date: .abbreviated, time: .shortened),               icon: "play.circle",     color: .green) }
            if let e = liveOrder.completedAt {           infoRow("Completed", e.formatted(date: .abbreviated, time: .shortened),               icon: "checkmark.circle",color: .green) }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    // MARK: Checklist
    private var taskChecklistCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Checklist").font(.headline)
                Spacer()
                let done = liveOrder.taskCompletions.filter { $0.completed }.count
                let total = liveOrder.taskCompletions.count
                HStack(spacing: 6) {
                    ProgressView(value: Double(done), total: Double(total)).frame(width: 60).tint(done == total ? .green : .orange)
                    Text("\(done)/\(total)").font(.caption.weight(.bold)).foregroundStyle(done == total ? .green : .orange)
                }
            }
            if !liveOrder.checklistName.isEmpty {
                Text(liveOrder.checklistName).font(.caption).foregroundStyle(.secondary)
            }
            Divider()
            let isEditable = liveOrder.status == .IN_PROGRESS
            ForEach(liveOrder.taskCompletions, id: \.id) { task in
                TaskRow(task: task, isEditable: isEditable) {
                    Task { await vm.toggleTaskCompletion(order: liveOrder, taskId: task.id) }
                }
                if task.id != liveOrder.taskCompletions.last?.id {
                    Divider().padding(.leading, 36)
                }
            }
            if !isEditable && liveOrder.status == .ASSIGNED {
                HStack(spacing: 6) {
                    Image(systemName: "info.circle").font(.caption).foregroundStyle(.blue)
                    Text("Begin work to enable checklist").font(.caption).foregroundStyle(.secondary)
                }
                .padding(.top, 4)
            }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    // MARK: Images
    private var imagesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Photos").font(.headline)
            if let beforeUrl = liveOrder.beforeImageUrl {
                VStack(alignment: .leading, spacing: 6) {
                    Label("Before", systemImage: "camera").font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                    RemoteImage(url: beforeUrl).frame(height: 150).frame(maxWidth: .infinity)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.green.opacity(0.3), lineWidth: 1))
                }
            }
            if !liveOrder.afterImageUrls.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    Label("After (\(liveOrder.afterImageUrls.count))", systemImage: "camera.fill")
                        .font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(liveOrder.afterImageUrls, id: \.self) { url in
                                RemoteImage(url: url).frame(width: 120, height: 120).clipShape(RoundedRectangle(cornerRadius: 10))
                            }
                        }
                    }
                }
            }
            if liveOrder.status == .IN_PROGRESS {
                HStack(spacing: 10) {
                    if liveOrder.beforeImageUrl == nil {
                        Button { showBeforeCamera = true } label: {
                            Label("Before Photo", systemImage: "camera").font(.caption.weight(.semibold))
                                .frame(maxWidth: .infinity).padding(.vertical, 12)
                                .background(Color.blue.opacity(0.1), in: RoundedRectangle(cornerRadius: 10))
                                .foregroundStyle(.blue)
                        }
                        .buttonStyle(.plain)
                    }
                    Button { showAfterCamera = true } label: {
                        Label("After Photo", systemImage: "camera.fill").font(.caption.weight(.semibold))
                            .frame(maxWidth: .infinity).padding(.vertical, 12)
                            .background(Color.green.opacity(0.1), in: RoundedRectangle(cornerRadius: 10))
                            .foregroundStyle(.green)
                    }
                    .buttonStyle(.plain)
                }
            } else if liveOrder.beforeImageUrl == nil && liveOrder.afterImageUrls.isEmpty {
                HStack(spacing: 6) {
                    Image(systemName: "photo.on.rectangle").foregroundStyle(.tertiary)
                    Text("No photos captured").font(.caption).foregroundStyle(.tertiary)
                }
            }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    // MARK: Signature
    private var signatureSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Client Signature").font(.headline)
            if let sigUrl = liveOrder.signatureImageUrl {
                RemoteImage(url: sigUrl).frame(height: 100).frame(maxWidth: .infinity)
                    .background(Color.white).clipShape(RoundedRectangle(cornerRadius: 10))
                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.green.opacity(0.4), lineWidth: 1))
                if let name = liveOrder.clientName {
                    Label("Signed by \(name)", systemImage: "checkmark.seal.fill")
                        .font(.caption.weight(.medium)).foregroundStyle(.green)
                }
                if let sigNotes = liveOrder.signatureNotes, !sigNotes.isEmpty {
                    Text(sigNotes).font(.caption).foregroundStyle(.secondary)
                }
            } else if liveOrder.status == .IN_PROGRESS {
                Button { showSignature = true } label: {
                    Label("Capture Signature", systemImage: "signature").font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity).padding(.vertical, 14)
                        .background(Color.purple.opacity(0.1), in: RoundedRectangle(cornerRadius: 12))
                        .foregroundStyle(.purple)
                }
                .buttonStyle(.plain)
            } else {
                HStack(spacing: 6) {
                    Image(systemName: "signature").foregroundStyle(.tertiary)
                    Text("No signature captured").font(.caption).foregroundStyle(.tertiary)
                }
            }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    // MARK: Spare Parts Button
    private var sparePartsButton: some View {
        Button { showSparePartsRequest = true } label: {
            HStack(spacing: 10) {
                Image(systemName: "shippingbox.fill").foregroundStyle(.orange)
                Text("Request Spare Parts").font(.subheadline.weight(.semibold)).foregroundStyle(.primary)
                Spacer()
                Image(systemName: "chevron.right").font(.caption).foregroundStyle(.tertiary)
            }
            .padding(16)
            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }

    // MARK: Navigate Button
    private var navigateButton: some View {
        Button { showNavigationMap = true } label: {
            HStack(spacing: 12) {
                ZStack {
                    Circle().fill(Color.blue.opacity(0.15)).frame(width: 44, height: 44)
                    Image(systemName: mapButtonIcon(liveOrder.status)).font(.title3).foregroundStyle(.blue)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(mapButtonTitle(liveOrder.status)).font(.subheadline.weight(.semibold))
                    Text("Tap to open navigation map").font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: "chevron.right").foregroundStyle(.tertiary)
            }
            .padding(16)
            .background(Color.blue.opacity(0.06), in: RoundedRectangle(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.blue.opacity(0.2), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private func mapButtonIcon(_ s: OrderStatus) -> String {
        switch s { case .ASSIGNED: return "map.fill"; case .IN_PROGRESS: return "pause.circle"; case .ON_HOLD: return "play.circle"; default: return "map.fill" }
    }
    private func mapButtonTitle(_ s: OrderStatus) -> String {
        switch s { case .ASSIGNED: return "Navigate & Begin Work"; case .IN_PROGRESS: return "Navigate & Manage Work"; case .ON_HOLD: return "Navigate & Resume Work"; default: return "Open Map" }
    }

    private func infoRow(_ label: String, _ value: String, icon: String, color: Color) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon).font(.caption).foregroundStyle(color).frame(width: 20)
            Text(label).font(.caption.weight(.medium)).foregroundStyle(.secondary)
            Spacer()
            Text(value).font(.subheadline).lineLimit(1)
        }
    }
}

// MARK: - Task Row
private struct TaskRow: View {
    let task: TaskCompletion; let isEditable: Bool; let onToggle: () -> Void
    @State private var isAnimating = false

    var body: some View {
        HStack(spacing: 12) {
            Button {
                guard isEditable else { return }
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) { isAnimating = true }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { isAnimating = false; onToggle() }
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
            } label: {
                ZStack {
                    Circle().stroke(task.completed ? Color.green : Color(.systemGray4), lineWidth: 2).frame(width: 26, height: 26)
                    if task.completed {
                        Circle().fill(Color.green).frame(width: 20, height: 20)
                        Image(systemName: "checkmark").font(.system(size: 11, weight: .bold)).foregroundStyle(.white)
                    }
                }
                .scaleEffect(isAnimating ? 0.85 : 1.0)
            }
            .buttonStyle(.plain).disabled(!isEditable)

            VStack(alignment: .leading, spacing: 2) {
                Text(task.title).font(.subheadline)
                    .strikethrough(task.completed, color: .secondary)
                    .foregroundStyle(task.completed ? .secondary : .primary)
                if let completedAt = task.completedAt {
                    Text(completedAt.formatted(date: .omitted, time: .shortened)).font(.caption2).foregroundStyle(.tertiary)
                }
            }
            Spacer()
        }
        .padding(.vertical, 4).contentShape(Rectangle())
        .onTapGesture {
            guard isEditable else { return }
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) { isAnimating = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { isAnimating = false; onToggle() }
        }
    }
}

// MARK: - Tech Map View
struct TechMapView: View {
    @ObservedObject var vm: TechnicianViewModel
    let order: WorkOrder
    @Environment(\.dismiss) private var dismiss
    @StateObject private var locationManager = LocationManagerService.shared

    @State private var region: MKCoordinateRegion
    @State private var route: MKRoute?
    @State private var boundaryCoords: [CLLocationCoordinate2D] = []
    @State private var isInsideBoundary = false
    @State private var distanceToAsset: Double = 0
    @State private var isLoadingRoute = false
    @State private var zoomTrigger: Int = 0
    @State private var transportType: Int = 1
    @State private var showHoldSheet = false
    @State private var holdNote = ""
    @State private var showBeginConfirm = false
    @State private var showCompleteConfirm = false
    @State private var boundaryError: String?
    @State private var showBoundaryError = false
    @State private var lastKnownLocation: CLLocationCoordinate2D?

    private var assetCoord: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: order.assetLatitude, longitude: order.assetLongitude)
    }
    private var liveOrder: WorkOrder { vm.workOrders.first(where: { $0.id == order.id }) ?? order }
    private var techLocation: CLLocationCoordinate2D? { locationManager.currentLocation ?? lastKnownLocation }

    init(vm: TechnicianViewModel, order: WorkOrder) {
        self.vm = vm; self.order = order
        _region = State(initialValue: MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: order.assetLatitude, longitude: order.assetLongitude),
            span: MKCoordinateSpan(latitudeDelta: 0.02, longitudeDelta: 0.02)
        ))
    }

    var body: some View {
        ZStack {
            TechMapViewRepresentable(region: $region, zoomTrigger: zoomTrigger, assetCoordinate: assetCoord, assetName: order.assetName, route: route, boundaryCoords: boundaryCoords, technicianLocation: techLocation)
                .ignoresSafeArea()
            VStack(spacing: 0) { topBar; Spacer() }
            VStack {
                Spacer().frame(height: 130)
                HStack {
                    Spacer()
                    VStack(spacing: 10) { zoomControls; recenterButton; transportToggle }.padding(.trailing, 14)
                }
                Spacer()
            }
            VStack(spacing: 0) { Spacer(); bottomPanel }
        }
        .overlay { if vm.isLoading { TechLoadingOverlay() } }
        .alert("Boundary Violation", isPresented: $showBoundaryError) { Button("OK") {} } message: { Text(boundaryError ?? "") }
        .sheet(isPresented: $showHoldSheet) { holdSheet }
        .confirmationDialog("Begin Work?", isPresented: $showBeginConfirm, titleVisibility: .visible) {
            Button("Begin Work") { Task { await performBeginWork() } }
            Button("Cancel", role: .cancel) {}
        } message: { Text("This will mark the work order as In Progress.") }
        .confirmationDialog("Complete Work Order?", isPresented: $showCompleteConfirm, titleVisibility: .visible) {
            Button("Complete Work Order") { Task { await performCompleteWork() } }
            Button("Cancel", role: .cancel) {}
        } message: { Text("This will mark the work order as completed.") }
        .task { await loadBoundary(); calculateRoute(); startLocationUpdates() }
        .onReceive(locationManager.$currentLocation) { loc in
            guard let loc = loc else { return }
            lastKnownLocation = loc; updateDistanceAndBoundary(loc)
        }
    }

    private var topBar: some View {
        HStack(spacing: 12) {
            Button { dismiss() } label: {
                Image(systemName: "xmark").font(.subheadline.weight(.bold)).foregroundStyle(.white)
                    .frame(width: 40, height: 40).background(Color.black.opacity(0.65), in: Circle())
            }
            Spacer()
            VStack(spacing: 2) {
                Text(order.assetName).font(.subheadline.weight(.semibold)).foregroundStyle(.white).lineLimit(1)
                Text(order.orderNumber).font(.caption2).foregroundStyle(.white.opacity(0.7))
            }
            .padding(.horizontal, 14).padding(.vertical, 8).background(Color.black.opacity(0.65), in: Capsule())
            Spacer()
            HStack(spacing: 6) {
                Circle().fill(boundaryCoords.isEmpty ? Color.gray : (isInsideBoundary ? Color.green : Color.red)).frame(width: 8, height: 8)
                Text(boundaryCoords.isEmpty ? "No boundary" : (isInsideBoundary ? "In zone" : "Out of zone"))
                    .font(.caption2.weight(.medium)).foregroundStyle(.white)
            }
            .padding(.horizontal, 10).padding(.vertical, 6).background(Color.black.opacity(0.65), in: Capsule())
        }
        .padding(.horizontal, 16).padding(.top, 56)
    }

    private var zoomControls: some View {
        VStack(spacing: 0) {
            Button { UIImpactFeedbackGenerator(style: .light).impactOccurred(); region.span.latitudeDelta = max(region.span.latitudeDelta * 0.5, 0.0001); region.span.longitudeDelta = max(region.span.longitudeDelta * 0.5, 0.0001); zoomTrigger += 1 } label: { Image(systemName: "plus").font(.body.weight(.bold)).frame(width: 44, height: 44) }
            Divider().frame(width: 34)
            Button { UIImpactFeedbackGenerator(style: .light).impactOccurred(); region.span.latitudeDelta = min(region.span.latitudeDelta * 2, 0.5); region.span.longitudeDelta = min(region.span.longitudeDelta * 2, 0.5); zoomTrigger += 1 } label: { Image(systemName: "minus").font(.body.weight(.bold)).frame(width: 44, height: 44) }
        }
        .foregroundStyle(.white).background(Color.black.opacity(0.65), in: RoundedRectangle(cornerRadius: 12))
    }

    private var recenterButton: some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            if let route = route { let rect = route.polyline.boundingMapRect; if !rect.isNull { region = MKCoordinateRegion(rect.insetBy(dx: -rect.width * 0.2, dy: -rect.height * 0.2)); zoomTrigger += 1 } }
            else { region = MKCoordinateRegion(center: assetCoord, span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)); zoomTrigger += 1 }
        } label: { Image(systemName: "location.fill").font(.body.weight(.semibold)).foregroundStyle(.blue).frame(width: 44, height: 44).background(Color.black.opacity(0.65), in: RoundedRectangle(cornerRadius: 12)) }
    }

    private var transportToggle: some View {
        VStack(spacing: 0) {
            Button { UIImpactFeedbackGenerator(style: .light).impactOccurred(); transportType = 0; calculateRoute() } label: { Image(systemName: "figure.walk").font(.body).foregroundStyle(transportType == 0 ? .blue : .white).frame(width: 44, height: 44) }
            Divider().frame(width: 34)
            Button { UIImpactFeedbackGenerator(style: .light).impactOccurred(); transportType = 1; calculateRoute() } label: { Image(systemName: "car.fill").font(.body).foregroundStyle(transportType == 1 ? .blue : .white).frame(width: 44, height: 44) }
        }
        .background(Color.black.opacity(0.65), in: RoundedRectangle(cornerRadius: 12))
    }

    private var bottomPanel: some View {
        VStack(spacing: 0) {
            if techLocation != nil {
                HStack(spacing: 20) {
                    HStack(spacing: 6) { Image(systemName: "location.fill").foregroundStyle(.blue).font(.caption); Text(formatDistance(distanceToAsset)).font(.subheadline.weight(.semibold)); Text("away").font(.caption).foregroundStyle(.secondary) }
                    if let route = route { HStack(spacing: 6) { Image(systemName: "clock").foregroundStyle(.orange).font(.caption); Text("\(Int(route.expectedTravelTime / 60)) min").font(.subheadline.weight(.semibold)); Text("ETA").font(.caption).foregroundStyle(.secondary) } }
                    Spacer()
                    Button { calculateRoute() } label: { Image(systemName: "arrow.clockwise").font(.caption.weight(.semibold)).foregroundStyle(.secondary) }.disabled(isLoadingRoute)
                }
                .padding(.horizontal, 20).padding(.vertical, 12).background(Color(.systemBackground).opacity(0.95))
                Divider()
            }
            actionButtonsPanel
                .padding(.horizontal, 16).padding(.vertical, 14)
                .padding(.bottom, max(safeBottomInset(), 12))
                .background(Color(.systemBackground).opacity(0.97))
        }
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .shadow(color: .black.opacity(0.15), radius: 20, y: -8)
        .padding(.horizontal, 8).padding(.bottom, 4)
    }

    @ViewBuilder
    private var actionButtonsPanel: some View {
        switch liveOrder.status {
        case .ASSIGNED:
            mapActionButton("Begin Work", icon: "play.fill", color: .blue, subtitle: isInsideBoundary || boundaryCoords.isEmpty ? "Tap to start" : "Must be in boundary") { guard checkBoundaryForAction() else { return }; showBeginConfirm = true }
        case .IN_PROGRESS:
            HStack(spacing: 10) {
                mapActionButton("Hold",   icon: "pause.fill",            color: .purple, subtitle: "Pause work",     compact: true) { guard checkBoundaryForAction() else { return }; showHoldSheet = true }
                mapActionButton("Finish", icon: "checkmark.circle.fill", color: .green,  subtitle: "Complete order", compact: true) { guard checkBoundaryForAction() else { return }; showCompleteConfirm = true }
            }
        case .ON_HOLD:
            mapActionButton("Resume Work", icon: "play.fill", color: .blue, subtitle: isInsideBoundary || boundaryCoords.isEmpty ? "Continue where you left off" : "Must be in boundary") { guard checkBoundaryForAction() else { return }; Task { await vm.resumeWork(order: liveOrder) } }
        case .COMPLETED:
            HStack(spacing: 8) { Image(systemName: "checkmark.circle.fill").foregroundStyle(.green); Text("Work order completed").font(.subheadline.weight(.medium)).foregroundStyle(.secondary) }.frame(maxWidth: .infinity).padding(.vertical, 12)
        case .CANCELLED:
            HStack(spacing: 8) { Image(systemName: "xmark.circle.fill").foregroundStyle(.red); Text("Work order cancelled").font(.subheadline.weight(.medium)).foregroundStyle(.secondary) }.frame(maxWidth: .infinity).padding(.vertical, 12)
        }
    }

    private func mapActionButton(_ title: String, icon: String, color: Color, subtitle: String, compact: Bool = false, action: @escaping () -> Void) -> some View {
        Button { UIImpactFeedbackGenerator(style: .medium).impactOccurred(); action() } label: {
            HStack(spacing: 10) {
                Image(systemName: icon).font(compact ? .subheadline : .body).frame(width: compact ? 20 : 24)
                VStack(alignment: .leading, spacing: 1) { Text(title).font(.subheadline.weight(.bold)); Text(subtitle).font(.caption).opacity(0.85) }
                if !compact { Spacer() }
            }
            .foregroundStyle(.white).frame(maxWidth: .infinity).padding(.vertical, compact ? 12 : 16).padding(.horizontal, 16)
            .background(color, in: RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(.plain)
    }

    private var holdSheet: some View {
        NavigationStack {
            VStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Reason for hold").font(.subheadline.weight(.medium))
                    TextField("Describe why work is being paused…", text: $holdNote, axis: .vertical).lineLimit(3...6).padding(12).background(Color(.tertiarySystemFill), in: RoundedRectangle(cornerRadius: 10))
                }
                .padding(.horizontal)
                Button {
                    guard let orderId = liveOrder.id else { return }
                    Task { await vm.holdWork(orderId: orderId, note: holdNote); holdNote = ""; showHoldSheet = false }
                } label: {
                    Text("Put On Hold").font(.headline).frame(maxWidth: .infinity).padding(.vertical, 16)
                        .background(holdNote.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? Color(.systemGray4) : Color.purple, in: RoundedRectangle(cornerRadius: 14))
                        .foregroundStyle(holdNote.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? Color(.systemGray) : .white)
                }
                .buttonStyle(.plain).disabled(holdNote.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty).padding(.horizontal)
                Spacer()
            }
            .padding(.top, 20)
            .navigationTitle("Hold Work Order").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Cancel") { showHoldSheet = false } } }
        }
        .presentationDetents([.medium])
    }

    private func performBeginWork() async {
        guard let loc = techLocation else { boundaryError = "Unable to get your current location. Please enable GPS."; showBoundaryError = true; return }
        let _ = await vm.beginWork(order: liveOrder, currentLocation: loc)
    }

    private func performCompleteWork() async {
        guard let loc = techLocation else { boundaryError = "Unable to get your current location."; showBoundaryError = true; return }
        if !boundaryCoords.isEmpty && !GeofenceHelper.isPointInside(loc, polygon: boundaryCoords) {
            await sendBoundaryViolationNotification()
            boundaryError = "You must be within the asset boundary to complete the work order."
            showBoundaryError = true; return
        }
        await vm.completeWorkOrder(liveOrder)
    }

    private func checkBoundaryForAction() -> Bool {
        guard !boundaryCoords.isEmpty else { return true }
        guard let loc = techLocation else { boundaryError = "Unable to determine your location."; showBoundaryError = true; return false }
        if !GeofenceHelper.isPointInside(loc, polygon: boundaryCoords) {
            let dist = Int(distanceToAsset)
            boundaryError = "You are approximately \(dist < 1000 ? "\(dist)m" : String(format: "%.1fkm", Double(dist)/1000)) from the asset boundary."
            showBoundaryError = true; return false
        }
        return true
    }

    private func sendBoundaryViolationNotification() async {
        let notif = AppNotification(userId: liveOrder.supervisorId, title: "Boundary Violation", message: "\(liveOrder.technicianName) attempted action on \(liveOrder.orderNumber) outside asset boundary", type: "BOUNDARY_VIOLATION", relatedId: liveOrder.id, isRead: false)
        try? await FirestoreService.shared.createNotification(notif)
    }

    private func startLocationUpdates() {
        LocationManagerService.shared.startUpdating()
        if let loc = LocationManagerService.shared.currentLocation { lastKnownLocation = loc; updateDistanceAndBoundary(loc) }
    }

    private func updateDistanceAndBoundary(_ loc: CLLocationCoordinate2D) {
        distanceToAsset = LocationManagerService.distance(from: loc, to: assetCoord)
        if !boundaryCoords.isEmpty { isInsideBoundary = GeofenceHelper.isPointInside(loc, polygon: boundaryCoords) }
    }

    private func loadBoundary() async {
        if let asset = try? await FirestoreService.shared.getAsset(id: order.assetId), let coords = asset.polygonCoordinates, !coords.isEmpty {
            boundaryCoords = coords
            if let loc = techLocation { isInsideBoundary = GeofenceHelper.isPointInside(loc, polygon: boundaryCoords) }
        }
    }

    private func calculateRoute() {
        guard let techLoc = techLocation else { return }
        isLoadingRoute = true
        let request = MKDirections.Request()
        request.source = MKMapItem(placemark: MKPlacemark(coordinate: techLoc))
        request.destination = MKMapItem(placemark: MKPlacemark(coordinate: assetCoord))
        request.transportType = transportType == 0 ? .walking : .automobile
        request.requestsAlternateRoutes = false
        MKDirections(request: request).calculate { response, _ in
            DispatchQueue.main.async {
                self.isLoadingRoute = false
                if let route = response?.routes.first {
                    self.route = route
                    let rect = route.polyline.boundingMapRect
                    if !rect.isNull && rect.size.width > 0 { self.region = MKCoordinateRegion(rect.insetBy(dx: -rect.width * 0.25, dy: -rect.height * 0.25)); self.zoomTrigger += 1 }
                }
            }
        }
    }

    private func formatDistance(_ meters: Double) -> String {
        meters < 1000 ? "\(Int(meters))m" : String(format: "%.1f km", meters / 1000)
    }

    private func safeBottomInset() -> CGFloat {
        guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene, let window = scene.windows.first else { return 0 }
        return window.safeAreaInsets.bottom
    }
}

// MARK: - Tech Map Representable
struct TechMapViewRepresentable: UIViewRepresentable {
    @Binding var region: MKCoordinateRegion
    var zoomTrigger: Int
    let assetCoordinate: CLLocationCoordinate2D; let assetName: String
    let route: MKRoute?; let boundaryCoords: [CLLocationCoordinate2D]; let technicianLocation: CLLocationCoordinate2D?

    func makeUIView(context: Context) -> MKMapView {
        let map = MKMapView(); map.delegate = context.coordinator
        map.showsUserLocation = true; map.mapType = .mutedStandard
        map.isRotateEnabled = true; map.isPitchEnabled = false
        map.showsCompass = false; map.showsScale = true
        map.pointOfInterestFilter = .excludingAll; map.setRegion(region, animated: false)
        context.coordinator.mapView = map; return map
    }

    func updateUIView(_ map: MKMapView, context: Context) {
        let coord = context.coordinator
        if coord.lastZoomTrigger != zoomTrigger { coord.lastZoomTrigger = zoomTrigger; map.setRegion(region, animated: true) }
        map.removeOverlays(map.overlays); map.removeAnnotations(map.annotations.filter { !($0 is MKUserLocation) })
        let assetPin = AssetPinAnnotation(); assetPin.coordinate = assetCoordinate; assetPin.title = assetName; map.addAnnotation(assetPin)
        if boundaryCoords.count >= 3 { map.addOverlay(MKPolygon(coordinates: boundaryCoords, count: boundaryCoords.count), level: .aboveRoads) }
        if let route = route { map.addOverlay(route.polyline, level: .aboveRoads) }
    }

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    class Coordinator: NSObject, MKMapViewDelegate {
        var parent: TechMapViewRepresentable; var lastZoomTrigger: Int = 0; weak var mapView: MKMapView?
        init(_ parent: TechMapViewRepresentable) { self.parent = parent }

        func mapView(_ map: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
            if let polygon = overlay as? MKPolygon { let r = MKPolygonRenderer(polygon: polygon); r.fillColor = UIColor.systemBlue.withAlphaComponent(0.12); r.strokeColor = UIColor.systemBlue; r.lineWidth = 2.5; r.lineDashPattern = [6, 3]; return r }
            if let polyline = overlay as? MKPolyline { let r = MKPolylineRenderer(polyline: polyline); r.strokeColor = UIColor.systemBlue; r.lineWidth = 5; r.lineJoin = .round; r.lineCap = .round; return r }
            return MKOverlayRenderer(overlay: overlay)
        }

        func mapView(_ map: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
            if annotation is MKUserLocation { return nil }
            if annotation is AssetPinAnnotation {
                let id = "AssetPin"
                let v = (map.dequeueReusableAnnotationView(withIdentifier: id) as? MKMarkerAnnotationView) ?? MKMarkerAnnotationView(annotation: annotation, reuseIdentifier: id)
                v.annotation = annotation; v.markerTintColor = .systemRed; v.glyphImage = UIImage(systemName: "mappin.circle.fill"); v.displayPriority = .required; v.titleVisibility = .visible; v.canShowCallout = true; return v
            }
            return nil
        }

        func mapView(_ map: MKMapView, regionDidChangeAnimated animated: Bool) { DispatchQueue.main.async { self.parent.region = map.region } }
    }
}

// MARK: - Loading Overlay
private struct TechLoadingOverlay: View {
    var body: some View {
        ZStack {
            Color.black.opacity(0.25).ignoresSafeArea()
            ProgressView().tint(.white).scaleEffect(1.2).padding(20)
                .background(Color.black.opacity(0.6), in: RoundedRectangle(cornerRadius: 12))
        }
    }
}
