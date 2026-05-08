//
//
//
//import SwiftUI
//
//struct AssetCategoryListView: View {
//    @ObservedObject var vm: SupervisorViewModel
//    @State private var categories: [AssetCategory] = []
//    @State private var showForm = false
//    @State private var editingCategory: AssetCategory?
//    @State private var searchText = ""
//    @State private var currentPage = 1
//    private let pageSize = 5
//
//    private var filtered: [AssetCategory] {
//        if searchText.isEmpty { return categories }
//        return categories.filter {
//            $0.name.localizedCaseInsensitiveContains(searchText) ||
//            ($0.description ?? "").localizedCaseInsensitiveContains(searchText)
//        }
//    }
//    private var paged: [AssetCategory] {
//        let s = (currentPage - 1) * pageSize
//        let e = min(s + pageSize, filtered.count)
//        guard s < filtered.count else { return [] }
//        return Array(filtered[s..<e])
//    }
//    private var totalPages: Int { max(1, Int(ceil(Double(filtered.count) / Double(pageSize)))) }
//
//    var body: some View {
//        ZStack {
//            AppBackground()
//            VStack(spacing: 0) {
//                ThemedSearchBar(text: $searchText, placeholder: "Search categories…")
//                    .padding(.horizontal, 16).padding(.top, 12).padding(.bottom, 10)
//
//                if filtered.isEmpty && !vm.isLoading {
//                    Spacer()
//                    AppEmptyState(icon: "folder.badge.plus",
//                                  title: "No Categories",
//                                  subtitle: "Tap + to create your first category")
//                    Spacer()
//                } else {
//                    ScrollView {
//                        LazyVStack(spacing: 12) {
//                            ForEach(paged) { cat in
//                                Button {
//                                    editingCategory = cat
//                                    showForm = true
//                                } label: {
//                                    catRow(cat)
//                                }
//                                .buttonStyle(.plain)
//                                .contextMenu {
//                                    Button(role: .destructive) {
//                                        guard let id = cat.id else { return }
//                                        Task {
//                                            await vm.deleteAssetCategory(id: id)
//                                            categories = await vm.loadAssetCategories()
//                                        }
//                                    } label: { Label("Delete", systemImage: "trash") }
//                                }
//                            }
//                        }
//                        .padding(16)
//                    }
//                    PaginationView(currentPage: currentPage, totalPages: totalPages) { p in currentPage = p }
//                        .background(AppTheme.surface)
//                }
//            }
//        }
//        .navigationTitle("Asset Categories")
//        .navAppearance()
//        .toolbar {
//            ToolbarItem(placement: .primaryAction) {
//                Button { editingCategory = nil; showForm = true } label: {
//                    Image(systemName: "plus").foregroundColor(AppTheme.primary)
//                }
//            }
//        }
//        .sheet(isPresented: $showForm) {
//            AssetCategoryFormView(vm: vm, existing: editingCategory) {
//                Task { categories = await vm.loadAssetCategories() }
//            }
//        }
//        .task { categories = await vm.loadAssetCategories() }
//        .refreshable { categories = await vm.loadAssetCategories() }
//        .onChange(of: searchText) { _ in currentPage = 1 }
//    }
//
//    private func catRow(_ cat: AssetCategory) -> some View {
//        HStack(spacing: 14) {
//            ZStack {
//                RoundedRectangle(cornerRadius: 10).fill(AppTheme.primarySoft).frame(width: 44, height: 44)
//                Image(systemName: "folder.fill").foregroundColor(AppTheme.primary)
//            }
//            VStack(alignment: .leading, spacing: 3) {
//                Text(cat.name).font(.subheadline.weight(.semibold)).foregroundColor(AppTheme.textPrimary)
//                if let d = cat.description, !d.isEmpty {
//                    Text(d).font(.caption).foregroundColor(AppTheme.textSecondary).lineLimit(2)
//                }
//            }
//            Spacer()
//            Image(systemName: "chevron.right").font(.caption.weight(.semibold)).foregroundColor(AppTheme.textTertiary)
//        }
//        .padding(14)
//        .appCard()
//    }
//}
//
//struct AssetCategoryFormView: View {
//    @ObservedObject var vm: SupervisorViewModel
//    var existing: AssetCategory?
//    var onSave: () -> Void
//    @Environment(\.dismiss) private var dismiss
//
//    @State private var name = ""
//    @State private var description = ""
//
//    var body: some View {
//        NavigationStack {
//            ZStack {
//                AppBackground()
//                ScrollView {
//                    VStack(spacing: 16) {
//                        ThemedField(icon: "folder.fill",
//                                    placeholder: "Category name (e.g. Electrical)",
//                                    text: $name)
//
//                        VStack(alignment: .leading, spacing: 8) {
//                            ThemedSectionHeader(title: "Description (optional)", icon: "text.alignleft")
//                            TextField("", text: $description,
//                                      prompt: Text("Brief description…").foregroundColor(AppTheme.textTertiary),
//                                      axis: .vertical)
//                                .foregroundColor(AppTheme.textPrimary)
//                                .lineLimit(2...5)
//                                .padding(14)
//                                .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: AppTheme.fieldRadius))
//                                .overlay(
//                                    RoundedRectangle(cornerRadius: AppTheme.fieldRadius)
//                                        .stroke(AppTheme.border, lineWidth: 1)
//                                )
//                        }
//
//                        ThemedPrimaryButton(
//                            title: existing == nil ? "Create Category" : "Update Category",
//                            isEnabled: !name.trimmingCharacters(in: .whitespaces).isEmpty
//                        ) {
//                            Task {
//                                await vm.saveAssetCategory(
//                                    name: name, icon: "folder.fill", colorHex: "007AFF",
//                                    description: description.isEmpty ? nil : description,
//                                    existing: existing
//                                )
//                                onSave()
//                                dismiss()
//                            }
//                        }
//                    }
//                    .padding(16)
//                }
//            }
//            .navigationTitle(existing == nil ? "New Category" : "Edit Category")
//            .navigationBarTitleDisplayMode(.inline)
//            .navAppearance()
//            .toolbar {
//                ToolbarItem(placement: .cancellationAction) {
//                    Button("Cancel") { dismiss() }.foregroundColor(AppTheme.textSecondary)
//                }
//            }
//            .onAppear {
//                if let c = existing {
//                    name = c.name
//                    description = c.description ?? ""
//                }
//            }
//        }
//    }
//}

