//
//  TechWorkOrderViews.swift
//  CAFMField
//
//  FIXED: line 375 - 'await' cannot appear to the right of ??
//  Split nil-coalescing into explicit if/else for async call
//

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
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        WOFilterChip(title: "All", isSelected: selectedStatus == nil) { withAnimation { selectedStatus = nil } }
                        WOFilterChip(title: "Assigned", isSelected: selectedStatus == .ASSIGNED) { withAnimation { selectedStatus = .ASSIGNED } }
                        WOFilterChip(title: "In Progress", isSelected: selectedStatus == .IN_PROGRESS) { withAnimation { selectedStatus = .IN_PROGRESS } }
                        WOFilterChip(title: "On Hold", isSelected: selectedStatus == .ON_HOLD) { withAnimation { selectedStatus = .ON_HOLD } }
                        WOFilterChip(title: "Completed", isSelected: selectedStatus == .COMPLETED) { withAnimation { selectedStatus = .COMPLETED } }
                    }
                    .padding(.horizontal, 16).padding(.vertical, 10)
                }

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
        .navigationTitle("Work Orders")
        .task {
            await vm.loadWorkOrders()
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8).delay(0.1)) { animateList = true }
        }
        .refreshable { await vm.loadWorkOrders() }
        .loadingOverlay(vm.isLoading)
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
                Text(order.status.rawValue.replacingOccurrences(of: "_", with: " "))
                    .font(.caption2.weight(.bold)).textCase(.uppercase)
                    .padding(.horizontal, 8).padding(.vertical, 4)
                    .background(Color.statusColor(order.status).opacity(0.12), in: Capsule())
                    .foregroundStyle(Color.statusColor(order.status))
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
                Image(systemName: "chevron.right").font(.caption.weight(.semibold)).foregroundStyle(.tertiary)
            }
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
    }
}

struct WOFilterChip: View {
    let title: String; let isSelected: Bool; let action: () -> Void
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

    @State private var showNavigationMap = false
    @State private var showBeforeCamera = false
    @State private var showAfterCamera = false
    @State private var showSignature = false
    @State private var showSparePartsRequest = false
    @State private var showHoldSheet = false
    @State private var holdNote = ""
    @State private var showCompleteConfirm = false
    @State private var pickedImage: UIImage?

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                orderInfoCard.padding(.horizontal, 16)

                if !order.taskCompletions.isEmpty {
                    taskChecklistCard.padding(.horizontal, 16)
                }

