////////
////////  AssetManagementHubView.swift
////////  CAFMField
////////
////////  Created by maheeshi on 18/01/1405 AP.
////////
//////
////////
////////  AssetManagementHubView.swift
////////  CAFMField
////////
////////  Location: Views/Supervisor/AssetManagementHubView.swift
////////
//////
//////import SwiftUI
//////
//////struct AssetManagementHubView: View {
//////    @ObservedObject var vm: SupervisorViewModel
//////
//////    var body: some View {
//////        ScrollView {
//////            VStack(spacing: 16) {
//////                Text("Manage your assets, categories, QR codes, and checklists")
//////                    .font(.subheadline)
//////                    .foregroundStyle(.secondary)
//////                    .multilineTextAlignment(.center)
//////                    .padding(.horizontal, 32)
//////                    .padding(.top, 8)
//////
//////                LazyVGrid(columns: [
//////                    GridItem(.flexible(), spacing: 14),
//////                    GridItem(.flexible(), spacing: 14)
//////                ], spacing: 14) {
//////
//////                    NavigationLink {
//////                        SupervisorAssetListView(vm: vm)
//////                    } label: {
//////                        AssetHubCard(
//////                            title: "Asset\nBoundaries",
//////                            subtitle: "View, locate & set boundaries",
//////                            icon: "map.fill",
//////                            color: .blue
//////                        )
//////                    }
//////
//////                    NavigationLink {
//////                        AssetCategoryListView(vm: vm)
//////                    } label: {
//////                        AssetHubCard(
//////                            title: "Asset\nCategories",
//////                            subtitle: "Create & manage categories",
//////                            icon: "folder.fill",
//////                            color: .orange
//////                        )
//////                    }
//////
//////                    NavigationLink {
//////                        QRCodeGeneratorView(vm: vm)
//////                    } label: {
//////                        AssetHubCard(
//////                            title: "Generate\nQR Codes",
//////                            subtitle: "Create & save QR codes",
//////                            icon: "qrcode",
//////                            color: .purple
//////                        )
//////                    }
//////
//////                    NavigationLink {
//////                        ChecklistListView(vm: vm)
//////                    } label: {
//////                        AssetHubCard(
//////                            title: "Checklist\nManagement",
//////                            subtitle: "Create & edit checklists",
//////                            icon: "checklist",
//////                            color: .green
//////                        )
//////                    }
//////                }
//////                .padding(.horizontal, 16)
//////            }
//////            .padding(.bottom, 24)
//////        }
//////        .background(Color(.systemGroupedBackground))
//////        .navigationTitle("Asset Management")
//////    }
//////}
//////
//////struct AssetHubCard: View {
//////    let title: String
//////    let subtitle: String
//////    let icon: String
//////    let color: Color
//////
//////    var body: some View {
//////        VStack(alignment: .leading, spacing: 12) {
//////            ZStack {
//////                RoundedRectangle(cornerRadius: 12)
//////                    .fill(color.opacity(0.12))
//////                    .frame(width: 48, height: 48)
//////                Image(systemName: icon)
//////                    .font(.title3.weight(.semibold))
//////                    .foregroundStyle(color)
//////            }
//////
//////            Text(title)
//////                .font(.subheadline.weight(.bold))
//////                .foregroundStyle(.primary)
//////                .multilineTextAlignment(.leading)
//////                .lineLimit(2)
//////                .fixedSize(horizontal: false, vertical: true)
//////
//////            Text(subtitle)
//////                .font(.caption)
//////                .foregroundStyle(.secondary)
//////                .lineLimit(2)
//////        }
//////        .frame(maxWidth: .infinity, alignment: .leading)
//////        .padding(16)
//////        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
//////    }
//////}
////
////
////import SwiftUI
////
////struct AssetManagementHubView: View {
////    @ObservedObject var vm: SupervisorViewModel
////
////    var body: some View {
////        ZStack {
////            AppBackground()
////            ScrollView {
////                VStack(spacing: 16) {
////                    Text("Manage assets, categories, QR codes, and checklists")
////                        .font(.subheadline)
////                        .foregroundColor(AppTheme.textSecondary)
////                        .multilineTextAlignment(.center)
////                        .padding(.horizontal, 32)
////                        .padding(.top, 8)
////
////                    LazyVGrid(columns: [
////                        GridItem(.flexible(), spacing: 14),
////                        GridItem(.flexible(), spacing: 14)
////                    ], spacing: 14) {
////                        NavigationLink { SupervisorAssetListView(vm: vm) } label: {
////                            hubCard(title: "Asset\nBoundaries", subtitle: "Locate & set boundaries", icon: "map.fill")
////                        }
////                        NavigationLink { AssetCategoryListView(vm: vm) } label: {
////                            hubCard(title: "Asset\nCategories", subtitle: "Manage categories", icon: "folder.fill")
////                        }
////                        NavigationLink { QRCodeGeneratorView(vm: vm) } label: {
////                            hubCard(title: "Generate\nQR Codes", subtitle: "Create & save codes", icon: "qrcode")
////                        }
////                        NavigationLink { ChecklistListView(vm: vm) } label: {
////                            hubCard(title: "Checklist\nManagement", subtitle: "Edit checklists", icon: "checklist")
////                        }
////                    }
////                    .padding(.horizontal, 16)
////                }
////                .padding(.bottom, 24)
////            }
////        }
////        .navigationTitle("Asset Management")
////        .preferredColorScheme(.dark)
////        .toolbarBackground(AppTheme.bgTop, for: .navigationBar)
////        .toolbarBackground(.visible, for: .navigationBar)
////        .toolbarColorScheme(.dark, for: .navigationBar)
////    }
////
////    private func hubCard(title: String, subtitle: String, icon: String) -> some View {
////        VStack(alignment: .leading, spacing: 12) {
////            ZStack {
////                RoundedRectangle(cornerRadius: 12)
////                    .fill(AppTheme.accentMuted)
////                    .frame(width: 48, height: 48)
////                Image(systemName: icon)
////                    .font(.title3.weight(.semibold))
////                    .foregroundColor(AppTheme.accent)
////            }
////            Text(title)
////                .font(.subheadline.weight(.bold))
////                .foregroundColor(.white)
////                .multilineTextAlignment(.leading)
////                .lineLimit(2)
////                .fixedSize(horizontal: false, vertical: true)
////            Text(subtitle)
////                .font(.caption)
////                .foregroundColor(AppTheme.textSecondary)
////                .lineLimit(2)
////        }
////        .frame(maxWidth: .infinity, alignment: .leading)
////        .padding(16)
////        .glassCard()
////    }
////}
//
//import SwiftUI
//
//struct AssetManagementHubView: View {
//    @ObservedObject var vm: SupervisorViewModel
//
//    var body: some View {
//        ZStack {
//            AppBackground()
//            ScrollView {
//                VStack(spacing: 16) {
//                    Text("Manage assets, categories, QR codes, and checklists")
//                        .font(.subheadline)
//                        .foregroundColor(AppTheme.textSecondary)
//                        .multilineTextAlignment(.center)
//                        .padding(.horizontal, 32)
//                        .padding(.top, 8)
//
//                    LazyVGrid(columns: [
//                        GridItem(.flexible(), spacing: 14),
//                        GridItem(.flexible(), spacing: 14)
//                    ], spacing: 14) {
//                        NavigationLink { SupervisorAssetListView(vm: vm) } label: {
//                            hubCard(title: "Asset\nBoundaries", subtitle: "Locate & set boundaries", icon: "map.fill", color: AppTheme.primary, soft: AppTheme.primarySoft)
//                        }
//                        NavigationLink { AssetCategoryListView(vm: vm) } label: {
//                            hubCard(title: "Asset\nCategories", subtitle: "Manage categories", icon: "folder.fill", color: AppTheme.warning, soft: AppTheme.warningSoft)
//                        }
//                        NavigationLink { QRCodeGeneratorView(vm: vm) } label: {
//                            hubCard(title: "Generate\nQR Codes", subtitle: "Create & save codes", icon: "qrcode", color: AppTheme.info, soft: AppTheme.infoSoft)
//                        }
//                        NavigationLink { ChecklistListView(vm: vm) } label: {
//                            hubCard(title: "Checklist\nManagement", subtitle: "Edit checklists", icon: "checklist", color: AppTheme.success, soft: AppTheme.successSoft)
//                        }
//                    }
//                    .padding(.horizontal, 16)
//                }
//                .padding(.bottom, 24)
//            }
//        }
//        .navigationTitle("Asset Management")
//        .navAppearance()
//    }
//
//    private func hubCard(title: String, subtitle: String, icon: String, color: Color, soft: Color) -> some View {
//        VStack(alignment: .leading, spacing: 12) {
//            ZStack {
//                RoundedRectangle(cornerRadius: 12)
//                    .fill(soft)
//                    .frame(width: 48, height: 48)
//                Image(systemName: icon)
//                    .font(.title3.weight(.semibold))
//                    .foregroundColor(color)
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

                LazyVGrid(columns: [
                    GridItem(.flexible(), spacing: 14),
                    GridItem(.flexible(), spacing: 14)
                ], spacing: 14) {
                    NavigationLink { SupervisorAssetListView(vm: vm) } label: {
                        hubCard(title: "Asset\nBoundaries",  subtitle: "Locate & set boundaries",  icon: "map.fill",     color: AppTheme.primary,  soft: AppTheme.primarySoft)
                    }
                    NavigationLink { AssetCategoryListView(vm: vm) } label: {
                        hubCard(title: "Asset\nCategories",  subtitle: "Manage categories",         icon: "folder.fill",  color: AppTheme.warning,  soft: AppTheme.warningSoft)
                    }
                    NavigationLink { QRCodeGeneratorView(vm: vm) } label: {
                        hubCard(title: "Generate\nQR Codes", subtitle: "Create & save codes",       icon: "qrcode",       color: AppTheme.info,     soft: AppTheme.infoSoft)
                    }
                    NavigationLink { ChecklistListView(vm: vm) } label: {
                        hubCard(title: "Checklist\nManagement", subtitle: "Edit checklists",        icon: "checklist",    color: AppTheme.success,  soft: AppTheme.successSoft)
                    }
                }
                .padding(.horizontal, 16)
            }
            .padding(.bottom, 24)
        }
        .background(AppTheme.background)
        .navigationTitle("Asset Management")
        .navAppearance()
    }

    private func hubCard(title: String, subtitle: String, icon: String, color: Color, soft: Color) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 12).fill(soft).frame(width: 48, height: 48)
                Image(systemName: icon).font(.title3.weight(.semibold)).foregroundColor(color)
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
