//
//import SwiftUI
//import MapKit
//import CoreLocation
//
//
//struct SupervisorAssetListView: View {
//    @ObservedObject var vm: SupervisorViewModel
//    @State private var selectedCompanyId: String = ""
//    @State private var selectedContractId: String = ""
//    @State private var boundaryAsset: Asset?
//    @State private var animateCards = false
//    @State private var searchText = ""
//    @State private var currentPage = 1
//    private let pageSize = 5
//
//    private var filteredContracts: [Contract] {
//        guard !selectedCompanyId.isEmpty else { return [] }
//        return vm.contracts.filter { $0.companyId == selectedCompanyId }
//    }
//
//    private var contractAssets: [Asset] {
//        guard !selectedContractId.isEmpty else { return [] }
//        return vm.assets.filter { $0.contractId == selectedContractId }
//    }
//
//    private var filtered: [Asset] {
//        if searchText.isEmpty { return contractAssets }
//        return contractAssets.filter {
//            $0.assetTag.localizedCaseInsensitiveContains(searchText) ||
//            $0.name.localizedCaseInsensitiveContains(searchText)
//        }
//    }
//
//    private var paged: [Asset] {
//        let s = (currentPage - 1) * pageSize
//        let e = min(s + pageSize, filtered.count)
//        guard s < filtered.count else { return [] }
//        return Array(filtered[s..<e])
//    }
//
//    private var totalPages: Int {
//        max(1, Int(ceil(Double(filtered.count) / Double(pageSize))))
//    }
//
//    var body: some View {
//        NavigationStack {
//            ZStack {
//                AppBackground()
//                VStack(spacing: 0) {
//                    VStack(spacing: 10) {
//                        filterMenu(icon: "building.2.fill",
//                                   placeholder: "Select company…",
//                                   selection: $selectedCompanyId,
//                                   items: vm.companies.map { ($0.id ?? "", $0.companyName) })
//
//                        filterMenu(icon: "doc.text.fill",
//                                   placeholder: "Select contract…",
//                                   selection: $selectedContractId,
//                                   items: filteredContracts.map { ($0.id ?? "", $0.contractName) })
//                            .disabled(selectedCompanyId.isEmpty)
//                            .opacity(selectedCompanyId.isEmpty ? 0.5 : 1)
//
//                        if !selectedContractId.isEmpty {
//                            ThemedSearchBar(text: $searchText, placeholder: "Search by asset tag or name…")
//                        }
//                    }
//                    .padding(.horizontal, 16)
//                    .padding(.top, 12)
//                    .padding(.bottom, 10)
//
//                    if selectedContractId.isEmpty {
//                        Spacer()
//                        DarkEmptyState(icon: "line.3.horizontal.decrease.circle",
//                                       title: "Select Filters",
//                                       subtitle: "Choose a company and contract to view assets")
//                        Spacer()
//                    } else if contractAssets.isEmpty && !vm.isLoading {
//                        Spacer()
//                        DarkEmptyState(icon: "mappin.slash",
//                                       title: "No Assets Found",
//                                       subtitle: "No assets have been registered under this contract")
//                        Spacer()
//                    } else {
//                        HStack {
//                            Text("\(filtered.count) asset\(filtered.count == 1 ? "" : "s")")
//                                .font(.caption)
//                                .foregroundColor(AppTheme.textSecondary)
//                            Spacer()
//                        }
//                        .padding(.horizontal, 20)
//                        .padding(.bottom, 4)
//
//                        if paged.isEmpty {
//                            Spacer()
//                            DarkEmptyState(icon: "magnifyingglass",
//                                           title: "No Matches",
//                                           subtitle: "Try a different asset tag or name")
//                            Spacer()
//                        } else {
//                            ScrollView {
//                                LazyVStack(spacing: 14) {
//                                    ForEach(Array(paged.enumerated()), id: \.element.id) { index, asset in
//                                        AssetCard(asset: asset) { boundaryAsset = asset }
//                                            .offset(y: animateCards ? 0 : 20)
//                                            .opacity(animateCards ? 1 : 0)
//                                            .animation(
//                                                .spring(response: 0.45, dampingFraction: 0.8)
//                                                    .delay(Double(index) * 0.05),
//                                                value: animateCards
//                                            )
//                                    }
//                                }
//                                .padding(16)
//                            }
//                        }
//
//                        PaginationView(currentPage: currentPage, totalPages: totalPages) { page in
//                            currentPage = page
//                        }
//                        .background(AppTheme.bgTop)
//                    }
//                }
//            }
//            .navigationTitle("Assets")
//            .navigationBarTitleDisplayMode(.large)
//            .preferredColorScheme(.dark)
//            .toolbarBackground(AppTheme.bgTop, for: .navigationBar)
//            .toolbarBackground(.visible, for: .navigationBar)
//            .toolbarColorScheme(.dark, for: .navigationBar)
//            .onChange(of: selectedCompanyId) { _ in
//                selectedContractId = ""
//                searchText = ""
//                currentPage = 1
//                animateCards = false
//            }
//            .onChange(of: selectedContractId) { _ in
//                searchText = ""
//                currentPage = 1
//                if !selectedContractId.isEmpty {
//                    animateCards = false
//                    Task {
//                        await vm.loadAssets(contractId: selectedContractId)
//                        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
//                            animateCards = true
//                        }
//                    }
//                }
//            }
//            .onChange(of: searchText) { _ in currentPage = 1 }
//            .task {
//                await vm.loadCompanies()
//                await vm.loadContracts()
//            }
//            .refreshable {
//                await vm.loadCompanies()
//                await vm.loadContracts()
//                if !selectedContractId.isEmpty {
//                    await vm.loadAssets(contractId: selectedContractId)
//                }
//            }
//            .fullScreenCover(item: $boundaryAsset) { asset in
//                BoundaryEditorView(vm: vm, asset: asset)
//            }
//        }
//    }
//
//    private func filterMenu(icon: String, placeholder: String, selection: Binding<String>, items: [(String, String)]) -> some View {
//        Menu {
//            Button(placeholder) { selection.wrappedValue = "" }
//            Divider()
//            ForEach(items, id: \.0) { id, name in
//                Button {
//                    selection.wrappedValue = id
//                } label: {
//                    HStack {
//                        Text(name)
//                        if selection.wrappedValue == id { Image(systemName: "checkmark") }
//                    }
//                }
//            }
//        } label: {
//            HStack(spacing: 12) {
//                Image(systemName: icon).foregroundColor(AppTheme.accent).frame(width: 24)
//                Text(items.first(where: { $0.0 == selection.wrappedValue })?.1 ?? placeholder)
//                    .foregroundColor(selection.wrappedValue.isEmpty ? AppTheme.textTertiary : .white)
//                    .lineLimit(1)
//                Spacer()
//                Image(systemName: "chevron.up.chevron.down")
//                    .font(.caption)
//                    .foregroundColor(AppTheme.textTertiary)
//            }
//            .padding(14)
//            .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: AppTheme.fieldRadius))
//        }
//    }
//}
//
//struct AssetCard: View {
//    let asset: Asset
//    let onBoundary: () -> Void
//
//    private var hasBoundary: Bool { (asset.boundaryCoordinates ?? []).count >= 3 }
//
//    var body: some View {
//        VStack(alignment: .leading, spacing: 0) {
//            MiniMapPreview(
//                coordinate: CLLocationCoordinate2D(latitude: asset.latitude, longitude: asset.longitude),
//                boundaryCoords: asset.polygonCoordinates
//            )
//            .frame(height: 130)
//            .clipped()
//
//            VStack(alignment: .leading, spacing: 12) {
//                HStack(alignment: .top) {
//                    VStack(alignment: .leading, spacing: 3) {
//                        Text(asset.name)
//                            .font(.headline)
//                            .foregroundColor(.white)
//                        Text(asset.assetTag)
//                            .font(.caption.monospaced())
//                            .foregroundColor(AppTheme.textSecondary)
//                    }
//                    Spacer()
//                    ThemedChip(
//                        text: asset.status,
//                        color: asset.status == "ACTIVE" ? AppTheme.success : .gray
//                    )
//                }
//
//                HStack(spacing: 8) {
//                    infoChip(icon: "wrench.and.screwdriver", text: asset.assetType)
//                    infoChip(icon: "person.fill", text: asset.technicianName)
//                }
//
//                Divider().background(AppTheme.divider)
//
//                HStack {
//                    HStack(spacing: 6) {
//                        Circle()
//                            .fill(hasBoundary ? AppTheme.success : .orange)
//                            .frame(width: 8, height: 8)
//                        Text(hasBoundary ? "Boundary set" : "No boundary")
//                            .font(.caption.weight(.medium))
//                            .foregroundColor(hasBoundary ? AppTheme.success : .orange)
//                    }
//                    Spacer()
//                    Button {
//                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
//                        onBoundary()
//                    } label: {
//                        HStack(spacing: 5) {
//                            Image(systemName: hasBoundary ? "pencil.and.outline" : "plus.viewfinder")
//                            Text(hasBoundary ? "Edit" : "Add Boundary")
//                        }
//                        .font(.caption.weight(.semibold))
//                        .foregroundColor(.white)
//                        .padding(.horizontal, 14)
//                        .padding(.vertical, 8)
//                        .background(AppTheme.accent, in: Capsule())
//                    }
//                    .buttonStyle(.plain)
//                }
//            }
//            .padding(14)
//        }
//        .glassCard()
//    }
//
//    private func infoChip(icon: String, text: String) -> some View {
//        HStack(spacing: 4) {
//            Image(systemName: icon).font(.caption2)
//            Text(text).font(.caption).lineLimit(1)
//        }
//        .foregroundColor(AppTheme.textSecondary)
//        .padding(.horizontal, 8)
//        .padding(.vertical, 4)
//        .background(AppTheme.surface, in: Capsule())
//    }
//}
//
//// ═══════════════════════════════════════════════════════════════
//// MARK: - Mini Map Preview
//// ═══════════════════════════════════════════════════════════════
//
//struct MiniMapPreview: View {
//    let coordinate: CLLocationCoordinate2D
//    let boundaryCoords: [CLLocationCoordinate2D]?
//
//    @State private var snapshotImage: UIImage?
//    @State private var isLoading = true
//
//    var body: some View {
//        ZStack {
//            if let image = snapshotImage {
//                Image(uiImage: image).resizable().scaledToFill()
//                    .transition(.opacity)
//            } else {
//                Rectangle().fill(Color(.systemGray5))
//                    .overlay { if isLoading { ProgressView().tint(.secondary) } }
//            }
//            VStack {
//                Spacer()
//                LinearGradient(
//                    colors: [.clear, Color(.secondarySystemGroupedBackground).opacity(0.7)],
//                    startPoint: .top, endPoint: .bottom
//                ).frame(height: 36)
//            }
//        }
//        .task(id: "\(coordinate.latitude)-\(coordinate.longitude)") {
//            await generateSnapshot()
//        }
//    }
//
//    private func generateSnapshot() async {
//        let options = MKMapSnapshotter.Options()
//        options.region = MKCoordinateRegion(
//            center: coordinate,
//            span: MKCoordinateSpan(latitudeDelta: 0.002, longitudeDelta: 0.002)
//        )
//        options.size = CGSize(width: 420, height: 220)
//        options.mapType = .hybridFlyover
//
//        do {
//            let snapshot = try await MKMapSnapshotter(options: options).start()
//            let finalImage = UIGraphicsImageRenderer(size: snapshot.image.size).image { _ in
//                snapshot.image.draw(at: .zero)
//                if let coords = boundaryCoords, coords.count >= 3 {
//                    let path = UIBezierPath()
//                    for (i, c) in coords.enumerated() {
//                        let pt = snapshot.point(for: c)
//                        i == 0 ? path.move(to: pt) : path.addLine(to: pt)
//                    }
//                    path.close()
//                    UIColor.systemBlue.withAlphaComponent(0.15).setFill()
//                    UIColor.systemBlue.setStroke()
//                    path.lineWidth = 2; path.fill(); path.stroke()
//                }
//                let pinPt = snapshot.point(for: coordinate)
//                let outer = CGRect(x: pinPt.x - 10, y: pinPt.y - 10, width: 20, height: 20)
//                UIColor.systemRed.setFill()
//                UIBezierPath(ovalIn: outer).fill()
//                UIColor.white.setFill()
//                UIBezierPath(ovalIn: outer.insetBy(dx: 4, dy: 4)).fill()
//            }
//            await MainActor.run {
//                withAnimation(.easeIn(duration: 0.3)) { snapshotImage = finalImage; isLoading = false }
//            }
//        } catch {
//            await MainActor.run { isLoading = false }
//        }
//    }
//}
//
//
//// ═══════════════════════════════════════════════════════════════
//// MARK: - Boundary Editor (Full-Screen)
//// ═══════════════════════════════════════════════════════════════
//
//enum BoundaryDrawMode: String, CaseIterable, Identifiable {
//    case polygon = "Polygon"
//    case circle  = "Circle"
//    var id: String { rawValue }
//}
//
//struct BoundaryEditorView: View {
//    @ObservedObject var vm: SupervisorViewModel
//    let asset: Asset
//    @Environment(\.dismiss) private var dismiss
//
//    @State private var drawMode: BoundaryDrawMode = .polygon
//    @State private var polygonPoints: [CLLocationCoordinate2D] = []
//    @State private var circleRadius: Double = 50
//    @State private var isSaving = false
//    @State private var showSaved = false
//    @State private var showClearConfirm = false
//    @State private var showControls = true
//
//    /// Tracks whether an existing boundary was detected as a circle
//    @State private var existingIsCircle = false
//    @State private var existingCircleRadius: Double = 50
//
//    @State private var mapRegion: MKCoordinateRegion
//    /// Incremented to tell the map UIView to animate to the new region
//    @State private var zoomTrigger: Int = 0
//
//    private var assetCoord: CLLocationCoordinate2D {
//        CLLocationCoordinate2D(latitude: asset.latitude, longitude: asset.longitude)
//    }
//
//    init(vm: SupervisorViewModel, asset: Asset) {
//        self.vm = vm
//        self.asset = asset
//        let center = CLLocationCoordinate2D(latitude: asset.latitude, longitude: asset.longitude)
//        _mapRegion = State(initialValue: MKCoordinateRegion(
//            center: center,
//            span: MKCoordinateSpan(latitudeDelta: 0.004, longitudeDelta: 0.004)
//        ))
//
//        // Load existing boundary
//        if let coords = asset.boundaryCoordinates, coords.count >= 3 {
//            let pts = coords.compactMap { dict -> CLLocationCoordinate2D? in
//                guard let lat = dict["latitude"], let lng = dict["longitude"] else { return nil }
//                return CLLocationCoordinate2D(latitude: lat, longitude: lng)
//            }
//
//            // Detect if existing boundary is a circle (36 evenly-spaced points)
//            if pts.count >= 20, let detected = Self.detectCircle(points: pts, assetCenter: center) {
//                _existingIsCircle = State(initialValue: true)
//                _existingCircleRadius = State(initialValue: detected)
//                _circleRadius = State(initialValue: detected)
//                _drawMode = State(initialValue: .circle)
//            } else {
//                _polygonPoints = State(initialValue: pts)
//                _drawMode = State(initialValue: .polygon)
//            }
//        }
//    }
//
//    /// Circle: always centered on asset
//    private var circleCenter: CLLocationCoordinate2D { assetCoord }
//
//    private var canSave: Bool {
//        switch drawMode {
//        case .polygon: return polygonPoints.count >= 3
//        case .circle:  return circleRadius > 0
//        }
//    }
//
//    var body: some View {
//        ZStack {
//            // ── Map ──
//            BoundaryMapView(
//                region: $mapRegion,
//                zoomTrigger: zoomTrigger,
//                assetCoordinate: assetCoord,
//                polygonPoints: $polygonPoints,
//                circleCenter: drawMode == .circle ? circleCenter : nil,
//                circleRadius: drawMode == .circle ? circleRadius : 0,
//                drawMode: drawMode,
//                onTap: handleMapTap
//            )
//            .ignoresSafeArea()
//
//            // ── Top bar ──
//            VStack(spacing: 0) {
//                topBar
//                Spacer()
//            }
//
//            // ── Right-side map buttons ──
//            VStack(spacing: 0) {
//                Spacer().frame(height: 120)
//                HStack {
//                    Spacer()
//                    VStack(spacing: 10) {
//                        zoomControls
//                        recenterButton
//                    }
//                    .padding(.trailing, 14)
//                }
//                Spacer()
//            }
//
//            // ── Bottom controls ──
//            VStack(spacing: 0) {
//                Spacer()
//                if showControls {
//                    bottomPanel
//                        .transition(.move(edge: .bottom).combined(with: .opacity))
//                }
//            }
//            .animation(.spring(response: 0.35, dampingFraction: 0.85), value: showControls)
//        }
//        .loadingOverlay(isSaving)
//        .alert("Boundary Saved", isPresented: $showSaved) {
//            Button("Done") { dismiss() }
//        } message: {
//            Text("Asset boundary updated successfully.")
//        }
//        .confirmationDialog("Clear all boundaries?", isPresented: $showClearConfirm, titleVisibility: .visible) {
//            Button("Clear All", role: .destructive) { clearBoundary() }
//            Button("Cancel", role: .cancel) {}
//        }
//    }
//
//    // ════════════════════════════
//    // MARK: Top Bar
//    // ════════════════════════════
//
//    private var topBar: some View {
//        HStack {
//            mapButton(icon: "xmark") { dismiss() }
//
//            Spacer()
//
//            // Asset label
//            VStack(spacing: 1) {
//                Text(asset.name).font(.subheadline.weight(.semibold))
//                Text(asset.assetTag).font(.caption2).foregroundStyle(.white.opacity(0.7))
//            }
//            .padding(.horizontal, 14).padding(.vertical, 8)
//            .background(Color.black.opacity(0.7), in: Capsule())
//            .foregroundStyle(.white)
//
//            Spacer()
//
//            mapButton(icon: showControls ? "chevron.down" : "slider.horizontal.3") {
//                withAnimation { showControls.toggle() }
//            }
//        }
//        .padding(.horizontal, 16)
//        .padding(.top, 56)
//    }
//
//    // ════════════════════════════
//    // MARK: Zoom Controls
//    // ════════════════════════════
//
//    private var zoomControls: some View {
//        VStack(spacing: 0) {
//            Button {
//                UIImpactFeedbackGenerator(style: .light).impactOccurred()
//                mapRegion.span.latitudeDelta = max(mapRegion.span.latitudeDelta * 0.5, 0.0001)
//                mapRegion.span.longitudeDelta = max(mapRegion.span.longitudeDelta * 0.5, 0.0001)
//                zoomTrigger += 1
//            } label: {
//                Image(systemName: "plus")
//                    .font(.body.weight(.bold))
//                    .frame(width: 44, height: 44)
//            }
//
//            Divider().frame(width: 34)
//
//            Button {
//                UIImpactFeedbackGenerator(style: .light).impactOccurred()
//                mapRegion.span.latitudeDelta = min(mapRegion.span.latitudeDelta * 2.0, 1.0)
//                mapRegion.span.longitudeDelta = min(mapRegion.span.longitudeDelta * 2.0, 1.0)
//                zoomTrigger += 1
//            } label: {
//                Image(systemName: "minus")
//                    .font(.body.weight(.bold))
//                    .frame(width: 44, height: 44)
//            }
//        }
//        .foregroundStyle(.white)
//        .background(Color.black.opacity(0.7), in: RoundedRectangle(cornerRadius: 12))
//    }
//
//    private var recenterButton: some View {
//        Button {
//            UIImpactFeedbackGenerator(style: .light).impactOccurred()
//            mapRegion = MKCoordinateRegion(
//                center: assetCoord,
//                span: MKCoordinateSpan(latitudeDelta: 0.004, longitudeDelta: 0.004)
//            )
//            zoomTrigger += 1
//        } label: {
//            Image(systemName: "location.fill")
//                .font(.body.weight(.semibold))
//                .foregroundStyle(.blue)
//                .frame(width: 44, height: 44)
//                .background(Color.black.opacity(0.7), in: RoundedRectangle(cornerRadius: 12))
//        }
//    }
//
//    /// Reusable dark floating button
//    private func mapButton(icon: String, action: @escaping () -> Void) -> some View {
//        Button(action: action) {
//            Image(systemName: icon)
//                .font(.subheadline.weight(.bold))
//                .foregroundStyle(.white)
//                .frame(width: 40, height: 40)
//                .background(Color.black.opacity(0.7), in: Circle())
//        }
//    }
//
//    // ════════════════════════════
//    // MARK: Bottom Panel
//    // ════════════════════════════
//
//    private var bottomPanel: some View {
//        VStack(spacing: 0) {
//            // Handle
//            Capsule().fill(Color(.systemGray3)).frame(width: 36, height: 5)
//                .padding(.top, 10).padding(.bottom, 8)
//
//            // Mode tabs
//            HStack(spacing: 8) {
//                ForEach(BoundaryDrawMode.allCases) { mode in
//                    Button {
//                        guard drawMode != mode else { return }
//                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
//                        withAnimation(.easeInOut(duration: 0.25)) {
//                            drawMode = mode
//                            clearBoundary()
//                        }
//                    } label: {
//                        HStack(spacing: 6) {
//                            Image(systemName: mode == .polygon ? "pentagon" : "circle.dashed")
//                                .font(.caption.weight(.semibold))
//                            Text(mode.rawValue).font(.subheadline.weight(.medium))
//                        }
//                        .frame(maxWidth: .infinity)
//                        .padding(.vertical, 10)
//                        .background(
//                            drawMode == mode ? Color.blue : Color(.tertiarySystemFill),
//                            in: RoundedRectangle(cornerRadius: 10)
//                        )
//                        .foregroundStyle(drawMode == mode ? .white : .primary)
//                    }
//                    .buttonStyle(.plain)
//                }
//            }
//            .padding(.horizontal, 16)
//
//            Divider().padding(.vertical, 8)
//
//            // Mode controls
//            Group {
//                switch drawMode {
//                case .polygon: polygonControlsView
//                case .circle: circleControlsView
//                }
//            }
//            .padding(.horizontal, 16)
//
//            Divider().padding(.top, 10)
//
//            // Action bar
//            actionBar
//                .padding(.horizontal, 16)
//                .padding(.vertical, 12)
//                .padding(.bottom, 20)
//        }
//        .background(Color(.systemBackground).opacity(0.96))
//        .clipShape(RoundedRectangle(cornerRadius: 22))
//        .shadow(color: .black.opacity(0.2), radius: 20, y: -6)
//        .padding(.horizontal, 8)
//        .padding(.bottom, 4)
//    }
//
//    // ── Polygon controls ──
//    private var polygonControlsView: some View {
//        HStack {
//            HStack(spacing: 8) {
//                ZStack {
//                    Circle().fill(.blue.opacity(0.12)).frame(width: 36, height: 36)
//                    Text("\(polygonPoints.count)")
//                        .font(.subheadline.weight(.bold)).foregroundStyle(.blue)
//                }
//                VStack(alignment: .leading, spacing: 2) {
//                    Text("Points placed").font(.caption.weight(.medium))
//                    Text(polygonPoints.count < 3 ? "Need at least 3" : "Ready to save")
//                        .font(.caption2)
//                        .foregroundStyle(polygonPoints.count < 3 ? .orange : .green)
//                }
//            }
//            Spacer()
//            HStack(spacing: 4) {
//                Image(systemName: "hand.tap.fill").font(.caption2)
//                Text("Tap map to place").font(.caption2)
//            }
//            .foregroundStyle(.secondary)
//            .padding(.horizontal, 10).padding(.vertical, 6)
//            .background(Color(.tertiarySystemFill), in: Capsule())
//        }
//    }
//
//    // ── Circle controls: auto-centered on asset, slider for radius ──
//    private var circleControlsView: some View {
//        VStack(spacing: 12) {
//            // Radius slider
//            VStack(alignment: .leading, spacing: 6) {
//                HStack {
//                    Text("Radius").font(.caption.weight(.medium)).foregroundStyle(.secondary)
//                    Spacer()
//                    Text("\(Int(circleRadius)) m")
//                        .font(.subheadline.weight(.bold)).foregroundStyle(.purple)
//                }
//
//                Slider(value: $circleRadius, in: 10...500, step: 5) {
//                    Text("Radius")
//                } minimumValueLabel: {
//                    Text("10").font(.caption2).foregroundStyle(.secondary)
//                } maximumValueLabel: {
//                    Text("500").font(.caption2).foregroundStyle(.secondary)
//                }
//                .tint(.purple)
//            }
//
//            // Quick presets
//            HStack(spacing: 8) {
//                ForEach([25, 50, 100, 200, 300], id: \.self) { r in
//                    Button {
//                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
//                        withAnimation(.easeOut(duration: 0.2)) { circleRadius = Double(r) }
//                    } label: {
//                        Text("\(r)m")
//                            .font(.caption2.weight(.semibold))
//                            .frame(maxWidth: .infinity)
//                            .padding(.vertical, 7)
//                            .background(
//                                Int(circleRadius) == r
//                                    ? Color.purple.opacity(0.18)
//                                    : Color(.tertiarySystemFill),
//                                in: RoundedRectangle(cornerRadius: 8)
//                            )
//                            .foregroundStyle(Int(circleRadius) == r ? .purple : .primary)
//                    }
//                    .buttonStyle(.plain)
//                }
//            }
//
//            // Status
//            HStack(spacing: 6) {
//                Image(systemName: "checkmark.circle.fill")
//                    .foregroundStyle(.green)
//                Text("Circle centered on asset location")
//                    .font(.caption).foregroundStyle(.secondary)
//                Spacer()
//            }
//        }
//    }
//
//    // ── Action bar ──
//    private var actionBar: some View {
//        HStack(spacing: 10) {
//            Button {
//                showClearConfirm = true
//            } label: {
//                Image(systemName: "trash")
//                    .font(.body.weight(.medium))
//                    .frame(width: 46, height: 46)
//                    .background(Color.red.opacity(0.1), in: RoundedRectangle(cornerRadius: 12))
//                    .foregroundStyle(.red)
//            }
//            .buttonStyle(.plain)
//
//            if drawMode == .polygon && !polygonPoints.isEmpty {
//                Button {
//                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
//                    withAnimation(.easeOut(duration: 0.2)) { polygonPoints.removeLast() }
//                } label: {
//                    Image(systemName: "arrow.uturn.backward")
//                        .font(.body.weight(.medium))
//                        .frame(width: 46, height: 46)
//                        .background(Color.orange.opacity(0.1), in: RoundedRectangle(cornerRadius: 12))
//                        .foregroundStyle(.orange)
//                }
//                .buttonStyle(.plain)
//                .transition(.scale.combined(with: .opacity))
//            }
//
//            Spacer()
//
//            Button {
//                Task { await saveBoundary() }
//            } label: {
//                HStack(spacing: 6) {
//                    Image(systemName: "checkmark.circle.fill")
//                    Text("Save Boundary").font(.subheadline.weight(.semibold))
//                }
//                .padding(.horizontal, 22).padding(.vertical, 13)
//                .background(canSave ? Color.blue : Color(.systemGray4), in: Capsule())
//                .foregroundStyle(canSave ? .white : Color(.systemGray))
//            }
//            .buttonStyle(.plain)
//            .disabled(!canSave)
//        }
//    }
//
//    // MARK: - Actions
//
//    private func handleMapTap(_ coordinate: CLLocationCoordinate2D) {
//        guard drawMode == .polygon else { return } // Circle is auto-centered, no tap needed
//        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
//        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
//            polygonPoints.append(coordinate)
//        }
//    }
//
//    private func clearBoundary() {
//        withAnimation(.easeOut(duration: 0.25)) {
//            polygonPoints.removeAll()
//            circleRadius = 50
//            existingIsCircle = false
//        }
//    }
//
//    private func saveBoundary() async {
//        guard let assetId = asset.id else { return }
//        isSaving = true
//
//        let coords: [[String: Double]]
//        switch drawMode {
//        case .polygon:
//            coords = polygonPoints.map { ["latitude": $0.latitude, "longitude": $0.longitude] }
//        case .circle:
//            let pts = Self.generateCirclePoints(center: circleCenter, radiusMeters: circleRadius, segments: 64)
//            coords = pts.map { ["latitude": $0.latitude, "longitude": $0.longitude] }
//        }
//
//        await vm.saveAssetBoundary(assetId: assetId, coords: coords)
//        if !asset.contractId.isEmpty {
//            await vm.loadAssets(contractId: asset.contractId)
//        }
//
//        isSaving = false
//        UINotificationFeedbackGenerator().notificationOccurred(.success)
//        showSaved = true
//    }
//
//    // MARK: - Circle Helpers
//
//    /// Detect if points form a circle around a center. Returns radius if circle detected.
//    static func detectCircle(points: [CLLocationCoordinate2D], assetCenter: CLLocationCoordinate2D) -> Double? {
//        guard points.count >= 20 else { return nil }
//        let center = CLLocation(latitude: assetCenter.latitude, longitude: assetCenter.longitude)
//        let distances = points.map { CLLocation(latitude: $0.latitude, longitude: $0.longitude).distance(from: center) }
//        let avgDist = distances.reduce(0, +) / Double(distances.count)
//        // Check if all points are roughly the same distance from center (within 15%)
//        let allClose = distances.allSatisfy { abs($0 - avgDist) < avgDist * 0.15 }
//        return allClose ? avgDist : nil
//    }
//
//    static func generateCirclePoints(center: CLLocationCoordinate2D, radiusMeters: Double, segments: Int) -> [CLLocationCoordinate2D] {
//        let earthRadius = 6371000.0
//        return (0..<segments).map { i in
//            let angle = (Double(i) / Double(segments)) * 2.0 * .pi
//            let latOff = (radiusMeters / earthRadius) * cos(angle) * (180.0 / .pi)
//            let lngOff = (radiusMeters / (earthRadius * cos(center.latitude * .pi / 180.0))) * sin(angle) * (180.0 / .pi)
//            return CLLocationCoordinate2D(latitude: center.latitude + latOff, longitude: center.longitude + lngOff)
//        }
//    }
//}
//
//
//// ═══════════════════════════════════════════════════════════════
//// MARK: - Boundary Map (UIViewRepresentable)
//// ═══════════════════════════════════════════════════════════════
//
//struct BoundaryMapView: UIViewRepresentable {
//    @Binding var region: MKCoordinateRegion
//    var zoomTrigger: Int
//    let assetCoordinate: CLLocationCoordinate2D
//    @Binding var polygonPoints: [CLLocationCoordinate2D]
//    var circleCenter: CLLocationCoordinate2D?
//    var circleRadius: Double
//    var drawMode: BoundaryDrawMode
//    var onTap: (CLLocationCoordinate2D) -> Void
//
//    func makeUIView(context: Context) -> MKMapView {
//        let map = MKMapView()
//        map.delegate = context.coordinator
//        map.setRegion(region, animated: false)
//        map.showsUserLocation = true
//        map.mapType = .hybridFlyover
//        map.isRotateEnabled = true
//        map.isPitchEnabled = true
//        map.showsCompass = false  // We have custom controls
//        map.showsScale = true
//        map.pointOfInterestFilter = .excludingAll
//
//        let tap = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleTap(_:)))
//        tap.delegate = context.coordinator
//        map.addGestureRecognizer(tap)
//
//        context.coordinator.mapView = map
//        return map
//    }
//
//    func updateUIView(_ map: MKMapView, context: Context) {
//        // Zoom: animate to new region when trigger changes
//        let coord = context.coordinator
//        if coord.lastZoomTrigger != zoomTrigger {
//            coord.lastZoomTrigger = zoomTrigger
//            map.setRegion(region, animated: true)
//        }
//
//        // Clear overlays & annotations
//        map.removeOverlays(map.overlays)
//        map.removeAnnotations(map.annotations.filter { !($0 is MKUserLocation) })
//
//        // Asset pin
//        let assetPin = AssetPinAnnotation()
//        assetPin.coordinate = assetCoordinate
//        assetPin.title = "Asset Location"
//        map.addAnnotation(assetPin)
//
//        // Polygon mode
//        if drawMode == .polygon {
//            for (i, pt) in polygonPoints.enumerated() {
//                let pin = PolygonPointAnnotation()
//                pin.coordinate = pt
//                pin.pointIndex = i
//                map.addAnnotation(pin)
//            }
//            if polygonPoints.count >= 3 {
//                map.addOverlay(MKPolygon(coordinates: polygonPoints, count: polygonPoints.count), level: .aboveRoads)
//            } else if polygonPoints.count == 2 {
//                map.addOverlay(MKPolyline(coordinates: polygonPoints, count: 2), level: .aboveRoads)
//            }
//        }
//
//        // Circle mode — uses MKCircle for a smooth circle, NOT polygon points
//        if drawMode == .circle, let center = circleCenter, circleRadius > 0 {
//            map.addOverlay(MKCircle(center: center, radius: circleRadius), level: .aboveRoads)
//        }
//    }
//
//    func makeCoordinator() -> Coordinator { Coordinator(self) }
//
//    class Coordinator: NSObject, MKMapViewDelegate, UIGestureRecognizerDelegate {
//        var parent: BoundaryMapView
//        var lastZoomTrigger: Int = 0
//        weak var mapView: MKMapView?
//
//        init(_ parent: BoundaryMapView) {
//            self.parent = parent
//        }
//
//        func gestureRecognizer(_ g: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith o: UIGestureRecognizer) -> Bool { false }
//
//        @objc func handleTap(_ gesture: UITapGestureRecognizer) {
//            guard gesture.state == .ended, let map = gesture.view as? MKMapView else { return }
//            let point = gesture.location(in: map)
//            // Skip taps on annotation views
//            for ann in map.annotations where !(ann is MKUserLocation) {
//                let annPt = map.convert(ann.coordinate, toPointTo: map)
//                let hitBox = CGRect(x: annPt.x - 22, y: annPt.y - 44, width: 44, height: 44)
//                if hitBox.contains(point) { return }
//            }
//            let coord = map.convert(point, toCoordinateFrom: map)
//            parent.onTap(coord)
//        }
//
//        func mapView(_ map: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
//            if annotation is MKUserLocation { return nil }
//
//            if let poly = annotation as? PolygonPointAnnotation {
//                let id = "PolyPt"
//                let v = (map.dequeueReusableAnnotationView(withIdentifier: id) as? MKMarkerAnnotationView)
//                    ?? MKMarkerAnnotationView(annotation: annotation, reuseIdentifier: id)
//                v.annotation = poly
//                v.markerTintColor = .systemBlue
//                v.glyphText = "\(poly.pointIndex + 1)"
//                v.titleVisibility = .hidden
//                v.displayPriority = .required
//                v.animatesWhenAdded = true
//                return v
//            }
//
//            if annotation is AssetPinAnnotation {
//                let id = "AssetPt"
//                let v = (map.dequeueReusableAnnotationView(withIdentifier: id) as? MKMarkerAnnotationView)
//                    ?? MKMarkerAnnotationView(annotation: annotation, reuseIdentifier: id)
//                v.annotation = annotation
//                v.markerTintColor = .systemRed
//                v.glyphImage = UIImage(systemName: "mappin.circle.fill")
//                v.displayPriority = .required
//                v.titleVisibility = .visible
//                return v
//            }
//
//            return nil
//        }
//
//        func mapView(_ map: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
//            if let polygon = overlay as? MKPolygon {
//                let r = MKPolygonRenderer(polygon: polygon)
//                r.fillColor = UIColor.systemBlue.withAlphaComponent(0.15)
//                r.strokeColor = UIColor.systemBlue
//                r.lineWidth = 3
//                r.lineJoin = .round
//                return r
//            }
//            if let circle = overlay as? MKCircle {
//                let r = MKCircleRenderer(circle: circle)
//                r.fillColor = UIColor.systemPurple.withAlphaComponent(0.12)
//                r.strokeColor = UIColor.systemPurple
//                r.lineWidth = 3
//                return r
//            }
//            if let line = overlay as? MKPolyline {
//                let r = MKPolylineRenderer(polyline: line)
//                r.strokeColor = UIColor.systemBlue.withAlphaComponent(0.6)
//                r.lineWidth = 2
//                r.lineDashPattern = [8, 5]
//                return r
//            }
//            return MKOverlayRenderer(overlay: overlay)
//        }
//
//        func mapView(_ map: MKMapView, regionDidChangeAnimated animated: Bool) {
//            DispatchQueue.main.async {
//                self.parent.region = map.region
//            }
//        }
//    }
//}
//
//
//// ═══════════════════════════════════════════════════════════════
//// MARK: - Custom Annotations
//// ═══════════════════════════════════════════════════════════════
//
//class AssetPinAnnotation: MKPointAnnotation {}
//class PolygonPointAnnotation: MKPointAnnotation { var pointIndex: Int = 0 }
//
//
//// ═══════════════════════════════════════════════════════════════
//// MARK: - Asset List (Company → Contract drill-down)
//// ═══════════════════════════════════════════════════════════════
//
//struct AssetListView: View {
//    @ObservedObject var vm: SupervisorViewModel
//    let contract: Contract
//
//    var body: some View {
//        List {
//            if vm.assets.isEmpty && !vm.isLoading {
//                EmptyStateView(icon: "mappin.slash", title: "No assets", subtitle: "Technicians will add assets to this contract")
//            }
//            ForEach(vm.assets) { asset in
//                VStack(alignment: .leading, spacing: 6) {
//                    HStack {
//                        Text(asset.name).font(.headline)
//                        Spacer()
//                        StatusBadge(asset.status, color: asset.status == "ACTIVE" ? .green : .gray)
//                    }
//                    Text(asset.assetTag).font(.caption).foregroundStyle(.secondary)
//                    HStack(spacing: 4) {
//                        Image(systemName: "person.fill").font(.caption2)
//                        Text(asset.technicianName).font(.caption)
//                    }.foregroundStyle(.secondary)
//                }
//                .padding(.vertical, 4)
//            }
//        }
//        .navigationTitle(contract.contractName)
//        .task { await vm.loadAssets(contractId: contract.id) }
//        .refreshable { await vm.loadAssets(contractId: contract.id) }
//    }
//}
//
//
import SwiftUI
import MapKit
import CoreLocation

