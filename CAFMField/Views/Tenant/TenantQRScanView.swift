//
//
//import SwiftUI
//
//struct TenantQRScanView: View {
//    @ObservedObject var vm: TenantViewModel
//
//    @State private var showImagePicker = false
//    @State private var showSubmitForm = false
//
//    var body: some View {
//        NavigationStack {
//            ZStack {
//                AppBackground()
//
//                ScrollView {
//                    VStack(spacing: 20) {
//
//                        heroCard
//
//                        scanCard
//
//                        if let asset = vm.scannedAsset {
//                            assetFoundCard(asset)
//                        }
//
//                        instructionCard
//                    }
//                    .padding(16)
//                    .padding(.top, 8)
//                    .padding(.bottom, 32)
//                }
//            }
//            .navigationTitle("Scan Asset QR")
//            .navigationBarTitleDisplayMode(.large)
//            .navAppearance()
//
//            .sheet(isPresented: $showImagePicker) {
//                ImagePicker(image: .constant(nil)) { img in
//                    Task {
//                        await vm.lookupAssetFromQRImage(img)
//                    }
//                }
//            }
//
//            .sheet(isPresented: $showSubmitForm) {
//                SubmitWorkRequestView(
//                    vm: vm,
//                    asset: vm.scannedAsset
//                )
//            }
//
//            .loadingOverlay(vm.isLoading)
//
//            .alert("Error", isPresented: $vm.showError) {
//                Button("OK") {}
//            } message: {
//                Text(vm.errorMessage ?? "Something went wrong.")
//            }
//        }
//    }
//
//    // MARK: - Hero Card
//
//    private var heroCard: some View {
//        VStack(spacing: 18) {
//
//            ZStack {
//                Circle()
//                    .fill(AppTheme.primarySoft)
//                    .frame(width: 110, height: 110)
//
//                Image(systemName: "qrcode.viewfinder")
//                    .font(.system(size: 48, weight: .light))
//                    .foregroundColor(AppTheme.primary)
//                    .accessibilityHidden(true)
//            }
//
//            VStack(spacing: 8) {
//
//                Text("Scan Asset QR Code")
//                    .font(.title2.weight(.bold))
//                    .foregroundColor(AppTheme.textPrimary)
//
//                Text("Scan the asset QR code to create a maintenance work request.")
//                    .font(.subheadline)
//                    .foregroundColor(AppTheme.textSecondary)
//                    .multilineTextAlignment(.center)
//            }
//        }
//        .frame(maxWidth: .infinity)
//        .padding(.vertical, 28)
//        .padding(.horizontal, 20)
//        .appCard()
//    }
//
//    // MARK: - Scan Card
//
//    private var scanCard: some View {
//        VStack(spacing: 18) {
//
//            VStack(spacing: 10) {
//
//                Image(systemName: "camera.viewfinder")
//                    .font(.system(size: 36))
//                    .foregroundColor(AppTheme.primary)
//
//                Text("Scan QR Code")
//                    .font(.headline)
//                    .foregroundColor(AppTheme.textPrimary)
//
//                Text("Upload or scan an asset QR image to continue.")
//                    .font(.subheadline)
//                    .foregroundColor(AppTheme.textSecondary)
//                    .multilineTextAlignment(.center)
//            }
//
//            ThemedPrimaryButton(
//                title: "Scan QR from Photo",
//                icon: "photo.fill"
//            ) {
//                showImagePicker = true
//            }
//        }
//        .padding(20)
//        .appCard()
//    }
//
//    // MARK: - Asset Found Card
//
//    private func assetFoundCard(_ asset: Asset) -> some View {
//
//        VStack(alignment: .leading, spacing: 16) {
//
//            HStack(spacing: 12) {
//
//                ZStack {
//                    Circle()
//                        .fill(AppTheme.successSoft)
//                        .frame(width: 42, height: 42)
//
//                    Image(systemName: "checkmark.circle.fill")
//                        .foregroundColor(AppTheme.success)
//                }
//
//                VStack(alignment: .leading, spacing: 4) {
//
//                    Text("QR Verified")
//                        .font(.headline)
//                        .foregroundColor(AppTheme.success)
//
//                    Text("Asset successfully identified")
//                        .font(.caption)
//                        .foregroundColor(AppTheme.textSecondary)
//                }
//
//                Spacer()
//
//                Button {
//
//                    vm.scannedAsset = nil
//
//                } label: {
//
//                    Image(systemName: "xmark.circle.fill")
//                        .font(.title3)
//                        .foregroundColor(AppTheme.textTertiary)
//                }
//                .frame(
//                    width: AppTheme.minTouchTarget,
//                    height: AppTheme.minTouchTarget
//                )
//            }
//
//            Divider()
//                .background(AppTheme.divider)
//
//            VStack(spacing: 12) {
//
//                assetInfoRow(
//                    icon: "tag.fill",
//                    label: "Asset Name",
//                    value: asset.name
//                )
//
//                assetInfoRow(
//                    icon: "barcode",
//                    label: "Asset Tag",
//                    value: asset.assetTag
//                )
//
//                assetInfoRow(
//                    icon: "folder.fill",
//                    label: "Category",
//                    value: asset.assetType
//                )
//            }
//
//            ThemedPrimaryButton(
//                title: "Create Work Request",
//                icon: "exclamationmark.bubble.fill"
//            ) {
//                showSubmitForm = true
//            }
//        }
//        .padding(18)
//        .appCard()
//    }
//
//    // MARK: - Instructions Card
//
//    private var instructionCard: some View {
//
//        VStack(alignment: .leading, spacing: 14) {
//
//            HStack(spacing: 10) {
//
//                Image(systemName: "info.circle.fill")
//                    .foregroundColor(AppTheme.primary)
//
//                Text("How It Works")
//                    .font(.headline)
//                    .foregroundColor(AppTheme.textPrimary)
//            }
//
//            instructionRow(
//                number: "1",
//                text: "Go near the facility asset."
//            )
//
//            instructionRow(
//                number: "2",
//                text: "Scan or upload the asset QR code."
//            )
//
//            instructionRow(
//                number: "3",
//                text: "Verify the detected asset details."
//            )
//
//            instructionRow(
//                number: "4",
//                text: "Create the maintenance work request."
//            )
//        }
//        .padding(18)
//        .appCard()
//    }
//
//    // MARK: - Asset Info Row
//
//    private func assetInfoRow(
//        icon: String,
//        label: String,
//        value: String
//    ) -> some View {
//
//        HStack(spacing: 10) {
//
//            Image(systemName: icon)
//                .foregroundColor(AppTheme.primary)
//                .frame(width: 22)
//
//            Text(label)
//                .font(.caption)
//                .foregroundColor(AppTheme.textSecondary)
//
//            Spacer()
//
//            Text(value)
//                .font(.subheadline.weight(.medium))
//                .foregroundColor(AppTheme.textPrimary)
//                .lineLimit(1)
//        }
//        .accessibilityElement(children: .combine)
//        .accessibilityLabel("\(label): \(value)")
//    }
//
//    // MARK: - Instruction Row
//
//    private func instructionRow(
//        number: String,
//        text: String
//    ) -> some View {
//
//        HStack(alignment: .top, spacing: 12) {
//
//            ZStack {
//
//                Circle()
//                    .fill(AppTheme.primarySoft)
//                    .frame(width: 26, height: 26)
//
//                Text(number)
//                    .font(.caption.weight(.bold))
//                    .foregroundColor(AppTheme.primary)
//            }
//
//            Text(text)
//                .font(.subheadline)
//                .foregroundColor(AppTheme.textSecondary)
//
//            Spacer()
//        }
//    }
//}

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
            // FIX: was .large — the large title lives inside the scroll area
            // and is immediately collapsed when content starts at y=0, so it
            // appeared invisible until the user pulled down.
            // .inline pins the title permanently in the navigation bar.
            .navigationBarTitleDisplayMode(.inline)
            .navAppearance()

            .sheet(isPresented: $showImagePicker) {
                ImagePicker(image: .constant(nil)) { img in
                    Task { await vm.lookupAssetFromQRImage(img) }
                }
            }

            .sheet(isPresented: $showSubmitForm) {
                SubmitWorkRequestView(vm: vm, asset: vm.scannedAsset)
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
            ThemedPrimaryButton(title: "Scan QR from Photo", icon: "photo.fill") {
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
                    Circle().fill(AppTheme.successSoft).frame(width: 42, height: 42)
                    Image(systemName: "checkmark.circle.fill").foregroundColor(AppTheme.success)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text("QR Verified")
                        .font(.headline).foregroundColor(AppTheme.success)
                    Text("Asset successfully identified")
                        .font(.caption).foregroundColor(AppTheme.textSecondary)
                }
                Spacer()
                Button { vm.scannedAsset = nil } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title3).foregroundColor(AppTheme.textTertiary)
                }
                .frame(width: AppTheme.minTouchTarget, height: AppTheme.minTouchTarget)
            }

            Divider().background(AppTheme.divider)

            VStack(spacing: 12) {
                assetInfoRow(icon: "tag.fill",    label: "Asset Name", value: asset.name)
                assetInfoRow(icon: "barcode",     label: "Asset Tag",  value: asset.assetTag)
                assetInfoRow(icon: "folder.fill", label: "Category",   value: asset.assetType)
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
                Image(systemName: "info.circle.fill").foregroundColor(AppTheme.primary)
                Text("How It Works").font(.headline).foregroundColor(AppTheme.textPrimary)
            }
            instructionRow(number: "1", text: "Go near the facility asset.")
            instructionRow(number: "2", text: "Scan or upload the asset QR code.")
            instructionRow(number: "3", text: "Verify the detected asset details.")
            instructionRow(number: "4", text: "Create the maintenance work request.")
        }
        .padding(18)
        .appCard()
    }

    // MARK: - Helpers

    private func assetInfoRow(icon: String, label: String, value: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon).foregroundColor(AppTheme.primary).frame(width: 22)
            Text(label).font(.caption).foregroundColor(AppTheme.textSecondary)
            Spacer()
            Text(value).font(.subheadline.weight(.medium))
                .foregroundColor(AppTheme.textPrimary).lineLimit(1)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(label): \(value)")
    }

    private func instructionRow(number: String, text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                Circle().fill(AppTheme.primarySoft).frame(width: 26, height: 26)
                Text(number).font(.caption.weight(.bold)).foregroundColor(AppTheme.primary)
            }
            Text(text).font(.subheadline).foregroundColor(AppTheme.textSecondary)
            Spacer()
        }
    }
}
