//////
//////  ChecklistManagementViews.swift
//////  CAFMField
//////
//////  Location: Views/Supervisor/ChecklistManagementViews.swift
//////
//////  Matches existing SupervisorViewModel methods exactly:
//////    - vm.checklists: [Checklist]          (@Published)
//////    - vm.loadChecklists()
//////    - vm.saveChecklist(name:taskTitles:)
//////    - vm.deleteChecklist(_ cl: Checklist)
//////
//////  Matches existing Checklist model:
//////    - Checklist.name: String
//////    - Checklist.tasks: [ChecklistTask]
//////    - ChecklistTask.id, .title, .order
//////
////
////import SwiftUI
////
////// ═══════════════════════════════════════════════════════════════
////// MARK: - Checklist List View
////// ═══════════════════════════════════════════════════════════════
////
////struct ChecklistListView: View {
////    @ObservedObject var vm: SupervisorViewModel
////    @State private var showForm = false
////    @State private var editingChecklist: Checklist?
////    @State private var searchText = ""
////    @State private var currentPage = 1
////    private let pageSize = 10
////
////    private var filtered: [Checklist] {
////        if searchText.isEmpty { return vm.checklists }
////        return vm.checklists.filter {
////            $0.name.localizedCaseInsensitiveContains(searchText)
////        }
////    }
////
////    private var paged: [Checklist] {
////        let s = (currentPage - 1) * pageSize
////        let e = min(s + pageSize, filtered.count)
////        guard s < filtered.count else { return [] }
////        return Array(filtered[s..<e])
////    }
////
////    private var totalPages: Int {
////        max(1, Int(ceil(Double(filtered.count) / Double(pageSize))))
////    }
////
////    var body: some View {
////        VStack(spacing: 0) {
////
////            // Search bar
////            HStack(spacing: 8) {
////                Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
////                TextField("Search checklists…", text: $searchText)
////                    .textInputAutocapitalization(.never)
////                if !searchText.isEmpty {
////                    Button { searchText = "" } label: {
////                        Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary)
////                    }
////                }
////            }
////            .padding(10)
////            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 10))
////            .padding(.horizontal, 16)
////            .padding(.vertical, 8)
////
////            // Count label
////            HStack {
////                Text("\(filtered.count) checklist\(filtered.count == 1 ? "" : "s")")
////                    .font(.caption).foregroundStyle(.secondary)
////                Spacer()
////            }
////            .padding(.horizontal, 16)
////            .padding(.bottom, 4)
////
////            // Empty state
////            if vm.checklists.isEmpty && !vm.isLoading {
////                Spacer()
////                EmptyStateView(
////                    icon: "checklist",
////                    title: "No Checklists",
////                    subtitle: "Tap + to create your first checklist"
////                )
////                Spacer()
////            } else {
////                List {
////                    ForEach(paged) { checklist in
////                        ChecklistRowView(checklist: checklist)
////                            .contentShape(Rectangle())
////                            .onTapGesture {
////                                editingChecklist = checklist
////                                showForm = true
////                            }
////                            .swipeActions(edge: .trailing) {
////                                Button(role: .destructive) {
////                                    Task { await vm.deleteChecklist(checklist) }
////                                } label: {
////                                    Label("Delete", systemImage: "trash")
////                                }
////
////                                Button {
////                                    editingChecklist = checklist
////                                    showForm = true
////                                } label: {
////                                    Label("Edit", systemImage: "pencil")
////                                }
////                                .tint(.orange)
////                            }
////                    }
////                }
////                .listStyle(.insetGrouped)
////            }
////
////            PaginationView(currentPage: currentPage, totalPages: totalPages) { page in
////                currentPage = page
////            }
////        }
////        .navigationTitle("Checklists")
////        .toolbar {
////            ToolbarItem(placement: .primaryAction) {
////                Button {
////                    editingChecklist = nil
////                    showForm = true
////                } label: {
////                    Image(systemName: "plus")
////                }
////            }
////        }
////        .sheet(isPresented: $showForm) {
////            ChecklistFormView(vm: vm, existing: editingChecklist)
////        }
////        .task {
////            await vm.loadChecklists()
////        }
////        .refreshable {
////            await vm.loadChecklists()
////        }
////        .loadingOverlay(vm.isLoading)
////        .onChange(of: searchText) { _ in currentPage = 1 }
////        .alert("Success", isPresented: $vm.showSuccess) {
////            Button("OK") {}
////        } message: {
////            Text(vm.successMessage ?? "")
////        }
////        .alert("Error", isPresented: $vm.showError) {
////            Button("OK") {}
////        } message: {
////            Text(vm.errorMessage ?? "")
////        }
////    }
////}
////
////// ═══════════════════════════════════════════════════════════════
////// MARK: - Checklist Row
////// ═══════════════════════════════════════════════════════════════
////
////private struct ChecklistRowView: View {
////    let checklist: Checklist
////
////    var body: some View {
////        HStack(spacing: 14) {
////            ZStack {
////                RoundedRectangle(cornerRadius: 10)
////                    .fill(Color.green.opacity(0.1))
////                    .frame(width: 40, height: 40)
////                Image(systemName: "checklist")
////                    .font(.body.weight(.semibold))
////                    .foregroundStyle(.green)
////            }
////
////            VStack(alignment: .leading, spacing: 3) {
////                Text(checklist.name)
////                    .font(.subheadline.weight(.medium))
////
////                HStack(spacing: 6) {
////                    Image(systemName: "square.and.pencil").font(.caption2)
////                    Text("\(checklist.tasks.count) task\(checklist.tasks.count == 1 ? "" : "s")")
////                        .font(.caption)
////                }
////                .foregroundStyle(.secondary)
////            }
////
////            Spacer()
////
////            Image(systemName: "chevron.right")
////                .font(.caption.weight(.semibold))
////                .foregroundStyle(.tertiary)
////        }
////        .padding(.vertical, 4)
////    }
////}
////
////// ═══════════════════════════════════════════════════════════════
////// MARK: - Checklist Form (Create + Edit)
////// ═══════════════════════════════════════════════════════════════
////
////struct ChecklistFormView: View {
////    @ObservedObject var vm: SupervisorViewModel
////    var existing: Checklist?
////    @Environment(\.dismiss) private var dismiss
////
////    @State private var name = ""
////    @State private var taskTitles: [String] = []
////    @State private var newTaskText = ""
////    @State private var editingIndex: Int? = nil
////    @State private var editingText = ""
////    @State private var isSaving = false
////
////    var isEdit: Bool { existing != nil }
////
////    var canSave: Bool {
////        !name.trimmingCharacters(in: .whitespaces).isEmpty && !taskTitles.isEmpty
////    }
////
////    var body: some View {
////        NavigationStack {
////            Form {
////
////                // MARK: Name section
////                Section("Checklist Name") {
////                    TextField("e.g. HVAC Maintenance, Safety Inspection…", text: $name)
////                }
////
////                // MARK: Tasks section
////                Section {
////                    // Existing task rows
////                    ForEach(Array(taskTitles.enumerated()), id: \.offset) { index, taskTitle in
////                        if editingIndex == index {
////                            HStack(spacing: 10) {
////                                Image(systemName: "square").foregroundStyle(.tertiary)
////                                TextField("Task text…", text: $editingText)
////                                    .onSubmit { commitEdit(at: index) }
////                                Button("Done") { commitEdit(at: index) }
////                                    .font(.caption.weight(.semibold))
////                                    .foregroundStyle(.blue)
////                            }
////                        } else {
////                            HStack(spacing: 10) {
////                                Image(systemName: "square").foregroundStyle(.tertiary)
////                                Text(taskTitle).font(.subheadline)
////                                Spacer()
////                                Button {
////                                    editingIndex = index
////                                    editingText = taskTitle
////                                } label: {
////                                    Image(systemName: "pencil")
////                                        .font(.caption)
////                                        .foregroundStyle(.orange)
////                                }
////                                .buttonStyle(.plain)
////                            }
////                        }
////                    }
////                    .onDelete { indexSet in
////                        taskTitles.remove(atOffsets: indexSet)
////                    }
////                    .onMove { from, to in
////                        taskTitles.move(fromOffsets: from, toOffset: to)
////                    }
////
////                    // Add new task row
////                    HStack(spacing: 10) {
////                        Image(systemName: "plus.circle.fill").foregroundStyle(.green)
////                        TextField("Add a task…", text: $newTaskText)
////                            .onSubmit { addTask() }
////                        if !newTaskText.trimmingCharacters(in: .whitespaces).isEmpty {
////                            Button("Add") { addTask() }
////                                .font(.caption.weight(.semibold))
////                                .foregroundStyle(.green)
////                        }
////                    }
////
////                } header: {
////                    HStack {
////                        Text("Tasks (\(taskTitles.count))")
////                        Spacer()
////                        EditButton().font(.caption)
////                    }
////                } footer: {
////                    if taskTitles.isEmpty {
////                        Text("Add at least one task to save the checklist.")
////                            .font(.caption).foregroundStyle(.orange)
////                    } else {
////                        Text("Drag to reorder  •  Swipe left to delete  •  Tap pencil to edit")
////                            .font(.caption).foregroundStyle(.secondary)
////                    }
////                }
////            }
////            .navigationTitle(isEdit ? "Edit Checklist" : "New Checklist")
////            .navigationBarTitleDisplayMode(.inline)
////            .toolbar {
////                ToolbarItem(placement: .cancellationAction) {
////                    Button("Cancel") { dismiss() }
////                }
////                ToolbarItem(placement: .confirmationAction) {
////                    if isSaving {
////                        ProgressView().scaleEffect(0.8)
////                    } else {
////                        Button("Save") {
////                            Task { await save() }
////                        }
////                        .disabled(!canSave)
////                    }
////                }
////            }
////            .onAppear {
////                if let c = existing {
////                    name = c.name
////                    taskTitles = c.tasks
////                        .sorted { $0.order < $1.order }
////                        .map { $0.title }
////                }
////            }
////        }
////    }
////
////    // MARK: - Helpers
////
////    private func addTask() {
////        let text = newTaskText.trimmingCharacters(in: .whitespaces)
////        guard !text.isEmpty else { return }
////        withAnimation { taskTitles.append(text) }
////        newTaskText = ""
////    }
////
////    private func commitEdit(at index: Int) {
////        let text = editingText.trimmingCharacters(in: .whitespaces)
////        if !text.isEmpty { taskTitles[index] = text }
////        editingIndex = nil
////        editingText = ""
////    }
////
////    private func save() async {
////        isSaving = true
////        // For edit: delete old doc first since vm.saveChecklist always creates new
////        if let old = existing {
////            await vm.deleteChecklist(old)
////        }
////        await vm.saveChecklist(name: name, taskTitles: taskTitles)
////        isSaving = false
////        dismiss()
////    }
////}
//
//
//import SwiftUI
//
//struct ChecklistListView: View {
//    @ObservedObject var vm: SupervisorViewModel
//    @State private var showForm = false
//    @State private var editingChecklist: Checklist?
//    @State private var searchText = ""
//    @State private var currentPage = 1
//    private let pageSize = 5
//
//    private var filtered: [Checklist] {
//        if searchText.isEmpty { return vm.checklists }
//        return vm.checklists.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
//    }
//    private var paged: [Checklist] {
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
//                ThemedSearchBar(text: $searchText, placeholder: "Search checklists…")
//                    .padding(.horizontal, 16).padding(.top, 12).padding(.bottom, 10)
//
//                if filtered.isEmpty && !vm.isLoading {
//                    Spacer()
//                    DarkEmptyState(icon: "checklist", title: "No Checklists", subtitle: "Tap + to create one")
//                    Spacer()
//                } else {
//                    ScrollView {
//                        LazyVStack(spacing: 12) {
//                            ForEach(paged) { cl in
//                                Button {
//                                    editingChecklist = cl
//                                    showForm = true
//                                } label: {
//                                    checklistRow(cl)
//                                }
//                                .buttonStyle(.plain)
//                                .contextMenu {
//                                    Button(role: .destructive) {
//                                        Task { await vm.deleteChecklist(cl) }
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
//        .navigationTitle("Checklists")
//        .preferredColorScheme(.dark)
//        .toolbarBackground(AppTheme.bgTop, for: .navigationBar)
//        .toolbarBackground(.visible, for: .navigationBar)
//        .toolbarColorScheme(.dark, for: .navigationBar)
//        .toolbar {
//            ToolbarItem(placement: .primaryAction) {
//                Button { editingChecklist = nil; showForm = true } label: {
//                    Image(systemName: "plus").foregroundColor(AppTheme.accent)
//                }
//            }
//        }
//        .sheet(isPresented: $showForm) {
//            ChecklistFormView(vm: vm, existing: editingChecklist)
//        }
//        .task { await vm.loadChecklists() }
//        .refreshable { await vm.loadChecklists() }
//        .onChange(of: searchText) { _ in currentPage = 1 }
//        .loadingOverlay(vm.isLoading)
//    }
//
//    private func checklistRow(_ cl: Checklist) -> some View {
//        HStack(spacing: 14) {
//            ZStack {
//                RoundedRectangle(cornerRadius: 10).fill(AppTheme.accentMuted).frame(width: 44, height: 44)
//                Image(systemName: "checklist").foregroundColor(AppTheme.accent)
//            }
//            VStack(alignment: .leading, spacing: 3) {
//                Text(cl.name).font(.subheadline.weight(.semibold)).foregroundColor(.white)
//                Text("\(cl.tasks.count) task\(cl.tasks.count == 1 ? "" : "s")")
//                    .font(.caption).foregroundColor(AppTheme.textSecondary)
//            }
//            Spacer()
//            Image(systemName: "chevron.right").font(.caption.weight(.semibold)).foregroundColor(AppTheme.textTertiary)
//        }
//        .padding(14)
//        .glassCard()
//    }
//}
//
//struct ChecklistFormView: View {
//    @ObservedObject var vm: SupervisorViewModel
//    var existing: Checklist?
//    @Environment(\.dismiss) private var dismiss
//
//    @State private var name = ""
//    @State private var taskTitles: [String] = []
//    @State private var newTaskText = ""
//
//    var body: some View {
//        NavigationStack {
//            ZStack {
//                AppBackground()
//                ScrollView {
//                    VStack(spacing: 16) {
//                        ThemedField(icon: "checklist", placeholder: "Checklist name", text: $name)
//
//                        VStack(alignment: .leading, spacing: 12) {
//                            ThemedSectionHeader(title: "Tasks (\(taskTitles.count))", icon: "list.bullet")
//
//                            ForEach(Array(taskTitles.enumerated()), id: \.offset) { idx, t in
//                                HStack {
//                                    Image(systemName: "square").foregroundColor(AppTheme.textTertiary)
//                                    Text(t).foregroundColor(.white).font(.subheadline)
//                                    Spacer()
//                                    Button {
//                                        taskTitles.remove(at: idx)
//                                    } label: {
//                                        Image(systemName: "minus.circle.fill").foregroundColor(AppTheme.danger)
//                                    }
//                                }
//                                .padding(10)
//                                .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 8))
//                            }
//
//                            HStack {
//                                TextField("", text: $newTaskText,
//                                          prompt: Text("Add a task…").foregroundColor(AppTheme.textTertiary))
//                                    .foregroundColor(.white)
//                                    .padding(12)
//                                    .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 10))
//                                Button {
//                                    let t = newTaskText.trimmingCharacters(in: .whitespaces)
//                                    guard !t.isEmpty else { return }
//                                    taskTitles.append(t)
//                                    newTaskText = ""
//                                } label: {
//                                    Image(systemName: "plus.circle.fill")
//                                        .font(.title2)
//                                        .foregroundColor(AppTheme.accent)
//                                }
//                            }
//                        }
//                        .padding(14)
//                        .glassCard()
//
//                        ThemedPrimaryButton(
//                            title: existing == nil ? "Create Checklist" : "Update Checklist",
//                            isEnabled: !name.isEmpty && !taskTitles.isEmpty
//                        ) {
//                            Task {
//                                if let old = existing { await vm.deleteChecklist(old) }
//                                await vm.saveChecklist(name: name, taskTitles: taskTitles)
//                                dismiss()
//                            }
//                        }
//                    }
//                    .padding(16)
//                }
//            }
//            .navigationTitle(existing == nil ? "New Checklist" : "Edit Checklist")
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
//                if let c = existing {
//                    name = c.name
//                    taskTitles = c.tasks.sorted { $0.order < $1.order }.map { $0.title }
//                }
//            }
//        }
//    }
//}


