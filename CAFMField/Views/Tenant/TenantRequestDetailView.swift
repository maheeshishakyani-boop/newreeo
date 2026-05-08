//
//  TenantRequestDetailView.swift
//  CAFMField
//
//  Created by maheeshi on 2026-05-08.
//

// Views/Tenant/TenantRequestDetailView.swift

import SwiftUI
import FirebaseFirestore

struct TenantRequestDetailView: View {
    @ObservedObject var vm: TenantViewModel
    let request: WorkRequest

    private var workOrder: WorkOrder? {
        vm.workOrder(for: request)
    }

    var body: some View {
        ZStack {
            AppBackground()
            ScrollView {
                VStack(spacing: 16) {
                    heroSection
                    requestInfoCard
                    descriptionCard

                    if !request.imageUrls.isEmpty {
                        myPhotosCard
                    }

                    if let comment = request.reviewComment, !comment.isEmpty {
                        reviewCommentCard(comment)
                    }

                    if let wo = workOrder {
                        workOrderHeaderCard(wo)
                        if !wo.taskCompletions.isEmpty {
                            checklistCard(wo)
                        }
                        timelineCard(wo)
                        if wo.beforeImageUrl != nil || !wo.afterImageUrls.isEmpty {
                            workPhotosCard(wo)
                        }
                        if let sigUrl = wo.signatureImageUrl {
                            signatureCard(wo, sigUrl: sigUrl)
                        }
                    }
                }
                .padding(16)
                .padding(.bottom, 32)
            }
        }
        .navigationTitle("Request Details")
        .navigationBarTitleDisplayMode(.inline)
        .navAppearance()
        .task {
            // Only reload if work orders not yet loaded
            if vm.workOrders.isEmpty {
                await vm.loadDashboard()
            }
        }
    }

