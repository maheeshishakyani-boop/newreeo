//
//
//import SwiftUI
//import MapKit
//import CoreLocation
//
//// ═══════════════════════════════════════════════════════════════
//// MARK: - Tech Asset List
//// ═══════════════════════════════════════════════════════════════
//
//struct TechAssetListView: View {
//    @ObservedObject var vm: TechnicianViewModel
//    @State private var showCreateForm = false
//    @State private var animateList = false
//
//    var body: some View {
//        ZStack {
//            Color(.systemGroupedBackground).ignoresSafeArea()
//
//            if vm.assets.isEmpty && !vm.isLoading {
//                VStack(spacing: 16) {
//                    Spacer()
//                    ZStack {
//                        Circle().fill(.blue.opacity(0.06)).frame(width: 110, height: 110)
//                        Image(systemName: "mappin.circle")
//                            .font(.system(size: 40, weight: .light)).foregroundStyle(.blue.opacity(0.45))
//                    }
//                    Text("No Assets Yet").font(.title3.weight(.semibold))
//                    Text("Tap the button below to register\nyour first asset")
//                        .font(.subheadline).foregroundStyle(.secondary).multilineTextAlignment(.center)
//                    Spacer()
//                }
//            } else {
//                ScrollView {
//                    LazyVStack(spacing: 10) {
//                        ForEach(Array(vm.assets.enumerated()), id: \.element.id) { index, asset in
//                            TechAssetRow(asset: asset, vm: vm)
//                                .padding(.horizontal, 16)
//                                .offset(y: animateList ? 0 : 20)
//                                .opacity(animateList ? 1 : 0)
//                                .animation(
//                                    .spring(response: 0.4, dampingFraction: 0.8).delay(Double(index) * 0.04),
//                                    value: animateList
//                                )
//                        }
//                    }
//                    .padding(.vertical, 12)
//                }
//            }
//        }
//        .navigationTitle("My Assets")
//        .toolbar {
//            ToolbarItem(placement: .primaryAction) {
//                Button {
//                    showCreateForm = true
//                } label: {
//                    Image(systemName: "plus.circle.fill")
//                        .font(.title3)
//                }
//            }
//        }
//        .sheet(isPresented: $showCreateForm) {
//            AssetCreationFormView(vm: vm)
//        }
//        .task {
//            await vm.loadAssets()
//            await vm.loadContracts()
//            withAnimation(.spring(response: 0.4, dampingFraction: 0.8).delay(0.1)) {
//                animateList = true
//            }
//        }
//        .refreshable {
//            await vm.loadAssets()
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
//        .alert("Success", isPresented: $vm.showSuccess) {
//            Button("OK") {}
//        } message: {
//            Text(vm.successMessage ?? "")
//        }
//        .alert("Error", isPresented: $vm.showError) {
//            Button("OK") {}
//        } message: {
//            Text(vm.errorMessage ?? "")
//        }
//    }
//}
//
//// ═══════════════════════════════════════════════════════════════
//// MARK: - Asset Row
//// ═══════════════════════════════════════════════════════════════
//
//struct TechAssetRow: View {
//    let asset: Asset
//    let vm: TechnicianViewModel
//
//    @State private var showQR = false
//
//    var body: some View {
//        VStack(alignment: .leading, spacing: 10) {
//            HStack(alignment: .top) {
//                VStack(alignment: .leading, spacing: 3) {
//                    Text(asset.name).font(.headline)
//                    Text(asset.assetTag).font(.caption.monospaced()).foregroundStyle(.secondary)
//                }
//                Spacer()
//                Text(asset.status)
//                    .font(.caption2.weight(.bold)).textCase(.uppercase)
//                    .padding(.horizontal, 8).padding(.vertical, 4)
//                    .background(
//                        asset.status == "ACTIVE" ? Color.green.opacity(0.1) : Color.gray.opacity(0.1),
//                        in: Capsule()
//                    )
//                    .foregroundStyle(asset.status == "ACTIVE" ? .green : .gray)
//            }
//
//            HStack(spacing: 12) {
//                Label(asset.assetType, systemImage: "wrench.and.screwdriver")
//                    .font(.caption).foregroundStyle(.secondary)
//                Spacer()
//                Label(asset.companyName, systemImage: "building.2")
//                    .font(.caption).foregroundStyle(.secondary)
//            }
//
//            HStack(spacing: 12) {
//                Label(
//                    String(format: "%.4f, %.4f", asset.latitude, asset.longitude),
//                    systemImage: "mappin"
//                )
//                .font(.caption).foregroundStyle(.tertiary)
//
//                Spacer()
//
//                if let _ = asset.id {
//                    Button {
//                        showQR = true
//                    } label: {
//                        HStack(spacing: 4) {
//                            Image(systemName: "qrcode")
//                            Text("QR")
//                        }
//                        .font(.caption.weight(.medium))
//                        .padding(.horizontal, 10).padding(.vertical, 5)
//                        .background(Color(.tertiarySystemFill), in: Capsule())
//                        .foregroundStyle(.primary)
//                    }
//                    .buttonStyle(.plain)
//                }
//            }
//        }
//        .padding(14)
//        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
//        .sheet(isPresented: $showQR) {
//            QRCodeSheetView(asset: asset, vm: vm)
//        }
//    }
//}
//
//// ═══════════════════════════════════════════════════════════════
//// MARK: - QR Code Sheet
//// ═══════════════════════════════════════════════════════════════
//
//struct QRCodeSheetView: View {
//    let asset: Asset
//    let vm: TechnicianViewModel
//    @Environment(\.dismiss) private var dismiss
//
//    var body: some View {
//        NavigationStack {
//            VStack(spacing: 20) {
//                Text(asset.name).font(.headline)
//                Text(asset.assetTag).font(.subheadline).foregroundStyle(.secondary)
//
//                if let assetId = asset.id,
//                   let qrImage = vm.generateQRCode(for: assetId) {
//                    Image(uiImage: qrImage)
//                        .interpolation(.none)
//                        .resizable()
//                        .scaledToFit()
//                        .frame(width: 220, height: 220)
//                        .padding(20)
//                        .background(Color.white, in: RoundedRectangle(cornerRadius: 16))
//                } else {
//                    Text("Unable to generate QR code")
//                        .foregroundStyle(.secondary)
//                }
//
//                Spacer()
//            }
//            .padding(.top, 32)
//            .navigationTitle("Asset QR Code")
//            .navigationBarTitleDisplayMode(.inline)
//            .toolbar {
//                ToolbarItem(placement: .confirmationAction) {
//                    Button("Done") { dismiss() }
//                }
//            }
//        }
//    }
//}
//
//// ═══════════════════════════════════════════════════════════════
//// MARK: - Asset Creation Form
//// ═══════════════════════════════════════════════════════════════
//
//struct AssetCreationFormView: View {
//    @ObservedObject var vm: TechnicianViewModel
//    @Environment(\.dismiss) private var dismiss
//
//    @State private var name = ""
//    @State private var category = "Electrical Systems"
//    @State private var serialNumber = ""
//    @State private var notes = ""
//    @State private var selectedContractId = ""
//    @State private var selectedLocation: CLLocationCoordinate2D?
//    @State private var showLocationPicker = false
//
//    private let categories = [
//        "Electrical Systems", "Plumbing Systems", "HVAC & Mechanical",
//        "Civil & Masonry", "Carpentry & Joinery", "Elevator Maintenance",
//        "Roofing Systems", "Automation Systems", "Lighting Systems", "Other"
//    ]
//
//    private var selectedContract: Contract? {
//        vm.contracts.first(where: { $0.id == selectedContractId })
//    }
//
//    private var canSubmit: Bool {
//        !name.isEmpty && !selectedContractId.isEmpty && selectedLocation != nil
//    }
//
//    var body: some View {
//        NavigationStack {
//            Form {
//                // ── Asset Details ──
//                Section {
//                    TextField("Asset Name", text: $name)
//                    Picker("Category", selection: $category) {
//                        ForEach(categories, id: \.self) { Text($0) }
//                    }
//                    TextField("Serial Number (optional)", text: $serialNumber)
//                    TextField("Notes (optional)", text: $notes, axis: .vertical)
//                        .lineLimit(3...5)
//                } header: {
//                    Text("Asset Details")
//                } footer: {
//                    Text("Enter the basic information about this asset.")
//                }
//
//                // ── Contract ──
//                Section {
//                    if vm.contracts.isEmpty {
//                        HStack {
//                            Image(systemName: "exclamationmark.triangle")
//                                .foregroundStyle(.orange)
//                            Text("No contracts available")
//                                .font(.subheadline)
//                                .foregroundStyle(.secondary)
//                        }
//                    } else {
//                        Picker("Contract", selection: $selectedContractId) {
//                            Text("Select contract…").tag("")
//                            ForEach(vm.contracts) { c in
//                                Text("\(c.contractName) — \(c.companyName)").tag(c.id ?? "")
//                            }
//                        }
//                    }
//                } header: {
//                    Text("Assign to Contract")
//                }
//
//                // ── Location ──
//                Section {
//                    if let loc = selectedLocation {
//                        HStack {
//                            VStack(alignment: .leading, spacing: 4) {
//                                HStack(spacing: 6) {
//                                    Image(systemName: "checkmark.circle.fill")
//                                        .foregroundStyle(.green)
//                                    Text("Location Selected")
//                                        .font(.subheadline.weight(.medium))
//                                }
//                                Text(String(format: "%.6f, %.6f", loc.latitude, loc.longitude))
//                                    .font(.caption.monospaced())
//                                    .foregroundStyle(.secondary)
//                            }
//                            Spacer()
//                            Button("Change") {
//                                showLocationPicker = true
//                            }
//                            .font(.subheadline)
//                        }
//                    } else {
//                        Button {
//                            showLocationPicker = true
//                        } label: {
//                            HStack {
//                                Image(systemName: "map.fill")
//                                    .foregroundStyle(.blue)
//                                Text("Select Asset Location")
//                                    .font(.subheadline.weight(.medium))
//                                    .foregroundStyle(.primary)
//                                Spacer()
//                                Image(systemName: "chevron.right")
//                                    .font(.caption.weight(.semibold))
//                                    .foregroundStyle(.tertiary)
//                            }
//                        }
//                    }
//                } header: {
//                    Text("Location")
//                } footer: {
//                    Text("Pin the asset's physical location on the map or use your current location.")
//                }
//
//                // ── Submit ──
//                Section {
//                    Button {
//                        Task { await createAsset() }
//                    } label: {
//                        HStack {
//                            Spacer()
//                            if vm.isLoading {
//                                ProgressView().tint(.white)
//                            } else {
//                                Text("Create Asset")
//                                    .font(.headline)
//                            }
//                            Spacer()
//                        }
//                        .padding(.vertical, 4)
//                    }
//                    .disabled(!canSubmit || vm.isLoading)
//                    .listRowBackground(canSubmit ? Color.blue : Color(.systemGray4))
//                    .foregroundStyle(canSubmit ? .white : Color(.systemGray))
//                }
//            }
//            .navigationTitle("New Asset")
//            .navigationBarTitleDisplayMode(.inline)
//            .toolbar {
//                ToolbarItem(placement: .cancellationAction) {
//                    Button("Cancel") { dismiss() }
//                }
//            }
//            .fullScreenCover(isPresented: $showLocationPicker) {
//                AssetLocationPickerView(selectedLocation: $selectedLocation)
//            }
//            .task {
//                if vm.contracts.isEmpty { await vm.loadContracts() }
//            }
//        }
//    }
//
//    private func createAsset() async {
//        guard let loc = selectedLocation,
//              let contract = selectedContract else { return }
//
//        let _ = await vm.createAsset(
//            name: name,
//            category: category,
//            serial: serialNumber.isEmpty ? nil : serialNumber,
//            notes: notes.isEmpty ? nil : notes,
//            contractId: contract.id ?? "",
//            contractName: contract.contractName,
//            companyId: contract.companyId,
//            companyName: contract.companyName,
//            location: loc
//        )
//        dismiss()
//    }
//}
//
//// ═══════════════════════════════════════════════════════════════
//// MARK: - Location Picker (Full-Screen Map with Current Location Support)
//// ═══════════════════════════════════════════════════════════════
//
//struct AssetLocationPickerView: View {
//    @Binding var selectedLocation: CLLocationCoordinate2D?
//    @Environment(\.dismiss) private var dismiss
//
//    @State private var pinCoordinate: CLLocationCoordinate2D?
////    @State private var mapRegion = MKCoordinateRegion(
////        center: CLLocationCoordinate2D(latitude: 7.8731, longitude: 80.7718),
////        span: MKCoordinateSpan(latitudeDelta: 2.0, longitudeDelta: 2.0)
////    )
//    @State private var mapRegion = MKCoordinateRegion(
//        center: CLLocationCoordinate2D(latitude: 37.7749, longitude: -122.4194), // San Francisco
//        span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
//    )
//    @State private var zoomTrigger: Int = 0
//    @State private var isGettingCurrentLocation = false
//    @State private var locationError: String?
//    @State private var showLocationPermissionAlert = false
//
//    // Search
//    @State private var searchText = ""
//    @State private var searchResults: [MKMapItem] = []
//    @State private var isSearching = false
//    @State private var showSearchResults = false
//
//    var body: some View {
//        ZStack {
//            // ── Map ──
//            LocationPickerMapView(
//                region: $mapRegion,
//                zoomTrigger: zoomTrigger,
//                pinCoordinate: $pinCoordinate,
//                onTap: { coord in
//                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
//                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
//                        pinCoordinate = coord
//                    }
//                }
//            )
//            .ignoresSafeArea()
//            .onAppear {
//                LocationManagerService.shared.requestPermission()
//            }
//
//            // Loading overlay for current location
//            if isGettingCurrentLocation {
//                Color.black.opacity(0.3)
//                    .ignoresSafeArea()
//                VStack(spacing: 16) {
//                    ProgressView()
//                        .tint(.white)
//                        .scaleEffect(1.5)
//                    Text("Getting your location...")
//                        .font(.subheadline)
//                        .foregroundStyle(.white)
//                }
//                .padding(20)
//                .background(Color.black.opacity(0.8), in: RoundedRectangle(cornerRadius: 12))
//            }
//
//            VStack(spacing: 0) {
//                topBar
//                Spacer()
//            }
//
//            if showSearchResults && !searchResults.isEmpty {
//                VStack {
//                    Spacer().frame(height: 120)
//                    searchResultsList
//                    Spacer()
//                }
//            }
//
//            VStack(spacing: 0) {
//                Spacer().frame(height: 140)
//                HStack {
//                    Spacer()
//                    VStack(spacing: 10) {
//                        zoomControls
//                        currentLocationButton
//                    }
//                    .padding(.trailing, 14)
//                }
//                Spacer()
//            }
//
//            VStack {
//                Spacer()
//                bottomBar
//            }
//        }
//        .alert("Location Access Needed", isPresented: $showLocationPermissionAlert) {
//            Button("Cancel", role: .cancel) { }
//            Button("Open Settings") {
//                if let url = URL(string: UIApplication.openSettingsURLString) {
//                    UIApplication.shared.open(url)
//                }
//            }
//        } message: {
//            Text("Please enable location access to use your current location for asset placement.")
//        }
//        .alert("Location Error", isPresented: .constant(locationError != nil)) {
//            Button("OK") { locationError = nil }
//        } message: {
//            Text(locationError ?? "")
//        }
//    }
//
//    // MARK: - Current Location Handler
//
//    private func useCurrentLocation() {
//        let status = LocationManagerService.shared.authorizationStatus
//        
//        switch status {
//        case .notDetermined:
//            LocationManagerService.shared.requestPermission()
//            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
//                useCurrentLocation()
//            }
//            return
//        case .denied, .restricted:
//            showLocationPermissionAlert = true
//            return
//        case .authorizedWhenInUse, .authorizedAlways:
//            break
//        @unknown default:
//            break
//        }
//        
//        isGettingCurrentLocation = true
//        let generator = UINotificationFeedbackGenerator()
//        generator.prepare()
//        
//        if let loc = LocationManagerService.shared.currentLocation {
//            DispatchQueue.main.async {
//                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
//                    pinCoordinate = loc
//                    mapRegion = MKCoordinateRegion(
//                        center: loc,
//                        span: MKCoordinateSpan(latitudeDelta: 0.002, longitudeDelta: 0.002)
//                    )
//                    zoomTrigger += 1
//                }
//                isGettingCurrentLocation = false
//                generator.notificationOccurred(.success)
//            }
//        } else {
//            LocationManagerService.shared.requestCurrentLocation { coord in
//                DispatchQueue.main.async {
//                    isGettingCurrentLocation = false
//                    if let coord = coord {
//                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
//                            pinCoordinate = coord
//                            mapRegion = MKCoordinateRegion(
//                                center: coord,
//                                span: MKCoordinateSpan(latitudeDelta: 0.002, longitudeDelta: 0.002)
//                            )
//                            zoomTrigger += 1
//                        }
//                        generator.notificationOccurred(.success)
//                    } else {
//                        locationError = "Unable to get your current location. Please check your GPS signal and try again."
//                        generator.notificationOccurred(.error)
//                    }
//                }
//            }
//        }
//    }
//
//    // MARK: Top Bar
//
//    private var topBar: some View {
//        VStack(spacing: 8) {
//            HStack(spacing: 10) {
//                Button { dismiss() } label: {
//                    Image(systemName: "xmark")
//                        .font(.subheadline.weight(.bold))
//                        .foregroundStyle(.white)
//                        .frame(width: 40, height: 40)
//                        .background(Color.black.opacity(0.7), in: Circle())
//                }
//
//                HStack(spacing: 8) {
//                    Image(systemName: "magnifyingglass")
//                        .font(.subheadline)
//                        .foregroundStyle(.white.opacity(0.7))
//                    TextField("Search location…", text: $searchText)
//                        .font(.subheadline)
//                        .foregroundStyle(.white)
//                        .autocorrectionDisabled()
//                        .textInputAutocapitalization(.never)
//                        .onSubmit { performSearch() }
//                        .onChange(of: searchText) { newVal in
//                            if newVal.isEmpty {
//                                showSearchResults = false
//                                searchResults = []
//                            }
//                        }
//
//                    if !searchText.isEmpty {
//                        Button {
//                            searchText = ""
//                            searchResults = []
//                            showSearchResults = false
//                        } label: {
//                            Image(systemName: "xmark.circle.fill")
//                                .foregroundStyle(.white.opacity(0.5))
//                        }
//                    }
//                }
//                .padding(.horizontal, 12)
//                .padding(.vertical, 10)
//                .background(Color.black.opacity(0.7), in: Capsule())
//
//                Button { performSearch() } label: {
//                    Image(systemName: "arrow.right.circle.fill")
//                        .font(.title3)
//                        .foregroundStyle(.white)
//                        .frame(width: 40, height: 40)
//                        .background(Color.blue, in: Circle())
//                }
//                .disabled(searchText.isEmpty)
//                .opacity(searchText.isEmpty ? 0.5 : 1)
//            }
//        }
//        .padding(.horizontal, 16)
//        .padding(.top, 56)
//    }
//
//    // MARK: Search Results
//
//    private var searchResultsList: some View {
//        VStack(spacing: 0) {
//            ForEach(searchResults.prefix(5), id: \.self) { item in
//                Button {
//                    selectSearchResult(item)
//                } label: {
//                    HStack(spacing: 10) {
//                        Image(systemName: "mappin.circle.fill")
//                            .foregroundStyle(.red)
//                        VStack(alignment: .leading, spacing: 2) {
//                            Text(item.name ?? "Unknown")
//                                .font(.subheadline.weight(.medium))
//                                .foregroundStyle(.white)
//                            if let address = item.placemark.title {
//                                Text(address)
//                                    .font(.caption)
//                                    .foregroundStyle(.white.opacity(0.6))
//                                    .lineLimit(1)
//                            }
//                        }
//                        Spacer()
//                        Image(systemName: "chevron.right")
//                            .font(.caption).foregroundStyle(.white.opacity(0.4))
//                    }
//                    .padding(.horizontal, 14)
//                    .padding(.vertical, 12)
//                }
//
//                if item != searchResults.prefix(5).last {
//                    Divider().overlay(Color.white.opacity(0.1))
//                }
//            }
//        }
//        .background(Color.black.opacity(0.85), in: RoundedRectangle(cornerRadius: 14))
//        .padding(.horizontal, 16)
//    }
//
//    // MARK: Zoom + Location Controls
//
//    private var zoomControls: some View {
//        VStack(spacing: 0) {
//            Button {
//                UIImpactFeedbackGenerator(style: .light).impactOccurred()
//                mapRegion.span.latitudeDelta = max(mapRegion.span.latitudeDelta * 0.5, 0.0001)
//                mapRegion.span.longitudeDelta = max(mapRegion.span.longitudeDelta * 0.5, 0.0001)
//                zoomTrigger += 1
//            } label: {
//                Image(systemName: "plus").font(.body.weight(.bold))
//                    .frame(width: 44, height: 44)
//            }
//            Divider().frame(width: 34)
//            Button {
//                UIImpactFeedbackGenerator(style: .light).impactOccurred()
//                mapRegion.span.latitudeDelta = min(mapRegion.span.latitudeDelta * 2, 80)
//                mapRegion.span.longitudeDelta = min(mapRegion.span.longitudeDelta * 2, 80)
//                zoomTrigger += 1
//            } label: {
//                Image(systemName: "minus").font(.body.weight(.bold))
//                    .frame(width: 44, height: 44)
//            }
//        }
//        .foregroundStyle(.white)
//        .background(Color.black.opacity(0.7), in: RoundedRectangle(cornerRadius: 12))
//    }
//
//    private var currentLocationButton: some View {
//        Button {
//            useCurrentLocation()
//        } label: {
//            VStack(spacing: 4) {
//                Image(systemName: "location.fill")
//                    .font(.body.weight(.semibold))
//                Text("Current")
//                    .font(.caption2)
//            }
//            .foregroundStyle(.white)
//            .frame(width: 50, height: 50)
//            .background(
//                LocationManagerService.shared.currentLocation != nil
//                    ? Color.blue.opacity(0.9)
//                    : Color.gray.opacity(0.7),
//                in: RoundedRectangle(cornerRadius: 12)
//            )
//        }
//        .disabled(isGettingCurrentLocation)
//    }
//
//    // MARK: Bottom Bar
//
//    private var bottomBar: some View {
//        VStack(spacing: 0) {
//            if let pin = pinCoordinate {
//                HStack(spacing: 10) {
//                    Image(systemName: "mappin.circle.fill")
//                        .font(.title3).foregroundStyle(.red)
//                    VStack(alignment: .leading, spacing: 2) {
//                        Text("Selected Location")
//                            .font(.caption.weight(.medium))
//                        Text(String(format: "%.6f, %.6f", pin.latitude, pin.longitude))
//                            .font(.caption.monospaced())
//                            .foregroundStyle(.secondary)
//                    }
//                    Spacer()
//                    Button {
//                        withAnimation { pinCoordinate = nil }
//                    } label: {
//                        Text("Clear")
//                            .font(.caption.weight(.semibold))
//                            .foregroundStyle(.red)
//                            .padding(.horizontal, 12).padding(.vertical, 6)
//                            .background(Color.red.opacity(0.1), in: Capsule())
//                    }
//                    .buttonStyle(.plain)
//                }
//                .padding(.horizontal, 20)
//                .padding(.top, 16)
//                .padding(.bottom, 10)
//            } else {
//                VStack(spacing: 12) {
//                    HStack(spacing: 8) {
//                        Image(systemName: "hand.tap.fill")
//                            .foregroundStyle(.secondary)
//                        Text("Tap map to place pin")
//                            .font(.caption)
//                            .foregroundStyle(.secondary)
//                        
//                        Text("OR")
//                            .font(.caption.bold())
//                            .foregroundStyle(.secondary)
//                        
//                        Image(systemName: "location.fill")
//                            .foregroundStyle(.blue)
//                        Text("use current location")
//                            .font(.caption)
//                            .foregroundStyle(.secondary)
//                    }
//                    
//                    Button {
//                        useCurrentLocation()
//                    } label: {
//                        HStack {
//                            if isGettingCurrentLocation {
//                                ProgressView()
//                                    .tint(.blue)
//                                    .scaleEffect(0.8)
//                            } else {
//                                Image(systemName: "location.fill")
//                                Text("Use My Current Location")
//                            }
//                        }
//                        .font(.subheadline.weight(.medium))
//                        .frame(maxWidth: .infinity)
//                        .padding(.vertical, 12)
//                        .background(Color.blue.opacity(0.15), in: RoundedRectangle(cornerRadius: 12))
//                        .foregroundStyle(.blue)
//                    }
//                    .buttonStyle(.plain)
//                    .disabled(isGettingCurrentLocation)
//                }
//                .padding(.horizontal, 20)
//                .padding(.top, 16)
//                .padding(.bottom, 10)
//            }
//
//            Button {
//                UINotificationFeedbackGenerator().notificationOccurred(.success)
//                selectedLocation = pinCoordinate
//                dismiss()
//            } label: {
//                Text("Confirm Location")
//                    .font(.headline)
//                    .frame(maxWidth: .infinity)
//                    .padding(.vertical, 16)
//                    .background(pinCoordinate != nil ? Color.blue : Color(.systemGray4), in: RoundedRectangle(cornerRadius: 14))
//                    .foregroundStyle(pinCoordinate != nil ? .white : Color(.systemGray))
//            }
//            .buttonStyle(.plain)
//            .disabled(pinCoordinate == nil)
//            .padding(.horizontal, 20)
//            .padding(.bottom, 30)
//        }
//        .background(Color(.systemBackground).opacity(0.96))
//        .clipShape(RoundedRectangle(cornerRadius: 22))
//        .shadow(color: .black.opacity(0.2), radius: 20, y: -6)
//        .padding(.horizontal, 8)
//        .padding(.bottom, 4)
//    }
//
//    // MARK: Search Functions
//
//    private func performSearch() {
//        guard !searchText.isEmpty else { return }
//        isSearching = true
//        let request = MKLocalSearch.Request()
//        request.naturalLanguageQuery = searchText
//        request.region = mapRegion
//
//        MKLocalSearch(request: request).start { response, error in
//            DispatchQueue.main.async {
//                isSearching = false
//                if let items = response?.mapItems {
//                    searchResults = items
//                    showSearchResults = true
//                }
//            }
//        }
//    }
//
//    private func selectSearchResult(_ item: MKMapItem) {
//        let coord = item.placemark.coordinate
//        pinCoordinate = coord
//        mapRegion = MKCoordinateRegion(
//            center: coord,
//            span: MKCoordinateSpan(latitudeDelta: 0.005, longitudeDelta: 0.005)
//        )
//        zoomTrigger += 1
//        searchResults = []
//        showSearchResults = false
//        searchText = item.name ?? ""
//        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
//    }
//}
//
//// ═══════════════════════════════════════════════════════════════
//// MARK: - Location Picker Map (UIViewRepresentable)
//// ═══════════════════════════════════════════════════════════════
//
//struct LocationPickerMapView: UIViewRepresentable {
//    @Binding var region: MKCoordinateRegion
//    var zoomTrigger: Int
//    @Binding var pinCoordinate: CLLocationCoordinate2D?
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
//        map.showsCompass = false
//        map.showsScale = true
//        map.pointOfInterestFilter = .includingAll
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
//        if context.coordinator.lastZoomTrigger != zoomTrigger {
//            context.coordinator.lastZoomTrigger = zoomTrigger
//            map.setRegion(region, animated: true)
//        }
//
//        map.removeAnnotations(map.annotations.filter { !($0 is MKUserLocation) })
//
//        if let pin = pinCoordinate {
//            let annotation = MKPointAnnotation()
//            annotation.coordinate = pin
//            annotation.title = "Asset Location"
//            map.addAnnotation(annotation)
//        }
//    }
//
//    func makeCoordinator() -> Coordinator { Coordinator(self) }
//
//    class Coordinator: NSObject, MKMapViewDelegate, UIGestureRecognizerDelegate {
//        var parent: LocationPickerMapView
//        var lastZoomTrigger: Int = 0
//        weak var mapView: MKMapView?
//
//        init(_ parent: LocationPickerMapView) { self.parent = parent }
//
//        func gestureRecognizer(_ g: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith o: UIGestureRecognizer) -> Bool { false }
//
//        @objc func handleTap(_ gesture: UITapGestureRecognizer) {
//            guard gesture.state == .ended, let map = gesture.view as? MKMapView else { return }
//            let point = gesture.location(in: map)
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
//            let id = "AssetPin"
//            let v = (map.dequeueReusableAnnotationView(withIdentifier: id) as? MKMarkerAnnotationView)
//                ?? MKMarkerAnnotationView(annotation: annotation, reuseIdentifier: id)
//            v.annotation = annotation
//            v.markerTintColor = .systemRed
//            v.glyphImage = UIImage(systemName: "mappin.circle.fill")
//            v.displayPriority = .required
//            v.animatesWhenAdded = true
//            v.titleVisibility = .visible
//            v.isDraggable = true
//            return v
//        }
//
//        func mapView(_ map: MKMapView, annotationView view: MKAnnotationView, didChange newState: MKAnnotationView.DragState, fromOldState oldState: MKAnnotationView.DragState) {
//            if newState == .ending, let coord = view.annotation?.coordinate {
//                parent.pinCoordinate = coord
//            }
//        }
//
//        func mapView(_ map: MKMapView, regionDidChangeAnimated animated: Bool) {
//            DispatchQueue.main.async { self.parent.region = map.region }
//        }
//    }
//}

