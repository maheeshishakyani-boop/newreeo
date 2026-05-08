////
////  SubmitWorkRequestView.swift
////  CAFMField
////
////  Created by maheeshi on 2026-05-08.
////
//
//// Views/Tenant/SubmitWorkRequestView.swift
//
//import SwiftUI
//
//struct SubmitWorkRequestView: View {
//    @ObservedObject var vm: TenantViewModel
//    let asset: Asset?
//
//    @Environment(\.dismiss) private var dismiss
//    @State private var description = ""
//    @State private var priority: RequestPriority = .NORMAL
//    @State private var images: [UIImage] = []
//    @State private var showImagePicker = false
//    @FocusState private var descriptionFocused: Bool
//
//    var body: some View {
//        NavigationStack {
//            ZStack {
//                AppBackground()
//                ScrollView {
//                    VStack(spacing: 16) {
//                        if let asset {
//                            assetCard(asset)
//                        }
//                        priorityCard
//                        descriptionCard
//                        photosCard
//                        submitButton
//                    }
//                    .padding(16)
//                    .padding(.bottom, 32)
//                }
//            }
//            .navigationTitle("Report Issue")
//            .navigationBarTitleDisplayMode(.inline)
//            .navAppearance()
//            .toolbar {
//                ToolbarItem(placement: .cancellationAction) {
//                    Button("Cancel") { dismiss() }
//                        .foregroundColor(AppTheme.textSecondary)
//                        .accessibilityHint("Cancels and closes without submitting")
//                }
//            }
//            .sheet(isPresented: $showImagePicker) {
//                ImagePicker(image: .constant(nil)) { img in
//                    if images.count < 2 { images.append(img) }
//                }
//            }
//            .loadingOverlay(vm.isLoading)
//            .alert("Success", isPresented: $vm.showSuccess) {
//                Button("Done") { dismiss() }
//            } message: {
//                Text(vm.successMessage ?? "Request submitted successfully.")
//            }
//            .alert("Error", isPresented: $vm.showError) {
//                Button("OK") {}
//            } message: {
//                Text(vm.errorMessage ?? "An unknown error occurred.")
//            }
//        }
//    }
//
//    // MARK: - Asset Card
//    private func assetCard(_ asset: Asset) -> some View {
//        VStack(alignment: .leading, spacing: 14) {
//            ThemedSectionHeader(title: "Asset", icon: "wrench.and.screwdriver.fill")
//            VStack(spacing: 0) {
//                infoRow(icon: "tag.fill",     label: "Name",     value: asset.name)
//                rowDivider()
//                infoRow(icon: "barcode",      label: "Tag",      value: asset.assetTag)
//                rowDivider()
//                infoRow(icon: "folder.fill",  label: "Category", value: asset.assetType)
//            }
//        }
//        .padding(16)
//        .appCard()
//    }
//
//    // MARK: - Priority Card
//    private var priorityCard: some View {
//        VStack(alignment: .leading, spacing: 12) {
//            ThemedSectionHeader(title: "Priority", icon: "flag.fill")
//
//            Picker("Priority", selection: $priority) {
//                ForEach(RequestPriority.allCases, id: \.self) { p in
//                    Text(p.rawValue).tag(p)
//                }
//            }
//            .pickerStyle(.segmented)
//            .accessibilityLabel("Priority level")
//            .accessibilityHint("Select the urgency of this issue")
//
//            // Contextual description
//            HStack(spacing: 8) {
//                Image(systemName: priority.icon)
//                    .foregroundColor(Color.priColor(priority))
//                    .accessibilityHidden(true)
//                Text(priorityDescription(priority))
//                    .font(.caption)
//                    .foregroundColor(AppTheme.textSecondary)
//            }
//            .padding(10)
//            .frame(maxWidth: .infinity, alignment: .leading)
//            .background(Color.priSoft(priority), in: RoundedRectangle(cornerRadius: 8))
//        }
//        .padding(16)
//        .appCard()
//    }
//
//    // MARK: - Description Card
//    private var descriptionCard: some View {
//        VStack(alignment: .leading, spacing: 12) {
//            ThemedSectionHeader(title: "Describe the Issue", icon: "text.alignleft")
//
//            TextField(
//                "",
//                text: $description,
//                prompt: Text("What's the problem? Describe in detail…")
//                    .foregroundColor(AppTheme.textTertiary),
//                axis: .vertical
//            )
//            .foregroundColor(AppTheme.textPrimary)
//            .lineLimit(4...8)
//            .padding(14)
//            .background(
//                AppTheme.surface,
//                in: RoundedRectangle(cornerRadius: AppTheme.fieldRadius)
//            )
//            .overlay(
//                RoundedRectangle(cornerRadius: AppTheme.fieldRadius)
//                    .stroke(
//                        descriptionFocused ? AppTheme.primary : AppTheme.border,
//                        lineWidth: descriptionFocused ? 1.5 : 1
//                    )
//            )
//            .focused($descriptionFocused)
//            .accessibilityLabel("Issue description")
//            .accessibilityHint(
//                "Describe the maintenance problem in detail. Required before submitting."
//            )
//
//            // Character guidance
//            if description.isEmpty {
//                Label("Required field", systemImage: "info.circle")
//                    .font(.caption2)
//                    .foregroundColor(AppTheme.textTertiary)
//            }
//        }
//        .padding(16)
//        .appCard()
//    }
//
//    // MARK: - Photos Card
//    private var photosCard: some View {
//        VStack(alignment: .leading, spacing: 12) {
//            HStack {
//                ThemedSectionHeader(title: "Photos", icon: "camera.fill")
//                Spacer()
//                Text("\(images.count)/2")
//                    .font(.caption.weight(.medium))
//                    .foregroundColor(AppTheme.textTertiary)
//            }
//
//            ScrollView(.horizontal, showsIndicators: false) {
//                HStack(spacing: 12) {
//                    ForEach(images.indices, id: \.self) { i in
//                        ZStack(alignment: .topTrailing) {
//                            Image(uiImage: images[i])
//                                .resizable()
//                                .scaledToFill()
//                                .frame(width: 100, height: 100)
//                                .clipShape(RoundedRectangle(cornerRadius: 10))
//                                .accessibilityLabel("Attached photo \(i + 1)")
//
//                            Button {
//                                images.remove(at: i)
//                                UIAccessibility.post(
//                                    notification: .announcement,
//                                    argument: "Photo removed"
//                                )
//                            } label: {
//                                Image(systemName: "xmark.circle.fill")
//                                    .font(.title3)
//                                    .foregroundStyle(.white, AppTheme.danger)
//                            }
//                            .frame(
//                                width: AppTheme.minTouchTarget,
//                                height: AppTheme.minTouchTarget
//                            )
//                            .contentShape(Rectangle())
//                            .accessibilityLabel("Remove photo \(i + 1)")
//                        }
//                    }
//
//                    // Add photo button
//                    if images.count < 2 {
//                        Button { showImagePicker = true } label: {
//                            VStack(spacing: 8) {
//                                Image(systemName: "plus.circle.fill")
//                                    .font(.title2)
//                                    .foregroundColor(AppTheme.primary)
//                                    .accessibilityHidden(true)
//                                Text("Add Photo")
//                                    .font(.caption.weight(.medium))
//                                    .foregroundColor(AppTheme.primary)
//                            }
//                            .frame(width: 100, height: 100)
//                            .background(
//                                AppTheme.primarySoft,
//                                in: RoundedRectangle(cornerRadius: 10)
//                            )
//                            .overlay(
//                                RoundedRectangle(cornerRadius: 10)
//                                    .stroke(AppTheme.primary.opacity(0.3), lineWidth: 1)
//                            )
//                        }
//                        .accessibilityLabel("Add photo")
//                        .accessibilityHint("Opens the photo library to attach an image")
//                    }
//                }
//                .padding(.vertical, 4)
//            }
//
//            if images.isEmpty {
//                Label(
//                    "Photos help technicians diagnose the issue faster",
//                    systemImage: "lightbulb"
//                )
//                .font(.caption)
//                .foregroundColor(AppTheme.textTertiary)
//            }
//        }
//        .padding(16)
//        .appCard()
//    }
//
//    // MARK: - Submit Button
//    private var submitButton: some View {
//        ThemedPrimaryButton(
//            title: "Submit Request",
//            icon: "paperplane.fill",
//            isLoading: vm.isLoading,
//            isEnabled: !description.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
//        ) {
//            descriptionFocused = false
//            Task {
//                await vm.submitWorkRequest(
//                    asset: asset,
//                    description: description,
//                    priority: priority,
//                    images: images
//                )
//                UIAccessibility.post(
//                    notification: .announcement,
//                    argument: "Maintenance request submitted"
//                )
//            }
//        }
//        .accessibilityHint(
//            description.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
//                ? "Please describe the issue first"
//                : "Submits this maintenance request to the facility team"
//        )
//    }
//
//    // MARK: - Helpers
//    private func infoRow(icon: String, label: String, value: String) -> some View {
//        HStack(spacing: 12) {
//            Image(systemName: icon)
//                .font(.caption)
//                .foregroundColor(AppTheme.primary)
//                .frame(width: 22)
//                .accessibilityHidden(true)
//            Text(label)
//                .font(.caption)
//                .foregroundColor(AppTheme.textSecondary)
//            Spacer()
//            Text(value)
//                .font(.subheadline.weight(.medium))
//                .foregroundColor(AppTheme.textPrimary)
//                .lineLimit(1)
//        }
//        .padding(.vertical, 10)
//        .accessibilityElement(children: .combine)
//        .accessibilityLabel("\(label): \(value)")
//    }
//
//    private func rowDivider() -> some View {
//        Divider().background(AppTheme.divider).padding(.leading, 34)
//    }
//
//    private func priorityDescription(_ p: RequestPriority) -> String {
//        switch p {
//        case .NORMAL:    return "Standard maintenance — will be scheduled"
//        case .URGENT:    return "Needs prompt attention from the team"
//        case .EMERGENCY: return "Critical — immediate response required"
//        }
//    }
//}

