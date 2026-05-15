//
//import SwiftUI
//import FirebaseCore
//import FirebaseFirestore
//
//struct SupervisorTabView: View {
//    @EnvironmentObject var authVM: AuthViewModel
//    @StateObject private var vm = SupervisorViewModel()
//
//    init() {
//        // MARK: Adaptive Tab Bar (works in Light and Dark mode)
//        let appearance = UITabBarAppearance()
//        appearance.configureWithOpaqueBackground()
//        // Use system-adaptive background instead of hardcoded white
//        appearance.backgroundColor           = UIColor.systemBackground
//        appearance.shadowColor               = UIColor.separator
//
//        // Unselected state — uses secondary label color (adapts to dark mode)
//        appearance.stackedLayoutAppearance.normal.iconColor = UIColor.secondaryLabel
//        appearance.stackedLayoutAppearance.normal.titleTextAttributes = [
//            .foregroundColor: UIColor.secondaryLabel
//        ]
//        // Selected state — brand primary color
//        let brandBlue = UIColor(red: 0/255, green: 102/255, blue: 255/255, alpha: 1)
//        appearance.stackedLayoutAppearance.selected.iconColor = brandBlue
//        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [
//            .foregroundColor: brandBlue
//        ]
//
//        UITabBar.appearance().standardAppearance   = appearance
//        UITabBar.appearance().scrollEdgeAppearance = appearance
//
//        // MARK: Adaptive Navigation Bar
//        let nav = UINavigationBarAppearance()
//        nav.configureWithOpaqueBackground()
//        nav.backgroundColor  = UIColor.systemBackground   // adaptive
//        nav.shadowColor      = .clear
//        nav.titleTextAttributes = [.foregroundColor: UIColor.label]          // adaptive
//        nav.largeTitleTextAttributes = [.foregroundColor: UIColor.label]     // adaptive
//
//        UINavigationBar.appearance().standardAppearance  = nav
//        UINavigationBar.appearance().scrollEdgeAppearance = nav
//        UINavigationBar.appearance().compactAppearance   = nav
//    }
//
//    var body: some View {
//        TabView {
//            // Dashboard tab
//            SupervisorDashboardView(vm: vm)
//                .environmentObject(authVM)
//                .tabItem {
//                    Label("Dashboard", systemImage: "square.grid.2x2.fill")
//                }
//                .accessibilityLabel("Dashboard tab")
//
//            // Assets tab
//            SupervisorAssetListView(vm: vm)
//                .tabItem {
//                    Label("Assets", systemImage: "mappin.and.ellipse")
//                }
//                .accessibilityLabel("Assets tab")
//
//            // Requests tab
//            WorkRequestReviewListView(vm: vm)
//                .tabItem {
//                    Label("Requests", systemImage: "doc.text.fill")
//                }
//                .accessibilityLabel("Work requests tab")
//
//            // Orders tab
//            SupervisorWorkOrderListView(vm: vm)
//                .tabItem {
//                    Label("Orders", systemImage: "clipboard.fill")
//                }
//                .accessibilityLabel("Work orders tab")
//
//            // More tab
//            NavigationStack {
//                SupervisorMoreContentView(vm: vm)
//            }
//            .tabItem {
//                Label("More", systemImage: "ellipsis.circle.fill")
//            }
//            .accessibilityLabel("More options tab")
//        }
//        .tint(AppTheme.primary)
//    }
//}
//
//// MARK: - More Tab Content (preserved exactly, minor accessibility additions)
//struct SupervisorMoreContentView: View {
//    @ObservedObject var vm: SupervisorViewModel
//
//    var body: some View {
//        ZStack {
//            AppBackground()
//            ScrollView {
//                VStack(spacing: 16) {
//                    section(title: "Company & Contract", items: [
//                        (AnyView(CompanyListView(vm: vm)),     "Manage Companies", "building.2.fill",                   AppTheme.primary),
//                        (AnyView(AllContractsListView(vm: vm)), "Manage Contracts", "doc.text.fill",                    AppTheme.info)
//                    ])
//                    section(title: "Users", items: [
//                        (AnyView(CreateTechnicianView(vm: vm)), "Register Technician", "person.badge.plus",              AppTheme.success),
//                        (AnyView(CreateTenantView(vm: vm)),     "Register Tenant",     "person.crop.circle.badge.plus",  AppTheme.purple)
//                    ])
//                    section(title: "Management", items: [
//                        (AnyView(ChecklistListView(vm: vm)),        "Checklists",             "checklist",           AppTheme.success),
//                        (AnyView(AssetCategoryListView(vm: vm)),    "Asset Categories",       "folder.fill",         AppTheme.warning),
//                        (AnyView(InventoryManagementView(vm: vm)),  "Inventory",              "shippingbox.fill",    AppTheme.info),
//                        (AnyView(SparePartsReviewListView(vm: vm)), "Spare Parts Requests",   "gearshape.2.fill",   AppTheme.purple)
//                    ])
//                    section(title: "Reports", items: [
//                        (AnyView(KPIManagementView(vm: vm)),       "KPI Management",        "chart.bar.fill",       AppTheme.primary),
//                        (AnyView(ApprovalManagementView(vm: vm)),  "Approval Management",   "checkmark.seal.fill",  AppTheme.success)
//                    ])
//                }
//                .padding(16)
//            }
//        }
//        .navigationTitle("More")
//        .navAppearance()
//    }
//
//    private func section(title: String, items: [(AnyView, String, String, Color)]) -> some View {
//        VStack(alignment: .leading, spacing: 10) {
//            Text(title.uppercased())
//                .font(.caption.weight(.bold))
//                .foregroundColor(AppTheme.textTertiary)
//                .tracking(0.6)
//                .padding(.horizontal, 4)
//                .accessibilityAddTraits(.isHeader)
//                .accessibilityLabel(title)   // removes uppercase for VoiceOver
//
//            VStack(spacing: 0) {
//                ForEach(Array(items.enumerated()), id: \.offset) { idx, item in
//                    NavigationLink(destination: item.0) {
//                        HStack(spacing: 14) {
//                            ZStack {
//                                RoundedRectangle(cornerRadius: 10)
//                                    .fill(item.3.opacity(0.12))
//                                    .frame(width: 38, height: 38)
//                                Image(systemName: item.2)
//                                    .font(.caption.weight(.semibold))
//                                    .foregroundColor(item.3)
//                                    .accessibilityHidden(true)
//                            }
//                            Text(item.1)
//                                .font(.subheadline.weight(.medium))
//                                .foregroundColor(AppTheme.textPrimary)
//                            Spacer()
//                            Image(systemName: "chevron.right")
//                                .font(.caption.weight(.semibold))
//                                .foregroundColor(AppTheme.textTertiary)
//                                .accessibilityHidden(true)
//                        }
//                        .padding(14)
//                        .frame(minHeight: AppTheme.minTouchTarget)
//                    }
//                    .buttonStyle(.plain)
//                    .accessibilityLabel(item.1)
//                    .accessibilityHint("Opens \(item.1.lowercased())")
//
//                    if idx < items.count - 1 {
//                        Divider()
//                            .background(AppTheme.divider)
//                            .padding(.leading, 66)
//                    }
//                }
//            }
//            .appCard()
//        }
//    }
//}