                imagesSection.padding(.horizontal, 16)
                signatureSection.padding(.horizontal, 16)
                actionButtons.padding(.horizontal, 16).padding(.bottom, 24)
            }
            .padding(.top, 12)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(order.orderNumber)
        .navigationBarTitleDisplayMode(.inline)
        .alert("Error", isPresented: $vm.showError) { Button("OK") {} } message: { Text(vm.errorMessage ?? "") }
        .alert("Success", isPresented: $vm.showSuccess) { Button("OK") {} } message: { Text(vm.successMessage ?? "") }
        .confirmationDialog("Complete Work Order?", isPresented: $showCompleteConfirm, titleVisibility: .visible) {
            Button("Complete") { Task { await vm.completeWorkOrder(order) } }
            Button("Cancel", role: .cancel) {}
        } message: { Text("This will mark the work order as completed.") }
        .sheet(isPresented: $showHoldSheet) { holdSheet }
        .sheet(isPresented: $showNavigationMap) {
            NavigationMapView(order: order)
        }
        .sheet(isPresented: $showBeforeCamera) {
            ImagePicker(image: $pickedImage) { img in
                Task { await vm.captureBeforeImage(orderId: order.id ?? "", image: img) }
            }
        }
        .sheet(isPresented: $showAfterCamera) {
            ImagePicker(image: $pickedImage) { img in
                Task { await vm.addAfterImage(orderId: order.id ?? "", image: img, existingUrls: order.afterImageUrls) }
            }
        }
        .sheet(isPresented: $showSignature) {
            SignatureCaptureView { image, clientName, notes in
                Task { await vm.saveSignature(orderId: order.id ?? "", signatureImage: image, clientName: clientName, notes: notes) }
            }
        }
        .sheet(isPresented: $showSparePartsRequest) {
            SparePartRequestFormView(vm: vm, order: order)
        }
        .loadingOverlay(vm.isLoading)
    }

    // MARK: - Order Info Card
    private var orderInfoCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(order.orderNumber).font(.headline)
                Spacer()
                Text(order.status.rawValue.replacingOccurrences(of: "_", with: " "))
                    .font(.caption2.weight(.bold)).textCase(.uppercase)
                    .padding(.horizontal, 8).padding(.vertical, 4)
                    .background(Color.statusColor(order.status).opacity(0.12), in: Capsule())
                    .foregroundStyle(Color.statusColor(order.status))
            }
            Divider()
            infoRow("Asset", order.assetName, icon: "mappin.circle.fill")
            infoRow("Tag", order.assetTag, icon: "tag.fill")
            infoRow("Technician", order.technicianName, icon: "person.fill")
            infoRow("Priority", order.priority.rawValue, icon: "exclamationmark.circle")
            if !order.description.isEmpty {
                Divider()
                Text(order.description).font(.subheadline)
            }
            if let created = order.createdAt {
                infoRow("Created", created.dateValue().formatted(date: .abbreviated, time: .shortened), icon: "calendar")
            }
            if let started = order.startedAt {
                infoRow("Started", started.formatted(date: .abbreviated, time: .shortened), icon: "play.circle")
            }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Checklist
    private var taskChecklistCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Checklist: \(order.checklistName)").font(.headline)
                Spacer()
                let done = order.taskCompletions.filter { $0.completed }.count
                Text("\(done)/\(order.taskCompletions.count)")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(done == order.taskCompletions.count ? .green : .orange)
            }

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
                if task.id != order.taskCompletions.last?.id { Divider() }
            }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Images Section
    private var imagesSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Photos").font(.headline)

            if let beforeUrl = order.beforeImageUrl {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Before").font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                    RemoteImage(url: beforeUrl)
                        .frame(height: 120).frame(maxWidth: .infinity)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }

            if !order.afterImageUrls.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text("After").font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(order.afterImageUrls, id: \.self) { url in
                                RemoteImage(url: url)
                                    .frame(width: 100, height: 100)
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                            }
                        }
                    }
                }
            }

            if order.status == .IN_PROGRESS {
                HStack(spacing: 10) {
                    if order.beforeImageUrl == nil {
                        Button { showBeforeCamera = true } label: {
                            Label("Before Photo", systemImage: "camera")
                                .font(.caption.weight(.medium))
                                .frame(maxWidth: .infinity).padding(.vertical, 10)
                        }
                        .buttonStyle(.bordered)
                    }
                    Button { showAfterCamera = true } label: {
                        Label("After Photo", systemImage: "camera.fill")
                            .font(.caption.weight(.medium))
                            .frame(maxWidth: .infinity).padding(.vertical, 10)
                    }
                    .buttonStyle(.bordered)
                }
            }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Signature Section
    private var signatureSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Client Signature").font(.headline)

            if let sigUrl = order.signatureImageUrl {
                RemoteImage(url: sigUrl)
                    .frame(height: 80).frame(maxWidth: .infinity)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                if let name = order.clientName {
                    Text("Signed by: \(name)").font(.caption).foregroundStyle(.secondary)
                }
            } else if order.status == .IN_PROGRESS {
                Button { showSignature = true } label: {
                    Label("Capture Signature", systemImage: "pencil.tip.crop.circle")
                        .font(.subheadline.weight(.medium))
                        .frame(maxWidth: .infinity).padding(.vertical, 12)
                }
                .buttonStyle(.bordered)
            } else {
                Text("No signature captured").font(.caption).foregroundStyle(.tertiary)
            }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Action Buttons
    private var actionButtons: some View {
        VStack(spacing: 10) {
            switch order.status {
            case .ASSIGNED:
                actionBtn("Navigate to Asset", icon: "map.fill", color: .teal) {
                    showNavigationMap = true
                }

                actionBtn("Begin Work", icon: "play.fill", color: .blue) {
                    Task {
                        if let loc = LocationManagerService.shared.currentLocation {
                            let success = await vm.beginWork(order: order, currentLocation: loc)
                            if !success {
                                await sendBoundaryViolationNotification()
                            }
                        } else {
                            if let loc = await LocationManagerService.shared.getCurrentLocation() {
                                let success = await vm.beginWork(order: order, currentLocation: loc)
                                if !success { await sendBoundaryViolationNotification() }
                            }
                        }
                    }
                }

            case .IN_PROGRESS:
                actionBtn("Put On Hold", icon: "pause.fill", color: .purple) { showHoldSheet = true }
                actionBtn("Request Spare Parts", icon: "shippingbox.fill", color: .orange) { showSparePartsRequest = true }

                // FIXED: Split the nil-coalescing + await into if/else
                actionBtn("Complete Work Order", icon: "checkmark.circle.fill", color: .green) {
                    Task {
                        // Get current location — cannot use ?? with await
                        var currentLoc = LocationManagerService.shared.currentLocation
                        if currentLoc == nil {
                            currentLoc = await LocationManagerService.shared.getCurrentLocation()
                        }

                        if let loc = currentLoc {
                            let asset = try? await FirestoreService.shared.getAsset(id: order.assetId)
                            if let polygon = asset?.polygonCoordinates, !polygon.isEmpty {
                                let inside = GeofenceHelper.isPointInside(loc, polygon: polygon)
                                if !inside {
                                    await sendBoundaryViolationNotification()
                                    vm.errorMessage = "You must be within the asset boundary to complete work."
                                    vm.showError = true
                                    return
                                }
                            }
                        }
                        showCompleteConfirm = true
                    }
                }

            case .ON_HOLD:
                if let note = order.holdNote, !note.isEmpty {
                    HStack(spacing: 8) {
                        Image(systemName: "note.text").foregroundStyle(.purple)
                        Text("Hold reason: \(note)").font(.caption).foregroundStyle(.secondary)
                    }
                    .padding(12).frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.purple.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
                }
                actionBtn("Resume Work", icon: "play.fill", color: .blue) {
                    Task { await vm.resumeWork(order: order) }
                }

            case .COMPLETED:
                HStack(spacing: 8) {
                    Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
                    Text("This work order has been completed").font(.subheadline).foregroundStyle(.secondary)
                }
                .padding(14).frame(maxWidth: .infinity)
                .background(Color.green.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))

            case .CANCELLED:
                HStack(spacing: 8) {
                    Image(systemName: "xmark.circle.fill").foregroundStyle(.red)
                    Text("This work order has been cancelled").font(.subheadline).foregroundStyle(.secondary)
                }
                .padding(14).frame(maxWidth: .infinity)
                .background(Color.red.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
            }
        }
    }

    // MARK: - Hold Sheet
    private var holdSheet: some View {
        NavigationStack {
            Form {
                Section("Reason for Hold") {
                    TextField("Enter reason…", text: $holdNote, axis: .vertical).lineLimit(3...6)
                }
                Section {
                    Button {
                        guard let orderId = order.id else { return }
                        Task { await vm.holdWork(orderId: orderId, note: holdNote); showHoldSheet = false; holdNote = "" }
                    } label: {
                        HStack { Spacer(); Text("Put On Hold").font(.headline); Spacer() }
                    }
                    .disabled(holdNote.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .listRowBackground(Color.purple).foregroundStyle(.white)
                }
            }
            .navigationTitle("Hold Work Order").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { showHoldSheet = false } }
            }
        }
        .presentationDetents([.medium])
    }

    // MARK: - Helpers
    private func actionBtn(_ title: String, icon: String, color: Color, action: @escaping () -> Void) -> some View {
        Button {
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            action()
        } label: {
            HStack(spacing: 8) {
                Image(systemName: icon)
                Text(title).font(.subheadline.weight(.semibold))
            }
            .frame(maxWidth: .infinity).padding(.vertical, 14)
            .background(color, in: RoundedRectangle(cornerRadius: 14))
            .foregroundStyle(.white)
        }
        .buttonStyle(.plain)
    }

    private func infoRow(_ label: String, _ value: String, icon: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon).font(.caption).foregroundStyle(.secondary).frame(width: 20)
            Text(label).font(.caption.weight(.medium)).foregroundStyle(.secondary)
            Spacer()
            Text(value).font(.subheadline).lineLimit(1)
        }
    }

    private func sendBoundaryViolationNotification() async {
        let notif = AppNotification(
            userId: order.supervisorId,
            title: "Boundary Violation",
            message: "\(order.technicianName) attempted to start/finish \(order.orderNumber) outside asset boundary",
            type: "BOUNDARY_VIOLATION",
            relatedId: order.id,
            isRead: false
        )
        try? await FirestoreService.shared.createNotification(notif)
    }
}