// MARK: - Supervisor Asset List View
struct SupervisorAssetListView: View {
    @ObservedObject var vm: SupervisorViewModel
    @State private var selectedCompanyId: String = ""
    @State private var selectedContractId: String = ""
    @State private var boundaryAsset: Asset?
    @State private var animateCards = false
    @State private var searchText = ""
    @State private var currentPage = 1
    private let pageSize = 5

    private var filteredContracts: [Contract] {
        guard !selectedCompanyId.isEmpty else { return [] }
        return vm.contracts.filter { $0.companyId == selectedCompanyId }
    }

    private var contractAssets: [Asset] {
        guard !selectedContractId.isEmpty else { return [] }
        return vm.assets.filter { $0.contractId == selectedContractId }
    }

    private var filtered: [Asset] {
        if searchText.isEmpty { return contractAssets }
        return contractAssets.filter {
            $0.assetTag.localizedCaseInsensitiveContains(searchText) ||
            $0.name.localizedCaseInsensitiveContains(searchText)
        }
    }

    private var paged: [Asset] {
        let s = (currentPage - 1) * pageSize
        let e = min(s + pageSize, filtered.count)
        guard s < filtered.count else { return [] }
        return Array(filtered[s..<e])
    }

    private var totalPages: Int {
        max(1, Int(ceil(Double(filtered.count) / Double(pageSize))))
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()
                VStack(spacing: 0) {
                    VStack(spacing: 10) {
                        filterMenu(icon: "building.2.fill",
                                   placeholder: "Select company…",
                                   selection: $selectedCompanyId,
                                   items: vm.companies.map { ($0.id ?? "", $0.companyName) })

                        filterMenu(icon: "doc.text.fill",
                                   placeholder: "Select contract…",
                                   selection: $selectedContractId,
                                   items: filteredContracts.map { ($0.id ?? "", $0.contractName) })
                            .disabled(selectedCompanyId.isEmpty)
                            .opacity(selectedCompanyId.isEmpty ? 0.5 : 1)

                        if !selectedContractId.isEmpty {
                            ThemedSearchBar(text: $searchText, placeholder: "Search by asset tag or name…")
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                    .padding(.bottom, 10)

                    if selectedContractId.isEmpty {
                        Spacer()
                        AppEmptyState(icon: "line.3.horizontal.decrease.circle",
                                       title: "Select Filters",
                                       subtitle: "Choose a company and contract to view assets")
                        Spacer()
                    } else if contractAssets.isEmpty && !vm.isLoading {
                        Spacer()
                        AppEmptyState(icon: "mappin.slash",
                                       title: "No Assets Found",
                                       subtitle: "No assets have been registered under this contract")
                        Spacer()
                    } else {
                        HStack {
                            Text("\(filtered.count) asset\(filtered.count == 1 ? "" : "s")")
                                .font(.caption)
                                .foregroundColor(AppTheme.textSecondary)
                            Spacer()
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 4)

                        if paged.isEmpty {
                            Spacer()
                            AppEmptyState(icon: "magnifyingglass",
                                           title: "No Matches",
                                           subtitle: "Try a different asset tag or name")
                            Spacer()
                        } else {
                            ScrollView {
                                LazyVStack(spacing: 14) {
                                    ForEach(Array(paged.enumerated()), id: \.element.id) { index, asset in
                                        AssetCard(asset: asset) { boundaryAsset = asset }
                                            .offset(y: animateCards ? 0 : 20)
                                            .opacity(animateCards ? 1 : 0)
                                            .animation(
                                                .spring(response: 0.45, dampingFraction: 0.8)
                                                    .delay(Double(index) * 0.05),
                                                value: animateCards
                                            )
                                    }
                                }
                                .padding(16)
                            }
                        }

                        PaginationView(currentPage: currentPage, totalPages: totalPages) { page in
                            currentPage = page
                        }
                        .background(AppTheme.surface)
                    }
                }
            }
            .navigationTitle("Assets")
            .navigationBarTitleDisplayMode(.large)
            .navAppearance()
            .onChange(of: selectedCompanyId) { _ in
                selectedContractId = ""
                searchText = ""
                currentPage = 1
                animateCards = false
            }
            .onChange(of: selectedContractId) { _ in
                searchText = ""
                currentPage = 1
                if !selectedContractId.isEmpty {
                    animateCards = false
                    Task {
                        await vm.loadAssets(contractId: selectedContractId)
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                            animateCards = true
                        }
                    }
                }
            }
            .onChange(of: searchText) { _ in currentPage = 1 }
            .task {
                await vm.loadCompanies()
                await vm.loadContracts()
            }
            .refreshable {
                await vm.loadCompanies()
                await vm.loadContracts()
                if !selectedContractId.isEmpty {
                    await vm.loadAssets(contractId: selectedContractId)
                }
            }
            .fullScreenCover(item: $boundaryAsset) { asset in
                BoundaryEditorView(vm: vm, asset: asset)
            }
        }
    }

    private func filterMenu(icon: String, placeholder: String, selection: Binding<String>, items: [(String, String)]) -> some View {
        Menu {
            Button(placeholder) { selection.wrappedValue = "" }
            Divider()
            ForEach(items, id: \.0) { id, name in
                Button {
                    selection.wrappedValue = id
                } label: {
                    HStack {
                        Text(name)
                        if selection.wrappedValue == id { Image(systemName: "checkmark") }
                    }
                }
            }
        } label: {
            HStack(spacing: 12) {
                Image(systemName: icon).foregroundColor(AppTheme.primary).frame(width: 24)
                Text(items.first(where: { $0.0 == selection.wrappedValue })?.1 ?? placeholder)
                    .foregroundColor(selection.wrappedValue.isEmpty ? AppTheme.textTertiary : AppTheme.textPrimary)
                    .lineLimit(1)
                Spacer()
                Image(systemName: "chevron.up.chevron.down")
                    .font(.caption)
                    .foregroundColor(AppTheme.textTertiary)
            }
            .padding(14)
            .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: AppTheme.fieldRadius))
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.fieldRadius)
                    .stroke(AppTheme.border, lineWidth: 1)
            )
        }
    }
}

