//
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
//                    AppEmptyState(icon: "checklist", title: "No Checklists", subtitle: "Tap + to create one")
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
//                        .background(AppTheme.surface)
//                }
//            }
//        }
//        .navigationTitle("Checklists")
//        .navAppearance()
//        .toolbar {
//            ToolbarItem(placement: .primaryAction) {
//                Button { editingChecklist = nil; showForm = true } label: {
//                    Image(systemName: "plus").foregroundColor(AppTheme.primary)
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
//                RoundedRectangle(cornerRadius: 10).fill(AppTheme.primarySoft).frame(width: 44, height: 44)
//                Image(systemName: "checklist").foregroundColor(AppTheme.primary)
//            }
//            VStack(alignment: .leading, spacing: 3) {
//                Text(cl.name).font(.subheadline.weight(.semibold)).foregroundColor(AppTheme.textPrimary)
//                Text("\(cl.tasks.count) task\(cl.tasks.count == 1 ? "" : "s")")
//                    .font(.caption).foregroundColor(AppTheme.textSecondary)
//            }
//            Spacer()
//            Image(systemName: "chevron.right").font(.caption.weight(.semibold)).foregroundColor(AppTheme.textTertiary)
//        }
//        .padding(14)
//        .appCard()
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
//                                    Text(t).foregroundColor(AppTheme.textPrimary).font(.subheadline)
//                                    Spacer()
//                                    Button {
//                                        taskTitles.remove(at: idx)
//                                    } label: {
//                                        Image(systemName: "minus.circle.fill").foregroundColor(AppTheme.danger)
//                                    }
//                                }
//                                .padding(10)
//                                .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 8))
//                                .overlay(
//                                    RoundedRectangle(cornerRadius: 8)
//                                        .stroke(AppTheme.border, lineWidth: 0.5)
//                                )
//                            }
//
//                            HStack {
//                                TextField("", text: $newTaskText,
//                                          prompt: Text("Add a task…").foregroundColor(AppTheme.textTertiary))
//                                    .foregroundColor(AppTheme.textPrimary)
//                                    .padding(12)
//                                    .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 10))
//                                    .overlay(
//                                        RoundedRectangle(cornerRadius: 10)
//                                            .stroke(AppTheme.border, lineWidth: 1)
//                                    )
//                                Button {
//                                    let t = newTaskText.trimmingCharacters(in: .whitespaces)
//                                    guard !t.isEmpty else { return }
//                                    taskTitles.append(t)
//                                    newTaskText = ""
//                                } label: {
//                                    Image(systemName: "plus.circle.fill")
//                                        .font(.title2)
//                                        .foregroundColor(AppTheme.primary)
//                                }
//                            }
//                        }
//                        .padding(14)
//                        .appCard()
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
//            .navAppearance()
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
    @State private var showForm          = false
    @State private var editingChecklist: Checklist?
    @State private var searchText        = ""
    @State private var currentPage       = 1
    private let pageSize = 5

    private var filtered: [Checklist] {
        searchText.isEmpty ? vm.checklists
            : vm.checklists.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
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
                                .accessibilityLabel(
                                    "\(cl.name), \(cl.tasks.count) task\(cl.tasks.count == 1 ? "" : "s")"
                                )
                                .accessibilityHint("Double-tap to edit this checklist")
                                .contextMenu {
                                    Button(role: .destructive) {
                                        Task { await vm.deleteChecklist(cl) }
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                    .accessibilityLabel("Delete \(cl.name)")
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
        .navigationTitle("Checklists")
        .navAppearance()
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    editingChecklist = nil
                    showForm = true
                } label: {
                    Image(systemName: "plus").foregroundColor(AppTheme.primary)
                }
                .accessibilityLabel("Add checklist")
                .accessibilityHint("Creates a new checklist")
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
                    .accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(cl.name)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(AppTheme.textPrimary)
                Text("\(cl.tasks.count) task\(cl.tasks.count == 1 ? "" : "s")")
                    .font(.caption)
                    .foregroundColor(AppTheme.textSecondary)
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

// MARK: - Checklist Form
struct ChecklistFormView: View {
    @ObservedObject var vm: SupervisorViewModel
    var existing: Checklist?
    @Environment(\.dismiss) private var dismiss

    @State private var name        = ""
    @State private var taskTitles: [String] = []
    @State private var newTaskText = ""

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()
                ScrollView {
                    VStack(spacing: 16) {
                        ThemedField(icon: "checklist", placeholder: "Checklist name", text: $name)
                            .accessibilityHint("Enter a name for this checklist")

                        VStack(alignment: .leading, spacing: 12) {
                            ThemedSectionHeader(
                                title: "Tasks (\(taskTitles.count))",
                                icon:  "list.bullet"
                            )

                            ForEach(Array(taskTitles.enumerated()), id: \.offset) { idx, t in
                                HStack {
                                    Image(systemName: "square")
                                        .foregroundColor(AppTheme.textTertiary)
                                        .accessibilityHidden(true)
                                    Text(t)
                                        .foregroundColor(AppTheme.textPrimary)
                                        .font(.subheadline)
                                    Spacer()
                                    Button {
                                        taskTitles.remove(at: idx)
                                    } label: {
                                        Image(systemName: "minus.circle.fill")
                                            .foregroundColor(AppTheme.danger)
                                            .frame(width: AppTheme.minTouchTarget,
                                                   height: AppTheme.minTouchTarget)
                                    }
                                    .accessibilityLabel("Remove task: \(t)")
                                }
                                .padding(10)
                                .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 8))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(AppTheme.border, lineWidth: 0.5)
                                )
                                .accessibilityElement(children: .combine)
                                .accessibilityLabel("Task \(idx + 1): \(t)")
                                .accessibilityHint("Swipe or activate the remove button to delete this task")
                            }

                            HStack {
                                TextField(
                                    "",
                                    text:   $newTaskText,
                                    prompt: Text("Add a task…").foregroundColor(AppTheme.textTertiary)
                                )
                                .foregroundColor(AppTheme.textPrimary)
                                .padding(12)
                                .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 10))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10).stroke(AppTheme.border, lineWidth: 1)
                                )
                                .accessibilityLabel("New task")
                                .accessibilityHint("Type a task name and tap the plus button to add it")

                                Button {
                                    let t = newTaskText.trimmingCharacters(in: .whitespaces)
                                    guard !t.isEmpty else { return }
                                    taskTitles.append(t)
                                    newTaskText = ""
                                    UIAccessibility.post(
                                        notification: .announcement,
                                        argument: "Task added: \(t)"
                                    )
                                } label: {
                                    Image(systemName: "plus.circle.fill")
                                        .font(.title2)
                                        .foregroundColor(AppTheme.primary)
                                        .frame(width: AppTheme.minTouchTarget,
                                               height: AppTheme.minTouchTarget)
                                }
                                .accessibilityLabel("Add task")
                                .accessibilityHint("Adds the typed text as a new task")
                            }
                        }
                        .padding(14)
                        .appCard()

                        ThemedPrimaryButton(
                            title:     existing == nil ? "Create Checklist" : "Update Checklist",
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
                    Button("Cancel") { dismiss() }
                        .foregroundColor(AppTheme.textSecondary)
                }
            }
            .onAppear {
                if let c = existing {
                    name       = c.name
                    taskTitles = c.tasks.sorted { $0.order < $1.order }.map { $0.title }
                }
            }
        }
    }
}