// MARK: - Navigation Map View

struct NavigationMapView: View {
    let order: WorkOrder
    @Environment(\.dismiss) private var dismiss
    @StateObject private var locationManager = LocationManagerService.shared
    @State private var region: MKCoordinateRegion
    @State private var route: MKRoute?
    @State private var isInsideBoundary = false
    @State private var boundaryCoords: [CLLocationCoordinate2D] = []

    init(order: WorkOrder) {
        self.order = order
        let center = CLLocationCoordinate2D(latitude: order.assetLatitude, longitude: order.assetLongitude)
        _region = State(initialValue: MKCoordinateRegion(center: center, span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)))
    }

    var body: some View {
        NavigationStack {
            ZStack {
                NavigationMapRepresentable(
                    region: $region,
                    technicianLocation: locationManager.currentLocation,
                    assetLocation: CLLocationCoordinate2D(latitude: order.assetLatitude, longitude: order.assetLongitude),
                    route: route,
                    boundaryCoords: boundaryCoords
                )
                .ignoresSafeArea()

                VStack {
                    Spacer()
                    VStack(spacing: 8) {
                        HStack {
                            Image(systemName: "mappin.circle.fill").foregroundStyle(.red)
                            Text(order.assetName).font(.subheadline.weight(.semibold))
                            Spacer()
                            if isInsideBoundary {
                                HStack(spacing: 4) {
                                    Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
                                    Text("Inside boundary").font(.caption.weight(.medium)).foregroundStyle(.green)
                                }
                            } else {
                                HStack(spacing: 4) {
                                    Image(systemName: "xmark.circle.fill").foregroundStyle(.red)
                                    Text("Outside boundary").font(.caption.weight(.medium)).foregroundStyle(.red)
                                }
                            }
                        }
                        if let techLoc = locationManager.currentLocation {
                            let dist = GeofenceHelper.distance(
                                from: techLoc,
                                to: CLLocationCoordinate2D(latitude: order.assetLatitude, longitude: order.assetLongitude)
                            )
                            Text("Distance: \(Int(dist)) meters")
                                .font(.caption).foregroundStyle(.secondary)
                        }
                    }
                    .padding(16)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
                    .padding(.horizontal, 16)
                    .padding(.bottom, 24)
                }
            }
            .navigationTitle("Navigate to Asset")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
            }
            .task {
                await loadBoundary()
                calculateRoute()
            }
            .onChange(of: locationManager.currentLocation?.latitude) { _ in
                checkBoundary()
            }
        }
    }

    private func loadBoundary() async {
        if let asset = try? await FirestoreService.shared.getAsset(id: order.assetId),
           let coords = asset.polygonCoordinates {
            boundaryCoords = coords
        }
    }

    private func calculateRoute() {
        guard let techLoc = locationManager.currentLocation else { return }
        let request = MKDirections.Request()
        request.source = MKMapItem(placemark: MKPlacemark(coordinate: techLoc))
        request.destination = MKMapItem(placemark: MKPlacemark(coordinate: CLLocationCoordinate2D(latitude: order.assetLatitude, longitude: order.assetLongitude)))
        request.transportType = .walking

        MKDirections(request: request).calculate { response, _ in
            if let r = response?.routes.first {
                self.route = r
                self.region = MKCoordinateRegion(r.polyline.boundingMapRect.insetBy(dx: -500, dy: -500))
            }
        }
    }

    private func checkBoundary() {
        guard let loc = locationManager.currentLocation, !boundaryCoords.isEmpty else {
            isInsideBoundary = false
            return
        }
        isInsideBoundary = GeofenceHelper.isPointInside(loc, polygon: boundaryCoords)
    }
}