import SwiftUI
import MapKit
import CoreLocation

// MARK: - Asset List
struct TechAssetListView: View {
    @ObservedObject var vm: TechnicianViewModel
    @State private var showCreateForm = false
    @State private var animateList    = false

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground).ignoresSafeArea()

            if vm.assets.isEmpty && !vm.isLoading {
                VStack(spacing: 16) {
                    Spacer()
                    ZStack {
                        Circle().fill(.blue.opacity(0.06)).frame(width: 110, height: 110)
                        Image(systemName: "mappin.circle")
                            .font(.system(size: 40, weight: .light))
                            .foregroundStyle(.blue.opacity(0.45))
                            .accessibilityHidden(true)
                    }
                    Text("No Assets Yet").font(.title3.weight(.semibold))
                    Text("Tap the + button to register\nyour first asset")
                        .font(.subheadline).foregroundStyle(.secondary).multilineTextAlignment(.center)
                    Spacer()
                }
                .accessibilityElement(children: .combine)
                .accessibilityLabel("No assets yet. Tap the add button to register your first asset.")
            } else {
                ScrollView {
                    LazyVStack(spacing: 10) {
                        ForEach(Array(vm.assets.enumerated()), id: \.element.id) { index, asset in
                            TechAssetRow(asset: asset, vm: vm)
                                .padding(.horizontal, 16)
                                .offset(y: animateList ? 0 : (reduceMotion ? 0 : 20))
                                .opacity(animateList ? 1 : (reduceMotion ? 1 : 0))
                                .animation(
                                    reduceMotion ? nil
                                        : .spring(response: 0.4, dampingFraction: 0.8)
                                            .delay(Double(index) * 0.04),
                                    value: animateList
                                )
                        }
                    }
                    .padding(.vertical, 12)
                }
            }
        }
        .navigationTitle("My Assets")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showCreateForm = true
                } label: {
                    Image(systemName: "plus.circle.fill").font(.title3)
                }
                .accessibilityLabel("Add asset")
                .accessibilityHint("Opens the form to register a new asset")
            }
        }
        .sheet(isPresented: $showCreateForm) {
            AssetCreationFormView(vm: vm)
        }
        .task {
            await vm.loadAssets()
            await vm.loadContracts()
            if reduceMotion {
                animateList = true
            } else {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.8).delay(0.1)) {
                    animateList = true
                }
            }
            UIAccessibility.post(
                notification: .announcement,
                argument: "Assets loaded: \(vm.assets.count) assets"
            )
        }
        .refreshable { await vm.loadAssets() }
        .overlay {
            if vm.isLoading {
                ZStack {
                    Color.black.opacity(0.25).ignoresSafeArea()
                    ProgressView()
                        .tint(.white).scaleEffect(1.2).padding(20)
                        .background(Color.black.opacity(0.6), in: RoundedRectangle(cornerRadius: 12))
                }
                .accessibilityLabel("Loading assets")
            }
        }
        .alert("Success", isPresented: $vm.showSuccess) {
            Button("OK") {}
        } message: { Text(vm.successMessage ?? "") }
        .alert("Error", isPresented: $vm.showError) {
            Button("OK") {}
        } message: { Text(vm.errorMessage ?? "") }
    }
}

