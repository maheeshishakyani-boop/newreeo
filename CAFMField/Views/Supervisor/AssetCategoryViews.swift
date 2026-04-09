//
//  AssetCategoryViews.swift
//  CAFMField
//
//  SIMPLIFIED: Only name + description (no icons/colors)
//  Full CRUD: create, view list, edit, delete, search, pagination
//

import SwiftUI

struct AssetCategoryListView: View {
    @ObservedObject var vm: SupervisorViewModel
    @State private var categories: [AssetCategory] = []
    @State private var showForm = false
    @State private var editingCategory: AssetCategory?
    @State private var searchText = ""
    @State private var currentPage = 1
    private let pageSize = 10

    private var filtered: [AssetCategory] {
        if searchText.isEmpty { return categories }
        return categories.filter {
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

    private var totalPages: Int {
        max(1, Int(ceil(Double(filtered.count) / Double(pageSize))))
    }

    var body: some View {
        VStack(spacing: 0) {
            // Search
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                TextField("Search categories…", text: $searchText)
                    .textInputAutocapitalization(.never)
                if !searchText.isEmpty {
                    Button { searchText = "" } label: {
                        Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary)
                    }
                }
            }
            .padding(10)
            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 10))
            .padding(.horizontal, 16)
            .padding(.vertical, 8)

            // Count
            HStack {
                Text("\(filtered.count) categor\(filtered.count == 1 ? "y" : "ies")")
                    .font(.caption).foregroundStyle(.secondary)
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 4)

            if categories.isEmpty && !vm.isLoading {
                Spacer()
                EmptyStateView(icon: "folder.badge.plus", title: "No Categories", subtitle: "Tap + to create your first asset category")
                Spacer()
            } else {
                List {
                    ForEach(paged) { cat in
                        HStack(spacing: 14) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(Color.blue.opacity(0.1))
                                    .frame(width: 40, height: 40)
                                Image(systemName: "folder.fill")
                                    .font(.body.weight(.semibold))
                                    .foregroundStyle(.blue)
                            }

                            VStack(alignment: .leading, spacing: 2) {
                                Text(cat.name)
                                    .font(.subheadline.weight(.medium))
                                if let desc = cat.description, !desc.isEmpty {
                                    Text(desc)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(2)
                                }
                            }

                            Spacer()

                            Image(systemName: "chevron.right")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.tertiary)
                        }
                        .padding(.vertical, 4)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            editingCategory = cat
                            showForm = true
                        }
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                guard let id = cat.id else { return }
                                Task {
                                    await vm.deleteAssetCategory(id: id)
                                    await reload()
                                }
                            } label: { Label("Delete", systemImage: "trash") }

                            Button {
                                editingCategory = cat
                                showForm = true
                            } label: { Label("Edit", systemImage: "pencil") }
                                .tint(.orange)
                        }
                    }
                }
                .listStyle(.insetGrouped)
            }

            PaginationView(currentPage: currentPage, totalPages: totalPages) { page in
                currentPage = page
            }
        }
        .navigationTitle("Asset Categories")
        .toolbar(content: {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    editingCategory = nil
                    showForm = true
                } label: {
                    Image(systemName: "plus")
                }
            }
        })
        .sheet(isPresented: $showForm) {
            AssetCategoryFormView(vm: vm, existing: editingCategory) {
                Task { await reload() }
            }
        }
        .task { await reload() }
        .refreshable { await reload() }
        .loadingOverlay(vm.isLoading)
        .onChange(of: searchText) { _ in currentPage = 1 }
        .alert("Success", isPresented: $vm.showSuccess) {
            Button("OK") {}
        } message: { Text(vm.successMessage ?? "") }
        .alert("Error", isPresented: $vm.showError) {
            Button("OK") {}
        } message: { Text(vm.errorMessage ?? "") }
    }

    private func reload() async {
        categories = await vm.loadAssetCategories()
    }
}

struct AssetCategoryFormView: View {
    @ObservedObject var vm: SupervisorViewModel
    var existing: AssetCategory?
    var onSave: () -> Void
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var description = ""

    var isEdit: Bool { existing != nil }

    var body: some View {
        NavigationStack {
            Form {
                Section("Category Name") {
                    TextField("e.g. Electrical, Plumbing, HVAC…", text: $name)
                }

                Section("Description (optional)") {
                    TextField("Brief description of this category…", text: $description, axis: .vertical)
                        .lineLimit(2...4)
                }
            }
            .navigationTitle(isEdit ? "Edit Category" : "New Category")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(content: {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        Task {
                            await vm.saveAssetCategory(
                                name: name,
                                icon: "folder.fill",
                                colorHex: "007AFF",
                                description: description.isEmpty ? nil : description,
                                existing: existing
                            )
                            onSave()
                            dismiss()
                        }
                    }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            })
            .onAppear {
                if let c = existing {
                    name = c.name
                    description = c.description ?? ""
                }
            }
        }
    }
}
