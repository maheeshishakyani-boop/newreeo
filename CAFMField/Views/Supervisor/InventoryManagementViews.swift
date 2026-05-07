////////
////////  InventoryManagementViews.swift
////////  CAFMField
////////
////////  Full CRUD: create, view list, edit inline, delete, search, pagination
////////  FIXED: toolbar ambiguity
////////
//////
//////import SwiftUI
//////import FirebaseAuth
//////
//////struct InventoryManagementView: View {
//////    @ObservedObject var vm: SupervisorViewModel
//////    @State private var items: [InventoryItem] = []
//////    @State private var showForm = false
//////    @State private var editingItem: InventoryItem?
//////    @State private var searchText = ""
//////    @State private var currentPage = 1
//////    private let pageSize = 10
//////
//////    private var filtered: [InventoryItem] {
//////        if searchText.isEmpty { return items }
//////        return items.filter {
//////            $0.name.localizedCaseInsensitiveContains(searchText) ||
//////            $0.sku.localizedCaseInsensitiveContains(searchText) ||
//////            $0.category.localizedCaseInsensitiveContains(searchText)
//////        }
//////    }
//////
//////    private var paged: [InventoryItem] {
//////        let s = (currentPage - 1) * pageSize
//////        let e = min(s + pageSize, filtered.count)
//////        guard s < filtered.count else { return [] }
//////        return Array(filtered[s..<e])
//////    }
//////
//////    private var totalPages: Int {
//////        max(1, Int(ceil(Double(filtered.count) / Double(pageSize))))
//////    }
//////
//////    private var lowStockCount: Int { items.filter { $0.isLowStock }.count }
//////
//////    var body: some View {
//////        VStack(spacing: 0) {
//////            // Stats
//////            HStack(spacing: 16) {
//////                statChip("Total", value: "\(items.count)", color: .blue)
//////                statChip("Low Stock", value: "\(lowStockCount)", color: lowStockCount > 0 ? .red : .green)
//////            }
//////            .padding(.horizontal, 16).padding(.vertical, 10)
//////
//////            // Search
//////            HStack(spacing: 8) {
//////                Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
//////                TextField("Search items…", text: $searchText).textInputAutocapitalization(.never)
//////                if !searchText.isEmpty {
//////                    Button { searchText = "" } label: {
//////                        Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary)
//////                    }
//////                }
//////            }
//////            .padding(10)
//////            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 10))
//////            .padding(.horizontal, 16).padding(.bottom, 8)
//////
//////            if paged.isEmpty && !vm.isLoading {
//////                Spacer()
//////                EmptyStateView(icon: "shippingbox", title: "No Inventory Items", subtitle: "Tap + to add your first item")
//////                Spacer()
//////            } else {
//////                List {
//////                    ForEach(paged) { item in
//////                        VStack(alignment: .leading, spacing: 8) {
//////                            HStack {
//////                                VStack(alignment: .leading, spacing: 2) {
//////                                    Text(item.name).font(.subheadline.weight(.medium))
//////                                    Text(item.sku).font(.caption.monospaced()).foregroundStyle(.secondary)
//////                                }
//////                                Spacer()
//////                                if item.isLowStock {
//////                                    Text("LOW")
//////                                        .font(.caption2.weight(.bold))
//////                                        .padding(.horizontal, 8).padding(.vertical, 3)
//////                                        .background(Color.red.opacity(0.12), in: Capsule())
//////                                        .foregroundStyle(.red)
//////                                }
//////                            }
//////                            HStack(spacing: 16) {
//////                                Label("\(item.quantity) \(item.unit)", systemImage: "number")
//////                                    .font(.caption).foregroundStyle(item.isLowStock ? .red : .secondary)
//////                                Label(item.category, systemImage: "tag")
//////                                    .font(.caption).foregroundStyle(.secondary)
//////                                Spacer()
//////                                Label(item.location, systemImage: "mappin")
//////                                    .font(.caption).foregroundStyle(.tertiary)
//////                            }
//////                        }
//////                        .padding(.vertical, 4)
//////                        .contentShape(Rectangle())
//////                        .onTapGesture {
//////                            editingItem = item
//////                            showForm = true
//////                        }
//////                        .swipeActions(edge: .trailing) {
//////                            Button(role: .destructive) {
//////                                guard let id = item.id else { return }
//////                                Task {
//////                                    await vm.deleteInventoryItem(id: id)
//////                                    await reload()
//////                                }
//////                            } label: { Label("Delete", systemImage: "trash") }
//////
//////                            Button {
//////                                editingItem = item
//////                                showForm = true
//////                            } label: { Label("Edit", systemImage: "pencil") }
//////                                .tint(.orange)
//////                        }
//////                    }
//////                }
//////                .listStyle(.insetGrouped)
//////            }
//////
//////            PaginationView(currentPage: currentPage, totalPages: totalPages) { page in
//////                currentPage = page
//////            }
//////        }
//////        .navigationTitle("Inventory")
//////        .toolbar(content: {
//////            ToolbarItem(placement: .primaryAction) {
//////                Button {
//////                    editingItem = nil
//////                    showForm = true
//////                } label: { Image(systemName: "plus") }
//////            }
//////        })
//////        .sheet(isPresented: $showForm) {
//////            InventoryItemFormView(vm: vm, existing: editingItem) {
//////                Task { await reload() }
//////            }
//////        }
//////        .task { await reload() }
//////        .refreshable { await reload() }
//////        .loadingOverlay(vm.isLoading)
//////        .onChange(of: searchText) { _ in currentPage = 1 }
//////        .alert("Success", isPresented: $vm.showSuccess) { Button("OK") {} } message: { Text(vm.successMessage ?? "") }
//////        .alert("Error", isPresented: $vm.showError) { Button("OK") {} } message: { Text(vm.errorMessage ?? "") }
//////    }
//////
//////    private func statChip(_ label: String, value: String, color: Color) -> some View {
//////        HStack(spacing: 6) {
//////            Text(value).font(.subheadline.weight(.bold)).foregroundStyle(color)
//////            Text(label).font(.caption).foregroundStyle(.secondary)
//////        }
//////        .padding(.horizontal, 12).padding(.vertical, 6)
//////        .background(color.opacity(0.08), in: Capsule())
//////    }
//////
//////    private func reload() async {
//////        items = await vm.loadInventory()
//////        currentPage = 1
//////    }
//////}
//////
//////struct InventoryItemFormView: View {
//////    @ObservedObject var vm: SupervisorViewModel
//////    var existing: InventoryItem?
//////    var onSave: () -> Void
//////    @Environment(\.dismiss) private var dismiss
//////
//////    @State private var name = ""
//////    @State private var sku = ""
//////    @State private var quantity = 0
//////    @State private var unit = "pcs"
//////    @State private var minimumStock = 5
//////    @State private var category = ""
//////    @State private var location = ""
//////    @State private var notes = ""
//////
//////    private let units = ["pcs", "kg", "liters", "meters", "sets", "rolls", "boxes"]
//////
//////    var body: some View {
//////        NavigationStack {
//////            Form {
//////                Section("Item Details") {
//////                    TextField("Item Name", text: $name)
//////                    TextField("SKU / Part Number", text: $sku)
//////                        .textInputAutocapitalization(.characters)
//////                    TextField("Category", text: $category)
//////                }
//////                Section("Quantity") {
//////                    Stepper("Quantity: \(quantity)", value: $quantity, in: 0...99999)
//////                    Picker("Unit", selection: $unit) {
//////                        ForEach(units, id: \.self) { Text($0) }
//////                    }
//////                    Stepper("Min Stock Level: \(minimumStock)", value: $minimumStock, in: 0...9999)
//////                }
//////                Section("Storage") {
//////                    TextField("Storage Location", text: $location)
//////                    TextField("Notes (optional)", text: $notes, axis: .vertical)
//////                        .lineLimit(2...4)
//////                }
//////            }
//////            .navigationTitle(existing == nil ? "New Item" : "Edit Item")
//////            .navigationBarTitleDisplayMode(.inline)
//////            .toolbar(content: {
//////                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
//////                ToolbarItem(placement: .confirmationAction) {
//////                    Button("Save") {
//////                        Task {
//////                            let uid = Auth.auth().currentUser?.uid ?? ""
//////                            var item: InventoryItem
//////                            if var ex = existing {
//////                                ex.name = name; ex.sku = sku; ex.quantity = quantity
//////                                ex.unit = unit; ex.minimumStock = minimumStock
//////                                ex.category = category; ex.location = location
//////                                ex.notes = notes.isEmpty ? nil : notes
//////                                item = ex
//////                            } else {
//////                                item = InventoryItem(
//////                                    name: name, sku: sku, quantity: quantity,
//////                                    unit: unit, minimumStock: minimumStock,
//////                                    category: category, location: location,
//////                                    notes: notes.isEmpty ? nil : notes,
//////                                    createdBy: uid
//////                                )
//////                            }
//////                            await vm.saveInventoryItem(item)
//////                            onSave()
//////                            dismiss()
//////                        }
//////                    }
//////                    .disabled(name.isEmpty || sku.isEmpty || category.isEmpty)
//////                }
//////            })
//////            .onAppear {
//////                if let e = existing {
//////                    name = e.name; sku = e.sku; quantity = e.quantity
//////                    unit = e.unit; minimumStock = e.minimumStock
//////                    category = e.category; location = e.location
//////                    notes = e.notes ?? ""
//////                }
//////            }
//////        }
//////    }
//////}
////
////import SwiftUI
////import FirebaseAuth
////
////struct InventoryManagementView: View {
////    @ObservedObject var vm: SupervisorViewModel
////    @State private var items: [InventoryItem] = []
////    @State private var showForm = false
////    @State private var editingItem: InventoryItem?
////    @State private var searchText = ""
////    @State private var currentPage = 1
////    private let pageSize = 5
////
////    private var filtered: [InventoryItem] {
////        if searchText.isEmpty { return items }
////        return items.filter {
////            $0.name.localizedCaseInsensitiveContains(searchText) ||
////            $0.sku.localizedCaseInsensitiveContains(searchText) ||
////            $0.category.localizedCaseInsensitiveContains(searchText)
////        }
////    }
////    private var paged: [InventoryItem] {
////        let s = (currentPage - 1) * pageSize
////        let e = min(s + pageSize, filtered.count)
////        guard s < filtered.count else { return [] }
////        return Array(filtered[s..<e])
////    }
////    private var totalPages: Int { max(1, Int(ceil(Double(filtered.count) / Double(pageSize)))) }
////    private var lowStockCount: Int { items.filter { $0.isLowStock }.count }
////
////    var body: some View {
////        ZStack {
////            AppBackground()
////            VStack(spacing: 0) {
////                VStack(spacing: 12) {
////                    HStack(spacing: 12) {
////                        statChip("Total", value: items.count, color: AppTheme.accent)
////                        statChip("Low Stock", value: lowStockCount,
////                                 color: lowStockCount > 0 ? AppTheme.danger : AppTheme.success)
////                    }
////                    ThemedSearchBar(text: $searchText, placeholder: "Search items…")
////                }
////                .padding(.horizontal, 16).padding(.top, 12).padding(.bottom, 10)
////
////                if paged.isEmpty && !vm.isLoading {
////                    Spacer()
////                    DarkEmptyState(icon: "shippingbox",
////                                   title: "No Inventory",
////                                   subtitle: "Tap + to add your first item")
////                    Spacer()
////                } else {
////                    ScrollView {
////                        LazyVStack(spacing: 12) {
////                            ForEach(paged) { item in
////                                Button {
////                                    editingItem = item
////                                    showForm = true
////                                } label: {
////                                    itemRow(item)
////                                }
////                                .buttonStyle(.plain)
////                                .contextMenu {
////                                    Button(role: .destructive) {
////                                        guard let id = item.id else { return }
////                                        Task {
////                                            await vm.deleteInventoryItem(id: id)
////                                            items = await vm.loadInventory()
////                                        }
////                                    } label: { Label("Delete", systemImage: "trash") }
////                                }
////                            }
////                        }
////                        .padding(16)
////                    }
////                    PaginationView(currentPage: currentPage, totalPages: totalPages) { p in currentPage = p }
////                        .background(AppTheme.bgTop)
////                }
////            }
////        }
////        .navigationTitle("Inventory")
////        .preferredColorScheme(.dark)
////        .toolbarBackground(AppTheme.bgTop, for: .navigationBar)
////        .toolbarBackground(.visible, for: .navigationBar)
////        .toolbarColorScheme(.dark, for: .navigationBar)
////        .toolbar {
////            ToolbarItem(placement: .primaryAction) {
////                Button { editingItem = nil; showForm = true } label: {
////                    Image(systemName: "plus").foregroundColor(AppTheme.accent)
////                }
////            }
////        }
////        .sheet(isPresented: $showForm) {
////            InventoryItemFormView(vm: vm, existing: editingItem) {
////                Task { items = await vm.loadInventory() }
////            }
////        }
////        .task { items = await vm.loadInventory() }
////        .refreshable { items = await vm.loadInventory() }
////        .onChange(of: searchText) { _ in currentPage = 1 }
////    }
////
////    private func statChip(_ label: String, value: Int, color: Color) -> some View {
////        HStack(spacing: 8) {
////            Text("\(value)").font(.title3.bold()).foregroundColor(color)
////            Text(label).font(.caption).foregroundColor(AppTheme.textSecondary)
////        }
////        .frame(maxWidth: .infinity)
////        .padding(.vertical, 12)
////        .background(color.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
////        .overlay(RoundedRectangle(cornerRadius: 12).stroke(color.opacity(0.3), lineWidth: 1))
////    }
////
////    private func itemRow(_ item: InventoryItem) -> some View {
////        VStack(alignment: .leading, spacing: 10) {
////            HStack {
////                VStack(alignment: .leading, spacing: 2) {
////                    Text(item.name).font(.subheadline.weight(.semibold)).foregroundColor(.white)
////                    Text(item.sku).font(.caption.monospaced()).foregroundColor(AppTheme.textSecondary)
////                }
////                Spacer()
////                if item.isLowStock {
////                    ThemedChip(text: "LOW", color: AppTheme.danger)
////                }
////            }
////            HStack(spacing: 16) {
////                Label("\(item.quantity) \(item.unit)", systemImage: "number")
////                    .font(.caption)
////                    .foregroundColor(item.isLowStock ? AppTheme.danger : AppTheme.textSecondary)
////                Label(item.category, systemImage: "tag")
////                    .font(.caption).foregroundColor(AppTheme.textSecondary)
////                Spacer()
////                Label(item.location, systemImage: "mappin")
////                    .font(.caption).foregroundColor(AppTheme.textTertiary)
////            }
////        }
////        .padding(14)
////        .glassCard()
////    }
////}
////
////struct InventoryItemFormView: View {
////    @ObservedObject var vm: SupervisorViewModel
////    var existing: InventoryItem?
////    var onSave: () -> Void
////    @Environment(\.dismiss) private var dismiss
////
////    @State private var name = ""
////    @State private var sku = ""
////    @State private var quantity = 0
////    @State private var unit = "pcs"
////    @State private var minimumStock = 5
////    @State private var category = ""
////    @State private var location = ""
////    @State private var notes = ""
////
////    private let units = ["pcs", "kg", "liters", "meters", "sets", "rolls", "boxes"]
////
////    var body: some View {
////        NavigationStack {
////            ZStack {
////                AppBackground()
////                ScrollView {
////                    VStack(spacing: 16) {
////                        ThemedField(icon: "shippingbox.fill", placeholder: "Item name", text: $name)
////                        ThemedField(icon: "number", placeholder: "SKU / Part Number", text: $sku, autocapitalize: .characters)
////                        ThemedField(icon: "tag.fill", placeholder: "Category", text: $category)
////
////                        VStack(alignment: .leading, spacing: 12) {
////                            ThemedSectionHeader(title: "Stock", icon: "cube.box.fill")
////                            stepperRow(label: "Quantity", value: $quantity, range: 0...99999)
////                            stepperRow(label: "Min Stock", value: $minimumStock, range: 0...9999)
////                            HStack {
////                                Text("Unit").foregroundColor(AppTheme.textSecondary).font(.subheadline)
////                                Spacer()
////                                Menu {
////                                    ForEach(units, id: \.self) { u in
////                                        Button(u) { unit = u }
////                                    }
////                                } label: {
////                                    HStack {
////                                        Text(unit).foregroundColor(AppTheme.accent)
////                                        Image(systemName: "chevron.up.chevron.down").font(.caption2)
////                                    }
////                                }
////                            }
////                        }
////                        .padding(14)
////                        .glassCard()
////
////                        ThemedField(icon: "mappin", placeholder: "Storage location", text: $location)
////
////                        VStack(alignment: .leading, spacing: 8) {
////                            ThemedSectionHeader(title: "Notes", icon: "note.text")
////                            TextField("", text: $notes, axis: .vertical,
////                                      prompt: Text("Optional notes…").foregroundColor(AppTheme.textTertiary))
////                                .foregroundColor(.white)
////                                .lineLimit(2...5)
////                                .padding(14)
////                                .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: AppTheme.fieldRadius))
////                        }
////
////                        ThemedPrimaryButton(
////                            title: existing == nil ? "Create Item" : "Update Item",
////                            isEnabled: !name.isEmpty && !sku.isEmpty && !category.isEmpty
////                        ) {
////                            save()
////                        }
////                    }
////                    .padding(16)
////                }
////            }
////            .navigationTitle(existing == nil ? "New Item" : "Edit Item")
////            .navigationBarTitleDisplayMode(.inline)
////            .preferredColorScheme(.dark)
////            .toolbarBackground(AppTheme.bgTop, for: .navigationBar)
////            .toolbarBackground(.visible, for: .navigationBar)
////            .toolbarColorScheme(.dark, for: .navigationBar)
////            .toolbar {
////                ToolbarItem(placement: .cancellationAction) {
////                    Button("Cancel") { dismiss() }.foregroundColor(AppTheme.textSecondary)
////                }
////            }
////            .onAppear {
////                if let e = existing {
////                    name = e.name; sku = e.sku; quantity = e.quantity
////                    unit = e.unit; minimumStock = e.minimumStock
////                    category = e.category; location = e.location
////                    notes = e.notes ?? ""
////                }
////            }
////        }
////    }
////
////    private func stepperRow(label: String, value: Binding<Int>, range: ClosedRange<Int>) -> some View {
////        HStack {
////            Text(label).foregroundColor(AppTheme.textSecondary).font(.subheadline)
////            Spacer()
////            Text("\(value.wrappedValue)").foregroundColor(.white).font(.subheadline.weight(.semibold))
////            Stepper("", value: value, in: range).labelsHidden().colorScheme(.dark)
////        }
////    }
////
////    private func save() {
////        Task {
////            let uid = Auth.auth().currentUser?.uid ?? ""
////            var item: InventoryItem
////            if var ex = existing {
////                ex.name = name; ex.sku = sku; ex.quantity = quantity
////                ex.unit = unit; ex.minimumStock = minimumStock
////                ex.category = category; ex.location = location
////                ex.notes = notes.isEmpty ? nil : notes
////                item = ex
////            } else {
////                item = InventoryItem(
////                    name: name, sku: sku, quantity: quantity, unit: unit,
////                    minimumStock: minimumStock, category: category,
////                    location: location, notes: notes.isEmpty ? nil : notes,
////                    createdBy: uid
////                )
////            }
////            await vm.saveInventoryItem(item)
////            onSave()
////            dismiss()
////        }
////    }
////}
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
//                        statChip("Total", value: items.count, color: AppTheme.accent)
//                        statChip("Low Stock", value: lowStockCount,
//                                 color: lowStockCount > 0 ? AppTheme.danger : AppTheme.success)
//                    }
//                    ThemedSearchBar(text: $searchText, placeholder: "Search items…")
//                }
//                .padding(.horizontal, 16).padding(.top, 12).padding(.bottom, 10)
//
//                if paged.isEmpty && !vm.isLoading {
//                    Spacer()
//                    DarkEmptyState(icon: "shippingbox",
//                                   title: "No Inventory",
//                                   subtitle: "Tap + to add your first item")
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
//                        .background(AppTheme.bgTop)
//                }
//            }
//        }
//        .navigationTitle("Inventory")
//        .preferredColorScheme(.dark)
//        .toolbarBackground(AppTheme.bgTop, for: .navigationBar)
//        .toolbarBackground(.visible, for: .navigationBar)
//        .toolbarColorScheme(.dark, for: .navigationBar)
//        .toolbar {
//            ToolbarItem(placement: .primaryAction) {
//                Button { editingItem = nil; showForm = true } label: {
//                    Image(systemName: "plus").foregroundColor(AppTheme.accent)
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
//        .background(color.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
//        .overlay(RoundedRectangle(cornerRadius: 12).stroke(color.opacity(0.3), lineWidth: 1))
//    }
//
//    private func itemRow(_ item: InventoryItem) -> some View {
//        VStack(alignment: .leading, spacing: 10) {
//            HStack {
//                VStack(alignment: .leading, spacing: 2) {
//                    Text(item.name).font(.subheadline.weight(.semibold)).foregroundColor(.white)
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
//        .glassCard()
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
//                                        Text(unit).foregroundColor(AppTheme.accent)
//                                        Image(systemName: "chevron.up.chevron.down").font(.caption2)
//                                    }
//                                }
//                            }
//                        }
//                        .padding(14)
//                        .glassCard()
//
//                        ThemedField(icon: "mappin", placeholder: "Storage location", text: $location)
//
//                        VStack(alignment: .leading, spacing: 8) {
//                            ThemedSectionHeader(title: "Notes", icon: "note.text")
//                            TextField("", text: $notes,
//                                      prompt: Text("Optional notes…").foregroundColor(AppTheme.textTertiary),
//                                      axis: .vertical)
//                                .foregroundColor(.white)
//                                .lineLimit(2...5)
//                                .padding(14)
//                                .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: AppTheme.fieldRadius))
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
//            .preferredColorScheme(.dark)
//            .toolbarBackground(AppTheme.bgTop, for: .navigationBar)
//            .toolbarBackground(.visible, for: .navigationBar)
//            .toolbarColorScheme(.dark, for: .navigationBar)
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
//            Text("\(value.wrappedValue)").foregroundColor(.white).font(.subheadline.weight(.semibold))
//            Stepper("", value: value, in: range).labelsHidden().colorScheme(.dark)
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
    @State private var items: [InventoryItem] = []
    @State private var showForm = false
    @State private var editingItem: InventoryItem?
    @State private var searchText = ""
    @State private var currentPage = 1
    private let pageSize = 5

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
    private var totalPages: Int { max(1, Int(ceil(Double(filtered.count) / Double(pageSize)))) }
    private var lowStockCount: Int { items.filter { $0.isLowStock }.count }

    var body: some View {
        ZStack {
            AppBackground()
            VStack(spacing: 0) {
                VStack(spacing: 12) {
                    HStack(spacing: 12) {
                        statChip("Total", value: items.count, color: AppTheme.primary)
                        statChip("Low Stock", value: lowStockCount,
                                 color: lowStockCount > 0 ? AppTheme.danger : AppTheme.success)
                    }
                    ThemedSearchBar(text: $searchText, placeholder: "Search items…")
                }
                .padding(.horizontal, 16).padding(.top, 12).padding(.bottom, 10)

                if paged.isEmpty && !vm.isLoading {
                    Spacer()
                    AppEmptyState(icon: "shippingbox",
                                  title: "No Inventory",
                                  subtitle: "Tap + to add your first item")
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
                    PaginationView(currentPage: currentPage, totalPages: totalPages) { p in currentPage = p }
                        .background(AppTheme.surface)
                }
            }
        }
        .navigationTitle("Inventory")
        .navAppearance()
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button { editingItem = nil; showForm = true } label: {
                    Image(systemName: "plus").foregroundColor(AppTheme.primary)
                }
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
    }

    private func itemRow(_ item: InventoryItem) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.name).font(.subheadline.weight(.semibold)).foregroundColor(AppTheme.textPrimary)
                    Text(item.sku).font(.caption.monospaced()).foregroundColor(AppTheme.textSecondary)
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
            ZStack {
                AppBackground()
                ScrollView {
                    VStack(spacing: 16) {
                        ThemedField(icon: "shippingbox.fill", placeholder: "Item name", text: $name)
                        ThemedField(icon: "number", placeholder: "SKU / Part Number", text: $sku, autocapitalize: .characters)
                        ThemedField(icon: "tag.fill", placeholder: "Category", text: $category)

                        VStack(alignment: .leading, spacing: 12) {
                            ThemedSectionHeader(title: "Stock", icon: "cube.box.fill")
                            stepperRow(label: "Quantity", value: $quantity, range: 0...99999)
                            stepperRow(label: "Min Stock", value: $minimumStock, range: 0...9999)
                            HStack {
                                Text("Unit").foregroundColor(AppTheme.textSecondary).font(.subheadline)
                                Spacer()
                                Menu {
                                    ForEach(units, id: \.self) { u in
                                        Button(u) { unit = u }
                                    }
                                } label: {
                                    HStack {
                                        Text(unit).foregroundColor(AppTheme.primary)
                                        Image(systemName: "chevron.up.chevron.down").font(.caption2).foregroundColor(AppTheme.textTertiary)
                                    }
                                }
                            }
                        }
                        .padding(14)
                        .appCard()

                        ThemedField(icon: "mappin", placeholder: "Storage location", text: $location)

                        VStack(alignment: .leading, spacing: 8) {
                            ThemedSectionHeader(title: "Notes", icon: "note.text")
                            TextField("", text: $notes,
                                      prompt: Text("Optional notes…").foregroundColor(AppTheme.textTertiary),
                                      axis: .vertical)
                                .foregroundColor(AppTheme.textPrimary)
                                .lineLimit(2...5)
                                .padding(14)
                                .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: AppTheme.fieldRadius))
                                .overlay(
                                    RoundedRectangle(cornerRadius: AppTheme.fieldRadius)
                                        .stroke(AppTheme.border, lineWidth: 1)
                                )
                        }

                        ThemedPrimaryButton(
                            title: existing == nil ? "Create Item" : "Update Item",
                            isEnabled: !name.isEmpty && !sku.isEmpty && !category.isEmpty
                        ) {
                            save()
                        }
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
            Text("\(value.wrappedValue)").foregroundColor(AppTheme.textPrimary).font(.subheadline.weight(.semibold))
            Stepper("", value: value, in: range).labelsHidden()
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
                    minimumStock: minimumStock, category: category,
                    location: location, notes: notes.isEmpty ? nil : notes,
                    createdBy: uid
                )
            }
            await vm.saveInventoryItem(item)
            onSave()
            dismiss()
        }
    }
}