// MARK: - Asset Row
struct TechAssetRow: View {
    let asset: Asset
    let vm:    TechnicianViewModel
    @State private var showQR = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(asset.name).font(.headline)
                    Text(asset.assetTag)
                        .font(.caption.monospaced())
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Text(asset.status)
                    .font(.caption2.weight(.bold))
                    .textCase(.uppercase)
                    .padding(.horizontal, 8).padding(.vertical, 4)
                    .background(
                        asset.status == "ACTIVE" ? Color.green.opacity(0.1) : Color.gray.opacity(0.1),
                        in: Capsule()
                    )
                    .foregroundStyle(asset.status == "ACTIVE" ? .green : .gray)
            }

            HStack(spacing: 12) {
                Label(asset.assetType, systemImage: "wrench.and.screwdriver")
                    .font(.caption).foregroundStyle(.secondary)
                Spacer()
                Label(asset.companyName, systemImage: "building.2")
                    .font(.caption).foregroundStyle(.secondary)
            }

            HStack(spacing: 12) {
                Label(
                    String(format: "%.4f, %.4f", asset.latitude, asset.longitude),
                    systemImage: "mappin"
                )
                .font(.caption).foregroundStyle(.tertiary)
                Spacer()
                if let _ = asset.id {
                    Button {
                        showQR = true
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "qrcode")
                            Text("QR")
                        }
                        .font(.caption.weight(.medium))
                        .padding(.horizontal, 10).padding(.vertical, 5)
                        .frame(minHeight: AppTheme.minTouchTarget)
                        .background(Color(.tertiarySystemFill), in: Capsule())
                        .foregroundStyle(.primary)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("View QR code for \(asset.name)")
                    .accessibilityHint("Opens the QR code sheet for this asset")
                }
            }
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
        .accessibilityElement(children: .combine)
        .accessibilityLabel(
            "\(asset.name), tag \(asset.assetTag), type \(asset.assetType), " +
            "company \(asset.companyName), status \(asset.status.lowercased())"
        )
        .sheet(isPresented: $showQR) {
            QRCodeSheetView(asset: asset, vm: vm)
        }
    }
}

