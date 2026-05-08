//
//
//import SwiftUI
//import FirebaseAuth
//
//struct InventoryManagementView: View {
//    @ObservedObject var vm: SupervisorViewModel
//    @State private var items: [InventoryItem] = []
//    @State private var showForm = false
//    @State private var editingItem: InventoryItem?
//    @State private var searchText = ""
//    @State private var currentPage = 1
//    private let pageSize = 5
//
//    private var filtered: [InventoryItem] {
//        if searchText.isEmpty { return items }
//        return items.filter {
//            $0.name.localizedCaseInsensitiveContains(searchText) ||
//            $0.sku.localizedCaseInsensitiveContains(searchText) ||
//            $0.category.localizedCaseInsensitiveContains(searchText)
//        }
//    }
//    private var paged: [InventoryItem] {
//        let s = (currentPage - 1) * pageSize
//        let e = min(s + pageSize, filtered.count)
//        guard s < filtered.count else { return [] }
//        return Array(filtered[s..<e])
//    }
//    private var totalPages: Int { max(1, Int(ceil(Double(filtered.count) / Double(pageSize)))) }
//    private var lowStockCount: Int { items.filter { $0.isLowStock }.count }
//
//    var body: some View {
//        ZStack {
//            AppBackground()
//            VStack(spacing: 0) {
//                VStack(spacing: 12) {
//                    HStack(spacing: 12) {
//                        statChip("Total", value: items.count, color: AppTheme.primary)
//                        statChip("Low Stock", value: lowStockCount,
//                                 color: lowStockCount > 0 ? AppTheme.danger : AppTheme.success)
//                    }
//                    ThemedSearchBar(text: $searchText, placeholder: "Search items…")
//                }
//                .padding(.horizontal, 16).padding(.top, 12).padding(.bottom, 10)
//
//                if paged.isEmpty && !vm.isLoading {
//                    Spacer()
//                    AppEmptyState(icon: "shippingbox",
//                                  title: "No Inventory",
//                                  subtitle: "Tap + to add your first item")
//                    Spacer()
//                } else {
//                    ScrollView {
//                        LazyVStack(spacing: 12) {
//                            ForEach(paged) { item in
//                                Button {
//                                    editingItem = item
//                                    showForm = true
//                                } label: {
//                                    itemRow(item)
//                                }
//                                .buttonStyle(.plain)
//                                .contextMenu {
//                                    Button(role: .destructive) {
//                                        guard let id = item.id else { return }
//                                        Task {
//                                            await vm.deleteInventoryItem(id: id)
//                                            items = await vm.loadInventory()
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
//        .navigationTitle("Inventory")
//        .navAppearance()
//        .toolbar {
//            ToolbarItem(placement: .primaryAction) {
//                Button { editingItem = nil; showForm = true } label: {
//                    Image(systemName: "plus").foregroundColor(AppTheme.primary)
//                }
//            }
//        }
//        .sheet(isPresented: $showForm) {
//            InventoryItemFormView(vm: vm, existing: editingItem) {
//                Task { items = await vm.loadInventory() }
//            }
//        }
//        .task { items = await vm.loadInventory() }
//        .refreshable { items = await vm.loadInventory() }
//        .onChange(of: searchText) { _ in currentPage = 1 }
//    }
//
//    private func statChip(_ label: String, value: Int, color: Color) -> some View {
//        HStack(spacing: 8) {
//            Text("\(value)").font(.title3.bold()).foregroundColor(color)
//            Text(label).font(.caption).foregroundColor(AppTheme.textSecondary)
//        }
//        .frame(maxWidth: .infinity)
//        .padding(.vertical, 12)
//        .background(color.opacity(0.10), in: RoundedRectangle(cornerRadius: 12))
//        .overlay(RoundedRectangle(cornerRadius: 12).stroke(color.opacity(0.25), lineWidth: 1))
//    }
//
//    private func itemRow(_ item: InventoryItem) -> some View {
//        VStack(alignment: .leading, spacing: 10) {
//            HStack {
//                VStack(alignment: .leading, spacing: 2) {
//                    Text(item.name).font(.subheadline.weight(.semibold)).foregroundColor(AppTheme.textPrimary)
//                    Text(item.sku).font(.caption.monospaced()).foregroundColor(AppTheme.textSecondary)
//                }
//                Spacer()
//                if item.isLowStock {
//                    ThemedChip(text: "LOW", color: AppTheme.danger)
//                }
//            }
//            HStack(spacing: 16) {
//                Label("\(item.quantity) \(item.unit)", systemImage: "number")
//                    .font(.caption)
//                    .foregroundColor(item.isLowStock ? AppTheme.danger : AppTheme.textSecondary)
//                Label(item.category, systemImage: "tag")
//                    .font(.caption).foregroundColor(AppTheme.textSecondary)
//                Spacer()
//                Label(item.location, systemImage: "mappin")
//                    .font(.caption).foregroundColor(AppTheme.textTertiary)
//            }
//        }
//        .padding(14)
//        .appCard()
//    }
//}
//
//struct InventoryItemFormView: View {
//    @ObservedObject var vm: SupervisorViewModel
//    var existing: InventoryItem?
//    var onSave: () -> Void
//    @Environment(\.dismiss) private var dismiss
//
//    @State private var name = ""
//    @State private var sku = ""
//    @State private var quantity = 0
//    @State private var unit = "pcs"
//    @State private var minimumStock = 5
//    @State private var category = ""
//    @State private var location = ""
//    @State private var notes = ""
//
//    private let units = ["pcs", "kg", "liters", "meters", "sets", "rolls", "boxes"]
//
//    var body: some View {
//        NavigationStack {
//            ZStack {
//                AppBackground()
//                ScrollView {
//                    VStack(spacing: 16) {
//                        ThemedField(icon: "shippingbox.fill", placeholder: "Item name", text: $name)
//                        ThemedField(icon: "number", placeholder: "SKU / Part Number", text: $sku, autocapitalize: .characters)
//                        ThemedField(icon: "tag.fill", placeholder: "Category", text: $category)
//
//                        VStack(alignment: .leading, spacing: 12) {
//                            ThemedSectionHeader(title: "Stock", icon: "cube.box.fill")
//                            stepperRow(label: "Quantity", value: $quantity, range: 0...99999)
//                            stepperRow(label: "Min Stock", value: $minimumStock, range: 0...9999)
//                            HStack {
//                                Text("Unit").foregroundColor(AppTheme.textSecondary).font(.subheadline)
//                                Spacer()
//                                Menu {
//                                    ForEach(units, id: \.self) { u in
//                                        Button(u) { unit = u }
//                                    }
//                                } label: {
//                                    HStack {
//                                        Text(unit).foregroundColor(AppTheme.primary)
//                                        Image(systemName: "chevron.up.chevron.down").font(.caption2).foregroundColor(AppTheme.textTertiary)
//                                    }
//                                }
//                            }
//                        }
//                        .padding(14)
//                        .appCard()
//
//                        ThemedField(icon: "mappin", placeholder: "Storage location", text: $location)
//
//                        VStack(alignment: .leading, spacing: 8) {
//                            ThemedSectionHeader(title: "Notes", icon: "note.text")
//                            TextField("", text: $notes,
//                                      prompt: Text("Optional notes…").foregroundColor(AppTheme.textTertiary),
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
//                            title: existing == nil ? "Create Item" : "Update Item",
//                            isEnabled: !name.isEmpty && !sku.isEmpty && !category.isEmpty
//                        ) {
//                            save()
//                        }
//                    }
//                    .padding(16)
//                }
//            }
//            .navigationTitle(existing == nil ? "New Item" : "Edit Item")
//            .navigationBarTitleDisplayMode(.inline)
//            .navAppearance()
//            .toolbar {
//                ToolbarItem(placement: .cancellationAction) {
//                    Button("Cancel") { dismiss() }.foregroundColor(AppTheme.textSecondary)
//                }
//            }
//            .onAppear {
//                if let e = existing {
//                    name = e.name; sku = e.sku; quantity = e.quantity
//                    unit = e.unit; minimumStock = e.minimumStock
//                    category = e.category; location = e.location
//                    notes = e.notes ?? ""
//                }
//            }
//        }
//    }
//
//    private func stepperRow(label: String, value: Binding<Int>, range: ClosedRange<Int>) -> some View {
//        HStack {
//            Text(label).foregroundColor(AppTheme.textSecondary).font(.subheadline)
//            Spacer()
//            Text("\(value.wrappedValue)").foregroundColor(AppTheme.textPrimary).font(.subheadline.weight(.semibold))
//            Stepper("", value: value, in: range).labelsHidden()
//        }
//    }
//
//    private func save() {
//        Task {
//            let uid = Auth.auth().currentUser?.uid ?? ""
//            var item: InventoryItem
//            if var ex = existing {
//                ex.name = name; ex.sku = sku; ex.quantity = quantity
//                ex.unit = unit; ex.minimumStock = minimumStock
//                ex.category = category; ex.location = location
//                ex.notes = notes.isEmpty ? nil : notes
//                item = ex
//            } else {
//                item = InventoryItem(
//                    name: name, sku: sku, quantity: quantity, unit: unit,
//                    minimumStock: minimumStock, category: category,
//                    location: location, notes: notes.isEmpty ? nil : notes,
//                    createdBy: uid
//                )
//            }
//            await vm.saveInventoryItem(item)
//            onSave()
//            dismiss()
//        }
//    }
//}