// MARK: - Navigation Map UIViewRepresentable

struct NavigationMapRepresentable: UIViewRepresentable {
    @Binding var region: MKCoordinateRegion
    let technicianLocation: CLLocationCoordinate2D?
    let assetLocation: CLLocationCoordinate2D
    let route: MKRoute?
    let boundaryCoords: [CLLocationCoordinate2D]

    func makeUIView(context: Context) -> MKMapView {
        let map = MKMapView()
        map.delegate = context.coordinator
        map.showsUserLocation = true
        map.mapType = .standard
        map.setRegion(region, animated: false)
        return map
    }

    func updateUIView(_ map: MKMapView, context: Context) {
        map.removeOverlays(map.overlays)
        map.removeAnnotations(map.annotations.filter { !($0 is MKUserLocation) })

        let assetPin = MKPointAnnotation()
        assetPin.coordinate = assetLocation
        assetPin.title = "Asset Location"
        map.addAnnotation(assetPin)

        if boundaryCoords.count >= 3 {
            let polygon = MKPolygon(coordinates: boundaryCoords, count: boundaryCoords.count)
            map.addOverlay(polygon, level: .aboveRoads)
        }

        if let route = route {
            map.addOverlay(route.polyline, level: .aboveRoads)
        }

        map.setRegion(region, animated: true)
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    class Coordinator: NSObject, MKMapViewDelegate {
        func mapView(_ map: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
            if let polyline = overlay as? MKPolyline {
                let r = MKPolylineRenderer(polyline: polyline)
                r.strokeColor = .systemBlue
                r.lineWidth = 4
                r.lineDashPattern = [8, 4]
                return r
            }
            if let polygon = overlay as? MKPolygon {
                let r = MKPolygonRenderer(polygon: polygon)
                r.fillColor = UIColor.systemBlue.withAlphaComponent(0.1)
                r.strokeColor = .systemBlue
                r.lineWidth = 2
                return r
            }
            return MKOverlayRenderer(overlay: overlay)
        }

        func mapView(_ map: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
            if annotation is MKUserLocation { return nil }
            let id = "AssetPin"
            let v = (map.dequeueReusableAnnotationView(withIdentifier: id) as? MKMarkerAnnotationView)
                ?? MKMarkerAnnotationView(annotation: annotation, reuseIdentifier: id)
            v.annotation = annotation
            v.markerTintColor = .systemRed
            v.glyphImage = UIImage(systemName: "mappin.circle.fill")
            v.displayPriority = .required
            return v
        }
    }
}

// MARK: - Signature Capture View

struct SignatureCaptureView: View {
    let onSave: (UIImage, String, String?) -> Void
    @Environment(\.dismiss) private var dismiss