// MARK: - QR Code Sheet
struct QRCodeSheetView: View {
    let asset: Asset
    let vm:    TechnicianViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Text(asset.name)
                    .font(.headline)
                Text(asset.assetTag)
                    .font(.subheadline).foregroundStyle(.secondary)

                if let assetId = asset.id, let qrImage = vm.generateQRCode(for: assetId) {
                    Image(uiImage: qrImage)
                        .interpolation(.none)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 220, height: 220)
                        .padding(20)
                        .background(Color.white, in: RoundedRectangle(cornerRadius: 16))
                        .accessibilityLabel("QR code for \(asset.name), tag \(asset.assetTag)")
                        .accessibilityHint("This QR code can be scanned by tenants to report issues")
                } else {
                    Text("Unable to generate QR code")
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }
            .padding(.top, 32)
            .navigationTitle("Asset QR Code")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .accessibilityLabel("Close QR code")
                }
            }
        }
    }
}

//// MARK: - Asset Creation Form
//struct AssetCreationFormView: View {
//    @ObservedObject var vm: TechnicianViewModel
//    @Environment(\.dismiss) private var dismiss
//
//    @State private var name               = ""
//    @State private var category           = "Electrical Systems"
//    @State private var serialNumber       = ""
//    @State private var notes              = ""
//    @State private var selectedContractId = ""
//    @State private var selectedLocation:  CLLocationCoordinate2D?
//    @State private var showLocationPicker = false
//
//    private let categories = [
//        "Electrical Systems", "Plumbing Systems", "HVAC & Mechanical",
//        "Civil & Masonry", "Carpentry & Joinery", "Elevator Maintenance",
//        "Roofing Systems", "Automation Systems", "Lighting Systems", "Other"
//    ]
//    private var selectedContract: Contract? {
//        vm.contracts.first(where: { $0.id == selectedContractId })
//    }
//    private var canSubmit: Bool {
//        !name.isEmpty && !selectedContractId.isEmpty && selectedLocation != nil
//    }
//
//    var body: some View {
//        NavigationStack {
//            Form {
//                Section {
//                    TextField("Asset Name", text: $name)
//                        .accessibilityLabel("Asset name")
//                        .accessibilityHint("Enter a descriptive name for this asset")
//                    Picker("Category", selection: $category) {
//                        ForEach(categories, id: \.self) { Text($0) }
//                    }
//                    .accessibilityLabel("Category")
//                    .accessibilityHint("Select the category that best describes this asset")
//                    TextField("Serial Number (optional)", text: $serialNumber)
//                        .accessibilityLabel("Serial number")
//                        .accessibilityHint("Optional serial or model number")
//                    TextField("Notes (optional)", text: $notes, axis: .vertical)
//                        .lineLimit(3...5)
//                        .accessibilityLabel("Notes")
//                        .accessibilityHint("Optional additional notes about this asset")
//                } header: { Text("Asset Details") }
//                  footer: { Text("Enter the basic information about this asset.") }
//
//                Section {
//                    if vm.contracts.isEmpty {
//                        HStack {
//                            Image(systemName: "exclamationmark.triangle").foregroundStyle(.orange)
//                            Text("No contracts available").font(.subheadline).foregroundStyle(.secondary)
//                        }
//                        .accessibilityElement(children: .combine)
//                        .accessibilityLabel("Warning: No contracts available")
//                    } else {
//                        Picker("Contract", selection: $selectedContractId) {
//                            Text("Select contract…").tag("")
//                            ForEach(vm.contracts) { c in
//                                Text("\(c.contractName) — \(c.companyName)").tag(c.id ?? "")
//                            }
//                        }
//                        .accessibilityLabel("Contract")
//                        .accessibilityHint("Select which contract this asset belongs to")
//                    }
//                } header: { Text("Assign to Contract") }
//
//                Section {
//                    if let loc = selectedLocation {
//                        HStack {
//                            VStack(alignment: .leading, spacing: 4) {
//                                HStack(spacing: 6) {
//                                    Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
//                                    Text("Location Selected").font(.subheadline.weight(.medium))
//                                }
//                                Text(String(format: "%.6f, %.6f", loc.latitude, loc.longitude))
//                                    .font(.caption.monospaced()).foregroundStyle(.secondary)
//                            }
//                            Spacer()
//                            Button("Change") { showLocationPicker = true }
//                                .font(.subheadline)
//                                .frame(minHeight: AppTheme.minTouchTarget)
//                                .accessibilityLabel("Change location")
//                                .accessibilityHint("Opens the map to select a different location")
//                        }
//                        .accessibilityElement(children: .combine)
//                        .accessibilityLabel(
//                            "Location selected: \(String(format: "%.4f, %.4f", loc.latitude, loc.longitude)). Activate Change to pick a different location."
//                        )
//                    } else {
//                        Button {
//                            showLocationPicker = true
//                        } label: {
//                            HStack {
//                                Image(systemName: "map.fill").foregroundStyle(.blue)
//                                Text("Select Asset Location")
//                                    .font(.subheadline.weight(.medium))
//                                    .foregroundStyle(.primary)
//                                Spacer()
//                                Image(systemName: "chevron.right")
//                                    .font(.caption.weight(.semibold))
//                                    .foregroundStyle(.tertiary)
//                                    .accessibilityHidden(true)
//                            }
//                        }
//                        .frame(minHeight: AppTheme.minTouchTarget)
//                        .accessibilityLabel("Select asset location")
//                        .accessibilityHint("Opens a map to pin the physical location of this asset")
//                    }
//                } header: { Text("Location") }
//                  footer: { Text("Pin the asset's physical location on the map.") }
//
//                Section {
//                    Button {
//                        Task { await createAsset() }
//                    } label: {
//                        HStack {
//                            Spacer()
//                            if vm.isLoading {
//                                ProgressView().tint(.white)
//                            } else {
//                                Text("Create Asset").font(.headline)
//                            }
//                            Spacer()
//                        }
//                        .padding(.vertical, 4)
//                        .frame(minHeight: AppTheme.minTouchTarget)
//                    }
//                    .disabled(!canSubmit || vm.isLoading)
//                    .listRowBackground(canSubmit ? Color.blue : Color(.systemGray4))
//                    .foregroundStyle(canSubmit ? .white : Color(.systemGray))
//                    .accessibilityLabel("Create asset")
//                    .accessibilityHint(
//                        !canSubmit ? "Fill in asset name, select a contract, and set a location first"
//                            : "Creates the new asset with the entered details"
//                    )
//                }
//            }
//            .navigationTitle("New Asset")
//            .navigationBarTitleDisplayMode(.inline)
//            .toolbar {
//                ToolbarItem(placement: .cancellationAction) {
//                    Button("Cancel") { dismiss() }
//                        .accessibilityHint("Discards changes and closes this form")
//                }
//            }
//            .fullScreenCover(isPresented: $showLocationPicker) {
//                AssetLocationPickerView(selectedLocation: $selectedLocation)
//            }
//            .task {
//                if vm.contracts.isEmpty { await vm.loadContracts() }
//            }
//        }
//    }
//
//    private func createAsset() async {
//        guard let loc = selectedLocation, let contract = selectedContract else { return }
//        let _ = await vm.createAsset(
//            name: name, category: category,
//            serial: serialNumber.isEmpty ? nil : serialNumber,
//            notes: notes.isEmpty ? nil : notes,
//            contractId: contract.id ?? "", contractName: contract.contractName,
//            companyId: contract.companyId, companyName: contract.companyName,
//            location: loc
//        )
//        UIAccessibility.post(notification: .announcement, argument: "Asset \(name) created")
//        dismiss()
//    }
//}


