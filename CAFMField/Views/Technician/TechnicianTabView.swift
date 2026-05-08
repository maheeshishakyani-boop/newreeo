//
//import SwiftUI
//
//// MARK: - Technician Tab View
//// Location: Views/Technician/TechnicianTabView.swift
//
//struct TechnicianTabView: View {
//    @EnvironmentObject var authVM: AuthViewModel
//    @StateObject private var vm = TechnicianViewModel()
//
//    var body: some View {
//        TabView {
//            // Dashboard already has its own NavigationStack
//            TechnicianDashboardView(vm: vm)
//                .environmentObject(authVM)
//                .tabItem { Label("Home", systemImage: "house.fill") }
//
//            NavigationStack {
//                TechAssetListView(vm: vm)
//            }
//            .tabItem { Label("Assets", systemImage: "mappin.circle.fill") }
//
//            NavigationStack {
//                TechnicianKPIView(vm: vm)
//            }
//            .tabItem { Label("KPI", systemImage: "chart.bar.fill") }
//
//            NavigationStack {
//                TechnicianSettingsView()
//                    .environmentObject(authVM)
//            }
//            .tabItem { Label("Settings", systemImage: "gearshape.fill") }
//        }
//        .onAppear {
//            LocationManagerService.shared.requestPermission()
//            LocationManagerService.shared.startUpdating()
//        }
//    }
//}

import SwiftUI

struct TechnicianTabView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @StateObject private var vm = TechnicianViewModel()

    init() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor.systemBackground
        appearance.shadowColor     = UIColor.separator

        let brandBlue = UIColor(red: 0/255, green: 102/255, blue: 255/255, alpha: 1)
        appearance.stackedLayoutAppearance.normal.iconColor  = UIColor.secondaryLabel
        appearance.stackedLayoutAppearance.normal.titleTextAttributes  = [.foregroundColor: UIColor.secondaryLabel]
        appearance.stackedLayoutAppearance.selected.iconColor = brandBlue
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [.foregroundColor: brandBlue]

        UITabBar.appearance().standardAppearance   = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance

        let nav = UINavigationBarAppearance()
        nav.configureWithOpaqueBackground()
        nav.backgroundColor = UIColor.systemBackground
        nav.shadowColor     = .clear
        nav.titleTextAttributes      = [.foregroundColor: UIColor.label]
        nav.largeTitleTextAttributes = [.foregroundColor: UIColor.label]
        UINavigationBar.appearance().standardAppearance   = nav
        UINavigationBar.appearance().scrollEdgeAppearance = nav
        UINavigationBar.appearance().compactAppearance    = nav
    }

    var body: some View {
        TabView {
            TechnicianDashboardView(vm: vm)
                .environmentObject(authVM)
                .tabItem { Label("Home", systemImage: "house.fill") }
                .accessibilityLabel("Home tab")

            NavigationStack {
                TechAssetListView(vm: vm)
            }
            .tabItem { Label("Assets", systemImage: "mappin.circle.fill") }
            .accessibilityLabel("Assets tab")

            NavigationStack {
                TechnicianKPIView(vm: vm)
            }
            .tabItem { Label("KPI", systemImage: "chart.bar.fill") }
            .accessibilityLabel("KPI dashboard tab")

            NavigationStack {
                TechnicianSettingsView()
                    .environmentObject(authVM)
            }
            .tabItem { Label("Settings", systemImage: "gearshape.fill") }
            .accessibilityLabel("Settings tab")
        }
        .onAppear {
            LocationManagerService.shared.requestPermission()
            LocationManagerService.shared.startUpdating()
        }
    }
}