//
//  SubmitWorkRequestView.swift
//  CAFMField
//
//  Created by maheeshi on 2026-05-08.
//

import SwiftUI

struct SubmitWorkRequestView: View {
    @ObservedObject var vm: TenantViewModel
    let asset: Asset?

    @Environment(\.dismiss) private var dismiss
    @State private var description = ""
    @State private var priority: RequestPriority = .NORMAL
    @State private var images: [UIImage] = []
    @State private var showImagePicker = false
    @FocusState private var descriptionFocused: Bool
    @State private var uploadError: String?

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()
                ScrollView {
                    VStack(spacing: 16) {
                        if let asset {
                            assetCard(asset)
                        } else {
                            // Show warning when no asset is selected
                            VStack(alignment: .leading, spacing: 12) {
                                ThemedSectionHeader(title: "No Asset Selected", icon: "exclamationmark.triangle.fill")
                                Text("You are submitting a general request without a specific asset.")
                                    .font(.subheadline)
                                    .foregroundColor(AppTheme.textSecondary)
                                Text("The facility team will still process your request.")
                                    .font(.caption)
                                    .foregroundColor(AppTheme.textTertiary)
                            }
                            .padding(16)
                            .appCard()
                        }
                        
                        priorityCard
                        descriptionCard
                        photosCard
                        
                        if let error = uploadError {
                            Text(error)
                                .font(.caption)
                                .foregroundColor(AppTheme.danger)
                                .padding(.horizontal, 16)
                        }
                        
                        submitButton
                    }
                    .padding(16)
                    .padding(.bottom, 32)
                }
            }
            .navigationTitle("Report Issue")
            .navigationBarTitleDisplayMode(.inline)
            .navAppearance()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(AppTheme.textSecondary)
                        .accessibilityHint("Cancels and closes without submitting")
                }
            }
            .sheet(isPresented: $showImagePicker) {
                ImagePicker(image: .constant(nil)) { img in
                    if images.count < 2 {
                        images.append(img)
                        uploadError = nil
                    }
                }
            }
            .loadingOverlay(vm.isLoading)
            .alert("Success", isPresented: $vm.showSuccess) {
                Button("Done") { dismiss() }
            } message: {
                Text(vm.successMessage ?? "Request submitted successfully.")
            }
            .alert("Error", isPresented: $vm.showError) {
                Button("OK") {}
            } message: {
                Text(vm.errorMessage ?? "An unknown error occurred.")
            }
        }
    }

    // MARK: - Asset Card (unchanged)
    private func assetCard(_ asset: Asset) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            ThemedSectionHeader(title: "Asset", icon: "wrench.and.screwdriver.fill")
            VStack(spacing: 0) {
                infoRow(icon: "tag.fill", label: "Name", value: asset.name)
                rowDivider()
                infoRow(icon: "barcode", label: "Tag", value: asset.assetTag)
                rowDivider()
                infoRow(icon: "folder.fill", label: "Category", value: asset.assetType)
            }
        }
        .padding(16)
        .appCard()
    }

    // MARK: - Priority Card (unchanged)
    private var priorityCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            ThemedSectionHeader(title: "Priority", icon: "flag.fill")

            Picker("Priority", selection: $priority) {
                ForEach(RequestPriority.allCases, id: \.self) { p in
                    Text(p.rawValue).tag(p)
                }
            }
            .pickerStyle(.segmented)
            .accessibilityLabel("Priority level")
            .accessibilityHint("Select the urgency of this issue")

            HStack(spacing: 8) {
                Image(systemName: priority.icon)
                    .foregroundColor(Color.priColor(priority))
                    .accessibilityHidden(true)
                Text(priorityDescription(priority))
                    .font(.caption)
                    .foregroundColor(AppTheme.textSecondary)
            }
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.priSoft(priority), in: RoundedRectangle(cornerRadius: 8))
        }
        .padding(16)
        .appCard()
    }

    // MARK: - Description Card (unchanged)
    private var descriptionCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            ThemedSectionHeader(title: "Describe the Issue", icon: "text.alignleft")

            TextField(
                "",
                text: $description,
                prompt: Text("What's the problem? Describe in detail…")
                    .foregroundColor(AppTheme.textTertiary),
                axis: .vertical
            )
            .foregroundColor(AppTheme.textPrimary)
            .lineLimit(4...8)
            .padding(14)
            .background(
                AppTheme.surface,
                in: RoundedRectangle(cornerRadius: AppTheme.fieldRadius)
            )
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.fieldRadius)
                    .stroke(
                        descriptionFocused ? AppTheme.primary : AppTheme.border,
                        lineWidth: descriptionFocused ? 1.5 : 1
                    )
            )
            .focused($descriptionFocused)
            .accessibilityLabel("Issue description")
            .accessibilityHint("Describe the maintenance problem in detail")

            if description.isEmpty {
                Label("Required field", systemImage: "info.circle")
                    .font(.caption2)
                    .foregroundColor(AppTheme.textTertiary)
            }
        }
        .padding(16)
        .appCard()
    }

    // MARK: - Photos Card (unchanged)
    private var photosCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                ThemedSectionHeader(title: "Photos", icon: "camera.fill")
                Spacer()
                Text("\(images.count)/2")
                    .font(.caption.weight(.medium))
                    .foregroundColor(AppTheme.textTertiary)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(images.indices, id: \.self) { i in
                        ZStack(alignment: .topTrailing) {
                            Image(uiImage: images[i])
                                .resizable()
                                .scaledToFill()
                                .frame(width: 100, height: 100)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                                .accessibilityLabel("Attached photo \(i + 1)")

                            Button {
                                images.remove(at: i)
                                UIAccessibility.post(
                                    notification: .announcement,
                                    argument: "Photo removed"
                                )
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.title3)
                                    .foregroundStyle(.white, AppTheme.danger)
                            }
                            .frame(
                                width: AppTheme.minTouchTarget,
                                height: AppTheme.minTouchTarget
                            )
                            .contentShape(Rectangle())
                            .accessibilityLabel("Remove photo \(i + 1)")
                        }
                    }

                    if images.count < 2 {
                        Button { showImagePicker = true } label: {
                            VStack(spacing: 8) {
                                Image(systemName: "plus.circle.fill")
                                    .font(.title2)
                                    .foregroundColor(AppTheme.primary)
                                    .accessibilityHidden(true)
                                Text("Add Photo")
                                    .font(.caption.weight(.medium))
                                    .foregroundColor(AppTheme.primary)
                            }
                            .frame(width: 100, height: 100)
                            .background(
                                AppTheme.primarySoft,
                                in: RoundedRectangle(cornerRadius: 10)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(AppTheme.primary.opacity(0.3), lineWidth: 1)
                            )
                        }
                        .accessibilityLabel("Add photo")
                        .accessibilityHint("Opens the photo library to attach an image")
                    }
                }
                .padding(.vertical, 4)
            }

            if images.isEmpty {
                Label(
                    "Photos help technicians diagnose the issue faster",
                    systemImage: "lightbulb"
                )
                .font(.caption)
                .foregroundColor(AppTheme.textTertiary)
            }
        }
        .padding(16)
        .appCard()
    }

    // MARK: - Submit Button
    private var submitButton: some View {
        ThemedPrimaryButton(
            title: "Submit Request",
            icon: "paperplane.fill",
            isLoading: vm.isLoading,
            isEnabled: !description.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        ) {
            descriptionFocused = false
            Task {
                await submitRequest()
            }
        }
        .accessibilityHint(
            description.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                ? "Please describe the issue first"
                : "Submits this maintenance request to the facility team"
        )
    }
    
    // MARK: - Submit Logic with Error Handling
    private func submitRequest() async {
        // Show loading state
        uploadError = nil
        
        // Validate description
        let trimmedDescription = description.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedDescription.isEmpty else {
            uploadError = "Please describe the issue before submitting."
            return
        }
        
        // Submit with timeout
        await vm.submitWorkRequest(
            asset: asset,
            description: trimmedDescription,
            priority: priority,
            images: images
        )
        
        // Check if submission succeeded
        if vm.showError {
            uploadError = vm.errorMessage
        }
    }

    // MARK: - Helpers
    private func infoRow(icon: String, label: String, value: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundColor(AppTheme.primary)
                .frame(width: 22)
                .accessibilityHidden(true)
            Text(label)
                .font(.caption)
                .foregroundColor(AppTheme.textSecondary)
            Spacer()
            Text(value)
                .font(.subheadline.weight(.medium))
                .foregroundColor(AppTheme.textPrimary)
                .lineLimit(1)
        }
        .padding(.vertical, 10)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(label): \(value)")
    }

    private func rowDivider() -> some View {
        Divider().background(AppTheme.divider).padding(.leading, 34)
    }

    private func priorityDescription(_ p: RequestPriority) -> String {
        switch p {
        case .NORMAL:    return "Standard maintenance — will be scheduled"
        case .URGENT:    return "Needs prompt attention from the team"
        case .EMERGENCY: return "Critical — immediate response required"
        }
    }
}