import SwiftUI
import FirebaseCore
import FirebaseFirestore

// MARK: - Supervisor Tab View
struct SupervisorTabView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @StateObject private var vm = SupervisorViewModel()

    init() {
        // MARK: Adaptive Tab Bar
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor.systemBackground
        appearance.shadowColor     = UIColor.separator

        appearance.stackedLayoutAppearance.normal.iconColor = UIColor.secondaryLabel
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = [
            .foregroundColor: UIColor.secondaryLabel
        ]
        let brandBlue = UIColor(red: 0/255, green: 102/255, blue: 255/255, alpha: 1)
        appearance.stackedLayoutAppearance.selected.iconColor = brandBlue
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [
            .foregroundColor: brandBlue
        ]
        UITabBar.appearance().standardAppearance   = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance

        // MARK: Adaptive Navigation Bar
        let nav = UINavigationBarAppearance()
        nav.configureWithOpaqueBackground()
        nav.backgroundColor              = UIColor.systemBackground
        nav.shadowColor                  = .clear
        nav.titleTextAttributes          = [.foregroundColor: UIColor.label]
        nav.largeTitleTextAttributes     = [.foregroundColor: UIColor.label]
        UINavigationBar.appearance().standardAppearance   = nav
        UINavigationBar.appearance().scrollEdgeAppearance = nav
        UINavigationBar.appearance().compactAppearance    = nav
    }

    var body: some View {
        TabView {
            SupervisorDashboardView(vm: vm)
                .environmentObject(authVM)
                .tabItem { Label("Dashboard", systemImage: "square.grid.2x2.fill") }
                .accessibilityLabel("Dashboard tab")

            SupervisorAssetListView(vm: vm)
                .tabItem { Label("Assets", systemImage: "mappin.and.ellipse") }
                .accessibilityLabel("Assets tab")

            WorkRequestReviewListView(vm: vm)
                .tabItem { Label("Requests", systemImage: "doc.text.fill") }
                .accessibilityLabel("Work requests tab")

            SupervisorWorkOrderListView(vm: vm)
                .tabItem { Label("Orders", systemImage: "clipboard.fill") }
                .accessibilityLabel("Work orders tab")

            // FIX: Wrap in NavigationStack here (same as before) but the
            // content now uses .navigationBarTitleDisplayMode(.inline) so
            // "More" is always visible in the nav bar — it no longer hides
            // until the user scrolls down.
            NavigationStack {
                SupervisorMoreContentView(vm: vm)
            }
            .tabItem { Label("More", systemImage: "ellipsis.circle.fill") }
            .accessibilityLabel("More options tab")
        }
        .tint(AppTheme.primary)
    }
}

