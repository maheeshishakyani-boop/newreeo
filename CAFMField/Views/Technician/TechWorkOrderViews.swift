//////
//////  TechWorkOrderViews.swift
//////  CAFMField
//////
//////  FIXED: line 375 - 'await' cannot appear to the right of ??
//////  Split nil-coalescing into explicit if/else for async call
//////
////
////import SwiftUI
////import MapKit
////import CoreLocation
////import FirebaseFirestore
////import PencilKit
////
////// MARK: - Tech Work Order List View
////
////struct TechWorkOrderListView: View {
////    @ObservedObject var vm: TechnicianViewModel
////    @State private var selectedStatus: OrderStatus? = nil
////    @State private var animateList = false
////
////    private var filteredOrders: [WorkOrder] {
////        guard let status = selectedStatus else { return vm.workOrders }
////        return vm.workOrders.filter { $0.status == status }
////    }
////
////    var body: some View {
////        ZStack {
////            Color(.systemGroupedBackground).ignoresSafeArea()
////            VStack(spacing: 0) {
////                ScrollView(.horizontal, showsIndicators: false) {
////                    HStack(spacing: 8) {
////                        WOFilterChip(title: "All", isSelected: selectedStatus == nil) { withAnimation { selectedStatus = nil } }
////                        WOFilterChip(title: "Assigned", isSelected: selectedStatus == .ASSIGNED) { withAnimation { selectedStatus = .ASSIGNED } }
////                        WOFilterChip(title: "In Progress", isSelected: selectedStatus == .IN_PROGRESS) { withAnimation { selectedStatus = .IN_PROGRESS } }
////                        WOFilterChip(title: "On Hold", isSelected: selectedStatus == .ON_HOLD) { withAnimation { selectedStatus = .ON_HOLD } }
////                        WOFilterChip(title: "Completed", isSelected: selectedStatus == .COMPLETED) { withAnimation { selectedStatus = .COMPLETED } }
////                    }
////                    .padding(.horizontal, 16).padding(.vertical, 10)
////                }
////
////                if filteredOrders.isEmpty && !vm.isLoading {
////                    Spacer()
////                    EmptyStateView(icon: "clipboard", title: "No Work Orders", subtitle: "No orders match the selected filter")
////                    Spacer()
////                } else {
////                    ScrollView {
////                        LazyVStack(spacing: 10) {
////                            ForEach(Array(filteredOrders.enumerated()), id: \.element.id) { index, order in
////                                NavigationLink { TechWorkOrderDetailView(vm: vm, order: order) } label: {
////                                    TechWorkOrderRow(order: order)
////                                }
////                                .buttonStyle(.plain).padding(.horizontal, 16)
////                                .offset(y: animateList ? 0 : 20).opacity(animateList ? 1 : 0)
////                                .animation(.spring(response: 0.4, dampingFraction: 0.8).delay(Double(index) * 0.04), value: animateList)
////                            }
////                        }
////                        .padding(.vertical, 12)
////                    }
////                }
////            }
////        }
////        .navigationTitle("Work Orders")
////        .task {
////            await vm.loadWorkOrders()
////            withAnimation(.spring(response: 0.4, dampingFraction: 0.8).delay(0.1)) { animateList = true }
////        }
////        .refreshable { await vm.loadWorkOrders() }
////        .loadingOverlay(vm.isLoading)
////    }
////}
////
////struct TechWorkOrderRow: View {
////    let order: WorkOrder
////    var body: some View {
////        VStack(alignment: .leading, spacing: 10) {
////            HStack(alignment: .top) {
////                VStack(alignment: .leading, spacing: 3) {
////                    Text(order.orderNumber).font(.headline)
////                    Text(order.assetName).font(.caption).foregroundStyle(.secondary).lineLimit(1)
////                }
////                Spacer()
////                Text(order.status.rawValue.replacingOccurrences(of: "_", with: " "))
////                    .font(.caption2.weight(.bold)).textCase(.uppercase)
////                    .padding(.horizontal, 8).padding(.vertical, 4)
////                    .background(Color.statusColor(order.status).opacity(0.12), in: Capsule())
////                    .foregroundStyle(Color.statusColor(order.status))
////            }
////            if !order.description.isEmpty {
////                Text(order.description).font(.caption).foregroundStyle(.secondary).lineLimit(2)
////            }
////            HStack {
////                if let created = order.createdAt {
////                    Label(created.dateValue().formatted(date: .abbreviated, time: .shortened), systemImage: "calendar")
////                        .font(.caption2).foregroundStyle(.tertiary)
////                }
////                Spacer()
////                Image(systemName: "chevron.right").font(.caption.weight(.semibold)).foregroundStyle(.tertiary)
////            }
////        }
////        .padding(14)
////        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
////    }
////}
////
////struct WOFilterChip: View {
////    let title: String; let isSelected: Bool; let action: () -> Void
////    var body: some View {
////        Button(action: action) {
////            Text(title)
////                .font(.caption.weight(.semibold))
////                .padding(.horizontal, 14).padding(.vertical, 8)
////                .background(isSelected ? Color.blue : Color(.tertiarySystemFill), in: Capsule())
////                .foregroundStyle(isSelected ? .white : .primary)
////        }
////        .buttonStyle(.plain)
////    }
////}
////
////// MARK: - Tech Work Order Detail View
////
////struct TechWorkOrderDetailView: View {
////    @ObservedObject var vm: TechnicianViewModel
////    let order: WorkOrder
////
////    @State private var showNavigationMap = false
////    @State private var showBeforeCamera = false
////    @State private var showAfterCamera = false
////    @State private var showSignature = false
////    @State private var showSparePartsRequest = false
////    @State private var showHoldSheet = false
////    @State private var holdNote = ""
////    @State private var showCompleteConfirm = false
////    @State private var pickedImage: UIImage?
////
////    var body: some View {
////        ScrollView {
////            VStack(spacing: 16) {
////                orderInfoCard.padding(.horizontal, 16)
////
////                if !order.taskCompletions.isEmpty {
////                    taskChecklistCard.padding(.horizontal, 16)
////                }
////
////                imagesSection.padding(.horizontal, 16)
////                signatureSection.padding(.horizontal, 16)
////                actionButtons.padding(.horizontal, 16).padding(.bottom, 24)
////            }
////            .padding(.top, 12)
////        }
////        .background(Color(.systemGroupedBackground))
////        .navigationTitle(order.orderNumber)
////        .navigationBarTitleDisplayMode(.inline)
////        .alert("Error", isPresented: $vm.showError) { Button("OK") {} } message: { Text(vm.errorMessage ?? "") }
////        .alert("Success", isPresented: $vm.showSuccess) { Button("OK") {} } message: { Text(vm.successMessage ?? "") }
////        .confirmationDialog("Complete Work Order?", isPresented: $showCompleteConfirm, titleVisibility: .visible) {
////            Button("Complete") { Task { await vm.completeWorkOrder(order) } }
////            Button("Cancel", role: .cancel) {}
////        } message: { Text("This will mark the work order as completed.") }
////        .sheet(isPresented: $showHoldSheet) { holdSheet }
////        .sheet(isPresented: $showNavigationMap) {
////            NavigationMapView(order: order)
////        }
////        .sheet(isPresented: $showBeforeCamera) {
////            ImagePicker(image: $pickedImage) { img in
////                Task { await vm.captureBeforeImage(orderId: order.id ?? "", image: img) }
////            }
////        }
////        .sheet(isPresented: $showAfterCamera) {
////            ImagePicker(image: $pickedImage) { img in
////                Task { await vm.addAfterImage(orderId: order.id ?? "", image: img, existingUrls: order.afterImageUrls) }
////            }
////        }
////        .sheet(isPresented: $showSignature) {
////            SignatureCaptureView { image, clientName, notes in
////                Task { await vm.saveSignature(orderId: order.id ?? "", signatureImage: image, clientName: clientName, notes: notes) }
////            }
////        }
////        .sheet(isPresented: $showSparePartsRequest) {
////            SparePartRequestFormView(vm: vm, order: order)
////        }
////        .loadingOverlay(vm.isLoading)
////    }
////
////    // MARK: - Order Info Card
////    private var orderInfoCard: some View {
////        VStack(alignment: .leading, spacing: 12) {
////            HStack {
////                Text(order.orderNumber).font(.headline)
////                Spacer()
////                Text(order.status.rawValue.replacingOccurrences(of: "_", with: " "))
////                    .font(.caption2.weight(.bold)).textCase(.uppercase)
////                    .padding(.horizontal, 8).padding(.vertical, 4)
////                    .background(Color.statusColor(order.status).opacity(0.12), in: Capsule())
////                    .foregroundStyle(Color.statusColor(order.status))
////            }
////            Divider()
////            infoRow("Asset", order.assetName, icon: "mappin.circle.fill")
////            infoRow("Tag", order.assetTag, icon: "tag.fill")
////            infoRow("Technician", order.technicianName, icon: "person.fill")
////            infoRow("Priority", order.priority.rawValue, icon: "exclamationmark.circle")
////            if !order.description.isEmpty {
////                Divider()
////                Text(order.description).font(.subheadline)
////            }
////            if let created = order.createdAt {
////                infoRow("Created", created.dateValue().formatted(date: .abbreviated, time: .shortened), icon: "calendar")
////            }
////            if let started = order.startedAt {
////                infoRow("Started", started.formatted(date: .abbreviated, time: .shortened), icon: "play.circle")
////            }
////        }
////        .padding(16)
////        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
////    }
////
////    // MARK: - Checklist
////    private var taskChecklistCard: some View {
////        VStack(alignment: .leading, spacing: 10) {
////            HStack {
////                Text("Checklist: \(order.checklistName)").font(.headline)
////                Spacer()
////                let done = order.taskCompletions.filter { $0.completed }.count
////                Text("\(done)/\(order.taskCompletions.count)")
////                    .font(.caption.weight(.bold))
////                    .foregroundStyle(done == order.taskCompletions.count ? .green : .orange)
////            }
////
////            ForEach(order.taskCompletions, id: \.id) { task in
////                HStack(spacing: 10) {
////                    Button {
////                        Task { await vm.toggleTaskCompletion(order: order, taskId: task.id) }
////                    } label: {
////                        Image(systemName: task.completed ? "checkmark.circle.fill" : "circle")
////                            .font(.title3)
////                            .foregroundStyle(task.completed ? .green : .secondary)
////                    }
////                    .buttonStyle(.plain)
////                    .disabled(order.status != .IN_PROGRESS)
////
////                    Text(task.title)
////                        .font(.subheadline)
////                        .strikethrough(task.completed)
////                        .foregroundStyle(task.completed ? .secondary : .primary)
////                    Spacer()
////                }
////                .padding(.vertical, 4)
////                if task.id != order.taskCompletions.last?.id { Divider() }
////            }
////        }
////        .padding(16)
////        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
////    }
////
////    // MARK: - Images Section
////    private var imagesSection: some View {
////        VStack(alignment: .leading, spacing: 10) {
////            Text("Photos").font(.headline)
////
////            if let beforeUrl = order.beforeImageUrl {
////                VStack(alignment: .leading, spacing: 4) {
////                    Text("Before").font(.caption.weight(.semibold)).foregroundStyle(.secondary)
////                    RemoteImage(url: beforeUrl)
////                        .frame(height: 120).frame(maxWidth: .infinity)
////                        .clipShape(RoundedRectangle(cornerRadius: 10))
////                }
////            }
////
////            if !order.afterImageUrls.isEmpty {
////                VStack(alignment: .leading, spacing: 4) {
////                    Text("After").font(.caption.weight(.semibold)).foregroundStyle(.secondary)
////                    ScrollView(.horizontal, showsIndicators: false) {
////                        HStack(spacing: 8) {
////                            ForEach(order.afterImageUrls, id: \.self) { url in
////                                RemoteImage(url: url)
////                                    .frame(width: 100, height: 100)
////                                    .clipShape(RoundedRectangle(cornerRadius: 10))
////                            }
////                        }
////                    }
////                }
////            }
////
////            if order.status == .IN_PROGRESS {
////                HStack(spacing: 10) {
////                    if order.beforeImageUrl == nil {
////                        Button { showBeforeCamera = true } label: {
////                            Label("Before Photo", systemImage: "camera")
////                                .font(.caption.weight(.medium))
////                                .frame(maxWidth: .infinity).padding(.vertical, 10)
////                        }
////                        .buttonStyle(.bordered)
////                    }
////                    Button { showAfterCamera = true } label: {
////                        Label("After Photo", systemImage: "camera.fill")
////                            .font(.caption.weight(.medium))
////                            .frame(maxWidth: .infinity).padding(.vertical, 10)
////                    }
////                    .buttonStyle(.bordered)
////                }
////            }
////        }
////        .padding(16)
////        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
////    }
////
////    // MARK: - Signature Section
////    private var signatureSection: some View {
////        VStack(alignment: .leading, spacing: 10) {
////            Text("Client Signature").font(.headline)
////
////            if let sigUrl = order.signatureImageUrl {
////                RemoteImage(url: sigUrl)
////                    .frame(height: 80).frame(maxWidth: .infinity)
////                    .clipShape(RoundedRectangle(cornerRadius: 10))
////                if let name = order.clientName {
////                    Text("Signed by: \(name)").font(.caption).foregroundStyle(.secondary)
////                }
////            } else if order.status == .IN_PROGRESS {
////                Button { showSignature = true } label: {
////                    Label("Capture Signature", systemImage: "pencil.tip.crop.circle")
////                        .font(.subheadline.weight(.medium))
////                        .frame(maxWidth: .infinity).padding(.vertical, 12)
////                }
////                .buttonStyle(.bordered)
////            } else {
////                Text("No signature captured").font(.caption).foregroundStyle(.tertiary)
////            }
////        }
////        .padding(16)
////        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
////    }
////
////    // MARK: - Action Buttons
////    private var actionButtons: some View {
////        VStack(spacing: 10) {
////            switch order.status {
////            case .ASSIGNED:
////                actionBtn("Navigate to Asset", icon: "map.fill", color: .teal) {
////                    showNavigationMap = true
////                }
////
////                actionBtn("Begin Work", icon: "play.fill", color: .blue) {
////                    Task {
////                        if let loc = LocationManagerService.shared.currentLocation {
////                            let success = await vm.beginWork(order: order, currentLocation: loc)
////                            if !success {
////                                await sendBoundaryViolationNotification()
////                            }
////                        } else {
////                            if let loc = await LocationManagerService.shared.getCurrentLocation() {
////                                let success = await vm.beginWork(order: order, currentLocation: loc)
////                                if !success { await sendBoundaryViolationNotification() }
////                            }
////                        }
////                    }
////                }
////
////            case .IN_PROGRESS:
////                actionBtn("Put On Hold", icon: "pause.fill", color: .purple) { showHoldSheet = true }
////                actionBtn("Request Spare Parts", icon: "shippingbox.fill", color: .orange) { showSparePartsRequest = true }
////
////                // FIXED: Split the nil-coalescing + await into if/else
////                actionBtn("Complete Work Order", icon: "checkmark.circle.fill", color: .green) {
////                    Task {
////                        // Get current location — cannot use ?? with await
////                        var currentLoc = LocationManagerService.shared.currentLocation
////                        if currentLoc == nil {
////                            currentLoc = await LocationManagerService.shared.getCurrentLocation()
////                        }
////
////                        if let loc = currentLoc {
////                            let asset = try? await FirestoreService.shared.getAsset(id: order.assetId)
////                            if let polygon = asset?.polygonCoordinates, !polygon.isEmpty {
////                                let inside = GeofenceHelper.isPointInside(loc, polygon: polygon)
////                                if !inside {
////                                    await sendBoundaryViolationNotification()
////                                    vm.errorMessage = "You must be within the asset boundary to complete work."
////                                    vm.showError = true
////                                    return
////                                }
////                            }
////                        }
////                        showCompleteConfirm = true
////                    }
////                }
////
////            case .ON_HOLD:
////                if let note = order.holdNote, !note.isEmpty {
////                    HStack(spacing: 8) {
////                        Image(systemName: "note.text").foregroundStyle(.purple)
////                        Text("Hold reason: \(note)").font(.caption).foregroundStyle(.secondary)
////                    }
////                    .padding(12).frame(maxWidth: .infinity, alignment: .leading)
////                    .background(Color.purple.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
////                }
////                actionBtn("Resume Work", icon: "play.fill", color: .blue) {
////                    Task { await vm.resumeWork(order: order) }
////                }
////
////            case .COMPLETED:
////                HStack(spacing: 8) {
////                    Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
////                    Text("This work order has been completed").font(.subheadline).foregroundStyle(.secondary)
////                }
////                .padding(14).frame(maxWidth: .infinity)
////                .background(Color.green.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
////
////            case .CANCELLED:
////                HStack(spacing: 8) {
////                    Image(systemName: "xmark.circle.fill").foregroundStyle(.red)
////                    Text("This work order has been cancelled").font(.subheadline).foregroundStyle(.secondary)
////                }
////                .padding(14).frame(maxWidth: .infinity)
////                .background(Color.red.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
////            }
////        }
////    }
////
////    // MARK: - Hold Sheet
////    private var holdSheet: some View {
////        NavigationStack {
////            Form {
////                Section("Reason for Hold") {
////                    TextField("Enter reason…", text: $holdNote, axis: .vertical).lineLimit(3...6)
////                }
////                Section {
////                    Button {
////                        guard let orderId = order.id else { return }
////                        Task { await vm.holdWork(orderId: orderId, note: holdNote); showHoldSheet = false; holdNote = "" }
////                    } label: {
////                        HStack { Spacer(); Text("Put On Hold").font(.headline); Spacer() }
////                    }
////                    .disabled(holdNote.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
////                    .listRowBackground(Color.purple).foregroundStyle(.white)
////                }
////            }
////            .navigationTitle("Hold Work Order").navigationBarTitleDisplayMode(.inline)
////            .toolbar {
////                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { showHoldSheet = false } }
////            }
////        }
////        .presentationDetents([.medium])
////    }
////
////    // MARK: - Helpers
////    private func actionBtn(_ title: String, icon: String, color: Color, action: @escaping () -> Void) -> some View {
////        Button {
////            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
////            action()
////        } label: {
////            HStack(spacing: 8) {
////                Image(systemName: icon)
////                Text(title).font(.subheadline.weight(.semibold))
////            }
////            .frame(maxWidth: .infinity).padding(.vertical, 14)
////            .background(color, in: RoundedRectangle(cornerRadius: 14))
////            .foregroundStyle(.white)
////        }
////        .buttonStyle(.plain)
////    }
////
////    private func infoRow(_ label: String, _ value: String, icon: String) -> some View {
////        HStack(spacing: 8) {
////            Image(systemName: icon).font(.caption).foregroundStyle(.secondary).frame(width: 20)
////            Text(label).font(.caption.weight(.medium)).foregroundStyle(.secondary)
////            Spacer()
////            Text(value).font(.subheadline).lineLimit(1)
////        }
////    }
////
////    private func sendBoundaryViolationNotification() async {
////        let notif = AppNotification(
////            userId: order.supervisorId,
////            title: "Boundary Violation",
////            message: "\(order.technicianName) attempted to start/finish \(order.orderNumber) outside asset boundary",
////            type: "BOUNDARY_VIOLATION",
////            relatedId: order.id,
////            isRead: false
////        )
////        try? await FirestoreService.shared.createNotification(notif)
////    }
////}
////
////// MARK: - Navigation Map View
////
////struct NavigationMapView: View {
////    let order: WorkOrder
////    @Environment(\.dismiss) private var dismiss
////    @StateObject private var locationManager = LocationManagerService.shared
////    @State private var region: MKCoordinateRegion
////    @State private var route: MKRoute?
////    @State private var isInsideBoundary = false
////    @State private var boundaryCoords: [CLLocationCoordinate2D] = []
////
////    init(order: WorkOrder) {
////        self.order = order
////        let center = CLLocationCoordinate2D(latitude: order.assetLatitude, longitude: order.assetLongitude)
////        _region = State(initialValue: MKCoordinateRegion(center: center, span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)))
////    }
////
////    var body: some View {
////        NavigationStack {
////            ZStack {
////                NavigationMapRepresentable(
////                    region: $region,
////                    technicianLocation: locationManager.currentLocation,
////                    assetLocation: CLLocationCoordinate2D(latitude: order.assetLatitude, longitude: order.assetLongitude),
////                    route: route,
////                    boundaryCoords: boundaryCoords
////                )
////                .ignoresSafeArea()
////
////                VStack {
////                    Spacer()
////                    VStack(spacing: 8) {
////                        HStack {
////                            Image(systemName: "mappin.circle.fill").foregroundStyle(.red)
////                            Text(order.assetName).font(.subheadline.weight(.semibold))
////                            Spacer()
////                            if isInsideBoundary {
////                                HStack(spacing: 4) {
////                                    Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
////                                    Text("Inside boundary").font(.caption.weight(.medium)).foregroundStyle(.green)
////                                }
////                            } else {
////                                HStack(spacing: 4) {
////                                    Image(systemName: "xmark.circle.fill").foregroundStyle(.red)
////                                    Text("Outside boundary").font(.caption.weight(.medium)).foregroundStyle(.red)
////                                }
////                            }
////                        }
////                        if let techLoc = locationManager.currentLocation {
////                            let dist = GeofenceHelper.distance(
////                                from: techLoc,
////                                to: CLLocationCoordinate2D(latitude: order.assetLatitude, longitude: order.assetLongitude)
////                            )
////                            Text("Distance: \(Int(dist)) meters")
////                                .font(.caption).foregroundStyle(.secondary)
////                        }
////                    }
////                    .padding(16)
////                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
////                    .padding(.horizontal, 16)
////                    .padding(.bottom, 24)
////                }
////            }
////            .navigationTitle("Navigate to Asset")
////            .navigationBarTitleDisplayMode(.inline)
////            .toolbar {
////                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
////            }
////            .task {
////                await loadBoundary()
////                calculateRoute()
////            }
////            .onChange(of: locationManager.currentLocation?.latitude) { _ in
////                checkBoundary()
////            }
////        }
////    }
////
////    private func loadBoundary() async {
////        if let asset = try? await FirestoreService.shared.getAsset(id: order.assetId),
////           let coords = asset.polygonCoordinates {
////            boundaryCoords = coords
////        }
////    }
////
////    private func calculateRoute() {
////        guard let techLoc = locationManager.currentLocation else { return }
////        let request = MKDirections.Request()
////        request.source = MKMapItem(placemark: MKPlacemark(coordinate: techLoc))
////        request.destination = MKMapItem(placemark: MKPlacemark(coordinate: CLLocationCoordinate2D(latitude: order.assetLatitude, longitude: order.assetLongitude)))
////        request.transportType = .walking
////
////        MKDirections(request: request).calculate { response, _ in
////            if let r = response?.routes.first {
////                self.route = r
////                self.region = MKCoordinateRegion(r.polyline.boundingMapRect.insetBy(dx: -500, dy: -500))
////            }
////        }
////    }
////
////    private func checkBoundary() {
////        guard let loc = locationManager.currentLocation, !boundaryCoords.isEmpty else {
////            isInsideBoundary = false
////            return
////        }
////        isInsideBoundary = GeofenceHelper.isPointInside(loc, polygon: boundaryCoords)
////    }
////}
////
////// MARK: - Navigation Map UIViewRepresentable
////
////struct NavigationMapRepresentable: UIViewRepresentable {
////    @Binding var region: MKCoordinateRegion
////    let technicianLocation: CLLocationCoordinate2D?
////    let assetLocation: CLLocationCoordinate2D
////    let route: MKRoute?
////    let boundaryCoords: [CLLocationCoordinate2D]
////
////    func makeUIView(context: Context) -> MKMapView {
////        let map = MKMapView()
////        map.delegate = context.coordinator
////        map.showsUserLocation = true
////        map.mapType = .standard
////        map.setRegion(region, animated: false)
////        return map
////    }
////
////    func updateUIView(_ map: MKMapView, context: Context) {
////        map.removeOverlays(map.overlays)
////        map.removeAnnotations(map.annotations.filter { !($0 is MKUserLocation) })
////
////        let assetPin = MKPointAnnotation()
////        assetPin.coordinate = assetLocation
////        assetPin.title = "Asset Location"
////        map.addAnnotation(assetPin)
////
////        if boundaryCoords.count >= 3 {
////            let polygon = MKPolygon(coordinates: boundaryCoords, count: boundaryCoords.count)
////            map.addOverlay(polygon, level: .aboveRoads)
////        }
////
////        if let route = route {
////            map.addOverlay(route.polyline, level: .aboveRoads)
////        }
////
////        map.setRegion(region, animated: true)
////    }
////
////    func makeCoordinator() -> Coordinator { Coordinator() }
////
////    class Coordinator: NSObject, MKMapViewDelegate {
////        func mapView(_ map: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
////            if let polyline = overlay as? MKPolyline {
////                let r = MKPolylineRenderer(polyline: polyline)
////                r.strokeColor = .systemBlue
////                r.lineWidth = 4
////                r.lineDashPattern = [8, 4]
////                return r
////            }
////            if let polygon = overlay as? MKPolygon {
////                let r = MKPolygonRenderer(polygon: polygon)
////                r.fillColor = UIColor.systemBlue.withAlphaComponent(0.1)
////                r.strokeColor = .systemBlue
////                r.lineWidth = 2
////                return r
////            }
////            return MKOverlayRenderer(overlay: overlay)
////        }
////
////        func mapView(_ map: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
////            if annotation is MKUserLocation { return nil }
////            let id = "AssetPin"
////            let v = (map.dequeueReusableAnnotationView(withIdentifier: id) as? MKMarkerAnnotationView)
////                ?? MKMarkerAnnotationView(annotation: annotation, reuseIdentifier: id)
////            v.annotation = annotation
////            v.markerTintColor = .systemRed
////            v.glyphImage = UIImage(systemName: "mappin.circle.fill")
////            v.displayPriority = .required
////            return v
////        }
////    }
////}
////
////// MARK: - Signature Capture View
////
////struct SignatureCaptureView: View {
////    let onSave: (UIImage, String, String?) -> Void
////    @Environment(\.dismiss) private var dismiss
////
////    @State private var canvasView = PKCanvasView()
////    @State private var clientName = ""
////    @State private var notes = ""
////
////    var body: some View {
////        NavigationStack {
////            VStack(spacing: 16) {
////                VStack(alignment: .leading, spacing: 8) {
////                    Text("Client Name").font(.subheadline.weight(.medium)).foregroundStyle(.secondary)
////                    TextField("Full name", text: $clientName)
////                        .padding(12)
////                        .background(Color(.tertiarySystemFill), in: RoundedRectangle(cornerRadius: 10))
////
////                    Text("Notes (optional)").font(.subheadline.weight(.medium)).foregroundStyle(.secondary)
////                    TextField("Additional notes", text: $notes)
////                        .padding(12)
////                        .background(Color(.tertiarySystemFill), in: RoundedRectangle(cornerRadius: 10))
////                }
////                .padding(.horizontal)
////
////                VStack(spacing: 8) {
////                    Text("Sign below").font(.subheadline.weight(.medium)).foregroundStyle(.secondary)
////                    SignatureCanvasView(canvasView: $canvasView)
////                        .frame(height: 200)
////                        .background(.white)
////                        .clipShape(RoundedRectangle(cornerRadius: 16))
////                        .overlay(RoundedRectangle(cornerRadius: 16).stroke(.secondary.opacity(0.3), lineWidth: 1))
////                        .padding(.horizontal)
////                }
////
////                HStack(spacing: 16) {
////                    Button {
////                        canvasView.drawing = PKDrawing()
////                    } label: {
////                        Label("Clear", systemImage: "trash").frame(maxWidth: .infinity)
////                    }
////                    .buttonStyle(.bordered)
////
////                    Button {
////                        let renderer = UIGraphicsImageRenderer(size: canvasView.bounds.size)
////                        let image = renderer.image { _ in
////                            canvasView.drawHierarchy(in: canvasView.bounds, afterScreenUpdates: true)
////                        }
////                        onSave(image, clientName, notes.isEmpty ? nil : notes)
////                        dismiss()
////                    } label: {
////                        Label("Save", systemImage: "checkmark.circle.fill")
////                            .font(.headline).frame(maxWidth: .infinity)
////                    }
////                    .buttonStyle(.borderedProminent)
////                    .disabled(clientName.isEmpty || canvasView.drawing.strokes.isEmpty)
////                }
////                .padding(.horizontal)
////
////                Spacer()
////            }
////            .padding(.top)
////            .navigationTitle("Client Signature")
////            .navigationBarTitleDisplayMode(.inline)
////            .toolbar {
////                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
////            }
////        }
////    }
////}
////
////struct SignatureCanvasView: UIViewRepresentable {
////    @Binding var canvasView: PKCanvasView
////
////    func makeUIView(context: Context) -> PKCanvasView {
////        canvasView.drawingPolicy = .anyInput
////        canvasView.tool = PKInkingTool(.pen, color: .black, width: 3)
////        canvasView.backgroundColor = .white
////        canvasView.isOpaque = false
////        return canvasView
////    }
////
////    func updateUIView(_ uiView: PKCanvasView, context: Context) {}
////}
//
////
////  TechWorkOrderViews.swift
////  CAFMField
////
////  FIXED: Navigation with proper debugging and fallback options
////
//
//import SwiftUI
//import MapKit
//import CoreLocation
//import FirebaseFirestore
//import PencilKit
//
//// MARK: - Tech Work Order List View
//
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
//                ScrollView(.horizontal, showsIndicators: false) {
//                    HStack(spacing: 8) {
//                        WOFilterChip(title: "All", isSelected: selectedStatus == nil) { withAnimation { selectedStatus = nil } }
//                        WOFilterChip(title: "Assigned", isSelected: selectedStatus == .ASSIGNED) { withAnimation { selectedStatus = .ASSIGNED } }
//                        WOFilterChip(title: "In Progress", isSelected: selectedStatus == .IN_PROGRESS) { withAnimation { selectedStatus = .IN_PROGRESS } }
//                        WOFilterChip(title: "On Hold", isSelected: selectedStatus == .ON_HOLD) { withAnimation { selectedStatus = .ON_HOLD } }
//                        WOFilterChip(title: "Completed", isSelected: selectedStatus == .COMPLETED) { withAnimation { selectedStatus = .COMPLETED } }
//                    }
//                    .padding(.horizontal, 16).padding(.vertical, 10)
//                }
//
//                if filteredOrders.isEmpty && !vm.isLoading {
//                    Spacer()
//                    EmptyStateView(icon: "clipboard", title: "No Work Orders", subtitle: "No orders match the selected filter")
//                    Spacer()
//                } else {
//                    ScrollView {
//                        LazyVStack(spacing: 10) {
//                            ForEach(Array(filteredOrders.enumerated()), id: \.element.id) { index, order in
//                                NavigationLink { TechWorkOrderDetailView(vm: vm, order: order) } label: {
//                                    TechWorkOrderRow(order: order)
//                                }
//                                .buttonStyle(.plain).padding(.horizontal, 16)
//                                .offset(y: animateList ? 0 : 20).opacity(animateList ? 1 : 0)
//                                .animation(.spring(response: 0.4, dampingFraction: 0.8).delay(Double(index) * 0.04), value: animateList)
//                            }
//                        }
//                        .padding(.vertical, 12)
//                    }
//                }
//            }
//        }
//        .navigationTitle("Work Orders")
//        .task {
//            await vm.loadWorkOrders()
//            withAnimation(.spring(response: 0.4, dampingFraction: 0.8).delay(0.1)) { animateList = true }
//        }
//        .refreshable { await vm.loadWorkOrders() }
//        .overlay {
//            if vm.isLoading {
//                ZStack {
//                    Color.black.opacity(0.25)
//                        .ignoresSafeArea()
//                    ProgressView()
//                        .tint(.white)
//                        .scaleEffect(1.2)
//                        .padding(20)
//                        .background(Color.black.opacity(0.6), in: RoundedRectangle(cornerRadius: 12))
//                }
//            }
//        }
//    }
//}
//
//struct TechWorkOrderRow: View {
//    let order: WorkOrder
//    var body: some View {
//        VStack(alignment: .leading, spacing: 10) {
//            HStack(alignment: .top) {
//                VStack(alignment: .leading, spacing: 3) {
//                    Text(order.orderNumber).font(.headline)
//                    Text(order.assetName).font(.caption).foregroundStyle(.secondary).lineLimit(1)
//                }
//                Spacer()
//                Text(order.status.rawValue.replacingOccurrences(of: "_", with: " "))
//                    .font(.caption2.weight(.bold)).textCase(.uppercase)
//                    .padding(.horizontal, 8).padding(.vertical, 4)
//                    .background(Color.statusColor(order.status).opacity(0.12), in: Capsule())
//                    .foregroundStyle(Color.statusColor(order.status))
//            }
//            if !order.description.isEmpty {
//                Text(order.description).font(.caption).foregroundStyle(.secondary).lineLimit(2)
//            }
//            HStack {
//                if let created = order.createdAt {
//                    Label(created.dateValue().formatted(date: .abbreviated, time: .shortened), systemImage: "calendar")
//                        .font(.caption2).foregroundStyle(.tertiary)
//                }
//                Spacer()
//                Image(systemName: "chevron.right").font(.caption.weight(.semibold)).foregroundStyle(.tertiary)
//            }
//        }
//        .padding(14)
//        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
//    }
//}
//
//struct WOFilterChip: View {
//    let title: String; let isSelected: Bool; let action: () -> Void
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
//
//struct TechWorkOrderDetailView: View {
//    @ObservedObject var vm: TechnicianViewModel
//    let order: WorkOrder
//
//    @State private var showNavigationMap = false
//    @State private var showBeforeCamera = false
//    @State private var showAfterCamera = false
//    @State private var showSignature = false
//    @State private var showSparePartsRequest = false
//    @State private var showHoldSheet = false
//    @State private var holdNote = ""
//    @State private var showCompleteConfirm = false
//    @State private var pickedImage: UIImage?
//
//    var body: some View {
//        ScrollView {
//            VStack(spacing: 16) {
//                orderInfoCard.padding(.horizontal, 16)
//
//                if !order.taskCompletions.isEmpty {
//                    taskChecklistCard.padding(.horizontal, 16)
//                }
//
//                imagesSection.padding(.horizontal, 16)
//                signatureSection.padding(.horizontal, 16)
//                actionButtons.padding(.horizontal, 16).padding(.bottom, 24)
//            }
//            .padding(.top, 12)
//        }
//        .background(Color(.systemGroupedBackground))
//        .navigationTitle(order.orderNumber)
//        .navigationBarTitleDisplayMode(.inline)
//        .alert("Error", isPresented: $vm.showError) { Button("OK") {} } message: { Text(vm.errorMessage ?? "") }
//        .alert("Success", isPresented: $vm.showSuccess) { Button("OK") {} } message: { Text(vm.successMessage ?? "") }
//        .confirmationDialog("Complete Work Order?", isPresented: $showCompleteConfirm, titleVisibility: .visible) {
//            Button("Complete") { Task { await vm.completeWorkOrder(order) } }
//            Button("Cancel", role: .cancel) {}
//        } message: { Text("This will mark the work order as completed.") }
//        .sheet(isPresented: $showHoldSheet) { holdSheet }
//        .fullScreenCover(isPresented: $showNavigationMap) {
//            NavigationMapView(order: order)
//        }
//        .sheet(isPresented: $showBeforeCamera) {
//            ImagePicker(image: $pickedImage) { img in
//                Task { await vm.captureBeforeImage(orderId: order.id ?? "", image: img) }
//            }
//        }
//        .sheet(isPresented: $showAfterCamera) {
//            ImagePicker(image: $pickedImage) { img in
//                Task { await vm.addAfterImage(orderId: order.id ?? "", image: img, existingUrls: order.afterImageUrls) }
//            }
//        }
//        .sheet(isPresented: $showSignature) {
//            SignatureCaptureView { image, clientName, notes in
//                Task { await vm.saveSignature(orderId: order.id ?? "", signatureImage: image, clientName: clientName, notes: notes) }
//            }
//        }
//        .sheet(isPresented: $showSparePartsRequest) {
//            SparePartRequestFormView(vm: vm, order: order)
//        }
//        .overlay {
//            if vm.isLoading {
//                ZStack {
//                    Color.black.opacity(0.25)
//                        .ignoresSafeArea()
//                    ProgressView()
//                        .tint(.white)
//                        .scaleEffect(1.2)
//                        .padding(20)
//                        .background(Color.black.opacity(0.6), in: RoundedRectangle(cornerRadius: 12))
//                }
//            }
//        }
//    }
//
//    // MARK: - Order Info Card
//    private var orderInfoCard: some View {
//        VStack(alignment: .leading, spacing: 12) {
//            HStack {
//                Text(order.orderNumber).font(.headline)
//                Spacer()
//                Text(order.status.rawValue.replacingOccurrences(of: "_", with: " "))
//                    .font(.caption2.weight(.bold)).textCase(.uppercase)
//                    .padding(.horizontal, 8).padding(.vertical, 4)
//                    .background(Color.statusColor(order.status).opacity(0.12), in: Capsule())
//                    .foregroundStyle(Color.statusColor(order.status))
//            }
//            Divider()
//            infoRow("Asset", order.assetName, icon: "mappin.circle.fill")
//            infoRow("Tag", order.assetTag, icon: "tag.fill")
//            infoRow("Technician", order.technicianName, icon: "person.fill")
//            infoRow("Priority", order.priority.rawValue, icon: "exclamationmark.circle")
//            if !order.description.isEmpty {
//                Divider()
//                Text(order.description).font(.subheadline)
//            }
//            if let created = order.createdAt {
//                infoRow("Created", created.dateValue().formatted(date: .abbreviated, time: .shortened), icon: "calendar")
//            }
//            if let started = order.startedAt {
//                infoRow("Started", started.formatted(date: .abbreviated, time: .shortened), icon: "play.circle")
//            }
//        }
//        .padding(16)
//        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
//    }
//
//    // MARK: - Checklist
//    private var taskChecklistCard: some View {
//        VStack(alignment: .leading, spacing: 10) {
//            HStack {
//                Text("Checklist: \(order.checklistName)").font(.headline)
//                Spacer()
//                let done = order.taskCompletions.filter { $0.completed }.count
//                Text("\(done)/\(order.taskCompletions.count)")
//                    .font(.caption.weight(.bold))
//                    .foregroundStyle(done == order.taskCompletions.count ? .green : .orange)
//            }
//
//            ForEach(order.taskCompletions, id: \.id) { task in
//                HStack(spacing: 10) {
//                    Button {
//                        Task { await vm.toggleTaskCompletion(order: order, taskId: task.id) }
//                    } label: {
//                        Image(systemName: task.completed ? "checkmark.circle.fill" : "circle")
//                            .font(.title3)
//                            .foregroundStyle(task.completed ? .green : .secondary)
//                    }
//                    .buttonStyle(.plain)
//                    .disabled(order.status != .IN_PROGRESS)
//
//                    Text(task.title)
//                        .font(.subheadline)
//                        .strikethrough(task.completed)
//                        .foregroundStyle(task.completed ? .secondary : .primary)
//                    Spacer()
//                }
//                .padding(.vertical, 4)
//                if task.id != order.taskCompletions.last?.id { Divider() }
//            }
//        }
//        .padding(16)
//        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
//    }
//
//    // MARK: - Images Section
//    private var imagesSection: some View {
//        VStack(alignment: .leading, spacing: 10) {
//            Text("Photos").font(.headline)
//
//            if let beforeUrl = order.beforeImageUrl {
//                VStack(alignment: .leading, spacing: 4) {
//                    Text("Before").font(.caption.weight(.semibold)).foregroundStyle(.secondary)
//                    RemoteImage(url: beforeUrl)
//                        .frame(height: 120).frame(maxWidth: .infinity)
//                        .clipShape(RoundedRectangle(cornerRadius: 10))
//                }
//            }
//
//            if !order.afterImageUrls.isEmpty {
//                VStack(alignment: .leading, spacing: 4) {
//                    Text("After").font(.caption.weight(.semibold)).foregroundStyle(.secondary)
//                    ScrollView(.horizontal, showsIndicators: false) {
//                        HStack(spacing: 8) {
//                            ForEach(order.afterImageUrls, id: \.self) { url in
//                                RemoteImage(url: url)
//                                    .frame(width: 100, height: 100)
//                                    .clipShape(RoundedRectangle(cornerRadius: 10))
//                            }
//                        }
//                    }
//                }
//            }
//
//            if order.status == .IN_PROGRESS {
//                HStack(spacing: 10) {
//                    if order.beforeImageUrl == nil {
//                        Button { showBeforeCamera = true } label: {
//                            Label("Before Photo", systemImage: "camera")
//                                .font(.caption.weight(.medium))
//                                .frame(maxWidth: .infinity).padding(.vertical, 10)
//                        }
//                        .buttonStyle(.bordered)
//                    }
//                    Button { showAfterCamera = true } label: {
//                        Label("After Photo", systemImage: "camera.fill")
//                            .font(.caption.weight(.medium))
//                            .frame(maxWidth: .infinity).padding(.vertical, 10)
//                    }
//                    .buttonStyle(.bordered)
//                }
//            }
//        }
//        .padding(16)
//        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
//    }
//
//    // MARK: - Signature Section
//    private var signatureSection: some View {
//        VStack(alignment: .leading, spacing: 10) {
//            Text("Client Signature").font(.headline)
//
//            if let sigUrl = order.signatureImageUrl {
//                RemoteImage(url: sigUrl)
//                    .frame(height: 80).frame(maxWidth: .infinity)
//                    .clipShape(RoundedRectangle(cornerRadius: 10))
//                if let name = order.clientName {
//                    Text("Signed by: \(name)").font(.caption).foregroundStyle(.secondary)
//                }
//            } else if order.status == .IN_PROGRESS {
//                Button { showSignature = true } label: {
//                    Label("Capture Signature", systemImage: "pencil.tip.crop.circle")
//                        .font(.subheadline.weight(.medium))
//                        .frame(maxWidth: .infinity).padding(.vertical, 12)
//                }
//                .buttonStyle(.bordered)
//            } else {
//                Text("No signature captured").font(.caption).foregroundStyle(.tertiary)
//            }
//        }
//        .padding(16)
//        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
//    }
//
//    // MARK: - Action Buttons
//    private var actionButtons: some View {
//        VStack(spacing: 10) {
//            switch order.status {
//            case .ASSIGNED:
//                actionBtn("Navigate to Asset", icon: "map.fill", color: .teal) {
//                    showNavigationMap = true
//                }
//
//                actionBtn("Begin Work", icon: "play.fill", color: .blue) {
//                    Task {
//                        if let loc = LocationManagerService.shared.currentLocation {
//                            let success = await vm.beginWork(order: order, currentLocation: loc)
//                            if !success {
//                                await sendBoundaryViolationNotification()
//                            }
//                        } else {
//                            if let loc = await LocationManagerService.shared.getCurrentLocation() {
//                                let success = await vm.beginWork(order: order, currentLocation: loc)
//                                if !success { await sendBoundaryViolationNotification() }
//                            }
//                        }
//                    }
//                }
//
//            case .IN_PROGRESS:
//                actionBtn("Put On Hold", icon: "pause.fill", color: .purple) { showHoldSheet = true }
//                actionBtn("Request Spare Parts", icon: "shippingbox.fill", color: .orange) { showSparePartsRequest = true }
//
//                actionBtn("Complete Work Order", icon: "checkmark.circle.fill", color: .green) {
//                    Task {
//                        var currentLoc = LocationManagerService.shared.currentLocation
//                        if currentLoc == nil {
//                            currentLoc = await LocationManagerService.shared.getCurrentLocation()
//                        }
//
//                        if let loc = currentLoc {
//                            let asset = try? await FirestoreService.shared.getAsset(id: order.assetId)
//                            if let polygon = asset?.polygonCoordinates, !polygon.isEmpty {
//                                let inside = GeofenceHelper.isPointInside(loc, polygon: polygon)
//                                if !inside {
//                                    await sendBoundaryViolationNotification()
//                                    vm.errorMessage = "You must be within the asset boundary to complete work."
//                                    vm.showError = true
//                                    return
//                                }
//                            }
//                        }
//                        showCompleteConfirm = true
//                    }
//                }
//
//            case .ON_HOLD:
//                if let note = order.holdNote, !note.isEmpty {
//                    HStack(spacing: 8) {
//                        Image(systemName: "note.text").foregroundStyle(.purple)
//                        Text("Hold reason: \(note)").font(.caption).foregroundStyle(.secondary)
//                    }
//                    .padding(12).frame(maxWidth: .infinity, alignment: .leading)
//                    .background(Color.purple.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
//                }
//                actionBtn("Resume Work", icon: "play.fill", color: .blue) {
//                    Task { await vm.resumeWork(order: order) }
//                }
//
//            case .COMPLETED:
//                HStack(spacing: 8) {
//                    Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
//                    Text("This work order has been completed").font(.subheadline).foregroundStyle(.secondary)
//                }
//                .padding(14).frame(maxWidth: .infinity)
//                .background(Color.green.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
//
//            case .CANCELLED:
//                HStack(spacing: 8) {
//                    Image(systemName: "xmark.circle.fill").foregroundStyle(.red)
//                    Text("This work order has been cancelled").font(.subheadline).foregroundStyle(.secondary)
//                }
//                .padding(14).frame(maxWidth: .infinity)
//                .background(Color.red.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
//            }
//        }
//    }
//
//    // MARK: - Hold Sheet
//    private var holdSheet: some View {
//        NavigationStack {
//            Form {
//                Section("Reason for Hold") {
//                    TextField("Enter reason…", text: $holdNote, axis: .vertical).lineLimit(3...6)
//                }
//                Section {
//                    Button {
//                        guard let orderId = order.id else { return }
//                        Task { await vm.holdWork(orderId: orderId, note: holdNote); showHoldSheet = false; holdNote = "" }
//                    } label: {
//                        HStack { Spacer(); Text("Put On Hold").font(.headline); Spacer() }
//                    }
//                    .disabled(holdNote.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
//                    .listRowBackground(Color.purple).foregroundStyle(.white)
//                }
//            }
//            .navigationTitle("Hold Work Order").navigationBarTitleDisplayMode(.inline)
//            .toolbar {
//                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { showHoldSheet = false } }
//            }
//        }
//        .presentationDetents([.medium])
//    }
//
//    // MARK: - Helpers
//    private func actionBtn(_ title: String, icon: String, color: Color, action: @escaping () -> Void) -> some View {
//        Button {
//            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
//            action()
//        } label: {
//            HStack(spacing: 8) {
//                Image(systemName: icon)
//                Text(title).font(.subheadline.weight(.semibold))
//            }
//            .frame(maxWidth: .infinity).padding(.vertical, 14)
//            .background(color, in: RoundedRectangle(cornerRadius: 14))
//            .foregroundStyle(.white)
//        }
//        .buttonStyle(.plain)
//    }
//
//    private func infoRow(_ label: String, _ value: String, icon: String) -> some View {
//        HStack(spacing: 8) {
//            Image(systemName: icon).font(.caption).foregroundStyle(.secondary).frame(width: 20)
//            Text(label).font(.caption.weight(.medium)).foregroundStyle(.secondary)
//            Spacer()
//            Text(value).font(.subheadline).lineLimit(1)
//        }
//    }
//
//    private func sendBoundaryViolationNotification() async {
//        let notif = AppNotification(
//            userId: order.supervisorId,
//            title: "Boundary Violation",
//            message: "\(order.technicianName) attempted to start/finish \(order.orderNumber) outside asset boundary",
//            type: "BOUNDARY_VIOLATION",
//            relatedId: order.id,
//            isRead: false
//        )
//        try? await FirestoreService.shared.createNotification(notif)
//    }
//}
//
//// MARK: - Navigation Map View (FIXED WITH DEBUG)
//
//struct NavigationMapView: View {
//    let order: WorkOrder
//    @Environment(\.dismiss) private var dismiss
//    @StateObject private var locationManager = LocationManagerService.shared
//    @State private var region: MKCoordinateRegion
//    @State private var route: MKRoute?
//    @State private var isInsideBoundary = false
//    @State private var boundaryCoords: [CLLocationCoordinate2D] = []
//    @State private var isLoadingRoute = false
//    @State private var routeError: String?
//    @State private var transportType: Int = 1
//    @State private var debugInfo: String = ""
//    
//    private let transportOptions = ["Walking", "Driving"]
//    private let transportTypes: [MKDirectionsTransportType] = [.walking, .automobile]
//
//    init(order: WorkOrder) {
//        self.order = order
//        let center = CLLocationCoordinate2D(latitude: order.assetLatitude, longitude: order.assetLongitude)
//        _region = State(initialValue: MKCoordinateRegion(
//            center: center,
//            span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
//        ))
//    }
//
//    var body: some View {
//        NavigationStack {
//            ZStack {
//                NavigationMapViewRepresentable(
//                    region: $region,
//                    technicianLocation: locationManager.currentLocation,
//                    assetLocation: CLLocationCoordinate2D(latitude: order.assetLatitude, longitude: order.assetLongitude),
//                    assetName: order.assetName,
//                    route: route,
//                    boundaryCoords: boundaryCoords
//                )
//                .ignoresSafeArea()
//                .onAppear {
//                    locationManager.requestPermission()
//                    print("📍 Asset Location: \(order.assetLatitude), \(order.assetLongitude)")
//                }
//
//                if isLoadingRoute {
//                    Color.black.opacity(0.3).ignoresSafeArea()
//                    VStack(spacing: 16) {
//                        ProgressView().tint(.white).scaleEffect(1.5)
//                        Text("Calculating route...").font(.subheadline).foregroundStyle(.white)
//                    }
//                    .padding(20)
//                    .background(Color.black.opacity(0.8), in: RoundedRectangle(cornerRadius: 12))
//                }
//
//                if let error = routeError {
//                    Color.black.opacity(0.3).ignoresSafeArea()
//                    VStack(spacing: 16) {
//                        Image(systemName: "exclamationmark.triangle.fill")
//                            .font(.largeTitle).foregroundStyle(.orange)
//                        Text(error).font(.subheadline).multilineTextAlignment(.center).foregroundStyle(.white)
//                        
//                        if !debugInfo.isEmpty {
//                            Text(debugInfo).font(.caption2).foregroundStyle(.white.opacity(0.7))
//                        }
//                        
//                        Divider().background(Color.white.opacity(0.3))
//                        
//                        Text("Try these options:").font(.caption).foregroundStyle(.white.opacity(0.8))
//                        
//                        Picker("Transport Mode", selection: $transportType) {
//                            ForEach(0..<transportOptions.count, id: \.self) { index in
//                                Text(transportOptions[index]).tag(index)
//                            }
//                        }
//                        .pickerStyle(.segmented)
//                        .background(Color.white.opacity(0.2))
//                        .cornerRadius(8)
//                        
//                        Button("Calculate Route") {
//                            routeError = nil
//                            calculateRoute()
//                        }
//                        .buttonStyle(.borderedProminent)
//                        
//                        Button("Open in Apple Maps") {
//                            openInAppleMaps()
//                        }
//                        .buttonStyle(.bordered)
//                    }
//                    .padding(20)
//                    .background(Color.black.opacity(0.9), in: RoundedRectangle(cornerRadius: 16))
//                    .padding(40)
//                }
//
//                VStack {
//                    Spacer()
//                    VStack(spacing: 12) {
//                        HStack {
//                            Image(systemName: "mappin.circle.fill").foregroundStyle(.red)
//                            Text(order.assetName).font(.subheadline.weight(.semibold))
//                            Spacer()
//                            if isInsideBoundary {
//                                HStack(spacing: 4) {
//                                    Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
//                                    Text("Inside boundary").font(.caption.weight(.medium))
//                                }
//                            } else if !boundaryCoords.isEmpty {
//                                HStack(spacing: 4) {
//                                    Image(systemName: "xmark.circle.fill").foregroundStyle(.red)
//                                    Text("Outside boundary").font(.caption.weight(.medium))
//                                }
//                            }
//                        }
//                        
//                        if let techLoc = locationManager.currentLocation {
//                            let distance = calculateDistance(from: techLoc, to: CLLocationCoordinate2D(
//                                latitude: order.assetLatitude,
//                                longitude: order.assetLongitude
//                            ))
//                            HStack {
//                                Image(systemName: transportType == 0 ? "figure.walk" : "car.fill")
//                                Text("Distance: \(Int(distance)) meters")
//                                Spacer()
//                                if let route = route {
//                                    Text("Est. time: \(Int(route.expectedTravelTime / 60)) min")
//                                }
//                            }
//                            .font(.caption)
//                            .foregroundStyle(.secondary)
//                        }
//                        
//                        Button {
//                            openInAppleMaps()
//                        } label: {
//                            Label("Open in Apple Maps", systemImage: "map.fill")
//                                .font(.caption.weight(.medium))
//                                .frame(maxWidth: .infinity)
//                                .padding(.vertical, 8)
//                        }
//                        .buttonStyle(.bordered)
//                    }
//                    .padding(16)
//                    .background(.ultraThickMaterial, in: RoundedRectangle(cornerRadius: 20))
//                    .padding(.horizontal, 16)
//                    .padding(.bottom, 24)
//                }
//            }
//            .navigationTitle("Navigate to Asset")
//            .navigationBarTitleDisplayMode(.inline)
//            .toolbar {
//                ToolbarItem(placement: .confirmationAction) {
//                    Button("Done") { dismiss() }
//                }
//            }
//            .task {
//                await loadBoundary()
//                calculateRoute()
//            }
//            .onChange(of: locationManager.currentLocation?.latitude) { _ in
//                checkBoundary()
//            }
//            .onChange(of: transportType) { _ in
//                calculateRoute()
//            }
//        }
//    }
//
//    private func calculateDistance(from: CLLocationCoordinate2D, to: CLLocationCoordinate2D) -> Double {
//        let fromLoc = CLLocation(latitude: from.latitude, longitude: from.longitude)
//        let toLoc = CLLocation(latitude: to.latitude, longitude: to.longitude)
//        return fromLoc.distance(from: toLoc)
//    }
//
//    private func loadBoundary() async {
//        if let asset = try? await FirestoreService.shared.getAsset(id: order.assetId),
//           let coords = asset.polygonCoordinates {
//            boundaryCoords = coords
//        }
//    }
//
//    private func calculateRoute() {
//        guard let techLoc = locationManager.currentLocation else {
//            routeError = "Unable to get your current location."
//            return
//        }
//        
//        let assetLoc = CLLocationCoordinate2D(latitude: order.assetLatitude, longitude: order.assetLongitude)
//        
//        debugInfo = "Source: \(techLoc.latitude), \(techLoc.longitude)\nDest: \(assetLoc.latitude), \(assetLoc.longitude)"
//        print(debugInfo)
//        
//        if assetLoc.latitude == 0 && assetLoc.longitude == 0 {
//            routeError = "Asset location not set."
//            return
//        }
//        
//        isLoadingRoute = true
//        routeError = nil
//        
//        let request = MKDirections.Request()
//        request.source = MKMapItem(placemark: MKPlacemark(coordinate: techLoc))
//        request.destination = MKMapItem(placemark: MKPlacemark(coordinate: assetLoc))
//        request.transportType = transportTypes[transportType]
//        request.requestsAlternateRoutes = true
//        
//        MKDirections(request: request).calculate { response, error in
//            DispatchQueue.main.async {
//                isLoadingRoute = false
//                
//                if let error = error {
//                    print("❌ Route error: \(error.localizedDescription)")
//                    
//                    if (error as NSError).code == 6 {
//                        routeError = transportType == 0 ?
//                            "Walking route not available. Try Driving mode." :
//                            "No drivable route found. Try Walking mode or open in Apple Maps."
//                    } else {
//                        routeError = "Route error: \(error.localizedDescription)"
//                    }
//                    return
//                }
//                
//                if let route = response?.routes.first {
//                    self.route = route
//                    print("✅ Route found! Distance: \(route.distance)m, Time: \(route.expectedTravelTime)s")
//                    
//                    let rect = route.polyline.boundingMapRect
//                    if !rect.isNull && rect.size.width > 0 && rect.size.height > 0 {
//                        let insetRect = rect.insetBy(dx: -rect.width * 0.2, dy: -rect.height * 0.2)
//                        self.region = MKCoordinateRegion(insetRect)
//                    }
//                } else {
//                    routeError = "No route found."
//                }
//            }
//        }
//    }
//    
//    private func openInAppleMaps() {
//        guard let techLoc = locationManager.currentLocation else { return }
//        
//        let assetLoc = CLLocationCoordinate2D(latitude: order.assetLatitude, longitude: order.assetLongitude)
//        
//        let source = MKMapItem(placemark: MKPlacemark(coordinate: techLoc))
//        source.name = "My Location"
//        
//        let destination = MKMapItem(placemark: MKPlacemark(coordinate: assetLoc))
//        destination.name = order.assetName
//        
//        let launchOptions = [
//            MKLaunchOptionsDirectionsModeKey: transportType == 0 ? MKLaunchOptionsDirectionsModeWalking : MKLaunchOptionsDirectionsModeDriving
//        ]
//        
//        MKMapItem.openMaps(with: [source, destination], launchOptions: launchOptions)
//    }
//
//    private func checkBoundary() {
//        guard let loc = locationManager.currentLocation, !boundaryCoords.isEmpty else {
//            isInsideBoundary = false
//            return
//        }
//        isInsideBoundary = GeofenceHelper.isPointInside(loc, polygon: boundaryCoords)
//    }
//}
//
//// MARK: - Navigation Map UIViewRepresentable
//
//struct NavigationMapViewRepresentable: UIViewRepresentable {
//    @Binding var region: MKCoordinateRegion
//    let technicianLocation: CLLocationCoordinate2D?
//    let assetLocation: CLLocationCoordinate2D
//    let assetName: String
//    let route: MKRoute?
//    let boundaryCoords: [CLLocationCoordinate2D]
//    
//    func makeUIView(context: Context) -> MKMapView {
//        let map = MKMapView()
//        map.delegate = context.coordinator
//        map.showsUserLocation = true
//        map.mapType = .standard
//        map.isRotateEnabled = true
//        map.isPitchEnabled = true
//        map.showsCompass = true
//        map.showsScale = true
//        return map
//    }
//    
//    func updateUIView(_ map: MKMapView, context: Context) {
//        map.removeOverlays(map.overlays)
//        let annotationsToRemove = map.annotations.filter { !($0 is MKUserLocation) }
//        map.removeAnnotations(annotationsToRemove)
//        
//        let assetPin = MKPointAnnotation()
//        assetPin.coordinate = assetLocation
//        assetPin.title = assetName
//        assetPin.subtitle = "Asset Location"
//        map.addAnnotation(assetPin)
//        
//        if boundaryCoords.count >= 3 {
//            let polygon = MKPolygon(coordinates: boundaryCoords, count: boundaryCoords.count)
//            map.addOverlay(polygon, level: .aboveRoads)
//        }
//        
//        if let route = route {
//            map.addOverlay(route.polyline, level: .aboveRoads)
//            let rect = route.polyline.boundingMapRect
//            if !rect.isNull && rect.size.width > 0 && rect.size.height > 0 {
//                let insetRect = rect.insetBy(dx: -rect.width * 0.2, dy: -rect.height * 0.2)
//                map.setVisibleMapRect(insetRect, animated: true)
//            }
//        } else if let techLoc = technicianLocation {
//            let minLat = min(techLoc.latitude, assetLocation.latitude)
//            let maxLat = max(techLoc.latitude, assetLocation.latitude)
//            let minLon = min(techLoc.longitude, assetLocation.longitude)
//            let maxLon = max(techLoc.longitude, assetLocation.longitude)
//            
//            let center = CLLocationCoordinate2D(
//                latitude: (minLat + maxLat) / 2,
//                longitude: (minLon + maxLon) / 2
//            )
//            let span = MKCoordinateSpan(
//                latitudeDelta: max((maxLat - minLat) * 1.5, 0.05),
//                longitudeDelta: max((maxLon - minLon) * 1.5, 0.05)
//            )
//            map.setRegion(MKCoordinateRegion(center: center, span: span), animated: true)
//        }
//    }
//    
//    func makeCoordinator() -> Coordinator { Coordinator(self) }
//    
//    class Coordinator: NSObject, MKMapViewDelegate {
//        var parent: NavigationMapViewRepresentable
//        
//        init(_ parent: NavigationMapViewRepresentable) {
//            self.parent = parent
//        }
//        
//        func mapView(_ map: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
//            if let polyline = overlay as? MKPolyline {
//                let renderer = MKPolylineRenderer(polyline: polyline)
//                renderer.strokeColor = UIColor.systemBlue
//                renderer.lineWidth = 5
//                renderer.lineDashPattern = [8, 4]
//                return renderer
//            }
//            if let polygon = overlay as? MKPolygon {
//                let renderer = MKPolygonRenderer(polygon: polygon)
//                renderer.fillColor = UIColor.systemBlue.withAlphaComponent(0.15)
//                renderer.strokeColor = UIColor.systemBlue
//                renderer.lineWidth = 2
//                return renderer
//            }
//            return MKOverlayRenderer(overlay: overlay)
//        }
//        
//        func mapView(_ map: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
//            if annotation is MKUserLocation { return nil }
//            
//            let identifier = "AssetPin"
//            var annotationView = map.dequeueReusableAnnotationView(withIdentifier: identifier) as? MKMarkerAnnotationView
//            
//            if annotationView == nil {
//                annotationView = MKMarkerAnnotationView(annotation: annotation, reuseIdentifier: identifier)
//                annotationView?.canShowCallout = true
//                annotationView?.glyphImage = UIImage(systemName: "mappin.circle.fill")
//            } else {
//                annotationView?.annotation = annotation
//            }
//            
//            annotationView?.markerTintColor = UIColor.systemRed
//            annotationView?.displayPriority = .required
//            
//            let button = UIButton(type: .detailDisclosure)
//            annotationView?.rightCalloutAccessoryView = button
//            
//            return annotationView
//        }
//        
//        func mapView(_ map: MKMapView, annotationView view: MKAnnotationView, calloutAccessoryControlTapped control: UIControl) {
//            let destination = MKMapItem(placemark: MKPlacemark(coordinate: view.annotation!.coordinate))
//            destination.name = view.annotation?.title ?? "Asset Location"
//            destination.openInMaps(launchOptions: [
//                MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeDriving
//            ])
//        }
//    }
//}
//
//// MARK: - Signature Capture View
//
//struct SignatureCaptureView: View {
//    let onSave: (UIImage, String, String?) -> Void
//    @Environment(\.dismiss) private var dismiss
//
//    @State private var canvasView = PKCanvasView()
//    @State private var clientName = ""
//    @State private var notes = ""
//
//    var body: some View {
//        NavigationStack {
//            VStack(spacing: 16) {
//                VStack(alignment: .leading, spacing: 8) {
//                    Text("Client Name").font(.subheadline.weight(.medium)).foregroundStyle(.secondary)
//                    TextField("Full name", text: $clientName)
//                        .padding(12)
//                        .background(Color(.tertiarySystemFill), in: RoundedRectangle(cornerRadius: 10))
//
//                    Text("Notes (optional)").font(.subheadline.weight(.medium)).foregroundStyle(.secondary)
//                    TextField("Additional notes", text: $notes)
//                        .padding(12)
//                        .background(Color(.tertiarySystemFill), in: RoundedRectangle(cornerRadius: 10))
//                }
//                .padding(.horizontal)
//
//                VStack(spacing: 8) {
//                    Text("Sign below").font(.subheadline.weight(.medium)).foregroundStyle(.secondary)
//                    SignatureCanvasView(canvasView: $canvasView)
//                        .frame(height: 200)
//                        .background(.white)
//                        .clipShape(RoundedRectangle(cornerRadius: 16))
//                        .overlay(RoundedRectangle(cornerRadius: 16).stroke(.secondary.opacity(0.3), lineWidth: 1))
//                        .padding(.horizontal)
//                }
//
//                HStack(spacing: 16) {
//                    Button {
//                        canvasView.drawing = PKDrawing()
//                    } label: {
//                        Label("Clear", systemImage: "trash").frame(maxWidth: .infinity)
//                    }
//                    .buttonStyle(.bordered)
//
//                    Button {
//                        let renderer = UIGraphicsImageRenderer(size: canvasView.bounds.size)
//                        let image = renderer.image { _ in
//                            canvasView.drawHierarchy(in: canvasView.bounds, afterScreenUpdates: true)
//                        }
//                        onSave(image, clientName, notes.isEmpty ? nil : notes)
//                        dismiss()
//                    } label: {
//                        Label("Save", systemImage: "checkmark.circle.fill")
//                            .font(.headline).frame(maxWidth: .infinity)
//                    }
//                    .buttonStyle(.borderedProminent)
//                    .disabled(clientName.isEmpty || canvasView.drawing.strokes.isEmpty)
//                }
//                .padding(.horizontal)
//
//                Spacer()
//            }
//            .padding(.top)
//            .navigationTitle("Client Signature")
//            .navigationBarTitleDisplayMode(.inline)
//            .toolbar {
//                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
//            }
//        }
//    }
//}
//
//struct SignatureCanvasView: UIViewRepresentable {
//    @Binding var canvasView: PKCanvasView
//
//    func makeUIView(context: Context) -> PKCanvasView {
//        canvasView.drawingPolicy = .anyInput
//        canvasView.tool = PKInkingTool(.pen, color: .black, width: 3)
//        canvasView.backgroundColor = .white
//        canvasView.isOpaque = false
//        return canvasView
//    }
//
//    func updateUIView(_ uiView: PKCanvasView, context: Context) {}
//}
import SwiftUI
import MapKit
import CoreLocation
import FirebaseFirestore
import PencilKit