// MARK: - Asset Card
struct AssetCard: View {
    let asset: Asset
    let onBoundary: () -> Void

    private var hasBoundary: Bool { (asset.boundaryCoordinates ?? []).count >= 3 }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            MiniMapPreview(
                coordinate: CLLocationCoordinate2D(latitude: asset.latitude, longitude: asset.longitude),
                boundaryCoords: asset.polygonCoordinates
            )
            .frame(height: 130)
            .clipped()

            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(asset.name)
                            .font(.headline)
                            .foregroundColor(AppTheme.textPrimary)
                        Text(asset.assetTag)
                            .font(.caption.monospaced())
                            .foregroundColor(AppTheme.textSecondary)
                    }
                    Spacer()
                    ThemedChip(
                        text: asset.status,
                        color: asset.status == "ACTIVE" ? AppTheme.success : AppTheme.textSecondary
                    )
                }

                HStack(spacing: 8) {
                    infoChip(icon: "wrench.and.screwdriver", text: asset.assetType)
                    infoChip(icon: "person.fill", text: asset.technicianName)
                }

                Divider().background(AppTheme.divider)

                HStack {
                    HStack(spacing: 6) {
                        Circle()
                            .fill(hasBoundary ? AppTheme.success : AppTheme.warning)
                            .frame(width: 8, height: 8)
                        Text(hasBoundary ? "Boundary set" : "No boundary")
                            .font(.caption.weight(.medium))
                            .foregroundColor(hasBoundary ? AppTheme.success : AppTheme.warning)
                    }
                    Spacer()
                    Button {
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                        onBoundary()
                    } label: {
                        HStack(spacing: 5) {
                            Image(systemName: hasBoundary ? "pencil.and.outline" : "plus.viewfinder")
                            Text(hasBoundary ? "Edit" : "Add Boundary")
                        }
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(AppTheme.primary, in: Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(14)
        }
        .appCard()
    }

    private func infoChip(icon: String, text: String) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon).font(.caption2)
            Text(text).font(.caption).lineLimit(1)
        }
        .foregroundColor(AppTheme.textSecondary)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(AppTheme.surfaceAlt, in: Capsule())
    }
}

