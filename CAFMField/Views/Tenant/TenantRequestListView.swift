//
//  TenantRequestListView.swift
//  CAFMField
//
//  Created by maheeshi on 2026-05-08.
//

// Views/Tenant/TenantRequestListView.swift

import SwiftUI
import FirebaseFirestore

// MARK: - Request List View
struct TenantRequestListView: View {
    @ObservedObject var vm: TenantViewModel

    @State private var filterStatus: RequestStatus? = nil
    @State private var searchText = ""
    @State private var currentPage = 1
    private let pageSize = 5

    // MARK: - Computed
    private var filtered: [WorkRequest] {
        var r: [WorkRequest] = filterStatus == nil
            ? vm.workRequests
            : vm.workRequests.filter { $0.status == filterStatus }

        if !searchText.isEmpty {
            r = r.filter {
                $0.requestNumber.localizedCaseInsensitiveContains(searchText)
                    || ($0.assetName ?? "").localizedCaseInsensitiveContains(searchText)
                    || $0.description.localizedCaseInsensitiveContains(searchText)
            }
        }
        return r
    }

    private var paged: [WorkRequest] {
        let start = (currentPage - 1) * pageSize
        let end   = min(start + pageSize, filtered.count)
        guard start < filtered.count else { return [] }
        return Array(filtered[start..<end])
    }

    private var totalPages: Int {
        max(1, Int(ceil(Double(filtered.count) / Double(pageSize))))
    }

    // MARK: - Body
    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()
                VStack(spacing: 0) {
                    headerControls
                    contentArea
                    PaginationView(currentPage: currentPage, totalPages: totalPages) { page in
                        currentPage = page
                    }
                }
            }
            .navigationTitle("My Requests")
            .navigationBarTitleDisplayMode(.large)
            .navAppearance()
            .refreshable {
                await vm.loadWorkRequests()
                currentPage = 1
            }
            .task { await vm.loadWorkRequests() }
            .onChange(of: filterStatus) { _ in currentPage = 1 }
            .onChange(of: searchText) { _ in currentPage = 1 }
        }
    }

    // MARK: - Header Controls
    private var headerControls: some View {
        VStack(spacing: 12) {
            ThemedSearchBar(
                text: $searchText,
                placeholder: "Search by ID, asset, description…"
            )

            Picker("Filter by status", selection: $filterStatus) {
                Text("All").tag(nil as RequestStatus?)
                ForEach(RequestStatus.allCases, id: \.self) { s in
                    Text(s.rawValue.capitalized).tag(s as RequestStatus?)
                }
            }
            .pickerStyle(.segmented)
            .accessibilityLabel("Filter by status")
            .accessibilityHint("Select a status to filter your requests")

            HStack {
                Text(
                    "\(filtered.count) request\(filtered.count == 1 ? "" : "s")"
                )
                .font(.caption)
                .foregroundColor(AppTheme.textSecondary)
                Spacer()
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
        .padding(.bottom, 8)
    }

    // MARK: - Content Area
    @ViewBuilder
    private var contentArea: some View {
        if paged.isEmpty && !vm.isLoading {
            Spacer()
            AppEmptyState(
                icon: "doc.text",
                title: searchText.isEmpty ? "No Requests" : "No Matching Requests",
                subtitle: searchText.isEmpty
                    ? "Use the Scan QR tab to report your first issue"
                    : "Try adjusting your search or filter"
            )
            Spacer()
        } else {
            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(paged) { request in
                        NavigationLink {
                            TenantRequestDetailView(vm: vm, request: request)
                        } label: {
                            TenantWorkRequestCard(request: request)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(
                            "\(request.requestNumber), "
                            + "status \(request.status.rawValue.lowercased()), "
                            + "priority \(request.priority.rawValue.lowercased())"
                        )
                        .accessibilityHint("Double-tap to view request details")
                    }
                }
                .padding(16)
            }
        }
    }
}

// MARK: - Tenant Work Request Card
/// Reusable card used in both the list view and the dashboard.
struct TenantWorkRequestCard: View {
    let request: WorkRequest

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header row
            HStack {
                HStack(spacing: 10) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.reqStatusSoft(request.status))
                            .frame(width: 38, height: 38)
                        Image(systemName: "doc.text.fill")
                            .font(.caption.weight(.bold))
                            .foregroundColor(Color.reqStatusColor(request.status))
                            .accessibilityHidden(true)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(request.requestNumber)
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(AppTheme.textPrimary)
                        if let created = request.createdAt?.dateValue() {
                            Text(created.formatted(date: .abbreviated, time: .shortened))
                                .font(.caption2)
                                .foregroundColor(AppTheme.textTertiary)
                        }
                    }
                }
                Spacer()
                StatusBadge.forRequestStatus(request.status)
            }

            Divider().background(AppTheme.divider)

            // Detail rows
            VStack(spacing: 8) {
                if let assetName = request.assetName {
                    cardInfoRow(
                        icon: "wrench.and.screwdriver.fill",
                        label: "Asset",
                        value: assetName
                    )
                }
                cardInfoRow(
                    icon: "text.alignleft",
                    label: "Issue",
                    value: request.description
                )
                HStack(spacing: 8) {
                    Image(systemName: "flag.fill")
                        .font(.caption2)
                        .foregroundColor(AppTheme.textSecondary)
                        .frame(width: 18)
                        .accessibilityHidden(true)
                    Text("Priority")
                        .font(.caption)
                        .foregroundColor(AppTheme.textSecondary)
                    Spacer()
                    PriorityBadge(priority: request.priority)
                }
            }
        }
        .padding(16)
        .appCard()
    }

    private func cardInfoRow(icon: String, label: String, value: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.caption2)
                .foregroundColor(AppTheme.textSecondary)
                .frame(width: 18)
                .accessibilityHidden(true)
            Text(label)
                .font(.caption)
                .foregroundColor(AppTheme.textSecondary)
            Spacer()
            Text(value)
                .font(.caption.weight(.medium))
                .foregroundColor(AppTheme.textPrimary)
                .lineLimit(1)
        }
    }
}