// MARK: - Asset Creation Form (FIXED: Loads dynamic categories from Firestore)
struct AssetCreationFormView: View {
    @ObservedObject var vm: TechnicianViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var name               = ""
    @State private var category           = ""
    @State private var serialNumber       = ""
    @State private var notes              = ""
    @State private var selectedContractId = ""
    @State private var selectedLocation:  CLLocationCoordinate2D?
    @State private var showLocationPicker = false
    @State private var availableCategories: [AssetCategory] = []
    @State private var isLoadingCategories = false
    
    // Fallback categories if none exist in Firestore
    private let fallbackCategories = [
        "Electrical Systems", "Plumbing Systems", "HVAC & Mechanical",
        "Civil & Masonry", "Carpentry & Joinery", "Elevator Maintenance",
        "Roofing Systems", "Automation Systems", "Lighting Systems", "Other"
    ]
    
    private var categoryDisplayNames: [String] {
        if availableCategories.isEmpty {
            return fallbackCategories
        }
        return availableCategories.map { $0.name }
    }
    
    private var selectedContract: Contract? {
        vm.contracts.first(where: { $0.id == selectedContractId })
    }
    
    private var canSubmit: Bool {
        !name.isEmpty && !selectedContractId.isEmpty && selectedLocation != nil && !category.isEmpty
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Asset Name", text: $name)
                        .accessibilityLabel("Asset name")
                        .accessibilityHint("Enter a descriptive name for this asset")
                    
                    // MARK: - Dynamic Category Picker (LOADED FROM SUPERVISOR)
                    Picker("Category", selection: $category) {
                        if isLoadingCategories {
                            Text("Loading categories...").tag("")
                        } else if categoryDisplayNames.isEmpty {
                            Text("No categories available").tag("")
                        } else {
                            ForEach(categoryDisplayNames, id: \.self) { cat in
                                Text(cat).tag(cat)
                            }
                        }
                    }
                    .disabled(isLoadingCategories || categoryDisplayNames.isEmpty)
                    .accessibilityLabel("Category")
                    .accessibilityHint("Select the category that best describes this asset")
                    
                    TextField("Serial Number (optional)", text: $serialNumber)
                        .accessibilityLabel("Serial number")
                        .accessibilityHint("Optional serial or model number")
                    
                    TextField("Notes (optional)", text: $notes, axis: .vertical)
                        .lineLimit(3...5)
                        .accessibilityLabel("Notes")
                        .accessibilityHint("Optional additional notes about this asset")
                } header: {
                    Text("Asset Details")
                } footer: {
                    Text("Enter the basic information about this asset.")
                }
                
