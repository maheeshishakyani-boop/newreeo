//
//  QRCodeGeneratorView.swift
//  CAFMField
//
//  Created by maheeshi on 18/01/1405 AP.
//

//
//  QRCodeGeneratorView.swift
//  CAFMField
//
//  Location: Views/Supervisor/QRCodeGeneratorView.swift
//

import SwiftUI

struct QRCodeGeneratorView: View {
    @ObservedObject var vm: SupervisorViewModel
    @State private var selectedCompanyId = ""
    @State private var selectedContractId = ""
    @State private var selectedAsset: Asset?
    @State private var qrImage: UIImage?
    @State private var showShareSheet = false

    private var filteredContracts: [Contract] {
        vm.contracts.filter { $0.companyId == selectedCompanyId }
    }

    private var filteredAssets: [Asset] {
        vm.assets.filter { $0.contractId == selectedContractId }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Filters
                VStack(spacing: 12) {
                    filterPicker(
                        icon: "building.2.fill",
                        color: .blue,
                        placeholder: "Select company…",
                        selection: $selectedCompanyId,
                        items: vm.companies.map { ($0.id ?? "", $0.companyName) }
                    )

                    filterPicker(
                        icon: "doc.text.fill",
                        color: .orange,
                        placeholder: "Select contract…",
                        selection: $selectedContractId,
                        items: filteredContracts.map { ($0.id ?? "", $0.contractName) }
                    )
                    .disabled(selectedCompanyId.isEmpty)
                    .opacity(selectedCompanyId.isEmpty ? 0.5 : 1)
                }
                .padding(.horizontal, 16)

                // Asset List
                if !selectedContractId.isEmpty {
                    if filteredAssets.isEmpty {
                        VStack(spacing: 12) {
                            Image(systemName: "mappin.slash")
                                .font(.title)
                                .foregroundStyle(.tertiary)
                            Text("No assets under this contract")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 40)
                    } else {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Select an Asset")
                                .font(.headline)
                                .padding(.horizontal, 16)

                            ForEach(filteredAssets) { asset in
                                Button {
                                    selectedAsset = asset
                                    generateQR(for: asset)
                                } label: {
                                    HStack(spacing: 12) {
                                        Image(systemName: "cube.fill")
                                            .font(.body)
                                            .foregroundStyle(selectedAsset?.id == asset.id ? .blue : .secondary)
                                            .frame(width: 32)

                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(asset.name)
                                                .font(.subheadline.weight(.medium))
                                                .foregroundStyle(.primary)
                                            Text(asset.assetTag)
                                                .font(.caption.monospaced())
                                                .foregroundStyle(.secondary)
                                        }
                                        Spacer()
                                        if selectedAsset?.id == asset.id {
                                            Image(systemName: "checkmark.circle.fill")
                                                .foregroundStyle(.blue)
                                        }
                                    }
                                    .padding(14)
                                    .background(
                                        selectedAsset?.id == asset.id
                                            ? Color.blue.opacity(0.06)
                                            : Color(.secondarySystemGroupedBackground),
                                        in: RoundedRectangle(cornerRadius: 12)
                                    )
                                }
                                .buttonStyle(.plain)
                                .padding(.horizontal, 16)
                            }
                        }
                    }
                }

                // QR Code Display
                if let asset = selectedAsset, let qr = qrImage {
                    VStack(spacing: 16) {
                        Divider().padding(.horizontal, 32)

                        Text(asset.name)
                            .font(.headline)
                        Text(asset.assetTag)
                            .font(.caption.monospaced())
                            .foregroundStyle(.secondary)

                        Image(uiImage: qr)
                            .interpolation(.none)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 220, height: 220)
                            .padding(20)
                            .background(Color.white, in: RoundedRectangle(cornerRadius: 16))
                            .shadow(color: .black.opacity(0.1), radius: 10, y: 4)

                        HStack(spacing: 16) {
                            Button {
                                saveQRToPhotos()
                            } label: {
                                Label("Save to Photos", systemImage: "square.and.arrow.down")
                                    .font(.subheadline.weight(.medium))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                            }
                            .buttonStyle(.borderedProminent)

                            Button {
                                showShareSheet = true
                            } label: {
                                Label("Share", systemImage: "square.and.arrow.up")
                                    .font(.subheadline.weight(.medium))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                            }
                            .buttonStyle(.bordered)
                        }
                        .padding(.horizontal, 16)
                    }
                    .padding(.bottom, 24)
                }
            }
            .padding(.top, 8)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Generate QR Code")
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
            if let qr = qrImage {
                ShareSheet(items: [qr])
            }
        }
    }

    // MARK: - Helpers

    private func generateQR(for asset: Asset) {
        guard let assetId = asset.id else { return }
        qrImage = QRCodeService.shared.generate(from: assetId, size: 600)
    }

    private func saveQRToPhotos() {
        guard let qr = qrImage else { return }
        UIImageWriteToSavedPhotosAlbum(qr, nil, nil, nil)
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    private func filterPicker(icon: String, color: Color, placeholder: String,
                               selection: Binding<String>,
                               items: [(String, String)]) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.subheadline)
                .foregroundStyle(color)
                .frame(width: 28)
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
                HStack {
                    Text(items.first(where: { $0.0 == selection.wrappedValue })?.1 ?? placeholder)
                        .foregroundStyle(selection.wrappedValue.isEmpty ? .secondary : .primary)
                        .lineLimit(1)
                    Spacer()
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.caption).foregroundStyle(.tertiary)
                }
                .padding(.horizontal, 12).padding(.vertical, 10)
                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 10))
            }
        }
    }
}

// MARK: - Share Sheet

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiVC: UIActivityViewController, context: Context) {}
}