    // MARK: - Hero
    private var heroSection: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(AppTheme.primarySoft)
                    .frame(width: 84, height: 84)
                Image(systemName: "doc.text.fill")
                    .font(.system(size: 36))
                    .foregroundColor(AppTheme.primary)
                    .accessibilityHidden(true)
            }
            Text(request.requestNumber)
                .font(.title2.bold())
                .foregroundColor(AppTheme.textPrimary)
            HStack(spacing: 8) {
                StatusBadge.forRequestStatus(request.status)
                PriorityBadge(priority: request.priority)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .appCard()
        .accessibilityElement(children: .combine)
        .accessibilityLabel(
            "\(request.requestNumber), "
            + "status \(request.status.rawValue.lowercased()), "
            + "priority \(request.priority.rawValue.lowercased())"
        )
    }

    // MARK: - Request Info
    private var requestInfoCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            ThemedSectionHeader(title: "Request Information", icon: "info.circle.fill")
            VStack(spacing: 0) {
                if let a = request.assetName {
                    detailRow(icon: "wrench.and.screwdriver.fill", label: "Asset", value: a)
                    detailDivider()
                }
                if let t = request.assetTag {
                    detailRow(icon: "tag.fill", label: "Tag", value: t)
                    detailDivider()
                }
                if let d = request.createdAt?.dateValue() {
                    detailRow(
                        icon: "calendar",
                        label: "Submitted",
                        value: d.formatted(date: .abbreviated, time: .shortened)
                    )
                }
            }
        }
        .padding(16)
        .appCard()
    }

    // MARK: - Description
    private var descriptionCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            ThemedSectionHeader(title: "Issue Description", icon: "text.alignleft")
            Text(request.description)
                .font(.body)
                .foregroundColor(AppTheme.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(16)
        .appCard()
    }

    // MARK: - My Photos
    private var myPhotosCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            ThemedSectionHeader(
                title: "My Photos (\(request.imageUrls.count))",
                icon: "photo.fill"
            )
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(Array(request.imageUrls.enumerated()), id: \.offset) { idx, url in
                        RemoteImage(
                            url: url,
                            altText: "Your photo \(idx + 1) of \(request.imageUrls.count)"
                        )
                        .frame(width: 150, height: 150)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
            }
        }
        .padding(16)
        .appCard()
    }

    // MARK: - Review Comment
    private func reviewCommentCard(_ text: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            ThemedSectionHeader(title: "Reviewer Comment", icon: "text.bubble.fill")
            Text(text)
                .font(.body)
                .foregroundColor(AppTheme.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(16)
        .appCard()
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Reviewer comment: \(text)")
    }

    // MARK: - Work Order Header
    private func workOrderHeaderCard(_ wo: WorkOrder) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            ThemedSectionHeader(title: "Work Order Assigned", icon: "clipboard.fill")

            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color.ordStatusSoft(wo.status))
                        .frame(width: 44, height: 44)
                    Image(systemName: "clipboard.fill")
                        .foregroundColor(Color.ordStatusColor(wo.status))
                        .accessibilityHidden(true)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(wo.orderNumber)
                        .font(.subheadline.weight(.bold))
                        .foregroundColor(AppTheme.textPrimary)
                    Text("Work Order")
                        .font(.caption)
                        .foregroundColor(AppTheme.textSecondary)
                }
                Spacer()
                StatusBadge.forOrderStatus(wo.status)
            }

            Divider().background(AppTheme.divider)

            VStack(spacing: 0) {
                detailRow(icon: "person.fill",    label: "Technician", value: wo.technicianName)
                detailDivider()
                detailRow(icon: "flag.fill",      label: "Priority",   value: wo.priority.rawValue)
            }
        }
        .padding(16)
        .appCard()
        .accessibilityElement(children: .contain)
        .accessibilityLabel(
            "Work order \(wo.orderNumber), "
            + "assigned to \(wo.technicianName), "
            + "status \(wo.status.rawValue.lowercased())"
        )
    }

    // MARK: - Checklist
    private func checklistCard(_ wo: WorkOrder) -> some View {
        let done  = wo.taskCompletions.filter { $0.completed }.count
        let total = wo.taskCompletions.count

        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                ThemedSectionHeader(
                    title: wo.checklistName.isEmpty ? "Checklist" : wo.checklistName,
                    icon: "checklist"
                )
                Spacer()
                HStack(spacing: 6) {
                    ProgressView(value: Double(done), total: Double(total))
                        .frame(width: 50)
                        .tint(done == total ? AppTheme.success : AppTheme.warning)
                    Text("\(done)/\(total)")
                        .font(.caption.weight(.bold))
                        .foregroundColor(done == total ? AppTheme.success : AppTheme.warning)
                }
                .accessibilityElement(children: .combine)
                .accessibilityLabel("\(done) of \(total) tasks completed")
            }

            VStack(spacing: 0) {
                ForEach(wo.taskCompletions, id: \.id) { task in
                    HStack(spacing: 12) {
                        // Completion indicator
                        ZStack {
                            Circle()
                                .stroke(
                                    task.completed ? AppTheme.success : AppTheme.border,
                                    lineWidth: 2
                                )
                                .frame(width: 24, height: 24)
                            if task.completed {
                                Circle()
                                    .fill(AppTheme.success)
                                    .frame(width: 18, height: 18)
                                Image(systemName: "checkmark")
                                    .font(.system(size: 9, weight: .bold))
                                    .foregroundColor(.white)
                            }
                        }
                        .accessibilityHidden(true)

                        VStack(alignment: .leading, spacing: 2) {
                            Text(task.title)
                                .font(.subheadline)
                                .strikethrough(task.completed, color: AppTheme.textSecondary)
                                .foregroundColor(
                                    task.completed ? AppTheme.textSecondary : AppTheme.textPrimary
                                )
                            if let completedAt = task.completedAt {
                                Text(completedAt.formatted(date: .omitted, time: .shortened))
                                    .font(.caption2)
                                    .foregroundColor(AppTheme.textTertiary)
                            }
                        }
                        Spacer()
                    }
                    .padding(.vertical, 10)
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel(
                        task.completed ? "Completed: \(task.title)" : "Pending: \(task.title)"
                    )

                    if task.id != wo.taskCompletions.last?.id {
                        Divider().background(AppTheme.divider).padding(.leading, 36)
                    }
                }
            }
        }
        .padding(16)
        .appCard()
    }

    // MARK: - Timeline
    private func timelineCard(_ wo: WorkOrder) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            ThemedSectionHeader(title: "Timeline", icon: "clock.fill")
            VStack(spacing: 0) {
                if let created = wo.createdAt?.dateValue() {
                    detailRow(
                        icon: "calendar",
                        label: "Created",
                        value: created.formatted(date: .abbreviated, time: .shortened),
                        color: AppTheme.primary
                    )
                }
                if let started = wo.startedAt {
                    detailDivider()
                    detailRow(
                        icon: "play.circle.fill",
                        label: "Work Started",
                        value: started.formatted(date: .abbreviated, time: .shortened),
                        color: AppTheme.warning
                    )
                }
                if let completed = wo.completedAt {
                    detailDivider()
                    detailRow(
                        icon: "checkmark.circle.fill",
                        label: "Completed",
                        value: completed.formatted(date: .abbreviated, time: .shortened),
                        color: AppTheme.success
                    )
                }
                if let responseTime = wo.responseTimeMinutes {
                    detailDivider()
                    detailRow(
                        icon: "timer",
                        label: "Response Time",
                        value: formatMinutes(responseTime),
                        color: AppTheme.info
                    )
                }
                if let resolutionTime = wo.resolutionTimeMinutes {
                    detailDivider()
                    detailRow(
                        icon: "checkmark.seal.fill",
                        label: "Resolution Time",
                        value: formatMinutes(resolutionTime),
                        color: AppTheme.success
                    )
                }
            }
        }
        .padding(16)
        .appCard()
    }

    // MARK: - Work Photos
    private func workPhotosCard(_ wo: WorkOrder) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            ThemedSectionHeader(title: "Work Photos", icon: "camera.fill")

            if let beforeUrl = wo.beforeImageUrl {
                VStack(alignment: .leading, spacing: 6) {
                    Label("Before Work", systemImage: "camera")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(AppTheme.textSecondary)
                    RemoteImage(url: beforeUrl, altText: "Photo taken before work began")
                        .frame(height: 160)
                        .frame(maxWidth: .infinity)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(AppTheme.success.opacity(0.3), lineWidth: 1)
                        )
                }
            }

            if !wo.afterImageUrls.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    Label("After Work (\(wo.afterImageUrls.count))", systemImage: "camera.fill")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(AppTheme.textSecondary)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(Array(wo.afterImageUrls.enumerated()), id: \.offset) { idx, url in
                                RemoteImage(
                                    url: url,
                                    altText: "After photo \(idx + 1) of \(wo.afterImageUrls.count)"
                                )
                                .frame(width: 130, height: 130)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                            }
                        }
                    }
                }
            }
        }
        .padding(16)
        .appCard()
    }

    // MARK: - Signature
    private func signatureCard(_ wo: WorkOrder, sigUrl: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            ThemedSectionHeader(title: "Client Signature", icon: "signature")
            RemoteImage(url: sigUrl, altText: "Client sign-off signature")
                .frame(height: 100)
                .frame(maxWidth: .infinity)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(AppTheme.success.opacity(0.4), lineWidth: 1)
                )
            if let name = wo.clientName {
                Label("Signed by \(name)", systemImage: "checkmark.seal.fill")
                    .font(.caption.weight(.medium))
                    .foregroundColor(AppTheme.success)
                    .accessibilityLabel("Signed by \(name)")
            }
            if let notes = wo.signatureNotes, !notes.isEmpty {
                Text(notes)
                    .font(.caption)
                    .foregroundColor(AppTheme.textSecondary)
            }
        }
        .padding(16)
        .appCard()
    }

    // MARK: - Shared Helpers
    private func detailRow(
        icon: String,
        label: String,
        value: String,
        color: Color = AppTheme.primary
    ) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundColor(color)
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

    private func detailDivider() -> some View {
        Divider().background(AppTheme.divider).padding(.leading, 34)
    }

    private func formatMinutes(_ minutes: Double) -> String {
        guard minutes.isFinite else { return "—" }
        if minutes < 60 {
            return "\(Int(minutes))m"
        }
        let h = Int(minutes / 60)
        let m = Int(minutes.truncatingRemainder(dividingBy: 60))
        return m > 0 ? "\(h)h \(m)m" : "\(h)h"
    }
}