                Section {
                    if vm.contracts.isEmpty {
                        HStack {
                            Image(systemName: "exclamationmark.triangle").foregroundStyle(.orange)
                            Text("No contracts available").font(.subheadline).foregroundStyle(.secondary)
                        }
                        .accessibilityElement(children: .combine)
                        .accessibilityLabel("Warning: No contracts available")
                    } else {
                        Picker("Contract", selection: $selectedContractId) {
                            Text("Select contract…").tag("")
                            ForEach(vm.contracts) { c in
                                Text("\(c.contractName) — \(c.companyName)").tag(c.id ?? "")
                            }
                        }
                        .accessibilityLabel("Contract")
                        .accessibilityHint("Select which contract this asset belongs to")
                    }
                } header: {
                    Text("Assign to Contract")
                }
                
                Section {
                    if let loc = selectedLocation {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                HStack(spacing: 6) {
                                    Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
                                    Text("Location Selected").font(.subheadline.weight(.medium))
                                }
                                Text(String(format: "%.6f, %.6f", loc.latitude, loc.longitude))
                                    .font(.caption.monospaced()).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Button("Change") { showLocationPicker = true }
                                .font(.subheadline)
                                .frame(minHeight: AppTheme.minTouchTarget)
                                .accessibilityLabel("Change location")
                                .accessibilityHint("Opens the map to select a different location")
                        }
                        .accessibilityElement(children: .combine)
                        .accessibilityLabel(
                            "Location selected: \(String(format: "%.4f, %.4f", loc.latitude, loc.longitude)). Activate Change to pick a different location."
                        )
                    } else {
                        Button {
                            showLocationPicker = true
                        } label: {
                            HStack {
                                Image(systemName: "map.fill").foregroundStyle(.blue)
                                Text("Select Asset Location")
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(.primary)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(.tertiary)
                                    .accessibilityHidden(true)
                            }
                        }
                        .frame(minHeight: AppTheme.minTouchTarget)
                        .accessibilityLabel("Select asset location")
                        .accessibilityHint("Opens a map to pin the physical location of this asset")
                    }
                } header: {
                    Text("Location")
                } footer: {
                    Text("Pin the asset's physical location on the map.")
                }
                
                Section {
                    Button {
                        Task { await createAsset() }
                    } label: {
                        HStack {
                            Spacer()
                            if vm.isLoading {
                                ProgressView().tint(.white)
                            } else {
                                Text("Create Asset").font(.headline)
                            }
                            Spacer()
                        }
                        .padding(.vertical, 4)
                        .frame(minHeight: AppTheme.minTouchTarget)
                    }
                    .disabled(!canSubmit || vm.isLoading)
                    .listRowBackground(canSubmit ? Color.blue : Color(.systemGray4))
                    .foregroundStyle(canSubmit ? .white : Color(.systemGray))
                    .accessibilityLabel("Create asset")
                    .accessibilityHint(
                        !canSubmit ? "Fill in asset name, select a contract, and set a location first"
                            : "Creates the new asset with the entered details"
                    )
                }
            }
            .navigationTitle("New Asset")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .accessibilityHint("Discards changes and closes this form")
                }
            }
            .fullScreenCover(isPresented: $showLocationPicker) {
                AssetLocationPickerView(selectedLocation: $selectedLocation)
            }
            .task {
                if vm.contracts.isEmpty {
                    await vm.loadContracts()
                }
                await loadCategories()
            }
            .overlay {
                if isLoadingCategories {
                    ZStack {
                        Color.black.opacity(0.25).ignoresSafeArea()
                        ProgressView()
                            .tint(.white)
                            .scaleEffect(1.2)
                            .padding(20)
                            .background(Color.black.opacity(0.6), in: RoundedRectangle(cornerRadius: 12))
                    }
                    .accessibilityLabel("Loading asset categories")
                }
            }
        }
    }
    
    // MARK: - Load Categories from Firestore
    private func loadCategories() async {
        isLoadingCategories = true
        // Note: You need to add this method to FirestoreService
        // Or use the existing one if available
        do {
            let categories = try await FirestoreService.shared.fetchAssetCategories()
            availableCategories = categories
            // Auto-select first category if available
            if let firstCategory = categoryDisplayNames.first, category.isEmpty {
                category = firstCategory
            }
        } catch {
            print("❌ Failed to load categories: \(error)")
            // Fallback to hardcoded categories
            if category.isEmpty, let first = fallbackCategories.first {
                category = first
            }
        }
        isLoadingCategories = false
    }
    
    private func createAsset() async {
        guard let loc = selectedLocation, let contract = selectedContract else { return }
        let _ = await vm.createAsset(
            name: name,
            category: category,
            serial: serialNumber.isEmpty ? nil : serialNumber,
            notes: notes.isEmpty ? nil : notes,
            contractId: contract.id ?? "",
            contractName: contract.contractName,
            companyId: contract.companyId,
            companyName: contract.companyName,
            location: loc
        )
        UIAccessibility.post(notification: .announcement, argument: "Asset \(name) created")
        dismiss()
    }
}// MARK: - Location Picker
struct AssetLocationPickerView: View {
    @Binding var selectedLocation: CLLocationCoordinate2D?
    @Environment(\.dismiss) private var dismiss

