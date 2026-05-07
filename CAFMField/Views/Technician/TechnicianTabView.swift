////
////  TechnicianTabView.swift
////  CAFMField
////
////  Location: Views/Technician/TechnicianTabView.swift
////
////  UPDATED: New tab structure — Home, Assets, KPI, Settings
////
//
//import SwiftUI
//
//struct TechnicianTabView: View {
//    @EnvironmentObject var authVM: AuthViewModel
//    @StateObject private var vm = TechnicianViewModel()
//
//    var body: some View {
//        TabView {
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

// MARK: - Technician Tab View
// Location: Views/Technician/TechnicianTabView.swift

struct TechnicianTabView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @StateObject private var vm = TechnicianViewModel()

    var body: some View {
        TabView {
            // Dashboard already has its own NavigationStack
            TechnicianDashboardView(vm: vm)
                .environmentObject(authVM)
                .tabItem { Label("Home", systemImage: "house.fill") }

            NavigationStack {
                TechAssetListView(vm: vm)
            }
            .tabItem { Label("Assets", systemImage: "mappin.circle.fill") }

            NavigationStack {
                TechnicianKPIView(vm: vm)
            }
            .tabItem { Label("KPI", systemImage: "chart.bar.fill") }

            NavigationStack {
                TechnicianSettingsView()
                    .environmentObject(authVM)
            }
            .tabItem { Label("Settings", systemImage: "gearshape.fill") }
        }
        .onAppear {
            LocationManagerService.shared.requestPermission()
            LocationManagerService.shared.startUpdating()
        }
    }
}