import SwiftUI

struct AssetCategoryListView: View {
    @ObservedObject var vm: SupervisorViewModel
    @State private var categories:       [AssetCategory] = []
    @State private var showForm          = false
    @State private var editingCategory:  AssetCategory?
    @State private var searchText        = ""
    @State private var currentPage       = 1
    private let pageSize = 5

    private var filtered: [AssetCategory] {
        searchText.isEmpty ? categories
            : categories.filter {
                $0.name.localizedCaseInsensitiveContains(searchText) ||
                ($0.description ?? "").localizedCaseInsensitiveContains(searchText)
            }
    }
    private var paged: [AssetCategory] {
        let s = (currentPage - 1) * pageSize
        let e = min(s + pageSize, filtered.count)
        guard s < filtered.count else { return [] }
        return Array(filtered[s..<e])
    }
    private var totalPages: Int { max(1, Int(ceil(Double(filtered.count) / Double(pageSize)))) }

    var body: some View {
        ZStack {
            AppBackground()
            VStack(spacing: 0) {
                ThemedSearchBar(text: $searchText, placeholder: "Search categories…")
                    .padding(.horizontal, 16).padding(.top, 12).padding(.bottom, 10)

                if filtered.isEmpty && !vm.isLoading {
                    Spacer()
                    AppEmptyState(
                        icon:     "folder.badge.plus",
                        title:    "No Categories",
                        subtitle: "Tap + to create your first category"
                    )
                    Spacer()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(paged) { cat in
                                Button {
                                    editingCategory = cat
                                    showForm = true
                                } label: {
                                    catRow(cat)
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel(
                                    "\(cat.name)\(cat.description.map { ", \($0)" } ?? "")"
                                )
                                .accessibilityHint("Double-tap to edit this category")
                                .contextMenu {
                                    Button(role: .destructive) {
                                        guard let id = cat.id else { return }
                                        Task {
                                            await vm.deleteAssetCategory(id: id)
                                            categories = await vm.loadAssetCategories()
                                        }
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                    .accessibilityLabel("Delete \(cat.name)")
                                }
                            }
                        }
                        .padding(16)
                    }
                    PaginationView(currentPage: currentPage, totalPages: totalPages) { p in
                        currentPage = p
                    }
                    .background(AppTheme.surface)
                }
            }
        }
        .navigationTitle("Asset Categories")
        .navAppearance()
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    editingCategory = nil
                    showForm = true
                } label: {
                    Image(systemName: "plus").foregroundColor(AppTheme.primary)
                }
                .accessibilityLabel("Add category")
                .accessibilityHint("Creates a new asset category")
            }
        }
        .sheet(isPresented: $showForm) {
            AssetCategoryFormView(vm: vm, existing: editingCategory) {
                Task { categories = await vm.loadAssetCategories() }
            }
        }
        .task { categories = await vm.loadAssetCategories() }
        .refreshable { categories = await vm.loadAssetCategories() }
        .onChange(of: searchText) { _ in currentPage = 1 }
    }

    private func catRow(_ cat: AssetCategory) -> some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(AppTheme.primarySoft)
                    .frame(width: 44, height: 44)
                Image(systemName: "folder.fill")
                    .foregroundColor(AppTheme.primary)
                    .accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(cat.name)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(AppTheme.textPrimary)
                if let d = cat.description, !d.isEmpty {
                    Text(d)
                        .font(.caption)
                        .foregroundColor(AppTheme.textSecondary)
                        .lineLimit(2)
                }
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundColor(AppTheme.textTertiary)
                .accessibilityHidden(true)
        }
        .padding(14)
        .appCard()
    }
}

