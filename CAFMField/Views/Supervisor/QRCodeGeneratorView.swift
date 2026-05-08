////
////
////import SwiftUI
////import Photos
////
////struct QRCodeGeneratorView: View {
////    @ObservedObject var vm: SupervisorViewModel
////    @State private var selectedCompanyId = ""
////    @State private var selectedContractId = ""
////    @State private var selectedAsset: Asset?
////    @State private var qrImage: UIImage?
////    @State private var showShareSheet = false
////    @State private var alertMessage: String?
////    @State private var showAlert = false
////    @State private var assetSearch = ""
////
////    private var filteredContracts: [Contract] {
////        vm.contracts.filter { $0.companyId == selectedCompanyId }
////    }
////
////    private var filteredAssets: [Asset] {
////        let base = vm.assets.filter { $0.contractId == selectedContractId }
////        if assetSearch.isEmpty { return base }
////        return base.filter {
////            $0.assetTag.localizedCaseInsensitiveContains(assetSearch) ||
////            $0.name.localizedCaseInsensitiveContains(assetSearch)
////        }
////    }
////
////    var body: some View {
////        ZStack {
////            AppBackground()
////            ScrollView {
////                VStack(spacing: 16) {
////                    filterMenu(icon: "building.2.fill", placeholder: "Select company…",
////                               selection: $selectedCompanyId,
////                               items: vm.companies.map { ($0.id ?? "", $0.companyName) })
////
////                    filterMenu(icon: "doc.text.fill", placeholder: "Select contract…",
////                               selection: $selectedContractId,
////                               items: filteredContracts.map { ($0.id ?? "", $0.contractName) })
////                        .disabled(selectedCompanyId.isEmpty)
////                        .opacity(selectedCompanyId.isEmpty ? 0.5 : 1)
////
////                    if !selectedContractId.isEmpty {
////                        ThemedSearchBar(text: $assetSearch, placeholder: "Search by asset tag…")
////
////                        if filteredAssets.isEmpty {
////                            Text("No assets found")
////                                .font(.subheadline)
////                                .foregroundColor(AppTheme.textSecondary)
////                                .padding(.vertical, 24)
////                        } else {
////                            VStack(alignment: .leading, spacing: 10) {
////                                ThemedSectionHeader(title: "Select an Asset", icon: "cube.fill")
////                                ForEach(filteredAssets.prefix(10)) { asset in
////                                    assetRow(asset)
////                                }
////                                if filteredAssets.count > 10 {
////                                    Text("Showing 10 of \(filteredAssets.count). Refine search.")
////                                        .font(.caption2)
////                                        .foregroundColor(AppTheme.textTertiary)
////                                }
////                            }
////                        }
////                    }
////
////                    if let asset = selectedAsset, let qr = qrImage {
////                        qrPreview(asset: asset, qr: qr)
////                    }
////                }
////                .padding(16)
////            }
////        }
////        .navigationTitle("Generate QR Code")
////        .navAppearance()
////        .task {
////            await vm.loadCompanies()
////            await vm.loadContracts()
////        }
////        .onChange(of: selectedCompanyId) { _ in
////            selectedContractId = ""
////            selectedAsset = nil
////            qrImage = nil
////        }
////        .onChange(of: selectedContractId) { _ in
////            selectedAsset = nil
////            qrImage = nil
////            if !selectedContractId.isEmpty {
////                Task { await vm.loadAssets(contractId: selectedContractId) }
////            }
////        }
////        .sheet(isPresented: $showShareSheet) {
////            if let qr = qrImage { ShareSheet(items: [qr]) }
////        }
////        .alert("QR Code", isPresented: $showAlert, presenting: alertMessage) { _ in
////            Button("OK", role: .cancel) {}
////        } message: { message in
////            Text(message)
////        }
////    }
////
////    private func filterMenu(icon: String, placeholder: String, selection: Binding<String>, items: [(String, String)]) -> some View {
////        Menu {
////            Button(placeholder) { selection.wrappedValue = "" }
////            Divider()
////            ForEach(items, id: \.0) { id, name in
////                Button(name) { selection.wrappedValue = id }
////            }
////        } label: {
////            HStack(spacing: 12) {
////                Image(systemName: icon).foregroundColor(AppTheme.primary).frame(width: 22)
////                Text(items.first(where: { $0.0 == selection.wrappedValue })?.1 ?? placeholder)
////                    .foregroundColor(selection.wrappedValue.isEmpty ? AppTheme.textTertiary : AppTheme.textPrimary)
////                    .lineLimit(1)
////                Spacer()
////                Image(systemName: "chevron.up.chevron.down")
////                    .font(.caption)
////                    .foregroundColor(AppTheme.textTertiary)
////            }
////            .padding(14)
////            .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: AppTheme.fieldRadius))
////            .overlay(
////                RoundedRectangle(cornerRadius: AppTheme.fieldRadius)
////                    .stroke(AppTheme.border, lineWidth: 1)
////            )
////        }
////    }
////
////    private func assetRow(_ asset: Asset) -> some View {
////        Button {
////            selectedAsset = asset
////            generateQR(for: asset)
////        } label: {
////            HStack(spacing: 12) {
////                ZStack {
////                    RoundedRectangle(cornerRadius: 8)
////                        .fill(AppTheme.primarySoft)
////                        .frame(width: 38, height: 38)
////                    Image(systemName: "cube.fill").foregroundColor(AppTheme.primary)
////                }
////                VStack(alignment: .leading, spacing: 2) {
////                    Text(asset.name).font(.subheadline.weight(.medium)).foregroundColor(AppTheme.textPrimary)
////                    Text(asset.assetTag).font(.caption.monospaced()).foregroundColor(AppTheme.textSecondary)
////                }
////                Spacer()
////                if selectedAsset?.id == asset.id {
////                    Image(systemName: "checkmark.circle.fill").foregroundColor(AppTheme.primary)
////                }
////            }
////            .padding(12)
////            .background(
////                selectedAsset?.id == asset.id ? AppTheme.primarySoft : AppTheme.surface,
////                in: RoundedRectangle(cornerRadius: 10)
////            )
////            .overlay(
////                RoundedRectangle(cornerRadius: 10)
////                    .stroke(selectedAsset?.id == asset.id ? AppTheme.primary.opacity(0.4) : AppTheme.border, lineWidth: 1)
////            )
////        }
////        .buttonStyle(.plain)
////    }
////
////    private func qrPreview(asset: Asset, qr: UIImage) -> some View {
////        VStack(spacing: 14) {
////            Divider().background(AppTheme.divider)
////            Text(asset.name).font(.headline).foregroundColor(AppTheme.textPrimary)
////            Text(asset.assetTag).font(.caption.monospaced()).foregroundColor(AppTheme.textSecondary)
////            Image(uiImage: qr)
////                .interpolation(.none)
////                .resizable()
////                .scaledToFit()
////                .frame(width: 220, height: 220)
////                .padding(20)
////                .background(Color.white, in: RoundedRectangle(cornerRadius: 16))
////                .shadow(color: Color.black.opacity(0.08), radius: 12, y: 4)
////            HStack(spacing: 12) {
////                Button { saveQRToPhotos() } label: {
////                    Label("Save", systemImage: "square.and.arrow.down")
////                        .font(.subheadline.weight(.semibold))
////                        .foregroundColor(.white)
////                        .frame(maxWidth: .infinity).frame(height: 44)
////                        .background(AppTheme.primary, in: RoundedRectangle(cornerRadius: 10))
////                }
////                .buttonStyle(.plain)
////
////                Button { showShareSheet = true } label: {
////                    Label("Share", systemImage: "square.and.arrow.up")
////                        .font(.subheadline.weight(.semibold))
////                        .foregroundColor(AppTheme.primary)
////                        .frame(maxWidth: .infinity).frame(height: 44)
////                        .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 10))
////                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(AppTheme.border, lineWidth: 1))
////                }
////                .buttonStyle(.plain)
////            }
////        }
////    }
////
////    private func generateQR(for asset: Asset) {
////        guard let assetId = asset.id else { return }
////        qrImage = QRCodeService.shared.generate(from: assetId, size: 600)
////    }
////
////    private func saveQRToPhotos() {
////        guard let qr = qrImage else { return }
////        let status = PHPhotoLibrary.authorizationStatus(for: .addOnly)
////        func performSave() {
////            PHPhotoLibrary.shared().performChanges {
////                PHAssetChangeRequest.creationRequestForAsset(from: qr)
////            } completionHandler: { success, error in
////                DispatchQueue.main.async {
////                    alertMessage = success ? "QR code saved!" : "Failed: \(error?.localizedDescription ?? "")"
////                    showAlert = true
////                }
////            }
////        }
////        switch status {
////        case .authorized, .limited: performSave()
////        case .notDetermined:
////            PHPhotoLibrary.requestAuthorization(for: .addOnly) { s in
////                if s == .authorized || s == .limited { performSave() }
////            }
////        default:
////            alertMessage = "Photo access denied. Enable in Settings."
////            showAlert = true
////        }
////    }
////}
//
//import SwiftUI
//import Photos
//
//struct QRCodeGeneratorView: View {
//    @ObservedObject var vm: SupervisorViewModel
//    @State private var selectedCompanyId  = ""
//    @State private var selectedContractId = ""
//    @State private var selectedAsset:     Asset?
//    @State private var qrImage:           UIImage?
//    @State private var showShareSheet     = false
//    @State private var alertMessage:      String?
//    @State private var showAlert          = false
//    @State private var assetSearch        = ""
//    @State private var isGenerating       = false
//
//    private var filteredContracts: [Contract] {
//        vm.contracts.filter { $0.companyId == selectedCompanyId }
//    }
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
//                    // Step 1: Company
//                    filterMenu(
//                        icon:        "building.2.fill",
//                        placeholder: "Select company…",
//                        selection:   $selectedCompanyId,
//                        items:       vm.companies.map { ($0.id ?? "", $0.companyName) },
//                        label:       "Company",
//                        hint:        "Select a company to filter contracts"
//                    )
//
//                    // Step 2: Contract
//                    filterMenu(
//                        icon:        "doc.text.fill",
//                        placeholder: "Select contract…",
//                        selection:   $selectedContractId,
//                        items:       filteredContracts.map { ($0.id ?? "", $0.contractName) },
//                        label:       "Contract",
//                        hint:        "Select a contract to see its assets"
//                    )
//                    .disabled(selectedCompanyId.isEmpty)
//                    .opacity(selectedCompanyId.isEmpty ? 0.5 : 1)
//
//                    // Step 3: Asset search + list
//                    if !selectedContractId.isEmpty {
//                        ThemedSearchBar(text: $assetSearch, placeholder: "Search by asset tag…")
//
//                        if filteredAssets.isEmpty {
//                            VStack(spacing: 8) {
//                                Image(systemName: "cube.transparent")
//                                    .font(.title2)
//                                    .foregroundColor(AppTheme.textTertiary)
//                                    .accessibilityHidden(true)
//                                Text("No assets found")
//                                    .font(.subheadline)
//                                    .foregroundColor(AppTheme.textSecondary)
//                            }
//                            .frame(maxWidth: .infinity)
//                            .padding(.vertical, 24)
//                            .accessibilityElement(children: .combine)
//                            .accessibilityLabel("No assets found for this contract")
//                        } else {
//                            VStack(alignment: .leading, spacing: 10) {
//                                ThemedSectionHeader(title: "Select an Asset", icon: "cube.fill")
//
//                                ForEach(filteredAssets.prefix(10)) { asset in
//                                    assetRow(asset)
//                                }
//                                if filteredAssets.count > 10 {
//                                    Text("Showing 10 of \(filteredAssets.count). Refine search.")
//                                        .font(.caption2)
//                                        .foregroundColor(AppTheme.textTertiary)
//                                        .accessibilityLabel(
//                                            "Showing 10 of \(filteredAssets.count) assets. Type in the search bar to refine results."
//                                        )
//                                }
//                            }
//                        }
//                    }
//
//                    // Step 4: QR preview
//                    if let asset = selectedAsset, let qr = qrImage {
//                        qrPreview(asset: asset, qr: qr)
//                    }
//                }
//                .padding(16)
//            }
//        }
//        .navigationTitle("Generate QR Code")
//        .navAppearance()
//        .task {
//            await vm.loadCompanies()
//            await vm.loadContracts()
//        }
//        .onChange(of: selectedCompanyId) { _ in
//            selectedContractId = ""
//            selectedAsset      = nil
//            qrImage            = nil
//        }
//        .onChange(of: selectedContractId) { _ in
//            selectedAsset = nil
//            qrImage       = nil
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
//        .loadingOverlay(isGenerating)
//    }
//
//    // MARK: - Filter Menu
//    private func filterMenu(
//        icon:        String,
//        placeholder: String,
//        selection:   Binding<String>,
//        items:       [(String, String)],
//        label:       String,
//        hint:        String
//    ) -> some View {
//        let selectedName = items.first(where: { $0.0 == selection.wrappedValue })?.1 ?? placeholder
//
//        return Menu {
//            Button(placeholder) { selection.wrappedValue = "" }
//            Divider()
//            ForEach(items, id: \.0) { id, name in
//                Button(name) { selection.wrappedValue = id }
//            }
//        } label: {
//            HStack(spacing: 12) {
//                Image(systemName: icon)
//                    .foregroundColor(AppTheme.primary)
//                    .frame(width: 22)
//                    .accessibilityHidden(true)
//                Text(selectedName)
//                    .foregroundColor(
//                        selection.wrappedValue.isEmpty ? AppTheme.textTertiary : AppTheme.textPrimary
//                    )
//                    .lineLimit(1)
//                Spacer()
//                Image(systemName: "chevron.up.chevron.down")
//                    .font(.caption)
//                    .foregroundColor(AppTheme.textTertiary)
//                    .accessibilityHidden(true)
//            }
//            .padding(14)
//            .frame(minHeight: AppTheme.minTouchTarget)
//            .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: AppTheme.fieldRadius))
//            .overlay(
//                RoundedRectangle(cornerRadius: AppTheme.fieldRadius)
//                    .stroke(AppTheme.border, lineWidth: 1)
//            )
//        }
//        .accessibilityLabel("\(label): \(selectedName)")
//        .accessibilityHint(hint)
//    }
//
//    // MARK: - Asset Row
//    private func assetRow(_ asset: Asset) -> some View {
//        let isSelected = selectedAsset?.id == asset.id
//        return Button {
//            selectedAsset = asset
//            generateQR(for: asset)
//        } label: {
//            HStack(spacing: 12) {
//                ZStack {
//                    RoundedRectangle(cornerRadius: 8)
//                        .fill(AppTheme.primarySoft)
//                        .frame(width: 38, height: 38)
//                    Image(systemName: "cube.fill")
//                        .foregroundColor(AppTheme.primary)
//                        .accessibilityHidden(true)
//                }
//                VStack(alignment: .leading, spacing: 2) {
//                    Text(asset.name)
//                        .font(.subheadline.weight(.medium))
//                        .foregroundColor(AppTheme.textPrimary)
//                    Text(asset.assetTag)
//                        .font(.caption.monospaced())
//                        .foregroundColor(AppTheme.textSecondary)
//                }
//                Spacer()
//                if isSelected {
//                    Image(systemName: "checkmark.circle.fill")
//                        .foregroundColor(AppTheme.primary)
//                        .accessibilityHidden(true)
//                }
//            }
//            .padding(12)
//            .frame(minHeight: AppTheme.minTouchTarget)
//            .background(
//                isSelected ? AppTheme.primarySoft : AppTheme.surface,
//                in: RoundedRectangle(cornerRadius: 10)
//            )
//            .overlay(
//                RoundedRectangle(cornerRadius: 10)
//                    .stroke(
//                        isSelected ? AppTheme.primary.opacity(0.4) : AppTheme.border,
//                        lineWidth: 1
//                    )
//            )
//        }
//        .buttonStyle(.plain)
//        .accessibilityLabel("\(asset.name), tag \(asset.assetTag)")
//        .accessibilityValue(isSelected ? "Selected" : "")
//        .accessibilityHint("Double-tap to select this asset and generate its QR code")
//        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
//    }
//
//    // MARK: - QR Preview
//    private func qrPreview(asset: Asset, qr: UIImage) -> some View {
//        VStack(spacing: 14) {
//            Divider().background(AppTheme.divider)
//
//            Text(asset.name)
//                .font(.headline)
//                .foregroundColor(AppTheme.textPrimary)
//            Text(asset.assetTag)
//                .font(.caption.monospaced())
//                .foregroundColor(AppTheme.textSecondary)
//
//            Image(uiImage: qr)
//                .interpolation(.none)
//                .resizable()
//                .scaledToFit()
//                .frame(width: 220, height: 220)
//                .padding(20)
//                .background(Color.white, in: RoundedRectangle(cornerRadius: 16))
//                .shadow(color: Color.black.opacity(0.08), radius: 12, y: 4)
//                .accessibilityLabel("QR code for \(asset.name), tag \(asset.assetTag)")
//                .accessibilityHint("Save or share this QR code using the buttons below")
//
//            HStack(spacing: 12) {
//                Button { saveQRToPhotos() } label: {
//                    Label("Save", systemImage: "square.and.arrow.down")
//                        .font(.subheadline.weight(.semibold))
//                        .foregroundColor(.white)
//                        .frame(maxWidth: .infinity)
//                        .frame(height: AppTheme.minTouchTarget)
//                        .background(AppTheme.primary, in: RoundedRectangle(cornerRadius: 10))
//                }
//                .buttonStyle(.plain)
//                .accessibilityLabel("Save QR code to Photos")
//                .accessibilityHint("Saves the QR code image to your photo library")
//
//                Button { showShareSheet = true } label: {
//                    Label("Share", systemImage: "square.and.arrow.up")
//                        .font(.subheadline.weight(.semibold))
//                        .foregroundColor(AppTheme.primary)
//                        .frame(maxWidth: .infinity)
//                        .frame(height: AppTheme.minTouchTarget)
//                        .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 10))
//                        .overlay(
//                            RoundedRectangle(cornerRadius: 10).stroke(AppTheme.border, lineWidth: 1)
//                        )
//                }
//                .buttonStyle(.plain)
//                .accessibilityLabel("Share QR code")
//                .accessibilityHint("Opens the share sheet to send or export the QR code")
//            }
//        }
//    }
//
//    // MARK: - Actions
//    private func generateQR(for asset: Asset) {
//        guard let assetId = asset.id else { return }
//        isGenerating = true
//        qrImage = QRCodeService.shared.generate(from: assetId, size: 600)
//        isGenerating = false
//        UIAccessibility.post(
//            notification: .announcement,
//            argument: "QR code generated for \(asset.name)"
//        )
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
//                    alertMessage = success
//                        ? "QR code saved to Photos!"
//                        : "Failed: \(error?.localizedDescription ?? "Unknown error")"
//                    showAlert = true
//                    UIAccessibility.post(
//                        notification: .announcement,
//                        argument: alertMessage ?? ""
//                    )
//                }
//            }
//        }
//        switch status {
//        case .authorized, .limited:
//            performSave()
//        case .notDetermined:
//            PHPhotoLibrary.requestAuthorization(for: .addOnly) { s in
//                if s == .authorized || s == .limited { performSave() }
//            }
//        default:
//            alertMessage = "Photo access denied. Enable in Settings > Privacy > Photos."
//            showAlert    = true
//        }
//    }
//}