import SwiftUI

struct ChecklistListView: View {
    @ObservedObject var vm: SupervisorViewModel
    @State private var showForm = false
    @State private var editingChecklist: Checklist?
    @State private var searchText = ""
    @State private var currentPage = 1
    private let pageSize = 5

    private var filtered: [Checklist] {
        if searchText.isEmpty { return vm.checklists }
        return vm.checklists.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }
    private var paged: [Checklist] {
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
                ThemedSearchBar(text: $searchText, placeholder: "Search checklists…")
                    .padding(.horizontal, 16).padding(.top, 12).padding(.bottom, 10)

                if filtered.isEmpty && !vm.isLoading {
                    Spacer()
                    AppEmptyState(icon: "checklist", title: "No Checklists", subtitle: "Tap + to create one")
                    Spacer()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(paged) { cl in
                                Button {
                                    editingChecklist = cl
                                    showForm = true
                                } label: {
                                    checklistRow(cl)
                                }
                                .buttonStyle(.plain)
                                .contextMenu {
                                    Button(role: .destructive) {
                                        Task { await vm.deleteChecklist(cl) }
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
        .navigationTitle("Checklists")
        .navAppearance()
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button { editingChecklist = nil; showForm = true } label: {
                    Image(systemName: "plus").foregroundColor(AppTheme.primary)
                }
            }
        }
        .sheet(isPresented: $showForm) {
            ChecklistFormView(vm: vm, existing: editingChecklist)
        }
        .task { await vm.loadChecklists() }
        .refreshable { await vm.loadChecklists() }
        .onChange(of: searchText) { _ in currentPage = 1 }
        .loadingOverlay(vm.isLoading)
    }

    private func checklistRow(_ cl: Checklist) -> some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 10).fill(AppTheme.primarySoft).frame(width: 44, height: 44)
                Image(systemName: "checklist").foregroundColor(AppTheme.primary)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(cl.name).font(.subheadline.weight(.semibold)).foregroundColor(AppTheme.textPrimary)
                Text("\(cl.tasks.count) task\(cl.tasks.count == 1 ? "" : "s")")
                    .font(.caption).foregroundColor(AppTheme.textSecondary)
            }
            Spacer()
            Image(systemName: "chevron.right").font(.caption.weight(.semibold)).foregroundColor(AppTheme.textTertiary)
        }
        .padding(14)
        .appCard()
    }
}

