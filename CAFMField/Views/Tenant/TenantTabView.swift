//
//  Untitled.swift
//  CAFMField
//
//  Created by maheeshi on 2026-05-08.
//

// Views/Tenant/TenantTabView.swift

import SwiftUI

struct TenantTabView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @StateObject private var vm = TenantViewModel()

    init() {
        // MARK: Adaptive Tab Bar
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor.systemBackground
        appearance.shadowColor = UIColor.separator
        let brandBlue = UIColor(red: 0/255, green: 102/255, blue: 255/255, alpha: 1)
        appearance.stackedLayoutAppearance.normal.iconColor = UIColor.secondaryLabel
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = [.foregroundColor: UIColor.secondaryLabel]
        appearance.stackedLayoutAppearance.selected.iconColor = brandBlue
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [.foregroundColor: brandBlue]
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance

        // MARK: Adaptive Navigation Bar
        let nav = UINavigationBarAppearance()
        nav.configureWithOpaqueBackground()
        nav.backgroundColor = UIColor.systemBackground
        nav.shadowColor = .clear
        nav.titleTextAttributes = [.foregroundColor: UIColor.label]
        nav.largeTitleTextAttributes = [.foregroundColor: UIColor.label]
        UINavigationBar.appearance().standardAppearance = nav
        UINavigationBar.appearance().scrollEdgeAppearance = nav
        UINavigationBar.appearance().compactAppearance = nav
    }

    var body: some View {
        TabView {
            TenantDashboardView(vm: vm)
                .environmentObject(authVM)
                .tabItem { Label("Home", systemImage: "house.fill") }
                .accessibilityLabel("Home tab")

            TenantQRScanView(vm: vm)
                .tabItem { Label("Scan QR", systemImage: "qrcode.viewfinder") }
                .accessibilityLabel("Scan QR code tab")

            TenantRequestListView(vm: vm)
                .tabItem { Label("Requests", systemImage: "doc.text.fill") }
                .accessibilityLabel("My requests tab")

            TenantNotificationsView(vm: vm)
                .tabItem { Label("Alerts", systemImage: "bell.fill") }
                .accessibilityLabel("Alerts and notifications tab")
        }
        .tint(AppTheme.primary)
    }
}
