//
//  InventoryManagementViews.swift
//  CAFMField
//
//  Full CRUD: create, view list, edit inline, delete, search, pagination
//  FIXED: toolbar ambiguity
//

import SwiftUI
import FirebaseAuth

struct InventoryManagementView: View {
    @ObservedObject var vm: SupervisorViewModel
    @State private var items: [InventoryItem] = []
    @State private var showForm = false
    @State private var editingItem: InventoryItem?
    @State private var searchText = ""
    @State private var currentPage = 1
    private let pageSize = 10

    private var filtered: [InventoryItem] {
        if searchText.isEmpty { return items }
        return items.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) ||
            $0.sku.localizedCaseInsensitiveContains(searchText) ||
            $0.category.localizedCaseInsensitiveContains(searchText)
        }
    }

    private var paged: [InventoryItem] {
        let s = (currentPage - 1) * pageSize
        let e = min(s + pageSize, filtered.count)
        guard s < filtered.count else { return [] }
        return Array(filtered[s..<e])
    }

    private var totalPages: Int {
        max(1, Int(ceil(Double(filtered.count) / Double(pageSize))))
    }

    private var lowStockCount: Int { items.filter { $0.isLowStock }.count }

    var body: some View {
        VStack(spacing: 0) {
            // Stats
            HStack(spacing: 16) {
                statChip("Total", value: "\(items.count)", color: .blue)
                statChip("Low Stock", value: "\(lowStockCount)", color: lowStockCount > 0 ? .red : .green)
            }
            .padding(.horizontal, 16).padding(.vertical, 10)

            // Search
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                TextField("Search items…", text: $searchText).textInputAutocapitalization(.never)
                if !searchText.isEmpty {
                    Button { searchText = "" } label: {
                        Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary)
                    }
                }
            }
            .padding(10)
            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 10))
            .padding(.horizontal, 16).padding(.bottom, 8)

            if paged.isEmpty && !vm.isLoading {
                Spacer()
                EmptyStateView(icon: "shippingbox", title: "No Inventory Items", subtitle: "Tap + to add your first item")
                Spacer()
            } else {
                List {
                    ForEach(paged) { item in
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(item.name).font(.subheadline.weight(.medium))
                                    Text(item.sku).font(.caption.monospaced()).foregroundStyle(.secondary)
                                }
                                Spacer()
                                if item.isLowStock {
                                    Text("LOW")
                                        .font(.caption2.weight(.bold))
                                        .padding(.horizontal, 8).padding(.vertical, 3)
                                        .background(Color.red.opacity(0.12), in: Capsule())
                                        .foregroundStyle(.red)
                                }
                            }
                            HStack(spacing: 16) {
                                Label("\(item.quantity) \(item.unit)", systemImage: "number")
                                    .font(.caption).foregroundStyle(item.isLowStock ? .red : .secondary)
                                Label(item.category, systemImage: "tag")
                                    .font(.caption).foregroundStyle(.secondary)
                                Spacer()
                                Label(item.location, systemImage: "mappin")
                                    .font(.caption).foregroundStyle(.tertiary)
                            }
                        }
                        .padding(.vertical, 4)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            editingItem = item
                            showForm = true
                        }
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                guard let id = item.id else { return }
                                Task {
                                    await vm.deleteInventoryItem(id: id)
                                    await reload()
                                }
                            } label: { Label("Delete", systemImage: "trash") }

                            Button {
                                editingItem = item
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
        .navigationTitle("Inventory")
        .toolbar(content: {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    editingItem = nil
                    showForm = true
                } label: { Image(systemName: "plus") }
            }
        })
        .sheet(isPresented: $showForm) {
            InventoryItemFormView(vm: vm, existing: editingItem) {
                Task { await reload() }
            }
        }
        .task { await reload() }
        .refreshable { await reload() }
        .loadingOverlay(vm.isLoading)
        .onChange(of: searchText) { _ in currentPage = 1 }
        .alert("Success", isPresented: $vm.showSuccess) { Button("OK") {} } message: { Text(vm.successMessage ?? "") }
        .alert("Error", isPresented: $vm.showError) { Button("OK") {} } message: { Text(vm.errorMessage ?? "") }
    }

    private func statChip(_ label: String, value: String, color: Color) -> some View {
        HStack(spacing: 6) {
            Text(value).font(.subheadline.weight(.bold)).foregroundStyle(color)
            Text(label).font(.caption).foregroundStyle(.secondary)
        }
        .padding(.horizontal, 12).padding(.vertical, 6)
        .background(color.opacity(0.08), in: Capsule())
    }

    private func reload() async {
        items = await vm.loadInventory()
        currentPage = 1
    }
}

struct InventoryItemFormView: View {
    @ObservedObject var vm: SupervisorViewModel
    var existing: InventoryItem?
    var onSave: () -> Void
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var sku = ""
    @State private var quantity = 0
    @State private var unit = "pcs"
    @State private var minimumStock = 5
    @State private var category = ""
    @State private var location = ""
    @State private var notes = ""

    private let units = ["pcs", "kg", "liters", "meters", "sets", "rolls", "boxes"]

    var body: some View {
        NavigationStack {
            Form {
                Section("Item Details") {
                    TextField("Item Name", text: $name)
                    TextField("SKU / Part Number", text: $sku)
                        .textInputAutocapitalization(.characters)
                    TextField("Category", text: $category)
                }
                Section("Quantity") {
                    Stepper("Quantity: \(quantity)", value: $quantity, in: 0...99999)
                    Picker("Unit", selection: $unit) {
                        ForEach(units, id: \.self) { Text($0) }
                    }
                    Stepper("Min Stock Level: \(minimumStock)", value: $minimumStock, in: 0...9999)
                }
                Section("Storage") {
                    TextField("Storage Location", text: $location)
                    TextField("Notes (optional)", text: $notes, axis: .vertical)
                        .lineLimit(2...4)
                }
            }
            .navigationTitle(existing == nil ? "New Item" : "Edit Item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(content: {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        Task {
                            let uid = Auth.auth().currentUser?.uid ?? ""
                            var item: InventoryItem
                            if var ex = existing {
                                ex.name = name; ex.sku = sku; ex.quantity = quantity
                                ex.unit = unit; ex.minimumStock = minimumStock
                                ex.category = category; ex.location = location
                                ex.notes = notes.isEmpty ? nil : notes
                                item = ex
                            } else {
                                item = InventoryItem(
                                    name: name, sku: sku, quantity: quantity,
                                    unit: unit, minimumStock: minimumStock,
                                    category: category, location: location,
                                    notes: notes.isEmpty ? nil : notes,
                                    createdBy: uid
                                )
                            }
                            await vm.saveInventoryItem(item)
                            onSave()
                            dismiss()
                        }
                    }
                    .disabled(name.isEmpty || sku.isEmpty || category.isEmpty)
                }
            })
            .onAppear {
                if let e = existing {
                    name = e.name; sku = e.sku; quantity = e.quantity
                    unit = e.unit; minimumStock = e.minimumStock
                    category = e.category; location = e.location
                    notes = e.notes ?? ""
                }
            }
        }
    }
}