import SwiftUI
import Photos

struct QRCodeGeneratorView: View {
    @ObservedObject var vm: SupervisorViewModel
    @State private var selectedCompanyId  = ""
    @State private var selectedContractId = ""
    @State private var selectedAsset:     Asset?
    @State private var qrImage:           UIImage?
    @State private var showShareSheet     = false
    @State private var alertMessage:      String?
    @State private var showAlert          = false
    @State private var assetSearch        = ""
    @State private var isGenerating       = false
    
    // MARK: - Pagination Properties
    @State private var currentPage = 1
    private let pageSize = 5
    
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
    
    // MARK: - Pagination Computed Properties
    private var pagedAssets: [Asset] {
        let startIndex = (currentPage - 1) * pageSize
        let endIndex = min(startIndex + pageSize, filteredAssets.count)
        guard startIndex < filteredAssets.count else { return [] }
        return Array(filteredAssets[startIndex..<endIndex])
    }
    
    private var totalPages: Int {
        max(1, Int(ceil(Double(filteredAssets.count) / Double(pageSize))))
    }

    var body: some View {
        ZStack {
            AppBackground()
            VStack(spacing: 0) {
                ScrollView {
                    VStack(spacing: 16) {
                        // Step 1: Company
                        filterMenu(
                            icon:        "building.2.fill",
                            placeholder: "Select company…",
                            selection:   $selectedCompanyId,
                            items:       vm.companies.map { ($0.id ?? "", $0.companyName) },
                            label:       "Company",
                            hint:        "Select a company to filter contracts"
                        )
                        
                        // Step 2: Contract
                        filterMenu(
                            icon:        "doc.text.fill",
                            placeholder: "Select contract…",
                            selection:   $selectedContractId,
                            items:       filteredContracts.map { ($0.id ?? "", $0.contractName) },
                            label:       "Contract",
                            hint:        "Select a contract to see its assets"
                        )
                        .disabled(selectedCompanyId.isEmpty)
                        .opacity(selectedCompanyId.isEmpty ? 0.5 : 1)
                        
                        // Step 3: Asset search + list with Pagination
                        if !selectedContractId.isEmpty {
                            ThemedSearchBar(text: $assetSearch, placeholder: "Search by asset tag or name…")
                                .onChange(of: assetSearch) { _ in
                                    currentPage = 1
                                    selectedAsset = nil
                                    qrImage = nil
                                }
                            
                            if filteredAssets.isEmpty {
                                VStack(spacing: 8) {
                                    Image(systemName: "cube.transparent")
                                        .font(.title2)
                                        .foregroundColor(AppTheme.textTertiary)
                                        .accessibilityHidden(true)
                                    Text("No assets found")
                                        .font(.subheadline)
                                        .foregroundColor(AppTheme.textSecondary)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 24)
                                .accessibilityElement(children: .combine)
                                .accessibilityLabel("No assets found for this contract")
                            } else {
                                VStack(alignment: .leading, spacing: 10) {
                                    ThemedSectionHeader(title: "Select an Asset", icon: "cube.fill")
                                    
                                    // Show paged assets instead of all
                                    ForEach(pagedAssets) { asset in
                                        assetRow(asset)
                                    }
                                    
                                    // Pagination controls
                                    if totalPages > 1 {
                                        PaginationView(
                                            currentPage: currentPage,
                                            totalPages: totalPages
                                        ) { newPage in
                                            currentPage = newPage
                                            selectedAsset = nil
                                            qrImage = nil
                                        }
                                        .padding(.top, 8)
                                    }
                                    
                                    // Show count info
                                    Text("Showing \(pagedAssets.count) of \(filteredAssets.count) assets")
                                        .font(.caption2)
                                        .foregroundColor(AppTheme.textTertiary)
                                        .padding(.top, 4)
                                }
                            }
                        }
                        
                        // Step 4: QR preview
                        if let asset = selectedAsset, let qr = qrImage {
                            qrPreview(asset: asset, qr: qr)
                        }
                    }
                    .padding(16)
                }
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
            currentPage = 1
        }
        .onChange(of: selectedContractId) { _ in
            selectedAsset = nil
            qrImage = nil
            currentPage = 1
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
        .loadingOverlay(isGenerating)
    }
    
    // MARK: - Filter Menu (unchanged)
    private func filterMenu(
        icon: String,
        placeholder: String,
        selection: Binding<String>,
        items: [(String, String)],
        label: String,
        hint: String
    ) -> some View {
        let selectedName = items.first(where: { $0.0 == selection.wrappedValue })?.1 ?? placeholder
        
        return Menu {
            Button(placeholder) { selection.wrappedValue = "" }
            Divider()
            ForEach(items, id: \.0) { id, name in
                Button(name) { selection.wrappedValue = id }
            }
        } label: {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .foregroundColor(AppTheme.primary)
                    .frame(width: 22)
                    .accessibilityHidden(true)
                Text(selectedName)
                    .foregroundColor(
                        selection.wrappedValue.isEmpty ? AppTheme.textTertiary : AppTheme.textPrimary
                    )
                    .lineLimit(1)
                Spacer()
                Image(systemName: "chevron.up.chevron.down")
                    .font(.caption)
                    .foregroundColor(AppTheme.textTertiary)
                    .accessibilityHidden(true)
            }
            .padding(14)
            .frame(minHeight: AppTheme.minTouchTarget)
            .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: AppTheme.fieldRadius))
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.fieldRadius)
                    .stroke(AppTheme.border, lineWidth: 1)
            )
        }
        .accessibilityLabel("\(label): \(selectedName)")
        .accessibilityHint(hint)
    }
    
    // MARK: - Asset Row
    private func assetRow(_ asset: Asset) -> some View {
        let isSelected = selectedAsset?.id == asset.id
        return Button {
            selectedAsset = asset
            generateQR(for: asset)
        } label: {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(AppTheme.primarySoft)
                        .frame(width: 38, height: 38)
                    Image(systemName: "cube.fill")
                        .foregroundColor(AppTheme.primary)
                        .accessibilityHidden(true)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(asset.name)
                        .font(.subheadline.weight(.medium))
                        .foregroundColor(AppTheme.textPrimary)
                    Text(asset.assetTag)
                        .font(.caption.monospaced())
                        .foregroundColor(AppTheme.textSecondary)
                }
                Spacer()
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(AppTheme.primary)
                        .accessibilityHidden(true)
                }
            }
            .padding(12)
            .frame(minHeight: AppTheme.minTouchTarget)
            .background(
                isSelected ? AppTheme.primarySoft : AppTheme.surface,
                in: RoundedRectangle(cornerRadius: 10)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(
                        isSelected ? AppTheme.primary.opacity(0.4) : AppTheme.border,
                        lineWidth: 1
                    )
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(asset.name), tag \(asset.assetTag)")
        .accessibilityValue(isSelected ? "Selected" : "")
        .accessibilityHint("Double-tap to select this asset and generate its QR code")
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }
    
    // MARK: - QR Preview (unchanged)
    private func qrPreview(asset: Asset, qr: UIImage) -> some View {
        VStack(spacing: 14) {
            Divider().background(AppTheme.divider)
            
            Text(asset.name)
                .font(.headline)
                .foregroundColor(AppTheme.textPrimary)
            Text(asset.assetTag)
                .font(.caption.monospaced())
                .foregroundColor(AppTheme.textSecondary)
            
            Image(uiImage: qr)
                .interpolation(.none)
                .resizable()
                .scaledToFit()
                .frame(width: 220, height: 220)
                .padding(20)
                .background(Color.white, in: RoundedRectangle(cornerRadius: 16))
                .shadow(color: Color.black.opacity(0.08), radius: 12, y: 4)
                .accessibilityLabel("QR code for \(asset.name), tag \(asset.assetTag)")
                .accessibilityHint("Save or share this QR code using the buttons below")
            
            HStack(spacing: 12) {
                Button { saveQRToPhotos() } label: {
                    Label("Save", systemImage: "square.and.arrow.down")
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: AppTheme.minTouchTarget)
                        .background(AppTheme.primary, in: RoundedRectangle(cornerRadius: 10))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Save QR code to Photos")
                .accessibilityHint("Saves the QR code image to your photo library")
                
                Button { showShareSheet = true } label: {
                    Label("Share", systemImage: "square.and.arrow.up")
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(AppTheme.primary)
                        .frame(maxWidth: .infinity)
                        .frame(height: AppTheme.minTouchTarget)
                        .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 10))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10).stroke(AppTheme.border, lineWidth: 1)
                        )
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Share QR code")
                .accessibilityHint("Opens the share sheet to send or export the QR code")
            }
        }
    }
    
    // MARK: - Actions
    private func generateQR(for asset: Asset) {
        guard let assetId = asset.id else { return }
        isGenerating = true
        qrImage = QRCodeService.shared.generate(from: assetId, size: 600)
        isGenerating = false
        UIAccessibility.post(
            notification: .announcement,
            argument: "QR code generated for \(asset.name)"
        )
    }
    
    private func saveQRToPhotos() {
        guard let qr = qrImage else { return }
        let status = PHPhotoLibrary.authorizationStatus(for: .addOnly)
        func performSave() {
            PHPhotoLibrary.shared().performChanges {
                PHAssetChangeRequest.creationRequestForAsset(from: qr)
            } completionHandler: { success, error in
                DispatchQueue.main.async {
                    alertMessage = success
                        ? "QR code saved to Photos!"
                        : "Failed: \(error?.localizedDescription ?? "Unknown error")"
                    showAlert = true
                    UIAccessibility.post(
                        notification: .announcement,
                        argument: alertMessage ?? ""
                    )
                }
            }
        }
        switch status {
        case .authorized, .limited:
            performSave()
        case .notDetermined:
            PHPhotoLibrary.requestAuthorization(for: .addOnly) { s in
                if s == .authorized || s == .limited { performSave() }
            }
        default:
            alertMessage = "Photo access denied. Enable in Settings > Privacy > Photos."
            showAlert    = true
        }
    }
}