// MARK: - Mini Map Preview
struct MiniMapPreview: View {
    let coordinate: CLLocationCoordinate2D
    let boundaryCoords: [CLLocationCoordinate2D]?

    @State private var snapshotImage: UIImage?
    @State private var isLoading = true

    var body: some View {
        ZStack {
            if let image = snapshotImage {
                Image(uiImage: image).resizable().scaledToFill()
                    .transition(.opacity)
            } else {
                Rectangle().fill(Color(.systemGray6))
                    .overlay { if isLoading { ProgressView().tint(.secondary) } }
            }
            VStack {
                Spacer()
                LinearGradient(
                    colors: [.clear, Color(.secondarySystemGroupedBackground).opacity(0.7)],
                    startPoint: .top, endPoint: .bottom
                ).frame(height: 36)
            }
        }
        .task(id: "\(coordinate.latitude)-\(coordinate.longitude)") {
            await generateSnapshot()
        }
    }

    private func generateSnapshot() async {
        let options = MKMapSnapshotter.Options()
        options.region = MKCoordinateRegion(
            center: coordinate,
            span: MKCoordinateSpan(latitudeDelta: 0.002, longitudeDelta: 0.002)
        )
        options.size = CGSize(width: 420, height: 220)
        options.mapType = .hybridFlyover

        do {
            let snapshot = try await MKMapSnapshotter(options: options).start()
            let finalImage = UIGraphicsImageRenderer(size: snapshot.image.size).image { _ in
                snapshot.image.draw(at: .zero)
                if let coords = boundaryCoords, coords.count >= 3 {
                    let path = UIBezierPath()
                    for (i, c) in coords.enumerated() {
                        let pt = snapshot.point(for: c)
                        i == 0 ? path.move(to: pt) : path.addLine(to: pt)
                    }
                    path.close()
                    UIColor.systemBlue.withAlphaComponent(0.15).setFill()
                    UIColor.systemBlue.setStroke()
                    path.lineWidth = 2; path.fill(); path.stroke()
                }
                let pinPt = snapshot.point(for: coordinate)
                let outer = CGRect(x: pinPt.x - 10, y: pinPt.y - 10, width: 20, height: 20)
                UIColor.systemRed.setFill()
                UIBezierPath(ovalIn: outer).fill()
                UIColor.white.setFill()
                UIBezierPath(ovalIn: outer.insetBy(dx: 4, dy: 4)).fill()
            }
            await MainActor.run {
                withAnimation(.easeIn(duration: 0.3)) { snapshotImage = finalImage; isLoading = false }
            }
        } catch {
            await MainActor.run { isLoading = false }
        }
    }
}

