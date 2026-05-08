//// Views/Tenant/TenantQRScanView.swift
//
//import SwiftUI
//
//struct TenantQRScanView: View {
//    @ObservedObject var vm: TenantViewModel
//
//    @State private var manualId = ""
//    @State private var showImagePicker = false
//    @State private var showSubmitForm = false
//    @FocusState private var idFieldFocused: Bool
//
//    var body: some View {
//        NavigationStack {
//            ZStack {
//                AppBackground()
//                ScrollView {
//                    VStack(spacing: 20) {
//                        heroCard
//                        actionsCard
//                        if let asset = vm.scannedAsset {
//                            assetFoundCard(asset)
//                        }
//                        submitWithoutScanButton
//                    }
//                    .padding(16)
//                    .padding(.top, 8)
//                    .padding(.bottom, 32)
//                }
//            }
//            .navigationTitle("Scan QR")
//            .navigationBarTitleDisplayMode(.large)
//            .navAppearance()
//            .sheet(isPresented: $showImagePicker) {
//                ImagePicker(image: .constant(nil)) { img in
//                    Task { await vm.lookupAssetFromQRImage(img) }
//                }
//            }
//            .sheet(isPresented: $showSubmitForm) {
//                SubmitWorkRequestView(vm: vm, asset: vm.scannedAsset)
//            }
//            .loadingOverlay(vm.isLoading)
//            .alert("Error", isPresented: $vm.showError) {
//                Button("OK") {}
//            } message: {
//                Text(vm.errorMessage ?? "An unknown error occurred.")
//            }
//        }
//    }
//
//    // MARK: - Hero Card
//    private var heroCard: some View {
//        VStack(spacing: 16) {
//            ZStack {
//                Circle()
//                    .fill(AppTheme.primarySoft)
//                    .frame(width: 96, height: 96)
//                Image(systemName: "qrcode.viewfinder")
//                    .font(.system(size: 44, weight: .light))
//                    .foregroundColor(AppTheme.primary)
//                    .accessibilityHidden(true)
//            }
//            VStack(spacing: 6) {
//                Text("Scan Asset QR Code")
//                    .font(.title3.weight(.bold))
//                    .foregroundColor(AppTheme.textPrimary)
//                Text("Scan the QR code on any facility asset to report a maintenance issue")
//                    .font(.subheadline)
//                    .foregroundColor(AppTheme.textSecondary)
//                    .multilineTextAlignment(.center)
//            }
//        }
//        .frame(maxWidth: .infinity)
//        .padding(.vertical, 28)
//        .appCard()
//        .accessibilityElement(children: .combine)
//        .accessibilityLabel(
//            "Scan Asset QR Code. "
//            + "Scan the QR code on any facility asset to report a maintenance issue."
//        )
//    }
//
//    // MARK: - Actions Card
//    private var actionsCard: some View {
//        VStack(spacing: 16) {
//            // Primary action: scan from photo
//            ThemedPrimaryButton(
//                title: "Scan QR from Photo",
//                icon: "photo.fill"
//            ) {
//                showImagePicker = true
//            }
//            .accessibilityHint("Opens the photo library to scan a QR code from an image")
//
//            // Divider
//            HStack(spacing: 12) {
//                Rectangle()
//                    .fill(AppTheme.divider)
//                    .frame(height: 1)
//                Text("or enter manually")
//                    .font(.caption)
//                    .foregroundColor(AppTheme.textTertiary)
//                    .fixedSize()
//                Rectangle()
//                    .fill(AppTheme.divider)
//                    .frame(height: 1)
//            }
//
//            // Manual ID entry
//            HStack(spacing: 10) {
//                HStack(spacing: 12) {
//                    Image(systemName: "magnifyingglass")
//                        .foregroundColor(AppTheme.textSecondary)
//                        .frame(width: 22)
//                        .accessibilityHidden(true)
//                    TextField("Enter Asset ID", text: $manualId)
//                        .foregroundColor(AppTheme.textPrimary)
//                        .textInputAutocapitalization(.never)
//                        .autocorrectionDisabled()
//                        .focused($idFieldFocused)
//                        .submitLabel(.search)
//                        .onSubmit { performManualSearch() }
//                        .accessibilityLabel("Asset ID")
//                        .accessibilityHint("Enter the asset identifier and press Search")
//                }
//                .padding(14)
//                .frame(minHeight: AppTheme.minTouchTarget)
//                .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: AppTheme.fieldRadius))
//                .overlay(
//                    RoundedRectangle(cornerRadius: AppTheme.fieldRadius)
//                        .stroke(
//                            idFieldFocused ? AppTheme.primary : AppTheme.border,
//                            lineWidth: idFieldFocused ? 1.5 : 1
//                        )
//                )
//
//                Button { performManualSearch() } label: {
//                    Image(systemName: "arrow.right.circle.fill")
//                        .font(.title2)
//                        .foregroundColor(
//                            manualId.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
//                                ? AppTheme.textTertiary
//                                : AppTheme.primary
//                        )
//                        .frame(width: AppTheme.minTouchTarget, height: AppTheme.minTouchTarget)
//                }
//                .disabled(manualId.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
//                .accessibilityLabel("Search for asset")
//                .accessibilityHint("Searches for the asset with the entered ID")
//            }
//        }
//        .padding(16)
//        .appCard()
//    }
//
//    // MARK: - Asset Found Card
//    private func assetFoundCard(_ asset: Asset) -> some View {
//        VStack(alignment: .leading, spacing: 14) {
//            // Confirmed header
//            HStack(spacing: 10) {
//                ZStack {
//                    Circle()
//                        .fill(AppTheme.successSoft)
//                        .frame(width: 40, height: 40)
//                    Image(systemName: "checkmark.circle.fill")
//                        .foregroundColor(AppTheme.success)
//                        .accessibilityHidden(true)
//                }
//                VStack(alignment: .leading, spacing: 2) {
//                    Text("Asset Found")
//                        .font(.headline)
//                        .foregroundColor(AppTheme.success)
//                    Text("Ready to report an issue")
//                        .font(.caption)
//                        .foregroundColor(AppTheme.textSecondary)
//                }
//                Spacer()
//                // Clear button
//                Button {
//                    vm.scannedAsset = nil
//                    manualId = ""
//                } label: {
//                    Image(systemName: "xmark.circle.fill")
//                        .foregroundColor(AppTheme.textTertiary)
//                        .font(.title3)
//                }
//                .frame(width: AppTheme.minTouchTarget, height: AppTheme.minTouchTarget)
//                .accessibilityLabel("Clear scanned asset")
//            }
//
//            Divider().background(AppTheme.divider)
//
//            VStack(spacing: 10) {
//                assetInfoRow(icon: "tag.fill",      label: "Name",     value: asset.name)
//                assetInfoRow(icon: "barcode",       label: "Tag",      value: asset.assetTag)
//                assetInfoRow(icon: "folder.fill",   label: "Category", value: asset.assetType)
//            }
//
//            ThemedPrimaryButton(
//                title: "Report Issue for This Asset",
//                icon: "exclamationmark.bubble.fill"
//            ) {
//                showSubmitForm = true
//            }
//            .accessibilityHint(
//                "Opens the form to submit a maintenance request for \(asset.name)"
//            )
//        }
//        .padding(16)
//        .appCard()
//        .accessibilityElement(children: .contain)
//    }
//
//    private func assetInfoRow(icon: String, label: String, value: String) -> some View {
//        HStack(spacing: 8) {
//            Image(systemName: icon)
//                .font(.caption)
//                .foregroundColor(AppTheme.textSecondary)
//                .frame(width: 18)
//                .accessibilityHidden(true)
//            Text(label)
//                .font(.caption)
//                .foregroundColor(AppTheme.textSecondary)
//            Spacer()
//            Text(value)
//                .font(.subheadline.weight(.medium))
//                .foregroundColor(AppTheme.textPrimary)
//                .lineLimit(1)
//        }
//        .accessibilityElement(children: .combine)
//        .accessibilityLabel("\(label): \(value)")
//    }
//
//    // MARK: - Submit Without Scan
//    private var submitWithoutScanButton: some View {
//        Button { showSubmitForm = true } label: {
//            HStack(spacing: 8) {
//                Image(systemName: "square.and.pencil")
//                    .accessibilityHidden(true)
//                Text("Submit Without Scanning")
//                    .font(.subheadline.weight(.medium))
//            }
//            .foregroundColor(AppTheme.textSecondary)
//            .frame(maxWidth: .infinity)
//            .padding(.vertical, 14)
//            .frame(minHeight: AppTheme.minTouchTarget)
//            .background(
//                AppTheme.surface,
//                in: RoundedRectangle(cornerRadius: AppTheme.fieldRadius)
//            )
//            .overlay(
//                RoundedRectangle(cornerRadius: AppTheme.fieldRadius)
//                    .stroke(AppTheme.border, lineWidth: 1)
//            )
//        }
//        .accessibilityLabel("Submit request without QR scan")
//        .accessibilityHint("Opens the issue form without linking to a specific asset")
//    }
//
//    // MARK: - Helpers
//    private func performManualSearch() {
//        let trimmed = manualId.trimmingCharacters(in: .whitespacesAndNewlines)
//        guard !trimmed.isEmpty else { return }
//        idFieldFocused = false
//        Task { await vm.lookupAsset(byId: trimmed) }
//    }
//}

