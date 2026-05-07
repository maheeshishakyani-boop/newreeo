//import SwiftUI
//import Photos
//
//struct QRCodeGeneratorView: View {
//    @ObservedObject var vm: SupervisorViewModel
//    @State private var selectedCompanyId = ""
//    @State private var selectedContractId = ""
//    @State private var selectedAsset: Asset?
//    @State private var qrImage: UIImage?
//    @State private var showShareSheet = false
//    @State private var alertMessage: String?
//    @State private var showAlert = false
//
//    private var filteredContracts: [Contract] {
//        vm.contracts.filter { $0.companyId == selectedCompanyId }
//    }
//
//    private var filteredAssets: [Asset] {
//        vm.assets.filter { $0.contractId == selectedContractId }
//    }
//
//    var body: some View {
//        ScrollView {
//            VStack(spacing: 20) {
//                // Filters (unchanged)
//                VStack(spacing: 12) {
//                    filterPicker(
//                        icon: "building.2.fill",
//                        color: .blue,
//                        placeholder: "Select company…",
//                        selection: $selectedCompanyId,
//                        items: vm.companies.map { ($0.id ?? "", $0.companyName) }
//                    )
//
//                    filterPicker(
//                        icon: "doc.text.fill",
//                        color: .orange,
//                        placeholder: "Select contract…",
//                        selection: $selectedContractId,
//                        items: filteredContracts.map { ($0.id ?? "", $0.contractName) }
//                    )
//                    .disabled(selectedCompanyId.isEmpty)
//                    .opacity(selectedCompanyId.isEmpty ? 0.5 : 1)
//                }
//                .padding(.horizontal, 16)
//
//                // Asset List (unchanged)
//                if !selectedContractId.isEmpty {
//                    if filteredAssets.isEmpty {
//                        VStack(spacing: 12) {
//                            Image(systemName: "mappin.slash")
//                                .font(.title)
//                                .foregroundStyle(.tertiary)
//                            Text("No assets under this contract")
//                                .font(.subheadline)
//                                .foregroundStyle(.secondary)
//                        }
//                        .padding(.vertical, 40)
//                    } else {
//                        VStack(alignment: .leading, spacing: 8) {
//                            Text("Select an Asset")
//                                .font(.headline)
//                                .padding(.horizontal, 16)
//
//                            ForEach(filteredAssets) { asset in
//                                Button {
//                                    selectedAsset = asset
//                                    generateQR(for: asset)
//                                } label: {
//                                    HStack(spacing: 12) {
//                                        Image(systemName: "cube.fill")
//                                            .font(.body)
//                                            .foregroundStyle(selectedAsset?.id == asset.id ? .blue : .secondary)
//                                            .frame(width: 32)
//
//                                        VStack(alignment: .leading, spacing: 2) {
//                                            Text(asset.name)
//                                                .font(.subheadline.weight(.medium))
//                                                .foregroundStyle(.primary)
//                                            Text(asset.assetTag)
//                                                .font(.caption.monospaced())
//                                                .foregroundStyle(.secondary)
//                                        }
//                                        Spacer()
//                                        if selectedAsset?.id == asset.id {
//                                            Image(systemName: "checkmark.circle.fill")
//                                                .foregroundStyle(.blue)
//                                        }
//                                    }
//                                    .padding(14)
//                                    .background(
//                                        selectedAsset?.id == asset.id
//                                            ? Color.blue.opacity(0.06)
//                                            : Color(.secondarySystemGroupedBackground),
//                                        in: RoundedRectangle(cornerRadius: 12)
//                                    )
//                                }
//                                .buttonStyle(.plain)
//                                .padding(.horizontal, 16)
//                            }
//                        }
//                    }
//                }
//
//                // QR Code Display (unchanged)
//                if let asset = selectedAsset, let qr = qrImage {
//                    VStack(spacing: 16) {
//                        Divider().padding(.horizontal, 32)
//
//                        Text(asset.name)
//                            .font(.headline)
//                        Text(asset.assetTag)
//                            .font(.caption.monospaced())
//                            .foregroundStyle(.secondary)
//
//                        Image(uiImage: qr)
//                            .interpolation(.none)
//                            .resizable()
//                            .scaledToFit()
//                            .frame(width: 220, height: 220)
//                            .padding(20)
//                            .background(Color.white, in: RoundedRectangle(cornerRadius: 16))
//                            .shadow(color: .black.opacity(0.1), radius: 10, y: 4)
//
//                        HStack(spacing: 16) {
//                            Button {
//                                saveQRToPhotos()
//                            } label: {
//                                Label("Save to Photos", systemImage: "square.and.arrow.down")
//                                    .font(.subheadline.weight(.medium))
//                                    .frame(maxWidth: .infinity)
//                                    .padding(.vertical, 12)
//                            }
//                            .buttonStyle(.borderedProminent)
//
//                            Button {
//                                showShareSheet = true
//                            } label: {
//                                Label("Share", systemImage: "square.and.arrow.up")
//                                    .font(.subheadline.weight(.medium))
//                                    .frame(maxWidth: .infinity)
//                                    .padding(.vertical, 12)
//                            }
//                            .buttonStyle(.bordered)
//                        }
//                        .padding(.horizontal, 16)
//                    }
//                    .padding(.bottom, 24)
//                }
//            }
//            .padding(.top, 8)
//        }
//        .background(Color(.systemGroupedBackground))
//        .navigationTitle("Generate QR Code")
//        .task {
//            await vm.loadCompanies()
//            await vm.loadContracts()
//        }
//        .onChange(of: selectedCompanyId) { _ in
//            selectedContractId = ""
//            selectedAsset = nil
//            qrImage = nil
//        }
//        .onChange(of: selectedContractId) { _ in
//            selectedAsset = nil
//            qrImage = nil
//            if !selectedContractId.isEmpty {
//                Task { await vm.loadAssets(contractId: selectedContractId) }
//            }
//        }
//        .sheet(isPresented: $showShareSheet) {
//            if let qr = qrImage {
//                ShareSheet(items: [qr])
//            }
//        }
//        .alert("Save QR Code", isPresented: $showAlert, presenting: alertMessage) { _ in
//            Button("OK", role: .cancel) { }
//        } message: { message in
//            Text(message)
//        }
//    }
//
//    // MARK: - Helpers
//
//    private func generateQR(for asset: Asset) {
//        guard let assetId = asset.id else { return }
//        qrImage = QRCodeService.shared.generate(from: assetId, size: 600)
//    }
//
//    private func saveQRToPhotos() {
//        guard let qr = qrImage else {
//            showAlert(message: "No QR code to save.")
//            return
//        }
//
//        let status = PHPhotoLibrary.authorizationStatus(for: .addOnly)
//        switch status {
//        case .authorized, .limited:
//            performSave(qr)
//        case .notDetermined:
//            PHPhotoLibrary.requestAuthorization(for: .addOnly) { newStatus in
//                DispatchQueue.main.async {
//                    if newStatus == .authorized || newStatus == .limited {
//                        self.performSave(qr)
//                    } else {
//                        self.showAlert(message: "Permission denied. Please allow access in Settings.")
//                    }
//                }
//            }
//        case .denied, .restricted:
//            showAlert(message: "Photo library access is denied. Enable it in Settings.")
//        @unknown default:
//            showAlert(message: "Unknown authorization status.")
//        }
//    }
//
//    private func performSave(_ image: UIImage) {
//        PHPhotoLibrary.shared().performChanges {
//            PHAssetChangeRequest.creationRequestForAsset(from: image)
//        } completionHandler: { success, error in
//            DispatchQueue.main.async {
//                if success {
//                    let generator = UINotificationFeedbackGenerator()
//                    generator.notificationOccurred(.success)
//                    self.showAlert(message: "QR code saved successfully!")
//                } else {
//                    let errorMsg = error?.localizedDescription ?? "Unknown error"
//                    self.showAlert(message: "Failed to save: \(errorMsg)")
//                }
//            }
//        }
//    }
//
//    private func showAlert(message: String) {
//        alertMessage = message
//        showAlert = true
//    }
//
//    // MARK: - Filter Picker (unchanged)
//    private func filterPicker(icon: String, color: Color, placeholder: String,
//                               selection: Binding<String>,
//                               items: [(String, String)]) -> some View {
//        HStack(spacing: 10) {
//            Image(systemName: icon)
//                .font(.subheadline)
//                .foregroundStyle(color)
//                .frame(width: 28)
//            Menu {
//                Button(placeholder) { selection.wrappedValue = "" }
//                Divider()
//                ForEach(items, id: \.0) { id, name in
//                    Button {
//                        selection.wrappedValue = id
//                    } label: {
//                        HStack {
//                            Text(name)
//                            if selection.wrappedValue == id { Image(systemName: "checkmark") }
//                        }
//                    }
//                }
//            } label: {
//                HStack {
//                    Text(items.first(where: { $0.0 == selection.wrappedValue })?.1 ?? placeholder)
//                        .foregroundStyle(selection.wrappedValue.isEmpty ? .secondary : .primary)
//                        .lineLimit(1)
//                    Spacer()
//                    Image(systemName: "chevron.up.chevron.down")
//                        .font(.caption).foregroundStyle(.tertiary)
//                }
//                .padding(.horizontal, 12).padding(.vertical, 10)
//                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 10))
//            }
//        }
//    }
//}
//
//// MARK: - ShareSheet (unchanged)
//struct ShareSheet: UIViewControllerRepresentable {
//    let items: [Any]
//
//    func makeUIViewController(context: Context) -> UIActivityViewController {
//        UIActivityViewController(activityItems: items, applicationActivities: nil)
//    }
//
//    func updateUIViewController(_ uiVC: UIActivityViewController, context: Context) {}
//}

