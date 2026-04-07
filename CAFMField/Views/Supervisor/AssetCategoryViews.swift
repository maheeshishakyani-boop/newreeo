//
//  AssetCategoryViews.swift
//  CAFMField
//
//  Created by maheeshi on 18/01/1405 AP.
//

//
//  AssetCategoryViews.swift
//  CAFMField
//
//  Location: Views/Supervisor/AssetCategoryViews.swift
//

import SwiftUI

// MARK: - Asset Category List View

struct AssetCategoryListView: View {
    @ObservedObject var vm: SupervisorViewModel
    @State private var categories: [AssetCategory] = []
    @State private var showForm = false
    @State private var editingCategory: AssetCategory?
    @State private var currentPage = 1
    private let pageSize = 10

    private var pagedCategories: [AssetCategory] {
        let start = (currentPage - 1) * pageSize
        let end = min(start + pageSize, categories.count)
        guard start < categories.count else { return [] }
        return Array(categories[start..<end])
    }

    private var totalPages: Int {
        max(1, Int(ceil(Double(categories.count) / Double(pageSize))))
    }

    var body: some View {
        VStack(spacing: 0) {
            if categories.isEmpty && !vm.isLoading {
                VStack(spacing: 16) {
                    Spacer()
                    Image(systemName: "folder.badge.plus")
                        .font(.system(size: 48))
                        .foregroundStyle(.tertiary)
                    Text("No Categories")
                        .font(.title3.weight(.semibold))
                    Text("Create asset categories to organize your assets")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                    Spacer()
                }
                .padding(.horizontal, 32)
            } else {
                List {
                    ForEach(pagedCategories) { cat in
                        HStack(spacing: 14) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(Color(hex: cat.colorHex).opacity(0.12))
                                    .frame(width: 40, height: 40)
                                Image(systemName: cat.icon)
                                    .font(.body.weight(.semibold))
                                    .foregroundStyle(Color(hex: cat.colorHex))
                            }

                            VStack(alignment: .leading, spacing: 2) {
                                Text(cat.name)
                                    .font(.subheadline.weight(.medium))
                                if let desc = cat.description, !desc.isEmpty {
                                    Text(desc)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(1)
                                }
                            }

                            Spacer()
                        }
                        .padding(.vertical, 4)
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

                // Pagination
                if totalPages > 1 {
                    paginationBar
                }
            }
        }
        .navigationTitle("Asset Categories")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    editingCategory = nil
                    showForm = true
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $showForm) {
            AssetCategoryFormView(vm: vm, existing: editingCategory) {
                Task { await reload() }
            }
        }
        .task { await reload() }
        .refreshable { await reload() }
        .loadingOverlay(vm.isLoading)
    }

    private var paginationBar: some View {
        HStack(spacing: 16) {
            Button {
                if currentPage > 1 { currentPage -= 1 }
            } label: {
                Image(systemName: "chevron.left")
                    .font(.body.weight(.semibold))
            }
            .disabled(currentPage <= 1)

            Text("Page \(currentPage) of \(totalPages)")
                .font(.caption.weight(.medium))
                .foregroundStyle(.secondary)

            Button {
                if currentPage < totalPages { currentPage += 1 }
            } label: {
                Image(systemName: "chevron.right")
                    .font(.body.weight(.semibold))
            }
            .disabled(currentPage >= totalPages)
        }
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity)
        .background(Color(.secondarySystemGroupedBackground))
    }

    private func reload() async {
        categories = await vm.loadAssetCategories()
    }
}

// MARK: - Asset Category Form

struct AssetCategoryFormView: View {
    @ObservedObject var vm: SupervisorViewModel
    var existing: AssetCategory?
    var onSave: () -> Void
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var icon = "wrench.and.screwdriver"
    @State private var colorHex = "007AFF"
    @State private var description = ""

    private let iconOptions = [
        "wrench.and.screwdriver", "bolt.fill", "drop.fill",
        "fan.fill", "hammer.fill", "building.2.fill",
        "lightbulb.fill", "gearshape.fill", "cpu.fill",
        "antenna.radiowaves.left.and.right", "arrow.up.right.and.arrow.down.left.rectangle.fill",
        "pipette.fill", "leaf.fill", "flame.fill"
    ]

    private let colorOptions = [
        "007AFF", "FF9500", "34C759", "FF3B30",
        "AF52DE", "5856D6", "FF2D55", "00C7BE",
        "5AC8FA", "FFCC00"
    ]

    var body: some View {
        NavigationStack {
            Form {
                Section("Category Name") {
                    TextField("e.g. Electrical, Plumbing…", text: $name)
                }

                Section("Icon") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 12) {
                        ForEach(iconOptions, id: \.self) { ic in
                            Button {
                                icon = ic
                            } label: {
                                Image(systemName: ic)
                                    .font(.body)
                                    .frame(width: 36, height: 36)
                                    .background(
                                        icon == ic ? Color(hex: colorHex).opacity(0.2) : Color(.tertiarySystemFill),
                                        in: RoundedRectangle(cornerRadius: 8)
                                    )
                                    .foregroundStyle(icon == ic ? Color(hex: colorHex) : .primary)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                Section("Color") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5), spacing: 12) {
                        ForEach(colorOptions, id: \.self) { hex in
                            Button {
                                colorHex = hex
                            } label: {
                                ZStack {
                                    Circle()
                                        .fill(Color(hex: hex))
                                        .frame(width: 36, height: 36)
                                    if colorHex == hex {
                                        Image(systemName: "checkmark")
                                            .font(.caption.weight(.bold))
                                            .foregroundStyle(.white)
                                    }
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                Section("Description (optional)") {
                    TextField("Brief description…", text: $description, axis: .vertical)
                        .lineLimit(2...4)
                }

                // Preview
                Section("Preview") {
                    HStack(spacing: 14) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color(hex: colorHex).opacity(0.12))
                                .frame(width: 44, height: 44)
                            Image(systemName: icon)
                                .font(.body.weight(.semibold))
                                .foregroundStyle(Color(hex: colorHex))
                        }
                        Text(name.isEmpty ? "Category Name" : name)
                            .font(.subheadline.weight(.medium))
                    }
                }
            }
            .navigationTitle(existing == nil ? "New Category" : "Edit Category")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        Task {
                            await vm.saveAssetCategory(
                                name: name, icon: icon, colorHex: colorHex,
                                description: description.isEmpty ? nil : description,
                                existing: existing
                            )
                            onSave()
                            dismiss()
                        }
                    }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .onAppear {
                if let c = existing {
                    name = c.name
                    icon = c.icon
                    colorHex = c.colorHex
                    description = c.description ?? ""
                }
            }
        }
    }
}

// MARK: - Color from Hex

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r, g, b: Double
        switch hex.count {
        case 6:
            r = Double((int >> 16) & 0xFF) / 255.0
            g = Double((int >> 8) & 0xFF) / 255.0
            b = Double(int & 0xFF) / 255.0
        default:
            r = 0; g = 0; b = 0
        }
        self.init(red: r, green: g, blue: b)
    }
}