// MARK: - Boundary Editor (Full-Screen)
enum BoundaryDrawMode: String, CaseIterable, Identifiable {
    case polygon = "Polygon"
    case circle  = "Circle"
    var id: String { rawValue }
}

struct BoundaryEditorView: View {
    @ObservedObject var vm: SupervisorViewModel
    let asset: Asset
    @Environment(\.dismiss) private var dismiss

    @State private var drawMode: BoundaryDrawMode = .polygon
    @State private var polygonPoints: [CLLocationCoordinate2D] = []
    @State private var circleRadius: Double = 50
    @State private var isSaving = false
    @State private var showSaved = false
    @State private var showClearConfirm = false
    @State private var showControls = true

    @State private var existingIsCircle = false
    @State private var existingCircleRadius: Double = 50

    @State private var mapRegion: MKCoordinateRegion
    @State private var zoomTrigger: Int = 0

    private var assetCoord: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: asset.latitude, longitude: asset.longitude)
    }

    init(vm: SupervisorViewModel, asset: Asset) {
        self.vm = vm
        self.asset = asset
        let center = CLLocationCoordinate2D(latitude: asset.latitude, longitude: asset.longitude)
        _mapRegion = State(initialValue: MKCoordinateRegion(
            center: center,
            span: MKCoordinateSpan(latitudeDelta: 0.004, longitudeDelta: 0.004)
        ))

        if let coords = asset.boundaryCoordinates, coords.count >= 3 {
            let pts = coords.compactMap { dict -> CLLocationCoordinate2D? in
                guard let lat = dict["latitude"], let lng = dict["longitude"] else { return nil }
                return CLLocationCoordinate2D(latitude: lat, longitude: lng)
            }

            if pts.count >= 20, let detected = Self.detectCircle(points: pts, assetCenter: center) {
                _existingIsCircle = State(initialValue: true)
                _existingCircleRadius = State(initialValue: detected)
                _circleRadius = State(initialValue: detected)
                _drawMode = State(initialValue: .circle)
            } else {
                _polygonPoints = State(initialValue: pts)
                _drawMode = State(initialValue: .polygon)
            }
        }
    }

    private var circleCenter: CLLocationCoordinate2D { assetCoord }

    private var canSave: Bool {
        switch drawMode {
        case .polygon: return polygonPoints.count >= 3
        case .circle:  return circleRadius > 0
        }
    }

    var body: some View {
        ZStack {
            BoundaryMapView(
                region: $mapRegion,
                zoomTrigger: zoomTrigger,
                assetCoordinate: assetCoord,
                polygonPoints: $polygonPoints,
                circleCenter: drawMode == .circle ? circleCenter : nil,
                circleRadius: drawMode == .circle ? circleRadius : 0,
                drawMode: drawMode,
                onTap: handleMapTap
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                topBar
                Spacer()
            }

            VStack(spacing: 0) {
                Spacer().frame(height: 120)
                HStack {
                    Spacer()
                    VStack(spacing: 10) {
                        zoomControls
                        recenterButton
                    }
                    .padding(.trailing, 14)
                }
                Spacer()
            }

            VStack(spacing: 0) {
                Spacer()
                if showControls {
                    bottomPanel
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .animation(.spring(response: 0.35, dampingFraction: 0.85), value: showControls)
        }
        .loadingOverlay(isSaving)
        .alert("Boundary Saved", isPresented: $showSaved) {
            Button("Done") { dismiss() }
        } message: {
            Text("Asset boundary updated successfully.")
        }
        .confirmationDialog("Clear all boundaries?", isPresented: $showClearConfirm, titleVisibility: .visible) {
            Button("Clear All", role: .destructive) { clearBoundary() }
            Button("Cancel", role: .cancel) {}
        }
    }

    // MARK: Top Bar
    private var topBar: some View {
        HStack {
            mapButton(icon: "xmark") { dismiss() }

            Spacer()

            VStack(spacing: 1) {
                Text(asset.name).font(.subheadline.weight(.semibold))
                Text(asset.assetTag).font(.caption2).foregroundStyle(.white.opacity(0.7))
            }
            .padding(.horizontal, 14).padding(.vertical, 8)
            .background(Color.black.opacity(0.7), in: Capsule())
            .foregroundStyle(.white)

            Spacer()

            mapButton(icon: showControls ? "chevron.down" : "slider.horizontal.3") {
                withAnimation { showControls.toggle() }
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 56)
    }

    // MARK: Zoom Controls
    private var zoomControls: some View {
        VStack(spacing: 0) {
            Button {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                mapRegion.span.latitudeDelta = max(mapRegion.span.latitudeDelta * 0.5, 0.0001)
                mapRegion.span.longitudeDelta = max(mapRegion.span.longitudeDelta * 0.5, 0.0001)
                zoomTrigger += 1
            } label: {
                Image(systemName: "plus")
                    .font(.body.weight(.bold))
                    .frame(width: 44, height: 44)
            }

            Divider().frame(width: 34)

            Button {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                mapRegion.span.latitudeDelta = min(mapRegion.span.latitudeDelta * 2.0, 1.0)
                mapRegion.span.longitudeDelta = min(mapRegion.span.longitudeDelta * 2.0, 1.0)
                zoomTrigger += 1
            } label: {
                Image(systemName: "minus")
                    .font(.body.weight(.bold))
                    .frame(width: 44, height: 44)
            }
        }
        .foregroundStyle(.white)
        .background(Color.black.opacity(0.7), in: RoundedRectangle(cornerRadius: 12))
    }

    private var recenterButton: some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            mapRegion = MKCoordinateRegion(
                center: assetCoord,
                span: MKCoordinateSpan(latitudeDelta: 0.004, longitudeDelta: 0.004)
            )
            zoomTrigger += 1
        } label: {
            Image(systemName: "location.fill")
                .font(.body.weight(.semibold))
                .foregroundStyle(.blue)
                .frame(width: 44, height: 44)
                .background(Color.black.opacity(0.7), in: RoundedRectangle(cornerRadius: 12))
        }
    }

    private func mapButton(icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(.white)
                .frame(width: 40, height: 40)
                .background(Color.black.opacity(0.7), in: Circle())
        }
    }

    // MARK: Bottom Panel
    private var bottomPanel: some View {
        VStack(spacing: 0) {
            Capsule().fill(Color(.systemGray3)).frame(width: 36, height: 5)
                .padding(.top, 10).padding(.bottom, 8)

            HStack(spacing: 8) {
                ForEach(BoundaryDrawMode.allCases) { mode in
                    Button {
                        guard drawMode != mode else { return }
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        withAnimation(.easeInOut(duration: 0.25)) {
                            drawMode = mode
                            clearBoundary()
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: mode == .polygon ? "pentagon" : "circle.dashed")
                                .font(.caption.weight(.semibold))
                            Text(mode.rawValue).font(.subheadline.weight(.medium))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(
                            drawMode == mode ? Color.blue : Color(.tertiarySystemFill),
                            in: RoundedRectangle(cornerRadius: 10)
                        )
                        .foregroundStyle(drawMode == mode ? .white : .primary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)

            Divider().padding(.vertical, 8)

            Group {
                switch drawMode {
                case .polygon: polygonControlsView
                case .circle: circleControlsView
                }
            }
            .padding(.horizontal, 16)

            Divider().padding(.top, 10)

            actionBar
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .padding(.bottom, 20)
        }
        .background(Color(.systemBackground).opacity(0.96))
        .clipShape(RoundedRectangle(cornerRadius: 22))
        .shadow(color: .black.opacity(0.2), radius: 20, y: -6)
        .padding(.horizontal, 8)
        .padding(.bottom, 4)
    }

    private var polygonControlsView: some View {
        HStack {
            HStack(spacing: 8) {
                ZStack {
                    Circle().fill(.blue.opacity(0.12)).frame(width: 36, height: 36)
                    Text("\(polygonPoints.count)")
                        .font(.subheadline.weight(.bold)).foregroundStyle(.blue)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text("Points placed").font(.caption.weight(.medium))
                    Text(polygonPoints.count < 3 ? "Need at least 3" : "Ready to save")
                        .font(.caption2)
                        .foregroundStyle(polygonPoints.count < 3 ? .orange : .green)
                }
            }
            Spacer()
            HStack(spacing: 4) {
                Image(systemName: "hand.tap.fill").font(.caption2)
                Text("Tap map to place").font(.caption2)
            }
            .foregroundStyle(.secondary)
            .padding(.horizontal, 10).padding(.vertical, 6)
            .background(Color(.tertiarySystemFill), in: Capsule())
        }
    }

    private var circleControlsView: some View {
        VStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Radius").font(.caption.weight(.medium)).foregroundStyle(.secondary)
                    Spacer()
                    Text("\(Int(circleRadius)) m")
                        .font(.subheadline.weight(.bold)).foregroundStyle(.purple)
                }

                Slider(value: $circleRadius, in: 10...500, step: 5) {
                    Text("Radius")
                } minimumValueLabel: {
                    Text("10").font(.caption2).foregroundStyle(.secondary)
                } maximumValueLabel: {
                    Text("500").font(.caption2).foregroundStyle(.secondary)
                }
                .tint(.purple)
            }

            HStack(spacing: 8) {
                ForEach([25, 50, 100, 200, 300], id: \.self) { r in
                    Button {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        withAnimation(.easeOut(duration: 0.2)) { circleRadius = Double(r) }
                    } label: {
                        Text("\(r)m")
                            .font(.caption2.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 7)
                            .background(
                                Int(circleRadius) == r
                                    ? Color.purple.opacity(0.18)
                                    : Color(.tertiarySystemFill),
                                in: RoundedRectangle(cornerRadius: 8)
                            )
                            .foregroundStyle(Int(circleRadius) == r ? .purple : .primary)
                    }
                    .buttonStyle(.plain)
                }
            }

            HStack(spacing: 6) {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.green)
                Text("Circle centered on asset location")
                    .font(.caption).foregroundStyle(.secondary)
                Spacer()
            }
        }
    }

    private var actionBar: some View {
        HStack(spacing: 10) {
            Button {
                showClearConfirm = true
            } label: {
                Image(systemName: "trash")
                    .font(.body.weight(.medium))
                    .frame(width: 46, height: 46)
                    .background(Color.red.opacity(0.1), in: RoundedRectangle(cornerRadius: 12))
                    .foregroundStyle(.red)
            }
            .buttonStyle(.plain)

            if drawMode == .polygon && !polygonPoints.isEmpty {
                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    withAnimation(.easeOut(duration: 0.2)) { polygonPoints.removeLast() }
                } label: {
                    Image(systemName: "arrow.uturn.backward")
                        .font(.body.weight(.medium))
                        .frame(width: 46, height: 46)
                        .background(Color.orange.opacity(0.1), in: RoundedRectangle(cornerRadius: 12))
                        .foregroundStyle(.orange)
                }
                .buttonStyle(.plain)
                .transition(.scale.combined(with: .opacity))
            }

            Spacer()

            Button {
                Task { await saveBoundary() }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "checkmark.circle.fill")
                    Text("Save Boundary").font(.subheadline.weight(.semibold))
                }
                .padding(.horizontal, 22).padding(.vertical, 13)
                .background(canSave ? Color.blue : Color(.systemGray4), in: Capsule())
                .foregroundStyle(canSave ? .white : Color(.systemGray))
            }
            .buttonStyle(.plain)
            .disabled(!canSave)
        }
    }

    // MARK: - Actions
    private func handleMapTap(_ coordinate: CLLocationCoordinate2D) {
        guard drawMode == .polygon else { return }
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            polygonPoints.append(coordinate)
        }
    }

    private func clearBoundary() {
        withAnimation(.easeOut(duration: 0.25)) {
            polygonPoints.removeAll()
            circleRadius = 50
            existingIsCircle = false
        }
    }

    private func saveBoundary() async {
        guard let assetId = asset.id else { return }
        isSaving = true

        let coords: [[String: Double]]
        switch drawMode {
        case .polygon:
            coords = polygonPoints.map { ["latitude": $0.latitude, "longitude": $0.longitude] }
        case .circle:
            let pts = Self.generateCirclePoints(center: circleCenter, radiusMeters: circleRadius, segments: 64)
            coords = pts.map { ["latitude": $0.latitude, "longitude": $0.longitude] }
        }

        await vm.saveAssetBoundary(assetId: assetId, coords: coords)
        if !asset.contractId.isEmpty {
            await vm.loadAssets(contractId: asset.contractId)
        }

        isSaving = false
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        showSaved = true
    }

    // MARK: - Circle Helpers
    static func detectCircle(points: [CLLocationCoordinate2D], assetCenter: CLLocationCoordinate2D) -> Double? {
        guard points.count >= 20 else { return nil }
        let center = CLLocation(latitude: assetCenter.latitude, longitude: assetCenter.longitude)
        let distances = points.map { CLLocation(latitude: $0.latitude, longitude: $0.longitude).distance(from: center) }
        let avgDist = distances.reduce(0, +) / Double(distances.count)
        let allClose = distances.allSatisfy { abs($0 - avgDist) < avgDist * 0.15 }
        return allClose ? avgDist : nil
    }

    static func generateCirclePoints(center: CLLocationCoordinate2D, radiusMeters: Double, segments: Int) -> [CLLocationCoordinate2D] {
        let earthRadius = 6371000.0
        return (0..<segments).map { i in
            let angle = (Double(i) / Double(segments)) * 2.0 * .pi
            let latOff = (radiusMeters / earthRadius) * cos(angle) * (180.0 / .pi)
            let lngOff = (radiusMeters / (earthRadius * cos(center.latitude * .pi / 180.0))) * sin(angle) * (180.0 / .pi)
            return CLLocationCoordinate2D(latitude: center.latitude + latOff, longitude: center.longitude + lngOff)
        }
    }
}