    @State private var pinCoordinate:               CLLocationCoordinate2D?
    @State private var mapRegion = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 37.7749, longitude: -122.4194),
        span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
    )
    @State private var zoomTrigger:                 Int    = 0
    @State private var isGettingCurrentLocation     = false
    @State private var locationError:               String?
    @State private var showLocationPermissionAlert  = false
    @State private var searchText                   = ""
    @State private var searchResults: [MKMapItem]   = []
    @State private var showSearchResults            = false

    var body: some View {
        ZStack {
            LocationPickerMapView(
                region:          $mapRegion,
                zoomTrigger:     zoomTrigger,
                pinCoordinate:   $pinCoordinate,
                onTap: { coord in
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { pinCoordinate = coord }
                    UIAccessibility.post(notification: .announcement, argument: "Location pinned")
                }
            )
            .ignoresSafeArea()
            .onAppear { LocationManagerService.shared.requestPermission() }

            if isGettingCurrentLocation {
                Color.black.opacity(0.3).ignoresSafeArea()
                VStack(spacing: 16) {
                    ProgressView().tint(.white).scaleEffect(1.5)
                    Text("Getting your location...")
                        .font(.subheadline).foregroundStyle(.white)
                }
                .padding(20)
                .background(Color.black.opacity(0.8), in: RoundedRectangle(cornerRadius: 12))
                .accessibilityLabel("Getting your current location, please wait")
            }

            VStack(spacing: 0) { topBar; Spacer() }

            if showSearchResults && !searchResults.isEmpty {
                VStack {
                    Spacer().frame(height: 120)
                    searchResultsList
                    Spacer()
                }
            }

            VStack(spacing: 0) {
                Spacer().frame(height: 140)
                HStack {
                    Spacer()
                    VStack(spacing: 10) { zoomControls; currentLocationButton }
                        .padding(.trailing, 14)
                }
                Spacer()
            }

            VStack { Spacer(); bottomBar }
        }
        .alert("Location Access Needed", isPresented: $showLocationPermissionAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Open Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
        } message: {
            Text("Enable location access in Settings to use your current location.")
        }
        .alert("Location Error", isPresented: .constant(locationError != nil)) {
            Button("OK") { locationError = nil }
        } message: { Text(locationError ?? "") }
    }

    private func useCurrentLocation() {
        let status = LocationManagerService.shared.authorizationStatus
        switch status {
        case .denied, .restricted:
            showLocationPermissionAlert = true
            return
        case .notDetermined:
            LocationManagerService.shared.requestPermission()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { useCurrentLocation() }
            return
        default: break
        }
        isGettingCurrentLocation = true
        let generator = UINotificationFeedbackGenerator(); generator.prepare()
        if let loc = LocationManagerService.shared.currentLocation {
            DispatchQueue.main.async {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    pinCoordinate = loc
                    mapRegion = MKCoordinateRegion(center: loc, span: MKCoordinateSpan(latitudeDelta: 0.002, longitudeDelta: 0.002))
                    zoomTrigger += 1
                }
                isGettingCurrentLocation = false
                generator.notificationOccurred(.success)
                UIAccessibility.post(notification: .announcement, argument: "Current location set")
            }
        } else {
            LocationManagerService.shared.requestCurrentLocation { coord in
                DispatchQueue.main.async {
                    isGettingCurrentLocation = false
                    if let coord = coord {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            pinCoordinate = coord
                            mapRegion = MKCoordinateRegion(center: coord, span: MKCoordinateSpan(latitudeDelta: 0.002, longitudeDelta: 0.002))
                            zoomTrigger += 1
                        }
                        generator.notificationOccurred(.success)
                        UIAccessibility.post(notification: .announcement, argument: "Current location set")
                    } else {
                        locationError = "Unable to get your location. Check GPS signal and try again."
                        generator.notificationOccurred(.error)
                    }
                }
            }
        }
    }

    private var topBar: some View {
        VStack(spacing: 8) {
            HStack(spacing: 10) {
                Button { dismiss() } label: {
                    Image(systemName: "xmark").font(.subheadline.weight(.bold)).foregroundStyle(.white)
                        .frame(width: 40, height: 40).background(Color.black.opacity(0.7), in: Circle())
                }
                .accessibilityLabel("Close map")
                .accessibilityHint("Discards location selection and closes the map")

                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass").font(.subheadline).foregroundStyle(.white.opacity(0.7))
                    TextField("Search location…", text: $searchText)
                        .font(.subheadline).foregroundStyle(.white)
                        .autocorrectionDisabled().textInputAutocapitalization(.never)
                        .onSubmit { performSearch() }
                        .onChange(of: searchText) { newVal in
                            if newVal.isEmpty { showSearchResults = false; searchResults = [] }
                        }
                        .accessibilityLabel("Search location")
                        .accessibilityHint("Type an address or place name to search")
                    if !searchText.isEmpty {
                        Button { searchText = ""; searchResults = []; showSearchResults = false } label: {
                            Image(systemName: "xmark.circle.fill").foregroundStyle(.white.opacity(0.5))
                        }
                        .accessibilityLabel("Clear search")
                    }
                }
                .padding(.horizontal, 12).padding(.vertical, 10)
                .background(Color.black.opacity(0.7), in: Capsule())

                Button { performSearch() } label: {
                    Image(systemName: "arrow.right.circle.fill").font(.title3).foregroundStyle(.white)
                        .frame(width: 40, height: 40).background(Color.blue, in: Circle())
                }
                .disabled(searchText.isEmpty).opacity(searchText.isEmpty ? 0.5 : 1)
                .accessibilityLabel("Search")
                .accessibilityHint("Searches for the entered location")
            }
        }
        .padding(.horizontal, 16).padding(.top, 56)
    }

    private var searchResultsList: some View {
        VStack(spacing: 0) {
            ForEach(searchResults.prefix(5), id: \.self) { item in
                Button { selectSearchResult(item) } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "mappin.circle.fill").foregroundStyle(.red)
                            .accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.name ?? "Unknown")
                                .font(.subheadline.weight(.medium)).foregroundStyle(.white)
                            if let address = item.placemark.title {
                                Text(address).font(.caption).foregroundStyle(.white.opacity(0.6)).lineLimit(1)
                            }
                        }
                        Spacer()
                        Image(systemName: "chevron.right").font(.caption).foregroundStyle(.white.opacity(0.4))
                            .accessibilityHidden(true)
                    }
                    .padding(.horizontal, 14).padding(.vertical, 12)
                    .frame(minHeight: AppTheme.minTouchTarget)
                }
                .accessibilityLabel(item.name ?? "Unknown location")
                .accessibilityHint("Selects this location as the asset position")
                if item != searchResults.prefix(5).last {
                    Divider().overlay(Color.white.opacity(0.1))
                }
            }
        }
        .background(Color.black.opacity(0.85), in: RoundedRectangle(cornerRadius: 14))
        .padding(.horizontal, 16)
    }

    private var zoomControls: some View {
        VStack(spacing: 0) {
            Button {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                mapRegion.span.latitudeDelta  = max(mapRegion.span.latitudeDelta * 0.5, 0.0001)
                mapRegion.span.longitudeDelta = max(mapRegion.span.longitudeDelta * 0.5, 0.0001)
                zoomTrigger += 1
            } label: {
                Image(systemName: "plus").font(.body.weight(.bold)).frame(width: 44, height: 44)
            }
            .accessibilityLabel("Zoom in")
            Divider().frame(width: 34)
            Button {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                mapRegion.span.latitudeDelta  = min(mapRegion.span.latitudeDelta * 2, 80)
                mapRegion.span.longitudeDelta = min(mapRegion.span.longitudeDelta * 2, 80)
                zoomTrigger += 1
            } label: {
                Image(systemName: "minus").font(.body.weight(.bold)).frame(width: 44, height: 44)
            }
            .accessibilityLabel("Zoom out")
        }
        .foregroundStyle(.white)
        .background(Color.black.opacity(0.7), in: RoundedRectangle(cornerRadius: 12))
    }

    private var currentLocationButton: some View {
        Button { useCurrentLocation() } label: {
            VStack(spacing: 4) {
                Image(systemName: "location.fill").font(.body.weight(.semibold))
                Text("Current").font(.caption2)
            }
            .foregroundStyle(.white)
            .frame(width: 50, height: 50)
            .background(
                LocationManagerService.shared.currentLocation != nil
                    ? Color.blue.opacity(0.9) : Color.gray.opacity(0.7),
                in: RoundedRectangle(cornerRadius: 12)
            )
        }
        .disabled(isGettingCurrentLocation)
        .accessibilityLabel("Use current location")
        .accessibilityHint("Sets the pin to your current GPS position")
    }

    private var bottomBar: some View {
        VStack(spacing: 0) {
            if let pin = pinCoordinate {
                HStack(spacing: 10) {
                    Image(systemName: "mappin.circle.fill").font(.title3).foregroundStyle(.red)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Selected Location").font(.caption.weight(.medium))
                        Text(String(format: "%.6f, %.6f", pin.latitude, pin.longitude))
                            .font(.caption.monospaced()).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Button {
                        withAnimation { pinCoordinate = nil }
                        UIAccessibility.post(notification: .announcement, argument: "Location cleared")
                    } label: {
                        Text("Clear").font(.caption.weight(.semibold)).foregroundStyle(.red)
                            .padding(.horizontal, 12).padding(.vertical, 6)
                            .frame(minHeight: AppTheme.minTouchTarget)
                            .background(Color.red.opacity(0.1), in: Capsule())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Clear selected location")
                }
                .padding(.horizontal, 20).padding(.top, 16).padding(.bottom, 10)
                .accessibilityElement(children: .combine)
                .accessibilityLabel(
                    "Selected location: \(String(format: "%.4f, %.4f", pin.latitude, pin.longitude)). Activate Clear to remove it."
                )
            } else {
                VStack(spacing: 12) {
                    HStack(spacing: 8) {
                        Image(systemName: "hand.tap.fill").foregroundStyle(.secondary)
                        Text("Tap map to place pin").font(.caption).foregroundStyle(.secondary)
                        Text("OR").font(.caption.bold()).foregroundStyle(.secondary)
                        Image(systemName: "location.fill").foregroundStyle(.blue)
                        Text("use current location").font(.caption).foregroundStyle(.secondary)
                    }
                    Button { useCurrentLocation() } label: {
                        HStack {
                            if isGettingCurrentLocation {
                                ProgressView().tint(.blue).scaleEffect(0.8)
                            } else {
                                Image(systemName: "location.fill")
                                Text("Use My Current Location")
                            }
                        }
                        .font(.subheadline.weight(.medium))
                        .frame(maxWidth: .infinity).padding(.vertical, 12)
                        .background(Color.blue.opacity(0.15), in: RoundedRectangle(cornerRadius: 12))
                        .foregroundStyle(.blue)
                    }
                    .buttonStyle(.plain).disabled(isGettingCurrentLocation)
                    .accessibilityLabel("Use my current location")
                    .accessibilityHint("Sets the asset location to your current GPS position")
                }
                .padding(.horizontal, 20).padding(.top, 16).padding(.bottom, 10)
            }

            Button {
                UINotificationFeedbackGenerator().notificationOccurred(.success)
                selectedLocation = pinCoordinate
                UIAccessibility.post(notification: .announcement, argument: "Location confirmed")
                dismiss()
            } label: {
                Text("Confirm Location")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        pinCoordinate != nil ? Color.blue : Color(.systemGray4),
                        in: RoundedRectangle(cornerRadius: 14)
                    )
                    .foregroundStyle(pinCoordinate != nil ? .white : Color(.systemGray))
            }
            .buttonStyle(.plain)
            .disabled(pinCoordinate == nil)
            .padding(.horizontal, 20).padding(.bottom, 30)
            .accessibilityLabel("Confirm location")
            .accessibilityHint(
                pinCoordinate != nil ? "Confirms the selected location and closes the map"
                    : "Select a location on the map first"
            )
        }
        .background(Color(.systemBackground).opacity(0.96))
        .clipShape(RoundedRectangle(cornerRadius: 22))
        .shadow(color: .black.opacity(0.2), radius: 20, y: -6)
        .padding(.horizontal, 8).padding(.bottom, 4)
    }

    private func performSearch() {
        guard !searchText.isEmpty else { return }
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = searchText; request.region = mapRegion
        MKLocalSearch(request: request).start { response, _ in
            DispatchQueue.main.async {
                if let items = response?.mapItems {
                    searchResults = items; showSearchResults = true
                    UIAccessibility.post(notification: .announcement, argument: "\(items.count) results found")
                }
            }
        }
    }

    private func selectSearchResult(_ item: MKMapItem) {
        let coord = item.placemark.coordinate
        pinCoordinate = coord
        mapRegion = MKCoordinateRegion(center: coord, span: MKCoordinateSpan(latitudeDelta: 0.005, longitudeDelta: 0.005))
        zoomTrigger += 1; searchResults = []; showSearchResults = false
        searchText = item.name ?? ""
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        UIAccessibility.post(notification: .announcement, argument: "Location set to \(item.name ?? "selected place")")
    }
}