//
//import SwiftUI
//import Photos
//
//struct QRCodeGeneratorView: View {
//    @ObservedObject var vm: SupervisorViewModel
//    @State private var selectedCompanyId = ""
//    @State private var selectedContractId = ""
//    @State private var selectedAsset: Asset?
//    @State private var qrImage: UIImage?
//    @State private var showShareSheet = false
//    @State private var alertMessage: String?
//    @State private var showAlert = false
//    @State private var assetSearch = ""
//
//    private var filteredContracts: [Contract] {
//        vm.contracts.filter { $0.companyId == selectedCompanyId }
//    }
//
//    private var filteredAssets: [Asset] {
//        let base = vm.assets.filter { $0.contractId == selectedContractId }
//        if assetSearch.isEmpty { return base }
//        return base.filter {
//            $0.assetTag.localizedCaseInsensitiveContains(assetSearch) ||
//            $0.name.localizedCaseInsensitiveContains(assetSearch)
//        }
//    }
//
//    var body: some View {
//        ZStack {
//            AppBackground()
//            ScrollView {
//                VStack(spacing: 16) {
//                    filterMenu(icon: "building.2.fill", placeholder: "Select company…",
//                               selection: $selectedCompanyId,
//                               items: vm.companies.map { ($0.id ?? "", $0.companyName) })
//
//                    filterMenu(icon: "doc.text.fill", placeholder: "Select contract…",
//                               selection: $selectedContractId,
//                               items: filteredContracts.map { ($0.id ?? "", $0.contractName) })
//                        .disabled(selectedCompanyId.isEmpty)
//                        .opacity(selectedCompanyId.isEmpty ? 0.5 : 1)
//
//                    if !selectedContractId.isEmpty {
//                        ThemedSearchBar(text: $assetSearch, placeholder: "Search by asset tag…")
//
//                        if filteredAssets.isEmpty {
//                            Text("No assets found")
//                                .font(.subheadline)
//                                .foregroundColor(AppTheme.textSecondary)
//                                .padding(.vertical, 24)
//                        } else {
//                            VStack(alignment: .leading, spacing: 10) {
//                                ThemedSectionHeader(title: "Select an Asset", icon: "cube.fill")
//                                ForEach(filteredAssets.prefix(10)) { asset in
//                                    assetRow(asset)
//                                }
//                                if filteredAssets.count > 10 {
//                                    Text("Showing 10 of \(filteredAssets.count). Refine search.")
//                                        .font(.caption2)
//                                        .foregroundColor(AppTheme.textTertiary)
//                                }
//                            }
//                        }
//                    }
//
//                    if let asset = selectedAsset, let qr = qrImage {
//                        qrPreview(asset: asset, qr: qr)
//                    }
//                }
//                .padding(16)
//            }
//        }
//        .navigationTitle("Generate QR Code")
//        .preferredColorScheme(.dark)
//        .toolbarBackground(AppTheme.bgTop, for: .navigationBar)
//        .toolbarBackground(.visible, for: .navigationBar)
//        .toolbarColorScheme(.dark, for: .navigationBar)
//        .task {
//            await vm.loadCompanies()
//            await vm.loadContracts()
//        }
//        .onChange(of: selectedCompanyId) { _ in
//            selectedContractId = ""
//            selectedAsset = nil
//            qrImage = nil
//        }
//        .onChange(of: selectedContractId) { _ in
//            selectedAsset = nil
//            qrImage = nil
//            if !selectedContractId.isEmpty {
//                Task { await vm.loadAssets(contractId: selectedContractId) }
//            }
//        }
//        .sheet(isPresented: $showShareSheet) {
//            if let qr = qrImage { ShareSheet(items: [qr]) }
//        }
//        .alert("QR Code", isPresented: $showAlert, presenting: alertMessage) { _ in
//            Button("OK", role: .cancel) {}
//        } message: { message in
//            Text(message)
//        }
//    }
//
//    private func filterMenu(icon: String, placeholder: String, selection: Binding<String>, items: [(String, String)]) -> some View {
//        Menu {
//            Button(placeholder) { selection.wrappedValue = "" }
//            Divider()
//            ForEach(items, id: \.0) { id, name in
//                Button(name) { selection.wrappedValue = id }
//            }
//        } label: {
//            HStack(spacing: 12) {
//                Image(systemName: icon).foregroundColor(AppTheme.accent).frame(width: 22)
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
//
//    private func assetRow(_ asset: Asset) -> some View {
//        Button {
//            selectedAsset = asset
//            generateQR(for: asset)
//        } label: {
//            HStack(spacing: 12) {
//                ZStack {
//                    RoundedRectangle(cornerRadius: 8)
//                        .fill(AppTheme.accentMuted)
//                        .frame(width: 38, height: 38)
//                    Image(systemName: "cube.fill").foregroundColor(AppTheme.accent)
//                }
//                VStack(alignment: .leading, spacing: 2) {
//                    Text(asset.name).font(.subheadline.weight(.medium)).foregroundColor(.white)
//                    Text(asset.assetTag).font(.caption.monospaced()).foregroundColor(AppTheme.textSecondary)
//                }
//                Spacer()
//                if selectedAsset?.id == asset.id {
//                    Image(systemName: "checkmark.circle.fill").foregroundColor(AppTheme.accent)
//                }
//            }
//            .padding(12)
//            .background(
//                selectedAsset?.id == asset.id ? AppTheme.accentMuted : AppTheme.surface,
//                in: RoundedRectangle(cornerRadius: 10)
//            )
//        }
//        .buttonStyle(.plain)
//    }
//
//    private func qrPreview(asset: Asset, qr: UIImage) -> some View {
//        VStack(spacing: 14) {
//            Divider().background(AppTheme.divider)
//            Text(asset.name).font(.headline).foregroundColor(.white)
//            Text(asset.assetTag).font(.caption.monospaced()).foregroundColor(AppTheme.textSecondary)
//            Image(uiImage: qr)
//                .interpolation(.none)
//                .resizable()
//                .scaledToFit()
//                .frame(width: 220, height: 220)
//                .padding(20)
//                .background(Color.white, in: RoundedRectangle(cornerRadius: 16))
//            HStack(spacing: 12) {
//                Button { saveQRToPhotos() } label: {
//                    Label("Save", systemImage: "square.and.arrow.down")
//                        .font(.subheadline.weight(.semibold))
//                        .foregroundColor(.white)
//                        .frame(maxWidth: .infinity).frame(height: 44)
//                        .background(AppTheme.accent, in: RoundedRectangle(cornerRadius: 10))
//                }
//                .buttonStyle(.plain)
//
//                Button { showShareSheet = true } label: {
//                    Label("Share", systemImage: "square.and.arrow.up")
//                        .font(.subheadline.weight(.semibold))
//                        .foregroundColor(.white)
//                        .frame(maxWidth: .infinity).frame(height: 44)
//                        .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 10))
//                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(AppTheme.divider, lineWidth: 1))
//                }
//                .buttonStyle(.plain)
//            }
//        }
//    }
//
//    private func generateQR(for asset: Asset) {
//        guard let assetId = asset.id else { return }
//        qrImage = QRCodeService.shared.generate(from: assetId, size: 600)
//    }
//
//    private func saveQRToPhotos() {
//        guard let qr = qrImage else { return }
//        let status = PHPhotoLibrary.authorizationStatus(for: .addOnly)
//        func performSave() {
//            PHPhotoLibrary.shared().performChanges {
//                PHAssetChangeRequest.creationRequestForAsset(from: qr)
//            } completionHandler: { success, error in
//                DispatchQueue.main.async {
//                    alertMessage = success ? "QR code saved!" : "Failed: \(error?.localizedDescription ?? "")"
//                    showAlert = true
//                }
//            }
//        }
//        switch status {
//        case .authorized, .limited: performSave()
//        case .notDetermined:
//            PHPhotoLibrary.requestAuthorization(for: .addOnly) { s in
//                if s == .authorized || s == .limited { performSave() }
//            }
//        default:
//            alertMessage = "Photo access denied. Enable in Settings."
//            showAlert = true
//        }
//    }
////}
//import SwiftUI
//import Photos
//
//struct QRCodeGeneratorView: View {
//    @ObservedObject var vm: SupervisorViewModel
//    @State private var selectedCompanyId = ""
//    @State private var selectedContractId = ""
//    @State private var selectedAsset: Asset?
//    @State private var qrImage: UIImage?
//    @State private var showShareSheet = false
//    @State private var alertMessage: String?
//    @State private var showAlert = false
//    @State private var assetSearch = ""
//
//    private var filteredContracts: [Contract] {
//        vm.contracts.filter { $0.companyId == selectedCompanyId }
//    }
//
//    private var filteredAssets: [Asset] {
//        let base = vm.assets.filter { $0.contractId == selectedContractId }
//        if assetSearch.isEmpty { return base }
//        return base.filter {
//            $0.assetTag.localizedCaseInsensitiveContains(assetSearch) ||
//            $0.name.localizedCaseInsensitiveContains(assetSearch)
//        }
//    }
//
//    var body: some View {
//        ZStack {
//            AppBackground()
//            ScrollView {
//                VStack(spacing: 16) {
//                    filterMenu(icon: "building.2.fill", placeholder: "Select company…",
//                               selection: $selectedCompanyId,
//                               items: vm.companies.map { ($0.id ?? "", $0.companyName) })
//
//                    filterMenu(icon: "doc.text.fill", placeholder: "Select contract…",
//                               selection: $selectedContractId,
//                               items: filteredContracts.map { ($0.id ?? "", $0.contractName) })
//                        .disabled(selectedCompanyId.isEmpty)
//                        .opacity(selectedCompanyId.isEmpty ? 0.5 : 1)
//
//                    if !selectedContractId.isEmpty {
//                        ThemedSearchBar(text: $assetSearch, placeholder: "Search by asset tag…")
//
//                        if filteredAssets.isEmpty {
//                            Text("No assets found")
//                                .font(.subheadline)
//                                .foregroundColor(AppTheme.textSecondary)
//                                .padding(.vertical, 24)
//                        } else {
//                            VStack(alignment: .leading, spacing: 10) {
//                                ThemedSectionHeader(title: "Select an Asset", icon: "cube.fill")
//                                ForEach(filteredAssets.prefix(10)) { asset in
//                                    assetRow(asset)
//                                }
//                                if filteredAssets.count > 10 {
//                                    Text("Showing 10 of \(filteredAssets.count). Refine search.")
//                                        .font(.caption2)
//                                        .foregroundColor(AppTheme.textTertiary)
//                                }
//                            }
//                        }
//                    }
//
//                    if let asset = selectedAsset, let qr = qrImage {
//                        qrPreview(asset: asset, qr: qr)
//                    }
//                }
//                .padding(16)
//            }
//        }
//        .navigationTitle("Generate QR Code")
//        .preferredColorScheme(.dark)
//        .toolbarBackground(AppTheme.bgTop, for: .navigationBar)
//        .toolbarBackground(.visible, for: .navigationBar)
//        .toolbarColorScheme(.dark, for: .navigationBar)
//        .task {
//            await vm.loadCompanies()
//            await vm.loadContracts()
//        }
//        .onChange(of: selectedCompanyId) { _ in
//            selectedContractId = ""
//            selectedAsset = nil
//            qrImage = nil
//        }
//        .onChange(of: selectedContractId) { _ in
//            selectedAsset = nil
//            qrImage = nil
//            if !selectedContractId.isEmpty {
//                Task { await vm.loadAssets(contractId: selectedContractId) }
//            }
//        }
//        .sheet(isPresented: $showShareSheet) {
//            if let qr = qrImage { ShareSheet(items: [qr]) }
//        }
//        .alert("QR Code", isPresented: $showAlert, presenting: alertMessage) { _ in
//            Button("OK", role: .cancel) {}
//        } message: { message in
//            Text(message)
//        }
//    }
//
//    private func filterMenu(icon: String, placeholder: String, selection: Binding<String>, items: [(String, String)]) -> some View {
//        Menu {
//            Button(placeholder) { selection.wrappedValue = "" }
//            Divider()
//            ForEach(items, id: \.0) { id, name in
//                Button(name) { selection.wrappedValue = id }
//            }
//        } label: {
//            HStack(spacing: 12) {
//                Image(systemName: icon).foregroundColor(AppTheme.accent).frame(width: 22)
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
//
//    private func assetRow(_ asset: Asset) -> some View {
//        Button {
//            selectedAsset = asset
//            generateQR(for: asset)
//        } label: {
//            HStack(spacing: 12) {
//                ZStack {
//                    RoundedRectangle(cornerRadius: 8)
//                        .fill(AppTheme.accentMuted)
//                        .frame(width: 38, height: 38)
//                    Image(systemName: "cube.fill").foregroundColor(AppTheme.accent)
//                }
//                VStack(alignment: .leading, spacing: 2) {
//                    Text(asset.name).font(.subheadline.weight(.medium)).foregroundColor(.white)
//                    Text(asset.assetTag).font(.caption.monospaced()).foregroundColor(AppTheme.textSecondary)
//                }
//                Spacer()
//                if selectedAsset?.id == asset.id {
//                    Image(systemName: "checkmark.circle.fill").foregroundColor(AppTheme.accent)
//                }
//            }
//            .padding(12)
//            .background(
//                selectedAsset?.id == asset.id ? AppTheme.accentMuted : AppTheme.surface,
//                in: RoundedRectangle(cornerRadius: 10)
//            )
//        }
//        .buttonStyle(.plain)
//    }
//
//    private func qrPreview(asset: Asset, qr: UIImage) -> some View {
//        VStack(spacing: 14) {
//            Divider().background(AppTheme.divider)
//            Text(asset.name).font(.headline).foregroundColor(.white)
//            Text(asset.assetTag).font(.caption.monospaced()).foregroundColor(AppTheme.textSecondary)
//            Image(uiImage: qr)
//                .interpolation(.none)
//                .resizable()
//                .scaledToFit()
//                .frame(width: 220, height: 220)
//                .padding(20)
//                .background(Color.white, in: RoundedRectangle(cornerRadius: 16))
//            HStack(spacing: 12) {
//                Button { saveQRToPhotos() } label: {
//                    Label("Save", systemImage: "square.and.arrow.down")
//                        .font(.subheadline.weight(.semibold))
//                        .foregroundColor(.white)
//                        .frame(maxWidth: .infinity).frame(height: 44)
//                        .background(AppTheme.accent, in: RoundedRectangle(cornerRadius: 10))
//                }
//                .buttonStyle(.plain)
//
//                Button { showShareSheet = true } label: {
//                    Label("Share", systemImage: "square.and.arrow.up")
//                        .font(.subheadline.weight(.semibold))
//                        .foregroundColor(.white)
//                        .frame(maxWidth: .infinity).frame(height: 44)
//                        .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 10))
//                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(AppTheme.divider, lineWidth: 1))
//                }
//                .buttonStyle(.plain)
//            }
//        }
//    }
//
//    private func generateQR(for asset: Asset) {
//        guard let assetId = asset.id else { return }
//        qrImage = QRCodeService.shared.generate(from: assetId, size: 600)
//    }
//
//    private func saveQRToPhotos() {
//        guard let qr = qrImage else { return }
//        let status = PHPhotoLibrary.authorizationStatus(for: .addOnly)
//        func performSave() {
//            PHPhotoLibrary.shared().performChanges {
//                PHAssetChangeRequest.creationRequestForAsset(from: qr)
//            } completionHandler: { success, error in
//                DispatchQueue.main.async {
//                    alertMessage = success ? "QR code saved!" : "Failed: \(error?.localizedDescription ?? "")"
//                    showAlert = true
//                }
//            }
//        }
//        switch status {
//        case .authorized, .limited: performSave()
//        case .notDetermined:
//            PHPhotoLibrary.requestAuthorization(for: .addOnly) { s in
//                if s == .authorized || s == .limited { performSave() }
//            }
//        default:
//            alertMessage = "Photo access denied. Enable in Settings."
//            showAlert = true
//        }
//    }
//}
//
//// MARK: - ShareSheet
//struct ShareSheet: UIViewControllerRepresentable {
//    let items: [Any]
//    
//    func makeUIViewController(context: Context) -> UIActivityViewController {
//        UIActivityViewController(activityItems: items, applicationActivities: nil)
//    }
//    
//    func updateUIViewController(_ uiVC: UIActivityViewController, context: Context) {}
//}