import SwiftUI
import FirebaseAuth

struct InventoryManagementView: View {
    @ObservedObject var vm: SupervisorViewModel
    @State private var items:        [InventoryItem] = []
    @State private var showForm      = false
    @State private var editingItem:  InventoryItem?
    @State private var searchText    = ""
    @State private var currentPage   = 1
    private let pageSize = 5

    private var filtered: [InventoryItem] {
        searchText.isEmpty ? items
            : items.filter {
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
    private var totalPages: Int { max(1, Int(ceil(Double(filtered.count) / Double(pageSize)))) }
    private var lowStockCount: Int { items.filter { $0.isLowStock }.count }

    var body: some View {
        ZStack {
            AppBackground()
            VStack(spacing: 0) {
                VStack(spacing: 12) {
                    HStack(spacing: 12) {
                        statChip("Total", value: items.count, color: AppTheme.primary)
                        statChip(
                            "Low Stock",
                            value: lowStockCount,
                            color: lowStockCount > 0 ? AppTheme.danger : AppTheme.success
                        )
                    }
                    ThemedSearchBar(text: $searchText, placeholder: "Search items…")
                }
                .padding(.horizontal, 16).padding(.top, 12).padding(.bottom, 10)

                if paged.isEmpty && !vm.isLoading {
                    Spacer()
                    AppEmptyState(
                        icon:     "shippingbox",
                        title:    "No Inventory",
                        subtitle: "Tap + to add your first item"
                    )
                    Spacer()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(paged) { item in
                                Button {
                                    editingItem = item
                                    showForm = true
                                } label: {
                                    itemRow(item)
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel(
                                    "\(item.name), SKU \(item.sku), quantity \(item.quantity) \(item.unit), category \(item.category)\(item.isLowStock ? ", low stock warning" : "")"
                                )
                                .accessibilityHint("Double-tap to edit this item")
                                .contextMenu {
                                    Button(role: .destructive) {
                                        guard let id = item.id else { return }
                                        Task {
                                            await vm.deleteInventoryItem(id: id)
                                            items = await vm.loadInventory()
                                        }
                                    } label: { Label("Delete", systemImage: "trash") }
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
        .navigationTitle("Inventory")
        .navAppearance()
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    editingItem = nil; showForm = true
                } label: {
                    Image(systemName: "plus").foregroundColor(AppTheme.primary)
                }
                .accessibilityLabel("Add inventory item")
            }
        }
        .sheet(isPresented: $showForm) {
            InventoryItemFormView(vm: vm, existing: editingItem) {
                Task { items = await vm.loadInventory() }
            }
        }
        .task { items = await vm.loadInventory() }
        .refreshable { items = await vm.loadInventory() }
        .onChange(of: searchText) { _ in currentPage = 1 }
    }

    private func statChip(_ label: String, value: Int, color: Color) -> some View {
        HStack(spacing: 8) {
            Text("\(value)").font(.title3.bold()).foregroundColor(color)
            Text(label).font(.caption).foregroundColor(AppTheme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(color.opacity(0.10), in: RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(color.opacity(0.25), lineWidth: 1))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(label): \(value)")
    }

    private func itemRow(_ item: InventoryItem) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.name)
                        .font(.subheadline.weight(.semibold)).foregroundColor(AppTheme.textPrimary)
                    Text(item.sku)
                        .font(.caption.monospaced()).foregroundColor(AppTheme.textSecondary)
                }
                Spacer()
                if item.isLowStock {
                    ThemedChip(text: "LOW", color: AppTheme.danger)
                }
            }
            HStack(spacing: 16) {
                Label("\(item.quantity) \(item.unit)", systemImage: "number")
                    .font(.caption)
                    .foregroundColor(item.isLowStock ? AppTheme.danger : AppTheme.textSecondary)
                Label(item.category, systemImage: "tag")
                    .font(.caption).foregroundColor(AppTheme.textSecondary)
                Spacer()
                Label(item.location, systemImage: "mappin")
                    .font(.caption).foregroundColor(AppTheme.textTertiary)
            }
        }
        .padding(14)
        .appCard()
    }
}

// MARK: - Inventory Form
struct InventoryItemFormView: View {
    @ObservedObject var vm: SupervisorViewModel
    var existing: InventoryItem?
    var onSave:   () -> Void
    @Environment(\.dismiss) private var dismiss

    @State private var name         = ""
    @State private var sku          = ""
    @State private var quantity     = 0
    @State private var unit         = "pcs"
    @State private var minimumStock = 5
    @State private var category     = ""
    @State private var location     = ""
    @State private var notes        = ""

    private let units = ["pcs", "kg", "liters", "meters", "sets", "rolls", "boxes"]

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()
                ScrollView {
                    VStack(spacing: 16) {
                        ThemedField(icon: "shippingbox.fill", placeholder: "Item name", text: $name)
                            .accessibilityHint("Enter the name of this inventory item")
                        ThemedField(
                            icon: "number", placeholder: "SKU / Part Number", text: $sku,
                            autocapitalize: .characters
                        )
                        .accessibilityHint("Enter the SKU or part number code")
                        ThemedField(icon: "tag.fill", placeholder: "Category", text: $category)
                            .accessibilityHint("Enter the category for this item")

                        VStack(alignment: .leading, spacing: 12) {
                            ThemedSectionHeader(title: "Stock", icon: "cube.box.fill")
                            stepperRow(label: "Quantity",  value: $quantity,     range: 0...99999)
                            stepperRow(label: "Min Stock", value: $minimumStock, range: 0...9999)
                            HStack {
                                Text("Unit").foregroundColor(AppTheme.textSecondary).font(.subheadline)
                                Spacer()
                                Menu {
                                    ForEach(units, id: \.self) { u in Button(u) { unit = u } }
                                } label: {
                                    HStack {
                                        Text(unit).foregroundColor(AppTheme.primary)
                                        Image(systemName: "chevron.up.chevron.down")
                                            .font(.caption2).foregroundColor(AppTheme.textTertiary)
                                    }
                                }
                                .accessibilityLabel("Unit of measurement: \(unit)")
                                .accessibilityHint("Select the unit for stock quantity")
                            }
                        }
                        .padding(14).appCard()

                        ThemedField(icon: "mappin", placeholder: "Storage location", text: $location)
                            .accessibilityHint("Enter where this item is stored")

                        VStack(alignment: .leading, spacing: 8) {
                            ThemedSectionHeader(title: "Notes", icon: "note.text")
                            TextField(
                                "",
                                text:   $notes,
                                prompt: Text("Optional notes…").foregroundColor(AppTheme.textTertiary),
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
                            .accessibilityLabel("Notes")
                        }

                        ThemedPrimaryButton(
                            title:     existing == nil ? "Create Item" : "Update Item",
                            isEnabled: !name.isEmpty && !sku.isEmpty && !category.isEmpty
                        ) { save() }
                    }
                    .padding(16)
                }
            }
            .navigationTitle(existing == nil ? "New Item" : "Edit Item")
            .navigationBarTitleDisplayMode(.inline)
            .navAppearance()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }.foregroundColor(AppTheme.textSecondary)
                }
            }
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

    private func stepperRow(label: String, value: Binding<Int>, range: ClosedRange<Int>) -> some View {
        HStack {
            Text(label).foregroundColor(AppTheme.textSecondary).font(.subheadline)
            Spacer()
            Text("\(value.wrappedValue)")
                .foregroundColor(AppTheme.textPrimary).font(.subheadline.weight(.semibold))
            Stepper("", value: value, in: range).labelsHidden()
                .accessibilityLabel("\(label): \(value.wrappedValue)")
        }
    }

    private func save() {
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
                    name: name, sku: sku, quantity: quantity, unit: unit,
                    minimumStock: minimumStock, category: category, location: location,
                    notes: notes.isEmpty ? nil : notes, createdBy: uid
                )
            }
            await vm.saveInventoryItem(item)
            onSave()
            dismiss()
        }
    }
}