// MARK: - Boundary Map (UIViewRepresentable)
struct BoundaryMapView: UIViewRepresentable {
    @Binding var region: MKCoordinateRegion
    var zoomTrigger: Int
    let assetCoordinate: CLLocationCoordinate2D
    @Binding var polygonPoints: [CLLocationCoordinate2D]
    var circleCenter: CLLocationCoordinate2D?
    var circleRadius: Double
    var drawMode: BoundaryDrawMode
    var onTap: (CLLocationCoordinate2D) -> Void

    func makeUIView(context: Context) -> MKMapView {
        let map = MKMapView()
        map.delegate = context.coordinator
        map.setRegion(region, animated: false)
        map.showsUserLocation = true
        map.mapType = .hybridFlyover
        map.isRotateEnabled = true
        map.isPitchEnabled = true
        map.showsCompass = false
        map.showsScale = true
        map.pointOfInterestFilter = .excludingAll

        let tap = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleTap(_:)))
        tap.delegate = context.coordinator
        map.addGestureRecognizer(tap)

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
        map.removeAnnotations(map.annotations.filter { !($0 is MKUserLocation) })

        let assetPin = AssetPinAnnotation()
        assetPin.coordinate = assetCoordinate
        assetPin.title = "Asset Location"
        map.addAnnotation(assetPin)

        if drawMode == .polygon {
            for (i, pt) in polygonPoints.enumerated() {
                let pin = PolygonPointAnnotation()
                pin.coordinate = pt
                pin.pointIndex = i
                map.addAnnotation(pin)
            }
            if polygonPoints.count >= 3 {
                map.addOverlay(MKPolygon(coordinates: polygonPoints, count: polygonPoints.count), level: .aboveRoads)
            } else if polygonPoints.count == 2 {
                map.addOverlay(MKPolyline(coordinates: polygonPoints, count: 2), level: .aboveRoads)
            }
        }

        if drawMode == .circle, let center = circleCenter, circleRadius > 0 {
            map.addOverlay(MKCircle(center: center, radius: circleRadius), level: .aboveRoads)
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    class Coordinator: NSObject, MKMapViewDelegate, UIGestureRecognizerDelegate {
        var parent: BoundaryMapView
        var lastZoomTrigger: Int = 0
        weak var mapView: MKMapView?

        init(_ parent: BoundaryMapView) {
            self.parent = parent
        }

        func gestureRecognizer(_ g: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith o: UIGestureRecognizer) -> Bool { false }

        @objc func handleTap(_ gesture: UITapGestureRecognizer) {
            guard gesture.state == .ended, let map = gesture.view as? MKMapView else { return }
            let point = gesture.location(in: map)
            for ann in map.annotations where !(ann is MKUserLocation) {
                let annPt = map.convert(ann.coordinate, toPointTo: map)
                let hitBox = CGRect(x: annPt.x - 22, y: annPt.y - 44, width: 44, height: 44)
                if hitBox.contains(point) { return }
            }
            let coord = map.convert(point, toCoordinateFrom: map)
            parent.onTap(coord)
        }

        func mapView(_ map: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
            if annotation is MKUserLocation { return nil }

            if let poly = annotation as? PolygonPointAnnotation {
                let id = "PolyPt"
                let v = (map.dequeueReusableAnnotationView(withIdentifier: id) as? MKMarkerAnnotationView)
                    ?? MKMarkerAnnotationView(annotation: annotation, reuseIdentifier: id)
                v.annotation = poly
                v.markerTintColor = .systemBlue
                v.glyphText = "\(poly.pointIndex + 1)"
                v.titleVisibility = .hidden
                v.displayPriority = .required
                v.animatesWhenAdded = true
                return v
            }

            if annotation is AssetPinAnnotation {
                let id = "AssetPt"
                let v = (map.dequeueReusableAnnotationView(withIdentifier: id) as? MKMarkerAnnotationView)
                    ?? MKMarkerAnnotationView(annotation: annotation, reuseIdentifier: id)
                v.annotation = annotation
                v.markerTintColor = .systemRed
                v.glyphImage = UIImage(systemName: "mappin.circle.fill")
                v.displayPriority = .required
                v.titleVisibility = .visible
                return v
            }

            return nil
        }

        func mapView(_ map: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
            if let polygon = overlay as? MKPolygon {
                let r = MKPolygonRenderer(polygon: polygon)
                r.fillColor = UIColor.systemBlue.withAlphaComponent(0.15)
                r.strokeColor = UIColor.systemBlue
                r.lineWidth = 3
                r.lineJoin = .round
                return r
            }
            if let circle = overlay as? MKCircle {
                let r = MKCircleRenderer(circle: circle)
                r.fillColor = UIColor.systemPurple.withAlphaComponent(0.12)
                r.strokeColor = UIColor.systemPurple
                r.lineWidth = 3
                return r
            }
            if let line = overlay as? MKPolyline {
                let r = MKPolylineRenderer(polyline: line)
                r.strokeColor = UIColor.systemBlue.withAlphaComponent(0.6)
                r.lineWidth = 2
                r.lineDashPattern = [8, 5]
                return r
            }
            return MKOverlayRenderer(overlay: overlay)
        }

        func mapView(_ map: MKMapView, regionDidChangeAnimated animated: Bool) {
            DispatchQueue.main.async {
                self.parent.region = map.region
            }
        }
    }
}