// MARK: - More Tab Content
struct SupervisorMoreContentView: View {
    @ObservedObject var vm: SupervisorViewModel

    var body: some View {
        ZStack {
            AppBackground()
            ScrollView {
                VStack(spacing: 16) {
                    section(title: "Company & Contract", items: [
                        (AnyView(CompanyListView(vm: vm)),      "Manage Companies",  "building.2.fill",                  AppTheme.primary),
                        (AnyView(AllContractsListView(vm: vm)), "Manage Contracts",  "doc.text.fill",                    AppTheme.info)
                    ])
                    section(title: "Users", items: [
                        (AnyView(CreateTechnicianView(vm: vm)), "Register Technician", "person.badge.plus",              AppTheme.success),
                        (AnyView(CreateTenantView(vm: vm)),     "Register Tenant",     "person.crop.circle.badge.plus",  AppTheme.purple)
                    ])
                    section(title: "Management", items: [
                        (AnyView(ChecklistListView(vm: vm)),        "Checklists",           "checklist",         AppTheme.success),
                        (AnyView(AssetCategoryListView(vm: vm)),    "Asset Categories",     "folder.fill",       AppTheme.warning),
                        (AnyView(InventoryManagementView(vm: vm)),  "Inventory",            "shippingbox.fill",  AppTheme.info),
                        (AnyView(SparePartsReviewListView(vm: vm)), "Spare Parts Requests", "gearshape.2.fill",  AppTheme.purple)
                    ])
                    section(title: "Reports", items: [
                        (AnyView(KPIManagementView(vm: vm)),      "KPI Management",      "chart.bar.fill",      AppTheme.primary),
                        (AnyView(ApprovalManagementView(vm: vm)), "Approval Management", "checkmark.seal.fill", AppTheme.success)
                    ])
                }
                .padding(16)
            }
        }
        .navigationTitle("More")
        // FIX: .inline means the title always sits in the navigation bar
        // regardless of scroll position. Previously, no display mode was set
        // so it defaulted to .large, which only appears AFTER the user scrolls
        // up — making it look like the title was missing on first open.
        .navigationBarTitleDisplayMode(.inline)
        .navAppearance()
    }

    private func section(title: String, items: [(AnyView, String, String, Color)]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title.uppercased())
                .font(.caption.weight(.bold))
                .foregroundColor(AppTheme.textTertiary)
                .tracking(0.6)
                .padding(.horizontal, 4)
                .accessibilityAddTraits(.isHeader)
                .accessibilityLabel(title)

            VStack(spacing: 0) {
                ForEach(Array(items.enumerated()), id: \.offset) { idx, item in
                    NavigationLink(destination: item.0) {
                        HStack(spacing: 14) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(item.3.opacity(0.12))
                                    .frame(width: 38, height: 38)
                                Image(systemName: item.2)
                                    .font(.caption.weight(.semibold))
                                    .foregroundColor(item.3)
                                    .accessibilityHidden(true)
                            }
                            Text(item.1)
                                .font(.subheadline.weight(.medium))
                                .foregroundColor(AppTheme.textPrimary)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(AppTheme.textTertiary)
                                .accessibilityHidden(true)
                        }
                        .padding(14)
                        .frame(minHeight: AppTheme.minTouchTarget)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(item.1)
                    .accessibilityHint("Opens \(item.1.lowercased())")

                    if idx < items.count - 1 {
                        Divider()
                            .background(AppTheme.divider)
                            .padding(.leading, 66)
                    }
                }
            }
            .appCard()
        }
    }
}