import SwiftUI
import Photos

struct QRCodeGeneratorView: View {
    @ObservedObject var vm: SupervisorViewModel
    @State private var selectedCompanyId = ""
    @State private var selectedContractId = ""
    @State private var selectedAsset: Asset?
    @State private var qrImage: UIImage?
    @State private var showShareSheet = false
    @State private var alertMessage: String?
    @State private var showAlert = false
    @State private var assetSearch = ""

    private var filteredContracts: [Contract] {
        vm.contracts.filter { $0.companyId == selectedCompanyId }
    }

    private var filteredAssets: [Asset] {
        let base = vm.assets.filter { $0.contractId == selectedContractId }
        if assetSearch.isEmpty { return base }
        return base.filter {
            $0.assetTag.localizedCaseInsensitiveContains(assetSearch) ||
            $0.name.localizedCaseInsensitiveContains(assetSearch)
        }
    }

    var body: some View {
        ZStack {
            AppBackground()
            ScrollView {
                VStack(spacing: 16) {
                    filterMenu(icon: "building.2.fill", placeholder: "Select company…",
                               selection: $selectedCompanyId,
                               items: vm.companies.map { ($0.id ?? "", $0.companyName) })

                    filterMenu(icon: "doc.text.fill", placeholder: "Select contract…",
                               selection: $selectedContractId,
                               items: filteredContracts.map { ($0.id ?? "", $0.contractName) })
                        .disabled(selectedCompanyId.isEmpty)
                        .opacity(selectedCompanyId.isEmpty ? 0.5 : 1)

                    if !selectedContractId.isEmpty {
                        ThemedSearchBar(text: $assetSearch, placeholder: "Search by asset tag…")

                        if filteredAssets.isEmpty {
                            Text("No assets found")
                                .font(.subheadline)
                                .foregroundColor(AppTheme.textSecondary)
                                .padding(.vertical, 24)
                        } else {
                            VStack(alignment: .leading, spacing: 10) {
                                ThemedSectionHeader(title: "Select an Asset", icon: "cube.fill")
                                ForEach(filteredAssets.prefix(10)) { asset in
                                    assetRow(asset)
                                }
                                if filteredAssets.count > 10 {
                                    Text("Showing 10 of \(filteredAssets.count). Refine search.")
                                        .font(.caption2)
                                        .foregroundColor(AppTheme.textTertiary)
                                }
                            }
                        }
                    }

                    if let asset = selectedAsset, let qr = qrImage {
                        qrPreview(asset: asset, qr: qr)
                    }
                }
                .padding(16)
            }
        }
        .navigationTitle("Generate QR Code")
        .navAppearance()
        .task {
            await vm.loadCompanies()
            await vm.loadContracts()
        }
        .onChange(of: selectedCompanyId) { _ in
            selectedContractId = ""
            selectedAsset = nil
            qrImage = nil
        }
        .onChange(of: selectedContractId) { _ in
            selectedAsset = nil
            qrImage = nil
            if !selectedContractId.isEmpty {
                Task { await vm.loadAssets(contractId: selectedContractId) }
            }
        }
        .sheet(isPresented: $showShareSheet) {
            if let qr = qrImage { ShareSheet(items: [qr]) }
        }
        .alert("QR Code", isPresented: $showAlert, presenting: alertMessage) { _ in
            Button("OK", role: .cancel) {}
        } message: { message in
            Text(message)
        }
    }