// MARK: - Location Picker Map
struct LocationPickerMapView: UIViewRepresentable {
    @Binding var region:        MKCoordinateRegion
    var zoomTrigger:             Int
    @Binding var pinCoordinate: CLLocationCoordinate2D?
    var onTap:                   (CLLocationCoordinate2D) -> Void

    func makeUIView(context: Context) -> MKMapView {
        let map = MKMapView()
        map.delegate = context.coordinator
        map.setRegion(region, animated: false)
        map.showsUserLocation = true; map.mapType = .hybridFlyover
        map.isRotateEnabled = true; map.isPitchEnabled = true
        map.showsCompass = false; map.showsScale = true
        map.pointOfInterestFilter = .includingAll
        let tap = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleTap(_:)))
        tap.delegate = context.coordinator
        map.addGestureRecognizer(tap)
        context.coordinator.mapView = map
        return map
    }

    func updateUIView(_ map: MKMapView, context: Context) {
        if context.coordinator.lastZoomTrigger != zoomTrigger {
            context.coordinator.lastZoomTrigger = zoomTrigger; map.setRegion(region, animated: true)
        }
        map.removeAnnotations(map.annotations.filter { !($0 is MKUserLocation) })
        if let pin = pinCoordinate {
            let annotation = MKPointAnnotation()
            annotation.coordinate = pin; annotation.title = "Asset Location"
            map.addAnnotation(annotation)
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    class Coordinator: NSObject, MKMapViewDelegate, UIGestureRecognizerDelegate {
        var parent: LocationPickerMapView; var lastZoomTrigger: Int = 0; weak var mapView: MKMapView?
        init(_ parent: LocationPickerMapView) { self.parent = parent }
        func gestureRecognizer(_ g: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith o: UIGestureRecognizer) -> Bool { false }
        @objc func handleTap(_ gesture: UITapGestureRecognizer) {
            guard gesture.state == .ended, let map = gesture.view as? MKMapView else { return }
            let point = gesture.location(in: map)
            for ann in map.annotations where !(ann is MKUserLocation) {
                let annPt = map.convert(ann.coordinate, toPointTo: map)
                let hitBox = CGRect(x: annPt.x - 22, y: annPt.y - 44, width: 44, height: 44)
                if hitBox.contains(point) { return }
            }
            parent.onTap(map.convert(point, toCoordinateFrom: map))
        }
        func mapView(_ map: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
            if annotation is MKUserLocation { return nil }
            let id = "AssetPin"
            let v = (map.dequeueReusableAnnotationView(withIdentifier: id) as? MKMarkerAnnotationView)
                ?? MKMarkerAnnotationView(annotation: annotation, reuseIdentifier: id)
            v.annotation = annotation; v.markerTintColor = .systemRed
            v.glyphImage = UIImage(systemName: "mappin.circle.fill")
            v.displayPriority = .required; v.animatesWhenAdded = true
            v.titleVisibility = .visible; v.isDraggable = true
            return v
        }
        func mapView(_ map: MKMapView, annotationView view: MKAnnotationView, didChange newState: MKAnnotationView.DragState, fromOldState oldState: MKAnnotationView.DragState) {
            if newState == .ending, let coord = view.annotation?.coordinate { parent.pinCoordinate = coord }
        }
        func mapView(_ map: MKMapView, regionDidChangeAnimated animated: Bool) {
            DispatchQueue.main.async { self.parent.region = map.region }
        }
    }
}
