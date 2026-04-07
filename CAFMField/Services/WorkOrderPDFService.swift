//
//  WorkOrderPDFService.swift
//  CAFMField
//
//  Created by maheeshi on 18/01/1405 AP.
//

//
//  WorkOrderPDFService.swift
//  CAFMField
//
//  Location: Services/WorkOrderPDFService.swift
//

import Foundation
import PDFKit
import UIKit
import FirebaseCore
import FirebaseFirestore
class WorkOrderPDFService {
    static let shared = WorkOrderPDFService()
    private init() {}

    /// Generates a professional PDF for a completed work order.
    func generatePDF(for order: WorkOrder, kpiResult: KPIResult? = nil) -> Data {
        let pageWidth: CGFloat = 612   // US Letter
        let pageHeight: CGFloat = 792
        let margin: CGFloat = 50
        let contentWidth = pageWidth - margin * 2

        let pdfMetaData = [
            kCGPDFContextCreator: "CAFM Field",
            kCGPDFContextTitle: "Work Order \(order.orderNumber)"
        ]

        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = pdfMetaData as [String: Any]

        let renderer = UIGraphicsPDFRenderer(
            bounds: CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight),
            format: format
        )

        let data = renderer.pdfData { context in
            context.beginPage()
            var yPos: CGFloat = margin

            // ── Header ──
            let headerAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 24, weight: .bold),
                .foregroundColor: UIColor.systemBlue
            ]
            let title = "WORK ORDER REPORT"
            title.draw(at: CGPoint(x: margin, y: yPos), withAttributes: headerAttrs)
            yPos += 36

            // Subtitle
            let subAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 14, weight: .medium),
                .foregroundColor: UIColor.secondaryLabel
            ]
            "CAFM Field Management System".draw(at: CGPoint(x: margin, y: yPos), withAttributes: subAttrs)
            yPos += 28

            // Divider
            yPos = drawDivider(at: yPos, x: margin, width: contentWidth, context: context)
            yPos += 16

            // ── Order Details Section ──
            yPos = drawSectionTitle("Order Details", at: yPos, x: margin)
            yPos = drawKeyValue("Order Number", order.orderNumber, at: yPos, x: margin, width: contentWidth)
            yPos = drawKeyValue("Status", order.status.rawValue, at: yPos, x: margin, width: contentWidth)
            yPos = drawKeyValue("Priority", order.priority.rawValue, at: yPos, x: margin, width: contentWidth)
            yPos = drawKeyValue("Asset", "\(order.assetName) (\(order.assetTag))", at: yPos, x: margin, width: contentWidth)
            yPos = drawKeyValue("Technician", order.technicianName, at: yPos, x: margin, width: contentWidth)
            yPos += 8

            // ── Description ──
            if !order.description.isEmpty {
                yPos = drawSectionTitle("Description", at: yPos, x: margin)
                yPos = drawParagraph(order.description, at: yPos, x: margin, width: contentWidth)
                yPos += 8
            }

            // ── Timeline ──
            yPos = drawSectionTitle("Timeline", at: yPos, x: margin)
            if let created = order.createdAt?.dateValue() {
                yPos = drawKeyValue("Created", formatDate(created), at: yPos, x: margin, width: contentWidth)
            }
            if let started = order.startedAt {
                yPos = drawKeyValue("Started", formatDate(started), at: yPos, x: margin, width: contentWidth)
            }
            if let completed = order.completedAt {
                yPos = drawKeyValue("Completed", formatDate(completed), at: yPos, x: margin, width: contentWidth)
            }
            if let response = order.responseTimeMinutes {
                yPos = drawKeyValue("Response Time", formatMinutes(response), at: yPos, x: margin, width: contentWidth)
            }
            if let resolution = order.resolutionTimeMinutes {
                yPos = drawKeyValue("Resolution Time", formatMinutes(resolution), at: yPos, x: margin, width: contentWidth)
            }
            if order.totalHoldTimeMinutes > 0 {
                yPos = drawKeyValue("Total Hold Time", formatMinutes(order.totalHoldTimeMinutes), at: yPos, x: margin, width: contentWidth)
            }
            yPos += 8

            // ── Checklist ──
            if !order.taskCompletions.isEmpty {
                // Check if we need new page
                if yPos > pageHeight - 200 {
                    context.beginPage()
                    yPos = margin
                }

                yPos = drawSectionTitle("Checklist: \(order.checklistName)", at: yPos, x: margin)
                for task in order.taskCompletions {
                    let check = task.completed ? "✓" : "✗"
                    let color: UIColor = task.completed ? .systemGreen : .systemRed
                    let attrs: [NSAttributedString.Key: Any] = [
                        .font: UIFont.systemFont(ofSize: 11, weight: .medium),
                        .foregroundColor: color
                    ]
                    let textAttrs: [NSAttributedString.Key: Any] = [
                        .font: UIFont.systemFont(ofSize: 11),
                        .foregroundColor: UIColor.label
                    ]
                    check.draw(at: CGPoint(x: margin + 4, y: yPos), withAttributes: attrs)
                    task.title.draw(at: CGPoint(x: margin + 24, y: yPos), withAttributes: textAttrs)
                    yPos += 18
                }
                yPos += 8
            }

            // ── KPI Section ──
            if let kpi = kpiResult {
                if yPos > pageHeight - 150 {
                    context.beginPage()
                    yPos = margin
                }

                yPos = drawSectionTitle("KPI Performance", at: yPos, x: margin)

                let responseStatus = kpi.responseTimeMet ? "✓ Met" : "✗ Not Met"
                let resolutionStatus = kpi.resolutionTimeMet ? "✓ Met" : "✗ Not Met"

                yPos = drawKeyValue("Response Time Target",
                    "\(formatMinutes(kpi.responseTimeTarget)) — Actual: \(formatMinutes(kpi.responseTimeActual)) — \(responseStatus)",
                    at: yPos, x: margin, width: contentWidth)
                yPos = drawKeyValue("Resolution Time Target",
                    "\(formatMinutes(kpi.resolutionTimeTarget)) — Actual: \(formatMinutes(kpi.resolutionTimeActual)) — \(resolutionStatus)",
                    at: yPos, x: margin, width: contentWidth)

                let overallText = kpi.overallMet ? "KPI SATISFIED ✓" : "KPI NOT MET ✗"
                let overallColor: UIColor = kpi.overallMet ? .systemGreen : .systemRed
                let overallAttrs: [NSAttributedString.Key: Any] = [
                    .font: UIFont.systemFont(ofSize: 14, weight: .bold),
                    .foregroundColor: overallColor
                ]
                overallText.draw(at: CGPoint(x: margin, y: yPos), withAttributes: overallAttrs)
                yPos += 24
            }

            // ── Signature ──
            if order.signatureImageUrl != nil {
                if yPos > pageHeight - 120 {
                    context.beginPage()
                    yPos = margin
                }
                yPos = drawSectionTitle("Client Signature", at: yPos, x: margin)
                if let name = order.clientName {
                    yPos = drawKeyValue("Signed by", name, at: yPos, x: margin, width: contentWidth)
                }
                if let signedAt = order.signedAt {
                    yPos = drawKeyValue("Signed at", formatDate(signedAt), at: yPos, x: margin, width: contentWidth)
                }
                yPos += 8
            }

            // ── Footer ──
            let footerY = pageHeight - margin
            let footerAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 9),
                .foregroundColor: UIColor.tertiaryLabel
            ]
            let footerText = "Generated by CAFM Field on \(formatDate(Date())) — Page 1"
            let footerSize = footerText.size(withAttributes: footerAttrs)
            footerText.draw(at: CGPoint(x: (pageWidth - footerSize.width) / 2, y: footerY), withAttributes: footerAttrs)
        }

        return data
    }

    // MARK: - Drawing Helpers

    private func drawSectionTitle(_ title: String, at y: CGFloat, x: CGFloat) -> CGFloat {
        let attrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 14, weight: .bold),
            .foregroundColor: UIColor.label
        ]
        title.draw(at: CGPoint(x: x, y: y), withAttributes: attrs)
        return y + 22
    }

    private func drawKeyValue(_ key: String, _ value: String, at y: CGFloat, x: CGFloat, width: CGFloat) -> CGFloat {
        let keyAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 11, weight: .medium),
            .foregroundColor: UIColor.secondaryLabel
        ]
        let valAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 11),
            .foregroundColor: UIColor.label
        ]
        key.draw(at: CGPoint(x: x, y: y), withAttributes: keyAttrs)
        let valRect = CGRect(x: x + 140, y: y, width: width - 140, height: 30)
        value.draw(in: valRect, withAttributes: valAttrs)
        return y + 18
    }

    private func drawParagraph(_ text: String, at y: CGFloat, x: CGFloat, width: CGFloat) -> CGFloat {
        let attrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 11),
            .foregroundColor: UIColor.label
        ]
        let rect = CGRect(x: x, y: y, width: width, height: 200)
        let attrStr = NSAttributedString(string: text, attributes: attrs)
        let framesetter = CTFramesetterCreateWithAttributedString(attrStr)
        let suggestedSize = CTFramesetterSuggestFrameSizeWithConstraints(
            framesetter, CFRangeMake(0, 0), nil,
            CGSize(width: width, height: .greatestFiniteMagnitude), nil
        )
        text.draw(in: CGRect(x: x, y: y, width: width, height: suggestedSize.height), withAttributes: attrs)
        return y + suggestedSize.height + 4
    }

    private func drawDivider(at y: CGFloat, x: CGFloat, width: CGFloat, context: UIGraphicsPDFRendererContext) -> CGFloat {
        let ctx = context.cgContext
        ctx.setStrokeColor(UIColor.separator.cgColor)
        ctx.setLineWidth(0.5)
        ctx.move(to: CGPoint(x: x, y: y))
        ctx.addLine(to: CGPoint(x: x + width, y: y))
        ctx.strokePath()
        return y
    }

    private func formatDate(_ date: Date) -> String {
        let fmt = DateFormatter()
        fmt.dateStyle = .medium
        fmt.timeStyle = .short
        return fmt.string(from: date)
    }

    private func formatMinutes(_ mins: Double) -> String {
        if mins < 1 { return "< 1 min" }
        if mins < 60 { return String(format: "%.0f min", mins) }
        let hours = Int(mins) / 60
        let remaining = Int(mins) % 60
        return "\(hours)h \(remaining)m"
    }
}
