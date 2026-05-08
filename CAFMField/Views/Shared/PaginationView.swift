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
//            HStack(spacing: 8) {
//                Button {
//                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
//                    if currentPage > 1 { onPageChange(currentPage - 1) }
//                } label: {
//                    Image(systemName: "chevron.left")
//                        .font(.caption.weight(.bold))
//                        .frame(width: 36, height: 36)
//                        .background(currentPage > 1 ? AppTheme.surface : Color.clear, in: Circle())
//                        .overlay(Circle().stroke(currentPage > 1 ? AppTheme.border : Color.clear, lineWidth: 1))
//                        .foregroundColor(currentPage > 1 ? AppTheme.textPrimary : AppTheme.textTertiary)
//                }
//                .disabled(currentPage <= 1)
//
//                Spacer()
//
//                HStack(spacing: 6) {
//                    ForEach(pageRange, id: \.self) { page in
//                        Button {
//                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
//                            onPageChange(page)
//                        } label: {
//                            Text("\(page)")
//                                .font(.caption.weight(page == currentPage ? .bold : .medium))
//                                .frame(width: 32, height: 32)
//                                .background(
//                                    page == currentPage ? AppTheme.primary : AppTheme.surface,
//                                    in: Circle()
//                                )
//                                .overlay(Circle().stroke(page == currentPage ? Color.clear : AppTheme.border, lineWidth: 1))
//                                .foregroundColor(page == currentPage ? .white : AppTheme.textPrimary)
//                        }
//                    }
//                }
//
//                Spacer()
//
//                Button {
//                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
//                    if currentPage < totalPages { onPageChange(currentPage + 1) }
//                } label: {
//                    Image(systemName: "chevron.right")
//                        .font(.caption.weight(.bold))
//                        .frame(width: 36, height: 36)
//                        .background(currentPage < totalPages ? AppTheme.surface : Color.clear, in: Circle())
//                        .overlay(Circle().stroke(currentPage < totalPages ? AppTheme.border : Color.clear, lineWidth: 1))
//                        .foregroundColor(currentPage < totalPages ? AppTheme.textPrimary : AppTheme.textTertiary)
//                }
//                .disabled(currentPage >= totalPages)
//            }
//            .padding(.horizontal, 16)
//            .padding(.vertical, 12)
//            .background(AppTheme.background)
//        }
//    }
//
//    private var pageRange: [Int] {
//        let maxVisible = 5
//        if totalPages <= maxVisible { return Array(1...totalPages) }
//        let half = maxVisible / 2
//        var start = max(1, currentPage - half)
//        let end = min(totalPages, start + maxVisible - 1)
//        if end - start < maxVisible - 1 { start = max(1, end - maxVisible + 1) }
//        return Array(start...end)
//    }
//}


// Views/Shared/PaginationView.swift
// ADDED: accessibilityLabel on all buttons, page change announcement via VoiceOver

import SwiftUI

struct PaginationView: View {
    let currentPage:  Int
    let totalPages:   Int
    let onPageChange: (Int) -> Void

    var body: some View {
        if totalPages > 1 {
            HStack(spacing: 8) {
                // Previous page
                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    if currentPage > 1 { onPageChange(currentPage - 1) }
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.caption.weight(.bold))
                        .frame(width: AppTheme.minTouchTarget,
                               height: AppTheme.minTouchTarget)
                        .background(
                            currentPage > 1 ? AppTheme.surface : Color.clear,
                            in: Circle()
                        )
                        .overlay(
                            Circle().stroke(
                                currentPage > 1 ? AppTheme.border : Color.clear,
                                lineWidth: 1
                            )
                        )
                        .foregroundColor(
                            currentPage > 1 ? AppTheme.textPrimary : AppTheme.textTertiary
                        )
                }
                .disabled(currentPage <= 1)
                .accessibilityLabel("Previous page")
                .accessibilityHint(
                    currentPage > 1
                        ? "Goes to page \(currentPage - 1)"
                        : "Already on first page"
                )

                Spacer()

                HStack(spacing: 6) {
                    ForEach(pageRange, id: \.self) { page in
                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            onPageChange(page)
                        } label: {
                            Text("\(page)")
                                .font(.caption.weight(page == currentPage ? .bold : .medium))
                                .frame(width: 32, height: AppTheme.minTouchTarget)
                                .background(
                                    page == currentPage ? AppTheme.primary : AppTheme.surface,
                                    in: Circle()
                                )
                                .overlay(
                                    Circle().stroke(
                                        page == currentPage ? Color.clear : AppTheme.border,
                                        lineWidth: 1
                                    )
                                )
                                .foregroundColor(
                                    page == currentPage ? .white : AppTheme.textPrimary
                                )
                        }
                        .accessibilityLabel(
                            page == currentPage
                                ? "Page \(page), current page"
                                : "Page \(page)"
                        )
                        .accessibilityAddTraits(page == currentPage ? [.isSelected] : [])
                    }
                }

                Spacer()

                // Next page
                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    if currentPage < totalPages { onPageChange(currentPage + 1) }
                } label: {
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.bold))
                        .frame(width: AppTheme.minTouchTarget,
                               height: AppTheme.minTouchTarget)
                        .background(
                            currentPage < totalPages ? AppTheme.surface : Color.clear,
                            in: Circle()
                        )
                        .overlay(
                            Circle().stroke(
                                currentPage < totalPages ? AppTheme.border : Color.clear,
                                lineWidth: 1
                            )
                        )
                        .foregroundColor(
                            currentPage < totalPages
                                ? AppTheme.textPrimary
                                : AppTheme.textTertiary
                        )
                }
                .disabled(currentPage >= totalPages)
                .accessibilityLabel("Next page")
                .accessibilityHint(
                    currentPage < totalPages
                        ? "Goes to page \(currentPage + 1)"
                        : "Already on last page"
                )
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(AppTheme.background)
            .onChange(of: currentPage) { page in
                UIAccessibility.post(
                    notification: .announcement,
                    argument: "Page \(page) of \(totalPages)"
                )
            }
        }
    }

    private var pageRange: [Int] {
        let maxVisible = 5
        if totalPages <= maxVisible { return Array(1...totalPages) }
        let half  = maxVisible / 2
        var start = max(1, currentPage - half)
        let end   = min(totalPages, start + maxVisible - 1)
        if end - start < maxVisible - 1 { start = max(1, end - maxVisible + 1) }
        return Array(start...end)
    }
}