// Views/Tenant/TenantQRScanView.swift

import SwiftUI

struct TenantQRScanView: View {
    @ObservedObject var vm: TenantViewModel

    @State private var showImagePicker = false
    @State private var showSubmitForm = false

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()

                ScrollView {
                    VStack(spacing: 20) {

                        heroCard

                        scanCard

                        if let asset = vm.scannedAsset {
                            assetFoundCard(asset)
                        }

                        instructionCard
                    }
                    .padding(16)
                    .padding(.top, 8)
                    .padding(.bottom, 32)
                }
            }
            .navigationTitle("Scan Asset QR")
            .navigationBarTitleDisplayMode(.large)
            .navAppearance()

            .sheet(isPresented: $showImagePicker) {
                ImagePicker(image: .constant(nil)) { img in
                    Task {
                        await vm.lookupAssetFromQRImage(img)
                    }
                }
            }

            .sheet(isPresented: $showSubmitForm) {
                SubmitWorkRequestView(
                    vm: vm,
                    asset: vm.scannedAsset
                )
            }

            .loadingOverlay(vm.isLoading)

            .alert("Error", isPresented: $vm.showError) {
                Button("OK") {}
            } message: {
                Text(vm.errorMessage ?? "Something went wrong.")
            }
        }
    }

    // MARK: - Hero Card

    private var heroCard: some View {
        VStack(spacing: 18) {

            ZStack {
                Circle()
                    .fill(AppTheme.primarySoft)
                    .frame(width: 110, height: 110)

                Image(systemName: "qrcode.viewfinder")
                    .font(.system(size: 48, weight: .light))
                    .foregroundColor(AppTheme.primary)
                    .accessibilityHidden(true)
            }

            VStack(spacing: 8) {

                Text("Scan Asset QR Code")
                    .font(.title2.weight(.bold))
                    .foregroundColor(AppTheme.textPrimary)

                Text("Scan the asset QR code to create a maintenance work request.")
                    .font(.subheadline)
                    .foregroundColor(AppTheme.textSecondary)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 28)
        .padding(.horizontal, 20)
        .appCard()
    }

    // MARK: - Scan Card

    private var scanCard: some View {
        VStack(spacing: 18) {

            VStack(spacing: 10) {

                Image(systemName: "camera.viewfinder")
                    .font(.system(size: 36))
                    .foregroundColor(AppTheme.primary)

                Text("Scan QR Code")
                    .font(.headline)
                    .foregroundColor(AppTheme.textPrimary)

                Text("Upload or scan an asset QR image to continue.")
                    .font(.subheadline)
                    .foregroundColor(AppTheme.textSecondary)
                    .multilineTextAlignment(.center)
            }

            ThemedPrimaryButton(
                title: "Scan QR from Photo",
                icon: "photo.fill"
            ) {
                showImagePicker = true
            }
        }
        .padding(20)
        .appCard()
    }

    // MARK: - Asset Found Card

    private func assetFoundCard(_ asset: Asset) -> some View {

        VStack(alignment: .leading, spacing: 16) {

            HStack(spacing: 12) {

                ZStack {
                    Circle()
                        .fill(AppTheme.successSoft)
                        .frame(width: 42, height: 42)

                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(AppTheme.success)
                }

                VStack(alignment: .leading, spacing: 4) {

                    Text("QR Verified")
                        .font(.headline)
                        .foregroundColor(AppTheme.success)

                    Text("Asset successfully identified")
                        .font(.caption)
                        .foregroundColor(AppTheme.textSecondary)
                }

                Spacer()

                Button {

                    vm.scannedAsset = nil

                } label: {

                    Image(systemName: "xmark.circle.fill")
                        .font(.title3)
                        .foregroundColor(AppTheme.textTertiary)
                }
                .frame(
                    width: AppTheme.minTouchTarget,
                    height: AppTheme.minTouchTarget
                )
            }

            Divider()
                .background(AppTheme.divider)

            VStack(spacing: 12) {

                assetInfoRow(
                    icon: "tag.fill",
                    label: "Asset Name",
                    value: asset.name
                )

                assetInfoRow(
                    icon: "barcode",
                    label: "Asset Tag",
                    value: asset.assetTag
                )

                assetInfoRow(
                    icon: "folder.fill",
                    label: "Category",
                    value: asset.assetType
                )
            }

            ThemedPrimaryButton(
                title: "Create Work Request",
                icon: "exclamationmark.bubble.fill"
            ) {
                showSubmitForm = true
            }
        }
        .padding(18)
        .appCard()
    }

    // MARK: - Instructions Card

    private var instructionCard: some View {

        VStack(alignment: .leading, spacing: 14) {

            HStack(spacing: 10) {

                Image(systemName: "info.circle.fill")
                    .foregroundColor(AppTheme.primary)

                Text("How It Works")
                    .font(.headline)
                    .foregroundColor(AppTheme.textPrimary)
            }

            instructionRow(
                number: "1",
                text: "Go near the facility asset."
            )

            instructionRow(
                number: "2",
                text: "Scan or upload the asset QR code."
            )

            instructionRow(
                number: "3",
                text: "Verify the detected asset details."
            )

            instructionRow(
                number: "4",
                text: "Create the maintenance work request."
            )
        }
        .padding(18)
        .appCard()
    }

    // MARK: - Asset Info Row

    private func assetInfoRow(
        icon: String,
        label: String,
        value: String
    ) -> some View {

        HStack(spacing: 10) {

            Image(systemName: icon)
                .foregroundColor(AppTheme.primary)
                .frame(width: 22)

            Text(label)
                .font(.caption)
                .foregroundColor(AppTheme.textSecondary)

            Spacer()

            Text(value)
                .font(.subheadline.weight(.medium))
                .foregroundColor(AppTheme.textPrimary)
                .lineLimit(1)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(label): \(value)")
    }

    // MARK: - Instruction Row

    private func instructionRow(
        number: String,
        text: String
    ) -> some View {

        HStack(alignment: .top, spacing: 12) {

            ZStack {

                Circle()
                    .fill(AppTheme.primarySoft)
                    .frame(width: 26, height: 26)

                Text(number)
                    .font(.caption.weight(.bold))
                    .foregroundColor(AppTheme.primary)
            }

            Text(text)
                .font(.subheadline)
                .foregroundColor(AppTheme.textSecondary)

            Spacer()
        }
    }
}