struct ChecklistFormView: View {
    @ObservedObject var vm: SupervisorViewModel
    var existing: Checklist?
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var taskTitles: [String] = []
    @State private var newTaskText = ""

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()
                ScrollView {
                    VStack(spacing: 16) {
                        ThemedField(icon: "checklist", placeholder: "Checklist name", text: $name)

                        VStack(alignment: .leading, spacing: 12) {
                            ThemedSectionHeader(title: "Tasks (\(taskTitles.count))", icon: "list.bullet")

                            ForEach(Array(taskTitles.enumerated()), id: \.offset) { idx, t in
                                HStack {
                                    Image(systemName: "square").foregroundColor(AppTheme.textTertiary)
                                    Text(t).foregroundColor(AppTheme.textPrimary).font(.subheadline)
                                    Spacer()
                                    Button {
                                        taskTitles.remove(at: idx)
                                    } label: {
                                        Image(systemName: "minus.circle.fill").foregroundColor(AppTheme.danger)
                                    }
                                }
                                .padding(10)
                                .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 8))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(AppTheme.border, lineWidth: 0.5)
                                )
                            }

                            HStack {
                                TextField("", text: $newTaskText,
                                          prompt: Text("Add a task…").foregroundColor(AppTheme.textTertiary))
                                    .foregroundColor(AppTheme.textPrimary)
                                    .padding(12)
                                    .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 10))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 10)
                                            .stroke(AppTheme.border, lineWidth: 1)
                                    )
                                Button {
                                    let t = newTaskText.trimmingCharacters(in: .whitespaces)
                                    guard !t.isEmpty else { return }
                                    taskTitles.append(t)
                                    newTaskText = ""
                                } label: {
                                    Image(systemName: "plus.circle.fill")
                                        .font(.title2)
                                        .foregroundColor(AppTheme.primary)
                                }
                            }
                        }
                        .padding(14)
                        .appCard()

                        ThemedPrimaryButton(
                            title: existing == nil ? "Create Checklist" : "Update Checklist",
                            isEnabled: !name.isEmpty && !taskTitles.isEmpty
                        ) {
                            Task {
                                if let old = existing { await vm.deleteChecklist(old) }
                                await vm.saveChecklist(name: name, taskTitles: taskTitles)
                                dismiss()
                            }
                        }
                    }
                    .padding(16)
                }
            }
            .navigationTitle(existing == nil ? "New Checklist" : "Edit Checklist")
            .navigationBarTitleDisplayMode(.inline)
            .navAppearance()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }.foregroundColor(AppTheme.textSecondary)
                }
            }
            .onAppear {
                if let c = existing {
                    name = c.name
                    taskTitles = c.tasks.sorted { $0.order < $1.order }.map { $0.title }
                }
            }
        }
    }
}