// MARK: - Category Form
struct AssetCategoryFormView: View {
    @ObservedObject var vm: SupervisorViewModel
    var existing:  AssetCategory?
    var onSave:    () -> Void
    @Environment(\.dismiss) private var dismiss

    @State private var name        = ""
    @State private var description = ""

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()
                ScrollView {
                    VStack(spacing: 16) {
                        ThemedField(
                            icon:        "folder.fill",
                            placeholder: "Category name (e.g. Electrical)",
                            text:        $name
                        )
                        .accessibilityHint("Enter a descriptive name for this asset category")

                        VStack(alignment: .leading, spacing: 8) {
                            ThemedSectionHeader(title: "Description (optional)", icon: "text.alignleft")
                            TextField(
                                "",
                                text:   $description,
                                prompt: Text("Brief description…").foregroundColor(AppTheme.textTertiary),
                                axis:   .vertical
                            )
                            .foregroundColor(AppTheme.textPrimary)
                            .lineLimit(2...5)
                            .padding(14)
                            .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: AppTheme.fieldRadius))
                            .overlay(
                                RoundedRectangle(cornerRadius: AppTheme.fieldRadius)
                                    .stroke(AppTheme.border, lineWidth: 1)
                            )
                            .accessibilityLabel("Description")
                            .accessibilityHint("Optional description for this category")
                        }

                        ThemedPrimaryButton(
                            title:     existing == nil ? "Create Category" : "Update Category",
                            isEnabled: !name.trimmingCharacters(in: .whitespaces).isEmpty
                        ) {
                            Task {
                                await vm.saveAssetCategory(
                                    name:        name,
                                    icon:        "folder.fill",
                                    colorHex:    "007AFF",
                                    description: description.isEmpty ? nil : description,
                                    existing:    existing
                                )
                                onSave()
                                dismiss()
                            }
                        }
                    }
                    .padding(16)
                }
            }
            .navigationTitle(existing == nil ? "New Category" : "Edit Category")
            .navigationBarTitleDisplayMode(.inline)
            .navAppearance()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(AppTheme.textSecondary)
                        .accessibilityHint("Discards changes and closes this form")
                }
            }
            .onAppear {
                if let c = existing {
                    name        = c.name
                    description = c.description ?? ""
                }
            }
        }
    }
}
