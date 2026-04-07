//
//  AssetManagementHubView.swift
//  CAFMField
//
//  Created by maheeshi on 18/01/1405 AP.
//

//
//  AssetManagementHubView.swift
//  CAFMField
//
//  Location: Views/Supervisor/AssetManagementHubView.swift
//

import SwiftUI

struct AssetManagementHubView: View {
    @ObservedObject var vm: SupervisorViewModel

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Text("Manage your assets, categories, QR codes, and checklists")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                    .padding(.top, 8)

                LazyVGrid(columns: [
                    GridItem(.flexible(), spacing: 14),
                    GridItem(.flexible(), spacing: 14)
                ], spacing: 14) {

                    NavigationLink {
                        SupervisorAssetListView(vm: vm)
                    } label: {
                        AssetHubCard(
                            title: "Asset\nBoundaries",
                            subtitle: "View, locate & set boundaries",
                            icon: "map.fill",
                            color: .blue
                        )
                    }

                    NavigationLink {
                        AssetCategoryListView(vm: vm)
                    } label: {
                        AssetHubCard(
                            title: "Asset\nCategories",
                            subtitle: "Create & manage categories",
                            icon: "folder.fill",
                            color: .orange
                        )
                    }

                    NavigationLink {
                        QRCodeGeneratorView(vm: vm)
                    } label: {
                        AssetHubCard(
                            title: "Generate\nQR Codes",
                            subtitle: "Create & save QR codes",
                            icon: "qrcode",
                            color: .purple
                        )
                    }

                    NavigationLink {
                        ChecklistListView(vm: vm)
                    } label: {
                        AssetHubCard(
                            title: "Checklist\nManagement",
                            subtitle: "Create & edit checklists",
                            icon: "checklist",
                            color: .green
                        )
                    }
                }
                .padding(.horizontal, 16)
            }
            .padding(.bottom, 24)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Asset Management")
    }
}

struct AssetHubCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(color.opacity(0.12))
                    .frame(width: 48, height: 48)
                Image(systemName: icon)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(color)
            }

            Text(title)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(.primary)
                .multilineTextAlignment(.leading)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)

            Text(subtitle)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
    }
}