// MARK: - Tech Work Order List View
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
                filterScrollView
                contentView
            }
        }
        .navigationTitle("Work Orders")
        .task {
            await vm.loadWorkOrders()
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8).delay(0.1)) {
                animateList = true
            }
        }
        .refreshable { await vm.loadWorkOrders() }
        .overlay { if vm.isLoading { TechLoadingOverlay() } }
    }

    private var filterScrollView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                WOFilterChip(title: "All", isSelected: selectedStatus == nil) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) { selectedStatus = nil }
                }
                ForEach([OrderStatus.ASSIGNED, .IN_PROGRESS, .ON_HOLD, .COMPLETED], id: \.self) { status in
                    WOFilterChip(
                        title: status.rawValue.replacingOccurrences(of: "_", with: " ").capitalized,
                        isSelected: selectedStatus == status
                    ) {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) { selectedStatus = status }
                    }
                }
            }
            .padding(.horizontal, 16).padding(.vertical, 10)
        }
    }

    @ViewBuilder
    private var contentView: some View {
        if filteredOrders.isEmpty && !vm.isLoading {
            Spacer()
            EmptyStateView(icon: "clipboard", title: "No Work Orders", subtitle: "No orders match the selected filter")
            Spacer()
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
                    Label(
                        created.dateValue().formatted(date: .abbreviated, time: .shortened),
                        systemImage: "calendar"
                    )
                    .font(.caption2).foregroundStyle(.tertiary)
                }
                Spacer()
                // Progress indicator for in-progress orders
                if order.status == .IN_PROGRESS, !order.taskCompletions.isEmpty {
                    let done = order.taskCompletions.filter { $0.completed }.count
                    let total = order.taskCompletions.count
                    HStack(spacing: 4) {
                        ProgressView(value: Double(done), total: Double(total))
                            .frame(width: 40)
                            .tint(done == total ? .green : .orange)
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
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption.weight(.semibold))
                .padding(.horizontal, 14).padding(.vertical, 8)
                .background(isSelected ? Color.blue : Color(.tertiarySystemFill), in: Capsule())
                .foregroundStyle(isSelected ? .white : .primary)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Tech Work Order Detail View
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
        self.vm = vm
        self.order = order
        _currentOrder = State(initialValue: order)
    }

    // Always use the latest version from vm.workOrders
    private var liveOrder: WorkOrder {
        vm.workOrders.first(where: { $0.id == order.id }) ?? currentOrder
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Status banner
                statusBanner
                    .padding(.horizontal, 16)

                orderInfoCard
                    .padding(.horizontal, 16)

                // Checklist
                if !liveOrder.taskCompletions.isEmpty {
                    taskChecklistCard
                        .padding(.horizontal, 16)
                }

                // Before/After photos
                imagesSection
                    .padding(.horizontal, 16)

                // Signature
                signatureSection
                    .padding(.horizontal, 16)

                // Spare parts (only when in progress)
                if liveOrder.status == .IN_PROGRESS {
                    sparePartsButton
                        .padding(.horizontal, 16)
                }

                // Navigate / Map button — always visible unless completed/cancelled
                if liveOrder.status != .COMPLETED && liveOrder.status != .CANCELLED {
                    navigateButton
                        .padding(.horizontal, 16)
                        .padding(.bottom, 32)
                }
            }
            .padding(.top, 12)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(liveOrder.orderNumber)
        .navigationBarTitleDisplayMode(.inline)
        .alert("Error", isPresented: $vm.showError) { Button("OK") {} } message: { Text(vm.errorMessage ?? "") }
        .alert("Success", isPresented: $vm.showSuccess) { Button("OK") {} } message: { Text(vm.successMessage ?? "") }
        .confirmationDialog("Complete Work Order?", isPresented: $showCompleteConfirm, titleVisibility: .visible) {
            Button("Complete") { Task { await vm.completeWorkOrder(liveOrder) } }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This will mark the work order as completed.")
        }
        .fullScreenCover(isPresented: $showNavigationMap) {
            TechMapView(vm: vm, order: liveOrder)
        }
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
            if let updated = orders.first(where: { $0.id == order.id }) {
                currentOrder = updated
            }
        }
    }

    // MARK: - Status Banner
    private var statusBanner: some View {
        HStack(spacing: 12) {
            Image(systemName: statusIcon(liveOrder.status))
                .font(.title3)
                .foregroundStyle(Color.statusColor(liveOrder.status))
            VStack(alignment: .leading, spacing: 2) {
                Text(statusTitle(liveOrder.status))
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.statusColor(liveOrder.status))
                Text(statusSubtitle(liveOrder.status))
                    .font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            StatusPill(liveOrder.status)
        }
        .padding(14)
        .background(Color.statusColor(liveOrder.status).opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.statusColor(liveOrder.status).opacity(0.2), lineWidth: 1)
        )
    }

    private func statusIcon(_ s: OrderStatus) -> String {
        switch s {
        case .ASSIGNED: return "clipboard"
        case .IN_PROGRESS: return "wrench.and.screwdriver.fill"
        case .ON_HOLD: return "pause.circle.fill"
        case .COMPLETED: return "checkmark.circle.fill"
        case .CANCELLED: return "xmark.circle.fill"
        }
    }

    private func statusTitle(_ s: OrderStatus) -> String {
        switch s {
        case .ASSIGNED: return "Awaiting Start"
        case .IN_PROGRESS: return "Work In Progress"
        case .ON_HOLD: return "On Hold"
        case .COMPLETED: return "Completed"
        case .CANCELLED: return "Cancelled"
        }
    }

    private func statusSubtitle(_ s: OrderStatus) -> String {
        switch s {
        case .ASSIGNED: return "Navigate to asset & begin work"
        case .IN_PROGRESS: return "Complete checklist & capture photos"
        case .ON_HOLD: return liveOrder.holdNote ?? "Work paused"
        case .COMPLETED: return "Work order finished"
        case .CANCELLED: return "Order was cancelled"
        }
    }

    // MARK: - Order Info Card
    private var orderInfoCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Order Details").font(.headline)
                Spacer()
                Text(liveOrder.orderNumber)
                    .font(.caption.monospaced())
                    .foregroundStyle(.secondary)
            }
            Divider()
            infoRow("Asset", liveOrder.assetName, icon: "mappin.circle.fill", color: .red)
            infoRow("Tag", liveOrder.assetTag, icon: "tag.fill", color: .orange)
            infoRow("Priority", liveOrder.priority.rawValue, icon: "exclamationmark.circle", color: priorityColor(liveOrder.priority.rawValue))
            if !liveOrder.description.isEmpty {
                Divider()
                Text(liveOrder.description).font(.subheadline).foregroundStyle(.secondary)
            }
            if let created = liveOrder.createdAt {
                Divider()
                infoRow("Created", created.dateValue().formatted(date: .abbreviated, time: .shortened), icon: "calendar", color: .blue)
            }
            if let started = liveOrder.startedAt {
                infoRow("Started", started.formatted(date: .abbreviated, time: .shortened), icon: "play.circle", color: .green)
            }
            if let completed = liveOrder.completedAt {
                infoRow("Completed", completed.formatted(date: .abbreviated, time: .shortened), icon: "checkmark.circle", color: .green)
            }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    private func priorityColor(_ rawValue: String) -> Color {
        switch rawValue.uppercased() {
        case "LOW":      return .green
        case "MEDIUM":   return .orange
        case "HIGH":     return .red
        case "CRITICAL": return .red
        default:         return .secondary
        }
    }

    // MARK: - Checklist Card
    private var taskChecklistCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Checklist").font(.headline)
                Spacer()
                let done = liveOrder.taskCompletions.filter { $0.completed }.count
                let total = liveOrder.taskCompletions.count
                HStack(spacing: 6) {
                    ProgressView(value: Double(done), total: Double(total))
                        .frame(width: 60)
                        .tint(done == total ? .green : .orange)
                    Text("\(done)/\(total)")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(done == total ? .green : .orange)
                }
            }

            if !liveOrder.checklistName.isEmpty {
                Text(liveOrder.checklistName)
                    .font(.caption).foregroundStyle(.secondary)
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

    // MARK: - Images Section
    private var imagesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Photos").font(.headline)

            if let beforeUrl = liveOrder.beforeImageUrl {
                VStack(alignment: .leading, spacing: 6) {
                    Label("Before", systemImage: "camera").font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                    RemoteImage(url: beforeUrl)
                        .frame(height: 150).frame(maxWidth: .infinity)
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
                                RemoteImage(url: url)
                                    .frame(width: 120, height: 120)
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                            }
                        }
                    }
                }
            }

            if liveOrder.status == .IN_PROGRESS {
                HStack(spacing: 10) {
                    if liveOrder.beforeImageUrl == nil {
                        Button { showBeforeCamera = true } label: {
                            Label("Before Photo", systemImage: "camera")
                                .font(.caption.weight(.semibold))
                                .frame(maxWidth: .infinity).padding(.vertical, 12)
                                .background(Color.blue.opacity(0.1), in: RoundedRectangle(cornerRadius: 10))
                                .foregroundStyle(.blue)
                        }
                        .buttonStyle(.plain)
                    }
                    Button { showAfterCamera = true } label: {
                        Label("After Photo", systemImage: "camera.fill")
                            .font(.caption.weight(.semibold))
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

    // MARK: - Signature Section
    private var signatureSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Client Signature").font(.headline)

            if let sigUrl = liveOrder.signatureImageUrl {
                RemoteImage(url: sigUrl)
                    .frame(height: 100).frame(maxWidth: .infinity)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.green.opacity(0.4), lineWidth: 1))
                if let name = liveOrder.clientName {
                    Label("Signed by \(name)", systemImage: "checkmark.seal.fill")
                        .font(.caption.weight(.medium)).foregroundStyle(.green)
                }
                // signatureNotes — only show if the property exists on your WorkOrder model.
                // If it doesn't compile, delete the 3 lines below.
                if let sigNotes = liveOrder.signatureNotes, !sigNotes.isEmpty {
                    Text(sigNotes).font(.caption).foregroundStyle(.secondary)
                }
            } else if liveOrder.status == .IN_PROGRESS {
                Button { showSignature = true } label: {
                    Label("Capture Signature", systemImage: "signature")
                        .font(.subheadline.weight(.semibold))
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

    // MARK: - Spare Parts Button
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

    // MARK: - Navigate Button (opens map with all status controls)
    private var navigateButton: some View {
        Button { showNavigationMap = true } label: {
            HStack(spacing: 12) {
                ZStack {
                    Circle().fill(Color.blue.opacity(0.15)).frame(width: 44, height: 44)
                    Image(systemName: mapButtonIcon(liveOrder.status))
                        .font(.title3).foregroundStyle(.blue)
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
        switch s {
        case .ASSIGNED: return "map.fill"
        case .IN_PROGRESS: return "pause.circle"
        case .ON_HOLD: return "play.circle"
        default: return "map.fill"
        }
    }

    private func mapButtonTitle(_ s: OrderStatus) -> String {
        switch s {
        case .ASSIGNED: return "Navigate & Begin Work"
        case .IN_PROGRESS: return "Navigate & Manage Work"
        case .ON_HOLD: return "Navigate & Resume Work"
        default: return "Open Map"
        }
    }

    // MARK: - Helpers
    private func infoRow(_ label: String, _ value: String, icon: String, color: Color) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon).font(.caption).foregroundStyle(color).frame(width: 20)
            Text(label).font(.caption.weight(.medium)).foregroundStyle(.secondary)
            Spacer()
            Text(value).font(.subheadline).lineLimit(1)
        }
    }
}

// MARK: - Task Row (extracted for clean animation)
private struct TaskRow: View {
    let task: TaskCompletion
    let isEditable: Bool
    let onToggle: () -> Void

    @State private var isAnimating = false

    var body: some View {
        HStack(spacing: 12) {
            Button {
                guard isEditable else { return }
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    isAnimating = true
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                    isAnimating = false
                    onToggle()
                }
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
            } label: {
                ZStack {
                    Circle()
                        .stroke(task.completed ? Color.green : Color(.systemGray4), lineWidth: 2)
                        .frame(width: 26, height: 26)
                    if task.completed {
                        Circle().fill(Color.green).frame(width: 20, height: 20)
                        Image(systemName: "checkmark").font(.system(size: 11, weight: .bold)).foregroundStyle(.white)
                    }
                }
                .scaleEffect(isAnimating ? 0.85 : 1.0)
            }
            .buttonStyle(.plain)
            .disabled(!isEditable)

            VStack(alignment: .leading, spacing: 2) {
                Text(task.title)
                    .font(.subheadline)
                    .strikethrough(task.completed, color: .secondary)
                    .foregroundStyle(task.completed ? .secondary : .primary)
                if let completedAt = task.completedAt {
                    Text(completedAt.formatted(date: .omitted, time: .shortened))
                        .font(.caption2).foregroundStyle(.tertiary)
                }
            }

            Spacer()
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
        .onTapGesture {
            guard isEditable else { return }
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) { isAnimating = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                isAnimating = false
                onToggle()
            }
        }
    }
}

// MARK: - ═══════════════════════════════════════════════════════════
// MARK: - TechMapView — Navigation + Status Controls (ALL-IN-ONE)
// MARK: - ═══════════════════════════════════════════════════════════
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
    @State private var transportType: Int = 1 // 0=walk, 1=drive

    // Status action sheets
    @State private var showHoldSheet = false
    @State private var holdNote = ""
    @State private var showBeginConfirm = false
    @State private var showCompleteConfirm = false
    @State private var boundaryError: String?
    @State private var showBoundaryError = false

    // Cached technician location (persists through the session)
    @State private var lastKnownLocation: CLLocationCoordinate2D?

    private var assetCoord: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: order.assetLatitude, longitude: order.assetLongitude)
    }

    private var liveOrder: WorkOrder {
        vm.workOrders.first(where: { $0.id == order.id }) ?? order
    }

    private var techLocation: CLLocationCoordinate2D? {
        locationManager.currentLocation ?? lastKnownLocation
    }

    init(vm: TechnicianViewModel, order: WorkOrder) {
        self.vm = vm
        self.order = order
        _region = State(initialValue: MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: order.assetLatitude, longitude: order.assetLongitude),
            span: MKCoordinateSpan(latitudeDelta: 0.02, longitudeDelta: 0.02)
        ))
    }

    var body: some View {
        ZStack {
            // Map
            TechMapViewRepresentable(
                region: $region,
                zoomTrigger: zoomTrigger,
                assetCoordinate: assetCoord,
                assetName: order.assetName,
                route: route,
                boundaryCoords: boundaryCoords,
                technicianLocation: techLocation
            )
            .ignoresSafeArea()

            // Top bar
            VStack(spacing: 0) {
                topBar
                Spacer()
            }

            // Right side zoom controls
            VStack {
                Spacer().frame(height: 130)
                HStack {
                    Spacer()
                    VStack(spacing: 10) {
                        zoomControls
                        recenterButton
                        transportToggle
                    }
                    .padding(.trailing, 14)
                }
                Spacer()
            }

            // Bottom panel with distance info + action buttons
            VStack(spacing: 0) {
                Spacer()
                bottomPanel
            }
        }
        .overlay { if vm.isLoading { TechLoadingOverlay() } }
        .alert("Boundary Violation", isPresented: $showBoundaryError) {
            Button("OK") {}
        } message: {
            Text(boundaryError ?? "You must be within the asset boundary.")
        }
        .sheet(isPresented: $showHoldSheet) { holdSheet }
        .confirmationDialog("Begin Work?", isPresented: $showBeginConfirm, titleVisibility: .visible) {
            Button("Begin Work") {
                Task { await performBeginWork() }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This will mark the work order as In Progress.")
        }
        .confirmationDialog("Complete Work Order?", isPresented: $showCompleteConfirm, titleVisibility: .visible) {
            Button("Complete Work Order") {
                Task { await performCompleteWork() }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This will mark the work order as completed.")
        }
        .task {
            await loadBoundary()
            calculateRoute()
            startLocationUpdates()
        }
        .onReceive(locationManager.$currentLocation) { loc in
            guard let loc = loc else { return }
            // Cache the location
            lastKnownLocation = loc
            updateDistanceAndBoundary(loc)
        }
    }

    // MARK: - Top Bar
    private var topBar: some View {
        HStack(spacing: 12) {
            Button { dismiss() } label: {
                Image(systemName: "xmark")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.white)
                    .frame(width: 40, height: 40)
                    .background(Color.black.opacity(0.65), in: Circle())
            }

            Spacer()

            VStack(spacing: 2) {
                Text(order.assetName)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                Text(order.orderNumber)
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.7))
            }
            .padding(.horizontal, 14).padding(.vertical, 8)
            .background(Color.black.opacity(0.65), in: Capsule())

            Spacer()

            // Boundary status indicator
            HStack(spacing: 6) {
                Circle()
                    .fill(boundaryCoords.isEmpty ? Color.gray : (isInsideBoundary ? Color.green : Color.red))
                    .frame(width: 8, height: 8)
                Text(boundaryCoords.isEmpty ? "No boundary" : (isInsideBoundary ? "In zone" : "Out of zone"))
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(.white)
            }
            .padding(.horizontal, 10).padding(.vertical, 6)
            .background(Color.black.opacity(0.65), in: Capsule())
        }
        .padding(.horizontal, 16)
        .padding(.top, 56)
    }

    // MARK: - Zoom Controls
    private var zoomControls: some View {
        VStack(spacing: 0) {
            Button {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                region.span.latitudeDelta = max(region.span.latitudeDelta * 0.5, 0.0001)
                region.span.longitudeDelta = max(region.span.longitudeDelta * 0.5, 0.0001)
                zoomTrigger += 1
            } label: {
                Image(systemName: "plus").font(.body.weight(.bold)).frame(width: 44, height: 44)
            }
            Divider().frame(width: 34)
            Button {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                region.span.latitudeDelta = min(region.span.latitudeDelta * 2, 0.5)
                region.span.longitudeDelta = min(region.span.longitudeDelta * 2, 0.5)
                zoomTrigger += 1
            } label: {
                Image(systemName: "minus").font(.body.weight(.bold)).frame(width: 44, height: 44)
            }
        }
        .foregroundStyle(.white)
        .background(Color.black.opacity(0.65), in: RoundedRectangle(cornerRadius: 12))
    }

    private var recenterButton: some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            if let techLoc = techLocation, let route = route {
                let rect = route.polyline.boundingMapRect
                if !rect.isNull {
                    region = MKCoordinateRegion(rect.insetBy(dx: -rect.width * 0.2, dy: -rect.height * 0.2))
                    zoomTrigger += 1
                }
            } else {
                region = MKCoordinateRegion(
                    center: assetCoord,
                    span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
                )
                zoomTrigger += 1
            }
        } label: {
            Image(systemName: "location.fill")
                .font(.body.weight(.semibold))
                .foregroundStyle(.blue)
                .frame(width: 44, height: 44)
                .background(Color.black.opacity(0.65), in: RoundedRectangle(cornerRadius: 12))
        }
    }

    private var transportToggle: some View {
        VStack(spacing: 0) {
            Button {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                transportType = 0
                calculateRoute()
            } label: {
                Image(systemName: "figure.walk")
                    .font(.body)
                    .foregroundStyle(transportType == 0 ? .blue : .white)
                    .frame(width: 44, height: 44)
            }
            Divider().frame(width: 34)
            Button {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                transportType = 1
                calculateRoute()
            } label: {
                Image(systemName: "car.fill")
                    .font(.body)
                    .foregroundStyle(transportType == 1 ? .blue : .white)
                    .frame(width: 44, height: 44)
            }
        }
        .background(Color.black.opacity(0.65), in: RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Bottom Panel
    private var bottomPanel: some View {
        VStack(spacing: 0) {
            // Distance + ETA bar
            if let techLoc = techLocation {
                HStack(spacing: 20) {
                    HStack(spacing: 6) {
                        Image(systemName: "location.fill").foregroundStyle(.blue).font(.caption)
                        Text(formatDistance(distanceToAsset)).font(.subheadline.weight(.semibold))
                        Text("away").font(.caption).foregroundStyle(.secondary)
                    }
                    if let route = route {
                        HStack(spacing: 6) {
                            Image(systemName: "clock").foregroundStyle(.orange).font(.caption)
                            Text("\(Int(route.expectedTravelTime / 60)) min").font(.subheadline.weight(.semibold))
                            Text("ETA").font(.caption).foregroundStyle(.secondary)
                        }
                    }
                    Spacer()
                    // Route refresh
                    Button {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        calculateRoute()
                    } label: {
                        Image(systemName: isLoadingRoute ? "arrow.clockwise" : "arrow.clockwise")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                    }
                    .disabled(isLoadingRoute)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(Color(.systemBackground).opacity(0.95))
                Divider()
            }

            // Action buttons based on current status
            actionButtonsPanel
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .padding(.bottom, max(safeBottomInset(), 12))
                .background(Color(.systemBackground).opacity(0.97))
        }
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .shadow(color: .black.opacity(0.15), radius: 20, y: -8)
        .padding(.horizontal, 8)
        .padding(.bottom, 4)
    }

    @ViewBuilder
    private var actionButtonsPanel: some View {
        let status = liveOrder.status
        switch status {
        case .ASSIGNED:
            mapActionButton(
                "Begin Work",
                icon: "play.fill",
                color: .blue,
                subtitle: isInsideBoundary || boundaryCoords.isEmpty ? "Tap to start" : "Must be in boundary"
            ) {
                guard checkBoundaryForAction() else { return }
                showBeginConfirm = true
            }

        case .IN_PROGRESS:
            HStack(spacing: 10) {
                mapActionButton("Hold", icon: "pause.fill", color: .purple, subtitle: "Pause work", compact: true) {
                    guard checkBoundaryForAction() else { return }
                    showHoldSheet = true
                }
                mapActionButton("Finish", icon: "checkmark.circle.fill", color: .green, subtitle: "Complete order", compact: true) {
                    guard checkBoundaryForAction() else { return }
                    showCompleteConfirm = true
                }
            }

        case .ON_HOLD:
            mapActionButton(
                "Resume Work",
                icon: "play.fill",
                color: .blue,
                subtitle: isInsideBoundary || boundaryCoords.isEmpty ? "Continue where you left off" : "Must be in boundary"
            ) {
                guard checkBoundaryForAction() else { return }
                Task { await vm.resumeWork(order: liveOrder) }
            }

        case .COMPLETED:
            HStack(spacing: 8) {
                Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
                Text("Work order completed").font(.subheadline.weight(.medium)).foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)

        case .CANCELLED:
            HStack(spacing: 8) {
                Image(systemName: "xmark.circle.fill").foregroundStyle(.red)
                Text("Work order cancelled").font(.subheadline.weight(.medium)).foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
        }
    }

    private func mapActionButton(
        _ title: String,
        icon: String,
        color: Color,
        subtitle: String,
        compact: Bool = false,
        action: @escaping () -> Void
    ) -> some View {
        Button {
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            action()
        } label: {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(compact ? .subheadline : .body)
                    .frame(width: compact ? 20 : 24)
                VStack(alignment: .leading, spacing: 1) {
                    Text(title).font(.subheadline.weight(.bold))
                    Text(subtitle).font(.caption).opacity(0.85)
                }
                if !compact { Spacer() }
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, compact ? 12 : 16)
            .padding(.horizontal, 16)
            .background(color, in: RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(.plain)
    }

    // MARK: - Hold Sheet
    private var holdSheet: some View {
        NavigationStack {
            VStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Reason for hold").font(.subheadline.weight(.medium))
                    TextField("Describe why work is being paused…", text: $holdNote, axis: .vertical)
                        .lineLimit(3...6)
                        .padding(12)
                        .background(Color(.tertiarySystemFill), in: RoundedRectangle(cornerRadius: 10))
                }
                .padding(.horizontal)

                Button {
                    guard let orderId = liveOrder.id else { return }
                    Task {
                        await vm.holdWork(orderId: orderId, note: holdNote)
                        holdNote = ""
                        showHoldSheet = false
                    }
                } label: {
                    Text("Put On Hold")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(holdNote.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? Color(.systemGray4) : Color.purple, in: RoundedRectangle(cornerRadius: 14))
                        .foregroundStyle(holdNote.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? Color(.systemGray) : .white)
                }
                .buttonStyle(.plain)
                .disabled(holdNote.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .padding(.horizontal)

                Spacer()
            }
            .padding(.top, 20)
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

    // MARK: - Actions
    private func performBeginWork() async {
        guard let loc = techLocation else {
            boundaryError = "Unable to get your current location. Please enable GPS."
            showBoundaryError = true
            return
        }

        let success = await vm.beginWork(order: liveOrder, currentLocation: loc)
        if !success {
            // The vm already set the error message
        }
    }

    private func performCompleteWork() async {
        guard let loc = techLocation else {
            boundaryError = "Unable to get your current location."
            showBoundaryError = true
            return
        }

        if !boundaryCoords.isEmpty {
            let inside = GeofenceHelper.isPointInside(loc, polygon: boundaryCoords)
            if !inside {
                await sendBoundaryViolationNotification()
                boundaryError = "You must be within the asset boundary to complete the work order."
                showBoundaryError = true
                return
            }
        }

        await vm.completeWorkOrder(liveOrder)
    }

    private func checkBoundaryForAction() -> Bool {
        guard !boundaryCoords.isEmpty else { return true } // No boundary = no restriction
        guard let loc = techLocation else {
            boundaryError = "Unable to determine your location. Please enable GPS."
            showBoundaryError = true
            return false
        }
        let inside = GeofenceHelper.isPointInside(loc, polygon: boundaryCoords)
        if !inside {
            let dist = Int(distanceToAsset)
            boundaryError = "You are approximately \(dist < 1000 ? "\(dist)m" : String(format: "%.1fkm", Double(dist)/1000)) from the asset boundary. Please move inside the boundary to perform this action."
            showBoundaryError = true
            return false
        }
        return true
    }

    private func sendBoundaryViolationNotification() async {
        let notif = AppNotification(
            userId: liveOrder.supervisorId,
            title: "Boundary Violation",
            message: "\(liveOrder.technicianName) attempted action on \(liveOrder.orderNumber) outside asset boundary",
            type: "BOUNDARY_VIOLATION",
            relatedId: liveOrder.id,
            isRead: false
        )
        try? await FirestoreService.shared.createNotification(notif)
    }

    // MARK: - Location & Route
    private func startLocationUpdates() {
        LocationManagerService.shared.startUpdating()
        if let loc = LocationManagerService.shared.currentLocation {
            lastKnownLocation = loc
            updateDistanceAndBoundary(loc)
        }
    }

    private func updateDistanceAndBoundary(_ loc: CLLocationCoordinate2D) {
        distanceToAsset = LocationManagerService.distance(from: loc, to: assetCoord)
        if !boundaryCoords.isEmpty {
            isInsideBoundary = GeofenceHelper.isPointInside(loc, polygon: boundaryCoords)
        }
    }

    private func loadBoundary() async {
        if let asset = try? await FirestoreService.shared.getAsset(id: order.assetId),
           let coords = asset.polygonCoordinates, !coords.isEmpty {
            boundaryCoords = coords
            if let loc = techLocation {
                isInsideBoundary = GeofenceHelper.isPointInside(loc, polygon: boundaryCoords)
            }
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

        MKDirections(request: request).calculate { response, error in
            DispatchQueue.main.async {
                self.isLoadingRoute = false
                if let route = response?.routes.first {
                    self.route = route
                    let rect = route.polyline.boundingMapRect
                    if !rect.isNull && rect.size.width > 0 {
                        self.region = MKCoordinateRegion(rect.insetBy(dx: -rect.width * 0.25, dy: -rect.height * 0.25))
                        self.zoomTrigger += 1
                    }
                }
            }
        }
    }

    private func formatDistance(_ meters: Double) -> String {
        if meters < 1000 {
            return "\(Int(meters))m"
        } else {
            return String(format: "%.1f km", meters / 1000)
        }
    }

    private func safeBottomInset() -> CGFloat {
        guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = scene.windows.first else { return 0 }
        return window.safeAreaInsets.bottom
    }
}

// MARK: - Tech Map UIViewRepresentable
struct TechMapViewRepresentable: UIViewRepresentable {
    @Binding var region: MKCoordinateRegion
    var zoomTrigger: Int
    let assetCoordinate: CLLocationCoordinate2D
    let assetName: String
    let route: MKRoute?
    let boundaryCoords: [CLLocationCoordinate2D]
    let technicianLocation: CLLocationCoordinate2D?

    func makeUIView(context: Context) -> MKMapView {
        let map = MKMapView()
        map.delegate = context.coordinator
        map.showsUserLocation = true
        map.mapType = .mutedStandard
        map.isRotateEnabled = true
        map.isPitchEnabled = false
        map.showsCompass = false
        map.showsScale = true
        map.pointOfInterestFilter = .excludingAll
        map.setRegion(region, animated: false)
        context.coordinator.mapView = map
        return map
    }

    func updateUIView(_ map: MKMapView, context: Context) {
        let coord = context.coordinator
        if coord.lastZoomTrigger != zoomTrigger {
            coord.lastZoomTrigger = zoomTrigger
            map.setRegion(region, animated: true)
        }

        map.removeOverlays(map.overlays)
        let existing = map.annotations.filter { !($0 is MKUserLocation) }
        map.removeAnnotations(existing)

        // Asset pin
        let assetPin = AssetPinAnnotation()
        assetPin.coordinate = assetCoordinate
        assetPin.title = assetName
        map.addAnnotation(assetPin)

        // Boundary polygon
        if boundaryCoords.count >= 3 {
            map.addOverlay(MKPolygon(coordinates: boundaryCoords, count: boundaryCoords.count), level: .aboveRoads)
        }

        // Route polyline
        if let route = route {
            map.addOverlay(route.polyline, level: .aboveRoads)
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    class Coordinator: NSObject, MKMapViewDelegate {
        var parent: TechMapViewRepresentable
        var lastZoomTrigger: Int = 0
        weak var mapView: MKMapView?

        init(_ parent: TechMapViewRepresentable) { self.parent = parent }

        func mapView(_ map: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
            if let polygon = overlay as? MKPolygon {
                let r = MKPolygonRenderer(polygon: polygon)
                r.fillColor = UIColor.systemBlue.withAlphaComponent(0.12)
                r.strokeColor = UIColor.systemBlue
                r.lineWidth = 2.5
                r.lineDashPattern = [6, 3]
                return r
            }
            if let polyline = overlay as? MKPolyline {
                let r = MKPolylineRenderer(polyline: polyline)
                r.strokeColor = UIColor.systemBlue
                r.lineWidth = 5
                r.lineJoin = .round
                r.lineCap = .round
                return r
            }
            return MKOverlayRenderer(overlay: overlay)
        }

        func mapView(_ map: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
            if annotation is MKUserLocation { return nil }
            if annotation is AssetPinAnnotation {
                let id = "AssetPin"
                let v = (map.dequeueReusableAnnotationView(withIdentifier: id) as? MKMarkerAnnotationView)
                    ?? MKMarkerAnnotationView(annotation: annotation, reuseIdentifier: id)
                v.annotation = annotation
                v.markerTintColor = .systemRed
                v.glyphImage = UIImage(systemName: "mappin.circle.fill")
                v.displayPriority = .required
                v.titleVisibility = .visible
                v.canShowCallout = true
                return v
            }
            return nil
        }

        func mapView(_ map: MKMapView, regionDidChangeAnimated animated: Bool) {
            DispatchQueue.main.async { self.parent.region = map.region }
        }
    }
}

// MARK: - Tech Loading Overlay (scoped to this file — avoids conflict with SharedComponents)
private struct TechLoadingOverlay: View {
    var body: some View {
        ZStack {
            Color.black.opacity(0.25).ignoresSafeArea()
            ProgressView()
                .tint(.white)
                .scaleEffect(1.2)
                .padding(20)
                .background(Color.black.opacity(0.6), in: RoundedRectangle(cornerRadius: 12))
        }
    }
}
