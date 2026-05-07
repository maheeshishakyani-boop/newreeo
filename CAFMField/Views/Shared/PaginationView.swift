////
////  PaginationView.swift
////  CAFMField
////
////  Location: Views/Shared/PaginationView.swift
////
////  Reusable pagination bar used across all list views.
////
//
//import SwiftUI
//
//struct PaginationView: View {
//    let currentPage: Int
//    let totalPages: Int
//    let onPageChange: (Int) -> Void
//
//    var body: some View {
//        if totalPages > 1 {
//            HStack(spacing: 0) {
//                // Previous
//                Button {
//                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
//                    if currentPage > 1 { onPageChange(currentPage - 1) }
//                } label: {
//                    Image(systemName: "chevron.left")
//                        .font(.caption.weight(.bold))
//                        .frame(width: 36, height: 36)
//                        .background(
//                            currentPage > 1 ? Color(.tertiarySystemFill) : Color.clear,
//                            in: Circle()
//                        )
//                        .foregroundStyle(currentPage > 1 ? .primary : .quaternary)
//                }
//                .disabled(currentPage <= 1)
//
//                Spacer()
//
//                // Page indicators
//                HStack(spacing: 6) {
//                    ForEach(pageRange, id: \.self) { page in
//                        Button {
//                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
//                            onPageChange(page)
//                        } label: {
//                            Text("\(page)")
//                                .font(.caption.weight(page == currentPage ? .bold : .regular))
//                                .frame(width: 30, height: 30)
//                                .background(
//                                    page == currentPage ? Color.blue : Color(.tertiarySystemFill),
//                                    in: Circle()
//                                )
//                                .foregroundStyle(page == currentPage ? .white : .primary)
//                        }
//                        .buttonStyle(.plain)
//                    }
//                }
//
//                Spacer()
//
//                // Next
//                Button {
//                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
//                    if currentPage < totalPages { onPageChange(currentPage + 1) }
//                } label: {
//                    Image(systemName: "chevron.right")
//                        .font(.caption.weight(.bold))
//                        .frame(width: 36, height: 36)
//                        .background(
//                            currentPage < totalPages ? Color(.tertiarySystemFill) : Color.clear,
//                            in: Circle()
//                        )
//                        .foregroundStyle(currentPage < totalPages ? .primary : .quaternary)
//                }
//                .disabled(currentPage >= totalPages)
//            }
//            .padding(.horizontal, 16)
//            .padding(.vertical, 10)
//            .background(Color(.secondarySystemGroupedBackground))
//        }
//    }
//
//    /// Show max 5 page numbers centered around current page
//    private var pageRange: [Int] {
//        let maxVisible = 5
//        if totalPages <= maxVisible {
//            return Array(1...totalPages)
//        }
//        let half = maxVisible / 2
//        var start = max(1, currentPage - half)
//        var end = start + maxVisible - 1
//        if end > totalPages {
//            end = totalPages
//            start = max(1, end - maxVisible + 1)
//        }
//        return Array(start...end)
//    }
//}


import SwiftUI

struct PaginationView: View {
    let currentPage: Int
    let totalPages: Int
    let onPageChange: (Int) -> Void

    var body: some View {
        if totalPages > 1 {
            HStack(spacing: 8) {
                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    if currentPage > 1 { onPageChange(currentPage - 1) }
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.caption.weight(.bold))
                        .frame(width: 36, height: 36)
                        .background(currentPage > 1 ? AppTheme.surface : Color.clear, in: Circle())
                        .overlay(Circle().stroke(currentPage > 1 ? AppTheme.border : Color.clear, lineWidth: 1))
                        .foregroundColor(currentPage > 1 ? AppTheme.textPrimary : AppTheme.textTertiary)
                }
                .disabled(currentPage <= 1)

                Spacer()

                HStack(spacing: 6) {
                    ForEach(pageRange, id: \.self) { page in
                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            onPageChange(page)
                        } label: {
                            Text("\(page)")
                                .font(.caption.weight(page == currentPage ? .bold : .medium))
                                .frame(width: 32, height: 32)
                                .background(
                                    page == currentPage ? AppTheme.primary : AppTheme.surface,
                                    in: Circle()
                                )
                                .overlay(Circle().stroke(page == currentPage ? Color.clear : AppTheme.border, lineWidth: 1))
                                .foregroundColor(page == currentPage ? .white : AppTheme.textPrimary)
                        }
                    }
                }

                Spacer()

                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    if currentPage < totalPages { onPageChange(currentPage + 1) }
                } label: {
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.bold))
                        .frame(width: 36, height: 36)
                        .background(currentPage < totalPages ? AppTheme.surface : Color.clear, in: Circle())
                        .overlay(Circle().stroke(currentPage < totalPages ? AppTheme.border : Color.clear, lineWidth: 1))
                        .foregroundColor(currentPage < totalPages ? AppTheme.textPrimary : AppTheme.textTertiary)
                }
                .disabled(currentPage >= totalPages)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(AppTheme.background)
        }
    }

    private var pageRange: [Int] {
        let maxVisible = 5
        if totalPages <= maxVisible { return Array(1...totalPages) }
        let half = maxVisible / 2
        var start = max(1, currentPage - half)
        let end = min(totalPages, start + maxVisible - 1)
        if end - start < maxVisible - 1 { start = max(1, end - maxVisible + 1) }
        return Array(start...end)
    }
}