    @State private var canvasView = PKCanvasView()
    @State private var clientName = ""
    @State private var notes = ""

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Client Name").font(.subheadline.weight(.medium)).foregroundStyle(.secondary)
                    TextField("Full name", text: $clientName)
                        .padding(12)
                        .background(Color(.tertiarySystemFill), in: RoundedRectangle(cornerRadius: 10))

                    Text("Notes (optional)").font(.subheadline.weight(.medium)).foregroundStyle(.secondary)
                    TextField("Additional notes", text: $notes)
                        .padding(12)
                        .background(Color(.tertiarySystemFill), in: RoundedRectangle(cornerRadius: 10))
                }
                .padding(.horizontal)

                VStack(spacing: 8) {
                    Text("Sign below").font(.subheadline.weight(.medium)).foregroundStyle(.secondary)
                    SignatureCanvasView(canvasView: $canvasView)
                        .frame(height: 200)
                        .background(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .overlay(RoundedRectangle(cornerRadius: 16).stroke(.secondary.opacity(0.3), lineWidth: 1))
                        .padding(.horizontal)
                }

                HStack(spacing: 16) {
                    Button {
                        canvasView.drawing = PKDrawing()
                    } label: {
                        Label("Clear", systemImage: "trash").frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)

                    Button {
                        let renderer = UIGraphicsImageRenderer(size: canvasView.bounds.size)
                        let image = renderer.image { _ in
                            canvasView.drawHierarchy(in: canvasView.bounds, afterScreenUpdates: true)
                        }
                        onSave(image, clientName, notes.isEmpty ? nil : notes)
                        dismiss()
                    } label: {
                        Label("Save", systemImage: "checkmark.circle.fill")
                            .font(.headline).frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(clientName.isEmpty || canvasView.drawing.strokes.isEmpty)
                }
                .padding(.horizontal)

                Spacer()
            }
            .padding(.top)
            .navigationTitle("Client Signature")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
            }
        }
    }
}

struct SignatureCanvasView: UIViewRepresentable {
    @Binding var canvasView: PKCanvasView

    func makeUIView(context: Context) -> PKCanvasView {
        canvasView.drawingPolicy = .anyInput
        canvasView.tool = PKInkingTool(.pen, color: .black, width: 3)
        canvasView.backgroundColor = .white
        canvasView.isOpaque = false
        return canvasView
    }

    func updateUIView(_ uiView: PKCanvasView, context: Context) {}
}