    private func filterMenu(icon: String, placeholder: String, selection: Binding<String>, items: [(String, String)]) -> some View {
        Menu {
            Button(placeholder) { selection.wrappedValue = "" }
            Divider()
            ForEach(items, id: \.0) { id, name in
                Button(name) { selection.wrappedValue = id }
            }
        } label: {
            HStack(spacing: 12) {
                Image(systemName: icon).foregroundColor(AppTheme.primary).frame(width: 22)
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

    private func assetRow(_ asset: Asset) -> some View {
        Button {
            selectedAsset = asset
            generateQR(for: asset)
        } label: {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(AppTheme.primarySoft)
                        .frame(width: 38, height: 38)
                    Image(systemName: "cube.fill").foregroundColor(AppTheme.primary)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(asset.name).font(.subheadline.weight(.medium)).foregroundColor(AppTheme.textPrimary)
                    Text(asset.assetTag).font(.caption.monospaced()).foregroundColor(AppTheme.textSecondary)
                }
                Spacer()
                if selectedAsset?.id == asset.id {
                    Image(systemName: "checkmark.circle.fill").foregroundColor(AppTheme.primary)
                }
            }
            .padding(12)
            .background(
                selectedAsset?.id == asset.id ? AppTheme.primarySoft : AppTheme.surface,
                in: RoundedRectangle(cornerRadius: 10)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(selectedAsset?.id == asset.id ? AppTheme.primary.opacity(0.4) : AppTheme.border, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    private func qrPreview(asset: Asset, qr: UIImage) -> some View {
        VStack(spacing: 14) {
            Divider().background(AppTheme.divider)
            Text(asset.name).font(.headline).foregroundColor(AppTheme.textPrimary)
            Text(asset.assetTag).font(.caption.monospaced()).foregroundColor(AppTheme.textSecondary)
            Image(uiImage: qr)
                .interpolation(.none)
                .resizable()
                .scaledToFit()
                .frame(width: 220, height: 220)
                .padding(20)
                .background(Color.white, in: RoundedRectangle(cornerRadius: 16))
                .shadow(color: Color.black.opacity(0.08), radius: 12, y: 4)
            HStack(spacing: 12) {
                Button { saveQRToPhotos() } label: {
                    Label("Save", systemImage: "square.and.arrow.down")
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity).frame(height: 44)
                        .background(AppTheme.primary, in: RoundedRectangle(cornerRadius: 10))
                }
                .buttonStyle(.plain)

                Button { showShareSheet = true } label: {
                    Label("Share", systemImage: "square.and.arrow.up")
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(AppTheme.primary)
                        .frame(maxWidth: .infinity).frame(height: 44)
                        .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 10))
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(AppTheme.border, lineWidth: 1))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func generateQR(for asset: Asset) {
        guard let assetId = asset.id else { return }
        qrImage = QRCodeService.shared.generate(from: assetId, size: 600)
    }

    private func saveQRToPhotos() {
        guard let qr = qrImage else { return }
        let status = PHPhotoLibrary.authorizationStatus(for: .addOnly)
        func performSave() {
            PHPhotoLibrary.shared().performChanges {
                PHAssetChangeRequest.creationRequestForAsset(from: qr)
            } completionHandler: { success, error in
                DispatchQueue.main.async {
                    alertMessage = success ? "QR code saved!" : "Failed: \(error?.localizedDescription ?? "")"
                    showAlert = true
                }
            }
        }
        switch status {
        case .authorized, .limited: performSave()
        case .notDetermined:
            PHPhotoLibrary.requestAuthorization(for: .addOnly) { s in
                if s == .authorized || s == .limited { performSave() }
            }
        default:
            alertMessage = "Photo access denied. Enable in Settings."
            showAlert = true
        }
    }
}
