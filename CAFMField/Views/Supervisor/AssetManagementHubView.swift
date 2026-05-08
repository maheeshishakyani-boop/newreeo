//
//
//import SwiftUI
//
//struct AssetManagementHubView: View {
//    @ObservedObject var vm: SupervisorViewModel
//
//    var body: some View {
//        ScrollView {
//            VStack(spacing: 16) {
//                Text("Manage assets, categories, QR codes, and checklists")
//                    .font(.subheadline)
//                    .foregroundColor(AppTheme.textSecondary)
//                    .multilineTextAlignment(.center)
//                    .padding(.horizontal, 32)
//                    .padding(.top, 8)
//
//                LazyVGrid(columns: [
//                    GridItem(.flexible(), spacing: 14),
//                    GridItem(.flexible(), spacing: 14)
//                ], spacing: 14) {
//                    NavigationLink { SupervisorAssetListView(vm: vm) } label: {
//                        hubCard(title: "Asset\nBoundaries",  subtitle: "Locate & set boundaries",  icon: "map.fill",     color: AppTheme.primary,  soft: AppTheme.primarySoft)
//                    }
//                    NavigationLink { AssetCategoryListView(vm: vm) } label: {
//                        hubCard(title: "Asset\nCategories",  subtitle: "Manage categories",         icon: "folder.fill",  color: AppTheme.warning,  soft: AppTheme.warningSoft)
//                    }
//                    NavigationLink { QRCodeGeneratorView(vm: vm) } label: {
//                        hubCard(title: "Generate\nQR Codes", subtitle: "Create & save codes",       icon: "qrcode",       color: AppTheme.info,     soft: AppTheme.infoSoft)
//                    }
//                    NavigationLink { ChecklistListView(vm: vm) } label: {
//                        hubCard(title: "Checklist\nManagement", subtitle: "Edit checklists",        icon: "checklist",    color: AppTheme.success,  soft: AppTheme.successSoft)
//                    }
//                }
//                .padding(.horizontal, 16)
//            }
//            .padding(.bottom, 24)
//        }
//        .background(AppTheme.background)
//        .navigationTitle("Asset Management")
//        .navAppearance()
//    }
//
//    private func hubCard(title: String, subtitle: String, icon: String, color: Color, soft: Color) -> some View {
//        VStack(alignment: .leading, spacing: 12) {
//            ZStack {
//                RoundedRectangle(cornerRadius: 12).fill(soft).frame(width: 48, height: 48)
//                Image(systemName: icon).font(.title3.weight(.semibold)).foregroundColor(color)
//            }
//            Text(title)
//                .font(.subheadline.weight(.bold))
//                .foregroundColor(AppTheme.textPrimary)
//                .multilineTextAlignment(.leading)
//                .lineLimit(2)
//                .fixedSize(horizontal: false, vertical: true)
//            Text(subtitle)
//                .font(.caption)
//                .foregroundColor(AppTheme.textSecondary)
//                .lineLimit(2)
//        }
//        .frame(maxWidth: .infinity, alignment: .leading)
//        .padding(16)
//        .appCard()
//    }
//}

import SwiftUI

struct AssetManagementHubView: View {
    @ObservedObject var vm: SupervisorViewModel

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Text("Manage assets, categories, QR codes, and checklists")
                    .font(.subheadline)
                    .foregroundColor(AppTheme.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                    .padding(.top, 8)

                LazyVGrid(
                    columns: [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)],
                    spacing: 14
                ) {
                    NavigationLink { SupervisorAssetListView(vm: vm) } label: {
                        hubCard(
                            title:    "Asset\nBoundaries",
                            subtitle: "Locate & set boundaries",
                            icon:     "map.fill",
                            color:    AppTheme.primary,
                            soft:     AppTheme.primarySoft
                        )
                    }
                    .accessibilityLabel("Asset Boundaries")
                    .accessibilityHint("View assets and set geofence boundaries on a map")

                    NavigationLink { AssetCategoryListView(vm: vm) } label: {
                        hubCard(
                            title:    "Asset\nCategories",
                            subtitle: "Manage categories",
                            icon:     "folder.fill",
                            color:    AppTheme.warning,
                            soft:     AppTheme.warningSoft
                        )
                    }
                    .accessibilityLabel("Asset Categories")
                    .accessibilityHint("Create and manage asset category types")

                    NavigationLink { QRCodeGeneratorView(vm: vm) } label: {
                        hubCard(
                            title:    "Generate\nQR Codes",
                            subtitle: "Create & save codes",
                            icon:     "qrcode",
                            color:    AppTheme.info,
                            soft:     AppTheme.infoSoft
                        )
                    }
                    .accessibilityLabel("Generate QR Codes")
                    .accessibilityHint("Generate and save QR codes for assets")

                    NavigationLink { ChecklistListView(vm: vm) } label: {
                        hubCard(
                            title:    "Checklist\nManagement",
                            subtitle: "Edit checklists",
                            icon:     "checklist",
                            color:    AppTheme.success,
                            soft:     AppTheme.successSoft
                        )
                    }
                    .accessibilityLabel("Checklist Management")
                    .accessibilityHint("Create and edit maintenance checklists")
                }
                .padding(.horizontal, 16)
            }
            .padding(.bottom, 24)
        }
        .background(AppTheme.background)
        .navigationTitle("Asset Management")
        .navAppearance()
    }

    private func hubCard(
        title:    String,
        subtitle: String,
        icon:     String,
        color:    Color,
        soft:     Color
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 12).fill(soft).frame(width: 48, height: 48)
                Image(systemName: icon)
                    .font(.title3.weight(.semibold))
                    .foregroundColor(color)
                    .accessibilityHidden(true)
            }
            Text(title)
                .font(.subheadline.weight(.bold))
                .foregroundColor(AppTheme.textPrimary)
                .multilineTextAlignment(.leading)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
            Text(subtitle)
                .font(.caption)
                .foregroundColor(AppTheme.textSecondary)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .appCard()
    }
}