// MARK: - Custom Annotations
class AssetPinAnnotation: MKPointAnnotation {}
class PolygonPointAnnotation: MKPointAnnotation { var pointIndex: Int = 0 }


// MARK: - Asset List (Company → Contract drill-down)
struct AssetListView: View {
    @ObservedObject var vm: SupervisorViewModel
    let contract: Contract

    var body: some View {
        List {
            if vm.assets.isEmpty && !vm.isLoading {
                EmptyStateView(icon: "mappin.slash", title: "No assets", subtitle: "Technicians will add assets to this contract")
            }
            ForEach(vm.assets) { asset in
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text(asset.name).font(.headline)
                        Spacer()
                        StatusBadge(asset.status, color: asset.status == "ACTIVE" ? AppTheme.success : AppTheme.textSecondary)
                    }
                    Text(asset.assetTag).font(.caption).foregroundStyle(.secondary)
                    HStack(spacing: 4) {
                        Image(systemName: "person.fill").font(.caption2)
                        Text(asset.technicianName).font(.caption)
                    }.foregroundStyle(.secondary)
                }
                .padding(.vertical, 4)
            }
        }
        .navigationTitle(contract.contractName)
        .navAppearance()
        .task { await vm.loadAssets(contractId: contract.id) }
        .refreshable { await vm.loadAssets(contractId: contract.id) }
    }
}
