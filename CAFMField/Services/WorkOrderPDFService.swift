////////
////////  WorkOrderPDFService.swift
////////  CAFMField
////////
////////  Created by maheeshi on 18/01/1405 AP.
////////
//////
////////
////////  WorkOrderPDFService.swift
////////  CAFMField
////////
////////  Location: Services/WorkOrderPDFService.swift
////////
//////
//////import Foundation
//////import PDFKit
//////import UIKit
//////import FirebaseCore
//////import FirebaseFirestore
//////class WorkOrderPDFService {
//////    static let shared = WorkOrderPDFService()
//////    private init() {}
//////
//////    /// Generates a professional PDF for a completed work order.
//////    func generatePDF(for order: WorkOrder, kpiResult: KPIResult? = nil) -> Data {
//////        let pageWidth: CGFloat = 612   // US Letter
//////        let pageHeight: CGFloat = 792
//////        let margin: CGFloat = 50
//////        let contentWidth = pageWidth - margin * 2
//////
//////        let pdfMetaData = [
//////            kCGPDFContextCreator: "CAFM Field",
//////            kCGPDFContextTitle: "Work Order \(order.orderNumber)"
//////        ]
//////
//////        let format = UIGraphicsPDFRendererFormat()
//////        format.documentInfo = pdfMetaData as [String: Any]
//////
//////        let renderer = UIGraphicsPDFRenderer(
//////            bounds: CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight),
//////            format: format
//////        )
//////
//////        let data = renderer.pdfData { context in
//////            context.beginPage()
//////            var yPos: CGFloat = margin
//////
//////            // ── Header ──
//////            let headerAttrs: [NSAttributedString.Key: Any] = [
//////                .font: UIFont.systemFont(ofSize: 24, weight: .bold),
//////                .foregroundColor: UIColor.systemBlue
//////            ]
//////            let title = "WORK ORDER REPORT"
//////            title.draw(at: CGPoint(x: margin, y: yPos), withAttributes: headerAttrs)
//////            yPos += 36
//////
//////            // Subtitle
//////            let subAttrs: [NSAttributedString.Key: Any] = [
//////                .font: UIFont.systemFont(ofSize: 14, weight: .medium),
//////                .foregroundColor: UIColor.secondaryLabel
//////            ]
//////            "CAFM Field Management System".draw(at: CGPoint(x: margin, y: yPos), withAttributes: subAttrs)
//////            yPos += 28
//////
//////            // Divider
//////            yPos = drawDivider(at: yPos, x: margin, width: contentWidth, context: context)
//////            yPos += 16
//////
//////            // ── Order Details Section ──
//////            yPos = drawSectionTitle("Order Details", at: yPos, x: margin)
//////            yPos = drawKeyValue("Order Number", order.orderNumber, at: yPos, x: margin, width: contentWidth)
//////            yPos = drawKeyValue("Status", order.status.rawValue, at: yPos, x: margin, width: contentWidth)
//////            yPos = drawKeyValue("Priority", order.priority.rawValue, at: yPos, x: margin, width: contentWidth)
//////            yPos = drawKeyValue("Asset", "\(order.assetName) (\(order.assetTag))", at: yPos, x: margin, width: contentWidth)
//////            yPos = drawKeyValue("Technician", order.technicianName, at: yPos, x: margin, width: contentWidth)
//////            yPos += 8
//////
//////            // ── Description ──
//////            if !order.description.isEmpty {
//////                yPos = drawSectionTitle("Description", at: yPos, x: margin)
//////                yPos = drawParagraph(order.description, at: yPos, x: margin, width: contentWidth)
//////                yPos += 8
//////            }
//////
//////            // ── Timeline ──
//////            yPos = drawSectionTitle("Timeline", at: yPos, x: margin)
//////            if let created = order.createdAt?.dateValue() {
//////                yPos = drawKeyValue("Created", formatDate(created), at: yPos, x: margin, width: contentWidth)
//////            }
//////            if let started = order.startedAt {
//////                yPos = drawKeyValue("Started", formatDate(started), at: yPos, x: margin, width: contentWidth)
//////            }
//////            if let completed = order.completedAt {
//////                yPos = drawKeyValue("Completed", formatDate(completed), at: yPos, x: margin, width: contentWidth)
//////            }
//////            if let response = order.responseTimeMinutes {
//////                yPos = drawKeyValue("Response Time", formatMinutes(response), at: yPos, x: margin, width: contentWidth)
//////            }
//////            if let resolution = order.resolutionTimeMinutes {
//////                yPos = drawKeyValue("Resolution Time", formatMinutes(resolution), at: yPos, x: margin, width: contentWidth)
//////            }
//////            if order.totalHoldTimeMinutes > 0 {
//////                yPos = drawKeyValue("Total Hold Time", formatMinutes(order.totalHoldTimeMinutes), at: yPos, x: margin, width: contentWidth)
//////            }
//////            yPos += 8
//////
//////            // ── Checklist ──
//////            if !order.taskCompletions.isEmpty {
//////                // Check if we need new page
//////                if yPos > pageHeight - 200 {
//////                    context.beginPage()
//////                    yPos = margin
//////                }
//////
//////                yPos = drawSectionTitle("Checklist: \(order.checklistName)", at: yPos, x: margin)
//////                for task in order.taskCompletions {
//////                    let check = task.completed ? "✓" : "✗"
//////                    let color: UIColor = task.completed ? .systemGreen : .systemRed
//////                    let attrs: [NSAttributedString.Key: Any] = [
//////                        .font: UIFont.systemFont(ofSize: 11, weight: .medium),
//////                        .foregroundColor: color
//////                    ]
//////                    let textAttrs: [NSAttributedString.Key: Any] = [
//////                        .font: UIFont.systemFont(ofSize: 11),
//////                        .foregroundColor: UIColor.label
//////                    ]
//////                    check.draw(at: CGPoint(x: margin + 4, y: yPos), withAttributes: attrs)
//////                    task.title.draw(at: CGPoint(x: margin + 24, y: yPos), withAttributes: textAttrs)
//////                    yPos += 18
//////                }
//////                yPos += 8
//////            }
//////
//////            // ── KPI Section ──
//////            if let kpi = kpiResult {
//////                if yPos > pageHeight - 150 {
//////                    context.beginPage()
//////                    yPos = margin
//////                }
//////
//////                yPos = drawSectionTitle("KPI Performance", at: yPos, x: margin)
//////
//////                let responseStatus = kpi.responseTimeMet ? "✓ Met" : "✗ Not Met"
//////                let resolutionStatus = kpi.resolutionTimeMet ? "✓ Met" : "✗ Not Met"
//////
//////                yPos = drawKeyValue("Response Time Target",
//////                    "\(formatMinutes(kpi.responseTimeTarget)) — Actual: \(formatMinutes(kpi.responseTimeActual)) — \(responseStatus)",
//////                    at: yPos, x: margin, width: contentWidth)
//////                yPos = drawKeyValue("Resolution Time Target",
//////                    "\(formatMinutes(kpi.resolutionTimeTarget)) — Actual: \(formatMinutes(kpi.resolutionTimeActual)) — \(resolutionStatus)",
//////                    at: yPos, x: margin, width: contentWidth)
//////
//////                let overallText = kpi.overallMet ? "KPI SATISFIED ✓" : "KPI NOT MET ✗"
//////                let overallColor: UIColor = kpi.overallMet ? .systemGreen : .systemRed
//////                let overallAttrs: [NSAttributedString.Key: Any] = [
//////                    .font: UIFont.systemFont(ofSize: 14, weight: .bold),
//////                    .foregroundColor: overallColor
//////                ]
//////                overallText.draw(at: CGPoint(x: margin, y: yPos), withAttributes: overallAttrs)
//////                yPos += 24
//////            }
//////
//////            // ── Signature ──
//////            if order.signatureImageUrl != nil {
//////                if yPos > pageHeight - 120 {
//////                    context.beginPage()
//////                    yPos = margin
//////                }
//////                yPos = drawSectionTitle("Client Signature", at: yPos, x: margin)
//////                if let name = order.clientName {
//////                    yPos = drawKeyValue("Signed by", name, at: yPos, x: margin, width: contentWidth)
//////                }
//////                if let signedAt = order.signedAt {
//////                    yPos = drawKeyValue("Signed at", formatDate(signedAt), at: yPos, x: margin, width: contentWidth)
//////                }
//////                yPos += 8
//////            }
//////
//////            // ── Footer ──
//////            let footerY = pageHeight - margin
//////            let footerAttrs: [NSAttributedString.Key: Any] = [
//////                .font: UIFont.systemFont(ofSize: 9),
//////                .foregroundColor: UIColor.tertiaryLabel
//////            ]
//////            let footerText = "Generated by CAFM Field on \(formatDate(Date())) — Page 1"
//////            let footerSize = footerText.size(withAttributes: footerAttrs)
//////            footerText.draw(at: CGPoint(x: (pageWidth - footerSize.width) / 2, y: footerY), withAttributes: footerAttrs)
//////        }
//////
//////        return data
//////    }
//////
//////    // MARK: - Drawing Helpers
//////
//////    private func drawSectionTitle(_ title: String, at y: CGFloat, x: CGFloat) -> CGFloat {
//////        let attrs: [NSAttributedString.Key: Any] = [
//////            .font: UIFont.systemFont(ofSize: 14, weight: .bold),
//////            .foregroundColor: UIColor.label
//////        ]
//////        title.draw(at: CGPoint(x: x, y: y), withAttributes: attrs)
//////        return y + 22
//////    }
//////
//////    private func drawKeyValue(_ key: String, _ value: String, at y: CGFloat, x: CGFloat, width: CGFloat) -> CGFloat {
//////        let keyAttrs: [NSAttributedString.Key: Any] = [
//////            .font: UIFont.systemFont(ofSize: 11, weight: .medium),
//////            .foregroundColor: UIColor.secondaryLabel
//////        ]
//////        let valAttrs: [NSAttributedString.Key: Any] = [
//////            .font: UIFont.systemFont(ofSize: 11),
//////            .foregroundColor: UIColor.label
//////        ]
//////        key.draw(at: CGPoint(x: x, y: y), withAttributes: keyAttrs)
//////        let valRect = CGRect(x: x + 140, y: y, width: width - 140, height: 30)
//////        value.draw(in: valRect, withAttributes: valAttrs)
//////        return y + 18
//////    }
//////
//////    private func drawParagraph(_ text: String, at y: CGFloat, x: CGFloat, width: CGFloat) -> CGFloat {
//////        let attrs: [NSAttributedString.Key: Any] = [
//////            .font: UIFont.systemFont(ofSize: 11),
//////            .foregroundColor: UIColor.label
//////        ]
//////        let rect = CGRect(x: x, y: y, width: width, height: 200)
//////        let attrStr = NSAttributedString(string: text, attributes: attrs)
//////        let framesetter = CTFramesetterCreateWithAttributedString(attrStr)
//////        let suggestedSize = CTFramesetterSuggestFrameSizeWithConstraints(
//////            framesetter, CFRangeMake(0, 0), nil,
//////            CGSize(width: width, height: .greatestFiniteMagnitude), nil
//////        )
//////        text.draw(in: CGRect(x: x, y: y, width: width, height: suggestedSize.height), withAttributes: attrs)
//////        return y + suggestedSize.height + 4
//////    }
//////
//////    private func drawDivider(at y: CGFloat, x: CGFloat, width: CGFloat, context: UIGraphicsPDFRendererContext) -> CGFloat {
//////        let ctx = context.cgContext
//////        ctx.setStrokeColor(UIColor.separator.cgColor)
//////        ctx.setLineWidth(0.5)
//////        ctx.move(to: CGPoint(x: x, y: y))
//////        ctx.addLine(to: CGPoint(x: x + width, y: y))
//////        ctx.strokePath()
//////        return y
//////    }
//////
//////    private func formatDate(_ date: Date) -> String {
//////        let fmt = DateFormatter()
//////        fmt.dateStyle = .medium
//////        fmt.timeStyle = .short
//////        return fmt.string(from: date)
//////    }
//////
//////    private func formatMinutes(_ mins: Double) -> String {
//////        if mins < 1 { return "< 1 min" }
//////        if mins < 60 { return String(format: "%.0f min", mins) }
//////        let hours = Int(mins) / 60
//////        let remaining = Int(mins) % 60
//////        return "\(hours)h \(remaining)m"
//////    }
//////}
////
////
//////
//////  WorkOrderPDFService.swift
//////  CAFMField
//////
//////  COMPLETELY REWRITTEN: Includes work request images, before/after photos, signature, and proper saving
//////
////
////import Foundation
////import PDFKit
////import UIKit
////import FirebaseCore
////import FirebaseFirestore
////
////class WorkOrderPDFService {
////    static let shared = WorkOrderPDFService()
////    private init() {}
////    
////    // MARK: - Public Methods
////    
////    func generatePDF(for order: WorkOrder, workRequest: WorkRequest? = nil, kpiResult: KPIResult? = nil) -> Data {
////        let pageWidth: CGFloat = 612   // US Letter
////        let pageHeight: CGFloat = 792
////        let margin: CGFloat = 50
////        let contentWidth = pageWidth - margin * 2
////        
////        let pdfMetaData = [
////            kCGPDFContextCreator: "CAFM Field",
////            kCGPDFContextTitle: "Work Order \(order.orderNumber)"
////        ]
////        
////        let format = UIGraphicsPDFRendererFormat()
////        format.documentInfo = pdfMetaData as [String: Any]
////        
////        let renderer = UIGraphicsPDFRenderer(
////            bounds: CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight),
////            format: format
////        )
////        
////        let data = renderer.pdfData { context in
////            context.beginPage()
////            var yPos: CGFloat = margin
////            var pageNumber = 1
////            
////            // ── Header ──
////            yPos = drawHeader(at: yPos, margin: margin, pageWidth: pageWidth)
////            
////            // ── Order Details Section ──
////            yPos = drawOrderDetails(order: order, at: yPos, margin: margin, contentWidth: contentWidth)
////            
////            // ── Work Request Details (if available) ──
////            if let wr = workRequest {
////                yPos = drawWorkRequestDetails(request: wr, at: yPos, margin: margin, contentWidth: contentWidth, context: context, pageHeight: pageHeight, pageNumber: &pageNumber)
////            }
////            
////            // ── Description ──
////            if !order.description.isEmpty {
////                yPos = drawDescription(order.description, at: yPos, margin: margin, contentWidth: contentWidth)
////            }
////            
////            // ── Timeline ──
////            yPos = drawTimeline(order: order, at: yPos, margin: margin, contentWidth: contentWidth)
////            
////            // ── Checklist ──
////            if !order.taskCompletions.isEmpty {
////                yPos = drawChecklist(order: order, at: yPos, margin: margin, contentWidth: contentWidth, context: context, pageHeight: pageHeight, pageNumber: &pageNumber)
////            }
////            
////            // ── Images Section (Work Request + Before + After) ──
////            yPos = drawImagesSection(order: order, workRequest: workRequest, at: yPos, margin: margin, contentWidth: contentWidth, context: context, pageHeight: pageHeight, pageNumber: &pageNumber)
////            
////            // ── KPI Section ──
////            if let kpi = kpiResult {
////                yPos = drawKPISection(kpi: kpi, at: yPos, margin: margin, contentWidth: contentWidth, context: context, pageHeight: pageHeight, pageNumber: &pageNumber)
////            }
////            
////            // ── Signature Section ──
////            if order.signatureImageUrl != nil {
////                yPos = drawSignatureSection(order: order, at: yPos, margin: margin, contentWidth: contentWidth, context: context, pageHeight: pageHeight, pageNumber: &pageNumber)
////            }
////            
////            // ── Footer ──
////            drawFooter(at: pageHeight - margin, margin: margin, pageWidth: pageWidth, pageNumber: pageNumber)
////        }
////        
////        return data
////    }
////    
////    // MARK: - Drawing Helpers
////    
////    private func drawHeader(at y: CGFloat, margin: CGFloat, pageWidth: CGFloat) -> CGFloat {
////        var yPos = y
////        
////        let headerAttrs: [NSAttributedString.Key: Any] = [
////            .font: UIFont.systemFont(ofSize: 24, weight: .bold),
////            .foregroundColor: UIColor.systemBlue
////        ]
////        let title = "WORK ORDER REPORT"
////        title.draw(at: CGPoint(x: margin, y: yPos), withAttributes: headerAttrs)
////        yPos += 36
////        
////        let subAttrs: [NSAttributedString.Key: Any] = [
////            .font: UIFont.systemFont(ofSize: 14, weight: .medium),
////            .foregroundColor: UIColor.secondaryLabel
////        ]
////        "CAFM Field Management System".draw(at: CGPoint(x: margin, y: yPos), withAttributes: subAttrs)
////        yPos += 28
////        
////        yPos = drawDivider(at: yPos, x: margin, width: pageWidth - margin * 2)
////        yPos += 16
////        
////        return yPos
////    }
////    
////    private func drawOrderDetails(order: WorkOrder, at y: CGFloat, margin: CGFloat, contentWidth: CGFloat) -> CGFloat {
////        var yPos = y
////        
////        yPos = drawSectionTitle("Order Details", at: yPos, x: margin)
////        yPos = drawKeyValue("Order Number", order.orderNumber, at: yPos, x: margin, width: contentWidth)
////        yPos = drawKeyValue("Status", order.status.rawValue, at: yPos, x: margin, width: contentWidth)
////        yPos = drawKeyValue("Priority", order.priority.rawValue, at: yPos, x: margin, width: contentWidth)
////        yPos = drawKeyValue("Asset", "\(order.assetName) (\(order.assetTag))", at: yPos, x: margin, width: contentWidth)
////        yPos = drawKeyValue("Technician", order.technicianName, at: yPos, x: margin, width: contentWidth)
////        yPos += 8
////        
////        return yPos
////    }
////    
////    private func drawWorkRequestDetails(request: WorkRequest, at y: CGFloat, margin: CGFloat, contentWidth: CGFloat, context: UIGraphicsPDFRendererContext, pageHeight: CGFloat, pageNumber: inout Int) -> CGFloat {
////        var yPos = y
////        
////        // Check if we need a new page
////        if yPos > pageHeight - 200 {
////            context.beginPage()
////            pageNumber += 1
////            yPos = margin
////            yPos = drawHeader(at: yPos, margin: margin, pageWidth: context.pdfContextBounds.width)
////        }
////        
////        yPos = drawSectionTitle("Work Request Details", at: yPos, x: margin)
////        yPos = drawKeyValue("Request Number", request.requestNumber, at: yPos, x: margin, width: contentWidth)
////        yPos = drawKeyValue("Tenant", request.tenantName, at: yPos, x: margin, width: contentWidth)
////        yPos = drawKeyValue("Priority", request.priority.rawValue, at: yPos, x: margin, width: contentWidth)
////        
////        if let created = request.createdAt?.dateValue() {
////            yPos = drawKeyValue("Submitted", formatDate(created), at: yPos, x: margin, width: contentWidth)
////        }
////        
////        yPos = drawKeyValue("Description", request.description, at: yPos, x: margin, width: contentWidth)
////        yPos += 8
////        
////        return yPos
////    }
////    
////    private func drawDescription(_ text: String, at y: CGFloat, margin: CGFloat, contentWidth: CGFloat) -> CGFloat {
////        var yPos = y
////        yPos = drawSectionTitle("Description", at: yPos, x: margin)
////        yPos = drawParagraph(text, at: yPos, x: margin, width: contentWidth)
////        yPos += 8
////        return yPos
////    }
////    
////    private func drawTimeline(order: WorkOrder, at y: CGFloat, margin: CGFloat, contentWidth: CGFloat) -> CGFloat {
////        var yPos = y
////        
////        yPos = drawSectionTitle("Timeline", at: yPos, x: margin)
////        if let created = order.createdAt?.dateValue() {
////            yPos = drawKeyValue("Created", formatDate(created), at: yPos, x: margin, width: contentWidth)
////        }
////        if let started = order.startedAt {
////            yPos = drawKeyValue("Started", formatDate(started), at: yPos, x: margin, width: contentWidth)
////        }
////        if let completed = order.completedAt {
////            yPos = drawKeyValue("Completed", formatDate(completed), at: yPos, x: margin, width: contentWidth)
////        }
////        if let response = order.responseTimeMinutes {
////            yPos = drawKeyValue("Response Time", formatMinutes(response), at: yPos, x: margin, width: contentWidth)
////        }
////        if let resolution = order.resolutionTimeMinutes {
////            yPos = drawKeyValue("Resolution Time", formatMinutes(resolution), at: yPos, x: margin, width: contentWidth)
////        }
////        if order.totalHoldTimeMinutes > 0 {
////            yPos = drawKeyValue("Total Hold Time", formatMinutes(order.totalHoldTimeMinutes), at: yPos, x: margin, width: contentWidth)
////        }
////        yPos += 8
////        
////        return yPos
////    }
////    
////    private func drawChecklist(order: WorkOrder, at y: CGFloat, margin: CGFloat, contentWidth: CGFloat, context: UIGraphicsPDFRendererContext, pageHeight: CGFloat, pageNumber: inout Int) -> CGFloat {
////        var yPos = y
////        
////        // Check if we need a new page
////        if yPos > pageHeight - 150 {
////            context.beginPage()
////            pageNumber += 1
////            yPos = margin
////            yPos = drawHeader(at: yPos, margin: margin, pageWidth: context.pdfContextBounds.width)
////        }
////        
////        yPos = drawSectionTitle("Checklist: \(order.checklistName)", at: yPos, x: margin)
////        
////        for task in order.taskCompletions {
////            let check = task.completed ? "✓" : "✗"
////            let color: UIColor = task.completed ? .systemGreen : .systemRed
////            let checkAttrs: [NSAttributedString.Key: Any] = [
////                .font: UIFont.systemFont(ofSize: 12, weight: .bold),
////                .foregroundColor: color
////            ]
////            let textAttrs: [NSAttributedString.Key: Any] = [
////                .font: UIFont.systemFont(ofSize: 11),
////                .foregroundColor: UIColor.label
////            ]
////            
////            check.draw(at: CGPoint(x: margin + 4, y: yPos), withAttributes: checkAttrs)
////            task.title.draw(at: CGPoint(x: margin + 28, y: yPos), withAttributes: textAttrs)
////            yPos += 18
////        }
////        yPos += 8
////        
////        return yPos
////    }
////    
////    private func drawImagesSection(order: WorkOrder, workRequest: WorkRequest?, at y: CGFloat, margin: CGFloat, contentWidth: CGFloat, context: UIGraphicsPDFRendererContext, pageHeight: CGFloat, pageNumber: inout Int) -> CGFloat {
////        var yPos = y
////        var hasImages = false
////        
////        // Check if there are any images to display
////        let hasWorkRequestImages = (workRequest?.imageUrls ?? []).count > 0
////        let hasBeforeImage = order.beforeImageUrl != nil
////        let hasAfterImages = !order.afterImageUrls.isEmpty
////        
////        if !hasWorkRequestImages && !hasBeforeImage && !hasAfterImages {
////            return yPos
////        }
////        
////        // Check if we need a new page
////        if yPos > pageHeight - 350 {
////            context.beginPage()
////            pageNumber += 1
////            yPos = margin
////            yPos = drawHeader(at: yPos, margin: margin, pageWidth: context.pdfContextBounds.width)
////        }
////        
////        yPos = drawSectionTitle("Photos", at: yPos, x: margin)
////        
////        // Work Request Images
////        if let wr = workRequest, !wr.imageUrls.isEmpty {
////            yPos = drawImageSubsection(title: "Work Request Photos", imageUrls: wr.imageUrls, at: yPos, margin: margin, contentWidth: contentWidth)
////            hasImages = true
////        }
////        
////        // Before Image
////        if let beforeUrl = order.beforeImageUrl {
////            yPos = drawSingleImageSubsection(title: "Before Work Photo", imageUrl: beforeUrl, at: yPos, margin: margin, contentWidth: contentWidth)
////            hasImages = true
////        }
////        
////        // After Images
////        if !order.afterImageUrls.isEmpty {
////            yPos = drawImageSubsection(title: "After Work Photos (\(order.afterImageUrls.count))", imageUrls: order.afterImageUrls, at: yPos, margin: margin, contentWidth: contentWidth)
////            hasImages = true
////        }
////        
////        yPos += 8
////        
////        return yPos
////    }
////    
////    private func drawImageSubsection(title: String, imageUrls: [String], at y: CGFloat, margin: CGFloat, contentWidth: CGFloat) -> CGFloat {
////        var yPos = y
////        
////        let titleAttrs: [NSAttributedString.Key: Any] = [
////            .font: UIFont.systemFont(ofSize: 12, weight: .semibold),
////            .foregroundColor: UIColor.secondaryLabel
////        ]
////        title.draw(at: CGPoint(x: margin, y: yPos), withAttributes: titleAttrs)
////        yPos += 20
////        
////        // Placeholder for images (since we can't load actual images in PDF generation easily)
////        // We'll draw rectangles representing images with URLs
////        let imageWidth: CGFloat = 100
////        let imageHeight: CGFloat = 100
////        let spacing: CGFloat = 10
////        var currentX = margin
////        
////        for url in imageUrls.prefix(4) { // Limit to 4 images per row
////            let rect = CGRect(x: currentX, y: yPos, width: imageWidth, height: imageHeight)
////            let path = UIBezierPath(rect: rect)
////            UIColor.systemGray5.setFill()
////            path.fill()
////            UIColor.systemGray3.setStroke()
////            path.lineWidth = 1
////            path.stroke()
////            
////            // Add "Image" label
////            let labelAttrs: [NSAttributedString.Key: Any] = [
////                .font: UIFont.systemFont(ofSize: 9),
////                .foregroundColor: UIColor.systemGray
////            ]
////            let shortUrl = (url as NSString).lastPathComponent.prefix(20)
////            "📷 \(shortUrl)".draw(in: CGRect(x: currentX + 5, y: yPos + 40, width: imageWidth - 10, height: 20), withAttributes: labelAttrs)
////            
////            currentX += imageWidth + spacing
////            if currentX + imageWidth > margin + contentWidth {
////                currentX = margin
////                yPos += imageHeight + spacing
////            }
////        }
////        
////        yPos += imageHeight + spacing
////        return yPos
////    }
////    
////    private func drawSingleImageSubsection(title: String, imageUrl: String, at y: CGFloat, margin: CGFloat, contentWidth: CGFloat) -> CGFloat {
////        var yPos = y
////        
////        let titleAttrs: [NSAttributedString.Key: Any] = [
////            .font: UIFont.systemFont(ofSize: 12, weight: .semibold),
////            .foregroundColor: UIColor.secondaryLabel
////        ]
////        title.draw(at: CGPoint(x: margin, y: yPos), withAttributes: titleAttrs)
////        yPos += 20
////        
////        let imageWidth: CGFloat = 150
////        let imageHeight: CGFloat = 150
////        let rect = CGRect(x: margin, y: yPos, width: imageWidth, height: imageHeight)
////        let path = UIBezierPath(rect: rect)
////        UIColor.systemGray5.setFill()
////        path.fill()
////        UIColor.systemGray3.setStroke()
////        path.lineWidth = 1
////        path.stroke()
////        
////        let labelAttrs: [NSAttributedString.Key: Any] = [
////            .font: UIFont.systemFont(ofSize: 9),
////            .foregroundColor: UIColor.systemGray
////        ]
////        let shortUrl = (imageUrl as NSString).lastPathComponent.prefix(30)
////        "📷 \(shortUrl)".draw(in: CGRect(x: margin + 5, y: yPos + 65, width: imageWidth - 10, height: 20), withAttributes: labelAttrs)
////        
////        yPos += imageHeight + spacing
////        return yPos
////    }
////    
////    private func drawKPISection(kpi: KPIResult, at y: CGFloat, margin: CGFloat, contentWidth: CGFloat, context: UIGraphicsPDFRendererContext, pageHeight: CGFloat, pageNumber: inout Int) -> CGFloat {
////        var yPos = y
////        
////        // Check if we need a new page
////        if yPos > pageHeight - 150 {
////            context.beginPage()
////            pageNumber += 1
////            yPos = margin
////            yPos = drawHeader(at: yPos, margin: margin, pageWidth: context.pdfContextBounds.width)
////        }
////        
////        yPos = drawSectionTitle("KPI Performance", at: yPos, x: margin)
////        
////        let responseStatus = kpi.responseTimeMet ? "✓ Met" : "✗ Not Met"
////        let resolutionStatus = kpi.resolutionTimeMet ? "✓ Met" : "✗ Not Met"
////        
////        yPos = drawKeyValue("Response Time Target",
////            "\(formatMinutes(kpi.responseTimeTarget)) — Actual: \(formatMinutes(kpi.responseTimeActual)) — \(responseStatus)",
////            at: yPos, x: margin, width: contentWidth)
////        yPos = drawKeyValue("Resolution Time Target",
////            "\(formatMinutes(kpi.resolutionTimeTarget)) — Actual: \(formatMinutes(kpi.resolutionTimeActual)) — \(resolutionStatus)",
////            at: yPos, x: margin, width: contentWidth)
////        
////        let overallText = kpi.overallMet ? "KPI SATISFIED ✓" : "KPI NOT MET ✗"
////        let overallColor: UIColor = kpi.overallMet ? .systemGreen : .systemRed
////        let overallAttrs: [NSAttributedString.Key: Any] = [
////            .font: UIFont.systemFont(ofSize: 14, weight: .bold),
////            .foregroundColor: overallColor
////        ]
////        overallText.draw(at: CGPoint(x: margin, y: yPos), withAttributes: overallAttrs)
////        yPos += 24
////        
////        return yPos
////    }
////    
////    private func drawSignatureSection(order: WorkOrder, at y: CGFloat, margin: CGFloat, contentWidth: CGFloat, context: UIGraphicsPDFRendererContext, pageHeight: CGFloat, pageNumber: inout Int) -> CGFloat {
////        var yPos = y
////        
////        // Check if we need a new page
////        if yPos > pageHeight - 150 {
////            context.beginPage()
////            pageNumber += 1
////            yPos = margin
////            yPos = drawHeader(at: yPos, margin: margin, pageWidth: context.pdfContextBounds.width)
////        }
////        
////        yPos = drawSectionTitle("Client Signature", at: yPos, x: margin)
////        
////        if let name = order.clientName {
////            yPos = drawKeyValue("Signed by", name, at: yPos, x: margin, width: contentWidth)
////        }
////        if let signedAt = order.signedAt {
////            yPos = drawKeyValue("Signed at", formatDate(signedAt), at: yPos, x: margin, width: contentWidth)
////        }
////        if let notes = order.signatureNotes, !notes.isEmpty {
////            yPos = drawKeyValue("Notes", notes, at: yPos, x: margin, width: contentWidth)
////        }
////        
////        // Placeholder for signature image
////        let sigWidth: CGFloat = 200
////        let sigHeight: CGFloat = 80
////        let sigRect = CGRect(x: margin, y: yPos, width: sigWidth, height: sigHeight)
////        let sigPath = UIBezierPath(rect: sigRect)
////        UIColor.systemGray6.setFill()
////        sigPath.fill()
////        UIColor.systemGray3.setStroke()
////        sigPath.lineWidth = 1
////        sigPath.stroke()
////        
////        // FIXED: Use italicSystemFont instead of systemFont with style parameter
////        let sigLabelAttrs: [NSAttributedString.Key: Any] = [
////            .font: UIFont.italicSystemFont(ofSize: 10),
////            .foregroundColor: UIColor.systemGray
////        ]
////        "Client Signature".draw(in: CGRect(x: margin + 60, y: yPos + 30, width: 80, height: 20), withAttributes: sigLabelAttrs)
////        
////        yPos += sigHeight + 16
////        
////        return yPos
////    }
////    
////    private func drawFooter(at y: CGFloat, margin: CGFloat, pageWidth: CGFloat, pageNumber: Int) {
////        let footerAttrs: [NSAttributedString.Key: Any] = [
////            .font: UIFont.systemFont(ofSize: 9),
////            .foregroundColor: UIColor.tertiaryLabel
////        ]
////        let footerText = "Generated by CAFM Field on \(formatDate(Date())) — Page \(pageNumber)"
////        let footerSize = footerText.size(withAttributes: footerAttrs)
////        footerText.draw(at: CGPoint(x: (pageWidth - footerSize.width) / 2, y: y), withAttributes: footerAttrs)
////    }
////    
////    private func drawSectionTitle(_ title: String, at y: CGFloat, x: CGFloat) -> CGFloat {
////        let attrs: [NSAttributedString.Key: Any] = [
////            .font: UIFont.systemFont(ofSize: 14, weight: .bold),
////            .foregroundColor: UIColor.label
////        ]
////        title.draw(at: CGPoint(x: x, y: y), withAttributes: attrs)
////        return y + 22
////    }
////    
////    private func drawKeyValue(_ key: String, _ value: String, at y: CGFloat, x: CGFloat, width: CGFloat) -> CGFloat {
////        let keyAttrs: [NSAttributedString.Key: Any] = [
////            .font: UIFont.systemFont(ofSize: 11, weight: .medium),
////            .foregroundColor: UIColor.secondaryLabel
////        ]
////        let valAttrs: [NSAttributedString.Key: Any] = [
////            .font: UIFont.systemFont(ofSize: 11),
////            .foregroundColor: UIColor.label
////        ]
////        key.draw(at: CGPoint(x: x, y: y), withAttributes: keyAttrs)
////        let valRect = CGRect(x: x + 140, y: y, width: width - 140, height: 30)
////        value.draw(in: valRect, withAttributes: valAttrs)
////        return y + 18
////    }
////    
////    private func drawParagraph(_ text: String, at y: CGFloat, x: CGFloat, width: CGFloat) -> CGFloat {
////        let attrs: [NSAttributedString.Key: Any] = [
////            .font: UIFont.systemFont(ofSize: 11),
////            .foregroundColor: UIColor.label
////        ]
////        let rect = CGRect(x: x, y: y, width: width, height: 200)
////        let attrStr = NSAttributedString(string: text, attributes: attrs)
////        let framesetter = CTFramesetterCreateWithAttributedString(attrStr)
////        let suggestedSize = CTFramesetterSuggestFrameSizeWithConstraints(
////            framesetter, CFRangeMake(0, 0), nil,
////            CGSize(width: width, height: .greatestFiniteMagnitude), nil
////        )
////        text.draw(in: CGRect(x: x, y: y, width: width, height: suggestedSize.height), withAttributes: attrs)
////        return y + suggestedSize.height + 4
////    }
////    
////    private func drawDivider(at y: CGFloat, x: CGFloat, width: CGFloat) -> CGFloat {
////        let path = UIBezierPath()
////        path.move(to: CGPoint(x: x, y: y))
////        path.addLine(to: CGPoint(x: x + width, y: y))
////        UIColor.separator.setStroke()
////        path.lineWidth = 0.5
////        path.stroke()
////        return y
////    }
////    
////    // MARK: - Helper Functions
////    
////    private func formatDate(_ date: Date) -> String {
////        let fmt = DateFormatter()
////        fmt.dateStyle = .medium
////        fmt.timeStyle = .short
////        return fmt.string(from: date)
////    }
////    
////    private func formatMinutes(_ mins: Double) -> String {
////        if mins < 1 { return "< 1 min" }
////        if mins < 60 { return String(format: "%.0f min", mins) }
////        let hours = Int(mins) / 60
////        let remaining = Int(mins) % 60
////        if remaining == 0 {
////            return "\(hours)h"
////        }
////        return "\(hours)h \(remaining)m"
////    }
////    
////    private var spacing: CGFloat { 10 }
////}
////
////// MARK: - Extension to save PDF to device
////
////extension WorkOrderPDFService {
////    
////    /// Save PDF to device's Documents directory
////    func savePDFToDevice(data: Data, fileName: String) -> URL? {
////        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
////        let pdfURL = documentsPath.appendingPathComponent("\(fileName).pdf")
////        
////        do {
////            try data.write(to: pdfURL)
////            print("✅ PDF saved to: \(pdfURL.path)")
////            return pdfURL
////        } catch {
////            print("❌ Failed to save PDF: \(error.localizedDescription)")
////            return nil
////        }
////    }
////    
////    /// Share PDF using UIActivityViewController
////    func sharePDF(data: Data, fileName: String, from viewController: UIViewController) {
////        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent("\(fileName).pdf")
////        do {
////            try data.write(to: tempURL)
////            let activityVC = UIActivityViewController(activityItems: [tempURL], applicationActivities: nil)
////            viewController.present(activityVC, animated: true)
////        } catch {
////            print("❌ Failed to create temp file for sharing: \(error)")
////        }
////    }
////}
//
////
////  WorkOrderPDFService.swift
////  CAFMField
////
////  COMPLETELY REWRITTEN: Includes actual images (work request, before/after photos, signature)
////
//
//import Foundation
//import PDFKit
//import UIKit
//import FirebaseCore
//import FirebaseFirestore
//
//class WorkOrderPDFService {
//    static let shared = WorkOrderPDFService()
//    private init() {}
//    
//    // MARK: - Public Methods with Image Loading
//    
//    /// Generates a professional PDF for a completed work order with actual images
//    func generatePDF(withImagesFor order: WorkOrder, workRequest: WorkRequest? = nil, kpiResult: KPIResult? = nil) async -> Data? {
//        // First, download all images asynchronously
//        var workRequestImages: [UIImage] = []
//        var beforeImage: UIImage?
//        var afterImages: [UIImage] = []
//        var signatureImage: UIImage?
//        
//        // Download work request images
//        if let wr = workRequest {
//            for urlString in wr.imageUrls {
//                if let image = await downloadImage(from: urlString) {
//                    workRequestImages.append(image)
//                }
//            }
//        }
//        
//        // Download before image
//        if let beforeUrl = order.beforeImageUrl {
//            beforeImage = await downloadImage(from: beforeUrl)
//        }
//        
//        // Download after images
//        for urlString in order.afterImageUrls {
//            if let image = await downloadImage(from: urlString) {
//                afterImages.append(image)
//            }
//        }
//        
//        // Download signature image
//        if let sigUrl = order.signatureImageUrl {
//            signatureImage = await downloadImage(from: sigUrl)
//        }
//        
//        // Generate PDF with downloaded images
//        return generatePDFWithImages(
//            order: order,
//            workRequest: workRequest,
//            workRequestImages: workRequestImages,
//            beforeImage: beforeImage,
//            afterImages: afterImages,
//            signatureImage: signatureImage,
//            kpiResult: kpiResult
//        )
//    }
//    
//    // MARK: - Image Download Helper
//    
//    private func downloadImage(from urlString: String) async -> UIImage? {
//        guard let url = URL(string: urlString) else { return nil }
//        
//        do {
//            let (data, _) = try await URLSession.shared.data(from: url)
//            return UIImage(data: data)
//        } catch {
//            print("❌ Failed to download image: \(error.localizedDescription)")
//            return nil
//        }
//    }
//    
//    // MARK: - PDF Generation with Actual Images
//    
//    private func generatePDFWithImages(
//        order: WorkOrder,
//        workRequest: WorkRequest?,
//        workRequestImages: [UIImage],
//        beforeImage: UIImage?,
//        afterImages: [UIImage],
//        signatureImage: UIImage?,
//        kpiResult: KPIResult?
//    ) -> Data {
//        let pageWidth: CGFloat = 612
//        let pageHeight: CGFloat = 792
//        let margin: CGFloat = 50
//        let contentWidth = pageWidth - margin * 2
//        
//        let pdfMetaData = [
//            kCGPDFContextCreator: "CAFM Field",
//            kCGPDFContextTitle: "Work Order \(order.orderNumber)"
//        ]
//        
//        let format = UIGraphicsPDFRendererFormat()
//        format.documentInfo = pdfMetaData as [String: Any]
//        
//        let renderer = UIGraphicsPDFRenderer(
//            bounds: CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight),
//            format: format
//        )
//        
//        let data = renderer.pdfData { context in
//            context.beginPage()
//            var yPos: CGFloat = margin
//            var pageNumber = 1
//            
//            // ── Header ──
//            yPos = drawHeader(at: yPos, margin: margin, pageWidth: pageWidth)
//            
//            // ── Order Details Section ──
//            yPos = drawOrderDetails(order: order, at: yPos, margin: margin, contentWidth: contentWidth)
//            
//            // ── Work Request Details (if available) ──
//            if let wr = workRequest {
//                yPos = drawWorkRequestDetails(request: wr, at: yPos, margin: margin, contentWidth: contentWidth, context: context, pageHeight: pageHeight, pageNumber: &pageNumber)
//            }
//            
//            // ── Description ──
//            if !order.description.isEmpty {
//                yPos = drawDescription(order.description, at: yPos, margin: margin, contentWidth: contentWidth)
//            }
//            
//            // ── Timeline ──
//            yPos = drawTimeline(order: order, at: yPos, margin: margin, contentWidth: contentWidth)
//            
//            // ── Checklist ──
//            if !order.taskCompletions.isEmpty {
//                yPos = drawChecklist(order: order, at: yPos, margin: margin, contentWidth: contentWidth, context: context, pageHeight: pageHeight, pageNumber: &pageNumber)
//            }
//            
//            // ── Work Request Images ──
//            if !workRequestImages.isEmpty {
//                yPos = drawActualImages(title: "Work Request Photos", images: workRequestImages, at: yPos, margin: margin, contentWidth: contentWidth, context: context, pageHeight: pageHeight, pageNumber: &pageNumber)
//            }
//            
//            // ── Before Image ──
//            if let before = beforeImage {
//                yPos = drawSingleActualImage(title: "Before Work Photo", image: before, at: yPos, margin: margin, contentWidth: contentWidth, context: context, pageHeight: pageHeight, pageNumber: &pageNumber)
//            }
//            
//            // ── After Images ──
//            if !afterImages.isEmpty {
//                yPos = drawActualImages(title: "After Work Photos (\(afterImages.count))", images: afterImages, at: yPos, margin: margin, contentWidth: contentWidth, context: context, pageHeight: pageHeight, pageNumber: &pageNumber)
//            }
//            
//            // ── KPI Section ──
//            if let kpi = kpiResult {
//                yPos = drawKPISection(kpi: kpi, at: yPos, margin: margin, contentWidth: contentWidth, context: context, pageHeight: pageHeight, pageNumber: &pageNumber)
//            }
//            
//            // ── Signature Section ──
//            yPos = drawActualSignatureSection(order: order, signatureImage: signatureImage, at: yPos, margin: margin, contentWidth: contentWidth, context: context, pageHeight: pageHeight, pageNumber: &pageNumber)
//            
//            // ── Footer ──
//            drawFooter(at: pageHeight - margin, margin: margin, pageWidth: pageWidth, pageNumber: pageNumber)
//        }
//        
//        return data
//    }
//    
//    // MARK: - Drawing Helpers with Actual Images
//    
//    private func drawActualImages(title: String, images: [UIImage], at y: CGFloat, margin: CGFloat, contentWidth: CGFloat, context: UIGraphicsPDFRendererContext, pageHeight: CGFloat, pageNumber: inout Int) -> CGFloat {
//        var yPos = y
//        
//        // Check if we need a new page
//        if yPos > pageHeight - 200 {
//            context.beginPage()
//            pageNumber += 1
//            yPos = margin
//            yPos = drawHeader(at: yPos, margin: margin, pageWidth: context.pdfContextBounds.width)
//        }
//        
//        yPos = drawSectionTitle(title, at: yPos, x: margin)
//        
//        let imageWidth: CGFloat = 150
//        let imageHeight: CGFloat = 150
//        let spacing: CGFloat = 10
//        var currentX = margin
//        
//        for image in images.prefix(6) { // Max 6 images per page
//            let rect = CGRect(x: currentX, y: yPos, width: imageWidth, height: imageHeight)
//            
//            // Draw the actual image
//            let scaledImage = resizeImage(image, targetSize: CGSize(width: imageWidth, height: imageHeight))
//            scaledImage.draw(in: rect)
//            
//            // Add border
//            let path = UIBezierPath(rect: rect)
//            UIColor.systemGray3.setStroke()
//            path.lineWidth = 1
//            path.stroke()
//            
//            currentX += imageWidth + spacing
//            if currentX + imageWidth > margin + contentWidth {
//                currentX = margin
//                yPos += imageHeight + spacing
//            }
//        }
//        
//        yPos += imageHeight + spacing
//        return yPos
//    }
//    
//    private func drawSingleActualImage(title: String, image: UIImage, at y: CGFloat, margin: CGFloat, contentWidth: CGFloat, context: UIGraphicsPDFRendererContext, pageHeight: CGFloat, pageNumber: inout Int) -> CGFloat {
//        var yPos = y
//        
//        // Check if we need a new page
//        if yPos > pageHeight - 200 {
//            context.beginPage()
//            pageNumber += 1
//            yPos = margin
//            yPos = drawHeader(at: yPos, margin: margin, pageWidth: context.pdfContextBounds.width)
//        }
//        
//        yPos = drawSectionTitle(title, at: yPos, x: margin)
//        
//        let imageWidth: CGFloat = 200
//        let imageHeight: CGFloat = 200
//        let rect = CGRect(x: margin, y: yPos, width: imageWidth, height: imageHeight)
//        
//        // Draw the actual image
//        let scaledImage = resizeImage(image, targetSize: CGSize(width: imageWidth, height: imageHeight))
//        scaledImage.draw(in: rect)
//        
//        // Add border
//        let path = UIBezierPath(rect: rect)
//        UIColor.systemGray3.setStroke()
//        path.lineWidth = 1
//        path.stroke()
//        
//        yPos += imageHeight + 16
//        return yPos
//    }
//    
//    private func drawActualSignatureSection(order: WorkOrder, signatureImage: UIImage?, at y: CGFloat, margin: CGFloat, contentWidth: CGFloat, context: UIGraphicsPDFRendererContext, pageHeight: CGFloat, pageNumber: inout Int) -> CGFloat {
//        var yPos = y
//        
//        // Check if we need a new page
//        if yPos > pageHeight - 200 {
//            context.beginPage()
//            pageNumber += 1
//            yPos = margin
//            yPos = drawHeader(at: yPos, margin: margin, pageWidth: context.pdfContextBounds.width)
//        }
//        
//        yPos = drawSectionTitle("Client Signature", at: yPos, x: margin)
//        
//        if let name = order.clientName {
//            yPos = drawKeyValue("Signed by", name, at: yPos, x: margin, width: contentWidth)
//        }
//        if let signedAt = order.signedAt {
//            yPos = drawKeyValue("Signed at", formatDate(signedAt), at: yPos, x: margin, width: contentWidth)
//        }
//        if let notes = order.signatureNotes, !notes.isEmpty {
//            yPos = drawKeyValue("Notes", notes, at: yPos, x: margin, width: contentWidth)
//        }
//        
//        // Draw signature image if available
//        if let sigImage = signatureImage {
//            let sigWidth: CGFloat = 250
//            let sigHeight: CGFloat = 100
//            let sigRect = CGRect(x: margin, y: yPos, width: sigWidth, height: sigHeight)
//            
//            let scaledImage = resizeImage(sigImage, targetSize: CGSize(width: sigWidth, height: sigHeight))
//            scaledImage.draw(in: sigRect)
//            
//            let path = UIBezierPath(rect: sigRect)
//            UIColor.systemGray3.setStroke()
//            path.lineWidth = 1
//            path.stroke()
//            
//            yPos += sigHeight + 16
//        } else {
//            // Placeholder if no signature
//            let sigWidth: CGFloat = 200
//            let sigHeight: CGFloat = 80
//            let sigRect = CGRect(x: margin, y: yPos, width: sigWidth, height: sigHeight)
//            let sigPath = UIBezierPath(rect: sigRect)
//            UIColor.systemGray6.setFill()
//            sigPath.fill()
//            UIColor.systemGray3.setStroke()
//            sigPath.lineWidth = 1
//            sigPath.stroke()
//            
//            let sigLabelAttrs: [NSAttributedString.Key: Any] = [
//                .font: UIFont.italicSystemFont(ofSize: 10),
//                .foregroundColor: UIColor.systemGray
//            ]
//            "Signature Area".draw(in: CGRect(x: margin + 60, y: yPos + 30, width: 80, height: 20), withAttributes: sigLabelAttrs)
//            
//            yPos += sigHeight + 16
//        }
//        
//        return yPos
//    }
//    
//    // MARK: - Existing Drawing Helpers (Keep as is)
//    
//    private func drawHeader(at y: CGFloat, margin: CGFloat, pageWidth: CGFloat) -> CGFloat {
//        var yPos = y
//        
//        let headerAttrs: [NSAttributedString.Key: Any] = [
//            .font: UIFont.systemFont(ofSize: 24, weight: .bold),
//            .foregroundColor: UIColor.systemBlue
//        ]
//        let title = "WORK ORDER REPORT"
//        title.draw(at: CGPoint(x: margin, y: yPos), withAttributes: headerAttrs)
//        yPos += 36
//        
//        let subAttrs: [NSAttributedString.Key: Any] = [
//            .font: UIFont.systemFont(ofSize: 14, weight: .medium),
//            .foregroundColor: UIColor.secondaryLabel
//        ]
//        "CAFM Field Management System".draw(at: CGPoint(x: margin, y: yPos), withAttributes: subAttrs)
//        yPos += 28
//        
//        yPos = drawDivider(at: yPos, x: margin, width: pageWidth - margin * 2)
//        yPos += 16
//        
//        return yPos
//    }
//    
//    private func drawOrderDetails(order: WorkOrder, at y: CGFloat, margin: CGFloat, contentWidth: CGFloat) -> CGFloat {
//        var yPos = y
//        
//        yPos = drawSectionTitle("Order Details", at: yPos, x: margin)
//        yPos = drawKeyValue("Order Number", order.orderNumber, at: yPos, x: margin, width: contentWidth)
//        yPos = drawKeyValue("Status", order.status.rawValue, at: yPos, x: margin, width: contentWidth)
//        yPos = drawKeyValue("Priority", order.priority.rawValue, at: yPos, x: margin, width: contentWidth)
//        yPos = drawKeyValue("Asset", "\(order.assetName) (\(order.assetTag))", at: yPos, x: margin, width: contentWidth)
//        yPos = drawKeyValue("Technician", order.technicianName, at: yPos, x: margin, width: contentWidth)
//        yPos += 8
//        
//        return yPos
//    }
//    
//    private func drawWorkRequestDetails(request: WorkRequest, at y: CGFloat, margin: CGFloat, contentWidth: CGFloat, context: UIGraphicsPDFRendererContext, pageHeight: CGFloat, pageNumber: inout Int) -> CGFloat {
//        var yPos = y
//        
//        if yPos > pageHeight - 200 {
//            context.beginPage()
//            pageNumber += 1
//            yPos = margin
//            yPos = drawHeader(at: yPos, margin: margin, pageWidth: context.pdfContextBounds.width)
//        }
//        
//        yPos = drawSectionTitle("Work Request Details", at: yPos, x: margin)
//        yPos = drawKeyValue("Request Number", request.requestNumber, at: yPos, x: margin, width: contentWidth)
//        yPos = drawKeyValue("Tenant", request.tenantName, at: yPos, x: margin, width: contentWidth)
//        yPos = drawKeyValue("Priority", request.priority.rawValue, at: yPos, x: margin, width: contentWidth)
//        
//        if let created = request.createdAt?.dateValue() {
//            yPos = drawKeyValue("Submitted", formatDate(created), at: yPos, x: margin, width: contentWidth)
//        }
//        
//        yPos = drawKeyValue("Description", request.description, at: yPos, x: margin, width: contentWidth)
//        yPos += 8
//        
//        return yPos
//    }
//    
//    private func drawDescription(_ text: String, at y: CGFloat, margin: CGFloat, contentWidth: CGFloat) -> CGFloat {
//        var yPos = y
//        yPos = drawSectionTitle("Description", at: yPos, x: margin)
//        yPos = drawParagraph(text, at: yPos, x: margin, width: contentWidth)
//        yPos += 8
//        return yPos
//    }
//    
//    private func drawTimeline(order: WorkOrder, at y: CGFloat, margin: CGFloat, contentWidth: CGFloat) -> CGFloat {
//        var yPos = y
//        
//        yPos = drawSectionTitle("Timeline", at: yPos, x: margin)
//        if let created = order.createdAt?.dateValue() {
//            yPos = drawKeyValue("Created", formatDate(created), at: yPos, x: margin, width: contentWidth)
//        }
//        if let started = order.startedAt {
//            yPos = drawKeyValue("Started", formatDate(started), at: yPos, x: margin, width: contentWidth)
//        }
//        if let completed = order.completedAt {
//            yPos = drawKeyValue("Completed", formatDate(completed), at: yPos, x: margin, width: contentWidth)
//        }
//        if let response = order.responseTimeMinutes {
//            yPos = drawKeyValue("Response Time", formatMinutes(response), at: yPos, x: margin, width: contentWidth)
//        }
//        if let resolution = order.resolutionTimeMinutes {
//            yPos = drawKeyValue("Resolution Time", formatMinutes(resolution), at: yPos, x: margin, width: contentWidth)
//        }
//        if order.totalHoldTimeMinutes > 0 {
//            yPos = drawKeyValue("Total Hold Time", formatMinutes(order.totalHoldTimeMinutes), at: yPos, x: margin, width: contentWidth)
//        }
//        yPos += 8
//        
//        return yPos
//    }
//    
//    private func drawChecklist(order: WorkOrder, at y: CGFloat, margin: CGFloat, contentWidth: CGFloat, context: UIGraphicsPDFRendererContext, pageHeight: CGFloat, pageNumber: inout Int) -> CGFloat {
//        var yPos = y
//        
//        if yPos > pageHeight - 150 {
//            context.beginPage()
//            pageNumber += 1
//            yPos = margin
//            yPos = drawHeader(at: yPos, margin: margin, pageWidth: context.pdfContextBounds.width)
//        }
//        
//        yPos = drawSectionTitle("Checklist: \(order.checklistName)", at: yPos, x: margin)
//        
//        for task in order.taskCompletions {
//            let check = task.completed ? "✓" : "✗"
//            let color: UIColor = task.completed ? .systemGreen : .systemRed
//            let checkAttrs: [NSAttributedString.Key: Any] = [
//                .font: UIFont.systemFont(ofSize: 12, weight: .bold),
//                .foregroundColor: color
//            ]
//            let textAttrs: [NSAttributedString.Key: Any] = [
//                .font: UIFont.systemFont(ofSize: 11),
//                .foregroundColor: UIColor.label
//            ]
//            
//            check.draw(at: CGPoint(x: margin + 4, y: yPos), withAttributes: checkAttrs)
//            task.title.draw(at: CGPoint(x: margin + 28, y: yPos), withAttributes: textAttrs)
//            yPos += 18
//        }
//        yPos += 8
//        
//        return yPos
//    }
//    
//    private func drawKPISection(kpi: KPIResult, at y: CGFloat, margin: CGFloat, contentWidth: CGFloat, context: UIGraphicsPDFRendererContext, pageHeight: CGFloat, pageNumber: inout Int) -> CGFloat {
//        var yPos = y
//        
//        if yPos > pageHeight - 150 {
//            context.beginPage()
//            pageNumber += 1
//            yPos = margin
//            yPos = drawHeader(at: yPos, margin: margin, pageWidth: context.pdfContextBounds.width)
//        }
//        
//        yPos = drawSectionTitle("KPI Performance", at: yPos, x: margin)
//        
//        let responseStatus = kpi.responseTimeMet ? "✓ Met" : "✗ Not Met"
//        let resolutionStatus = kpi.resolutionTimeMet ? "✓ Met" : "✗ Not Met"
//        
//        yPos = drawKeyValue("Response Time Target",
//            "\(formatMinutes(kpi.responseTimeTarget)) — Actual: \(formatMinutes(kpi.responseTimeActual)) — \(responseStatus)",
//            at: yPos, x: margin, width: contentWidth)
//        yPos = drawKeyValue("Resolution Time Target",
//            "\(formatMinutes(kpi.resolutionTimeTarget)) — Actual: \(formatMinutes(kpi.resolutionTimeActual)) — \(resolutionStatus)",
//            at: yPos, x: margin, width: contentWidth)
//        
//        let overallText = kpi.overallMet ? "KPI SATISFIED ✓" : "KPI NOT MET ✗"
//        let overallColor: UIColor = kpi.overallMet ? .systemGreen : .systemRed
//        let overallAttrs: [NSAttributedString.Key: Any] = [
//            .font: UIFont.systemFont(ofSize: 14, weight: .bold),
//            .foregroundColor: overallColor
//        ]
//        overallText.draw(at: CGPoint(x: margin, y: yPos), withAttributes: overallAttrs)
//        yPos += 24
//        
//        return yPos
//    }
//    
//    private func drawSectionTitle(_ title: String, at y: CGFloat, x: CGFloat) -> CGFloat {
//        let attrs: [NSAttributedString.Key: Any] = [
//            .font: UIFont.systemFont(ofSize: 14, weight: .bold),
//            .foregroundColor: UIColor.label
//        ]
//        title.draw(at: CGPoint(x: x, y: y), withAttributes: attrs)
//        return y + 22
//    }
//    
//    private func drawKeyValue(_ key: String, _ value: String, at y: CGFloat, x: CGFloat, width: CGFloat) -> CGFloat {
//        let keyAttrs: [NSAttributedString.Key: Any] = [
//            .font: UIFont.systemFont(ofSize: 11, weight: .medium),
//            .foregroundColor: UIColor.secondaryLabel
//        ]
//        let valAttrs: [NSAttributedString.Key: Any] = [
//            .font: UIFont.systemFont(ofSize: 11),
//            .foregroundColor: UIColor.label
//        ]
//        key.draw(at: CGPoint(x: x, y: y), withAttributes: keyAttrs)
//        let valRect = CGRect(x: x + 140, y: y, width: width - 140, height: 30)
//        value.draw(in: valRect, withAttributes: valAttrs)
//        return y + 18
//    }
//    
//    private func drawParagraph(_ text: String, at y: CGFloat, x: CGFloat, width: CGFloat) -> CGFloat {
//        let attrs: [NSAttributedString.Key: Any] = [
//            .font: UIFont.systemFont(ofSize: 11),
//            .foregroundColor: UIColor.label
//        ]
//        let rect = CGRect(x: x, y: y, width: width, height: 200)
//        let attrStr = NSAttributedString(string: text, attributes: attrs)
//        let framesetter = CTFramesetterCreateWithAttributedString(attrStr)
//        let suggestedSize = CTFramesetterSuggestFrameSizeWithConstraints(
//            framesetter, CFRangeMake(0, 0), nil,
//            CGSize(width: width, height: .greatestFiniteMagnitude), nil
//        )
//        text.draw(in: CGRect(x: x, y: y, width: width, height: suggestedSize.height), withAttributes: attrs)
//        return y + suggestedSize.height + 4
//    }
//    
//    private func drawDivider(at y: CGFloat, x: CGFloat, width: CGFloat) -> CGFloat {
//        let path = UIBezierPath()
//        path.move(to: CGPoint(x: x, y: y))
//        path.addLine(to: CGPoint(x: x + width, y: y))
//        UIColor.separator.setStroke()
//        path.lineWidth = 0.5
//        path.stroke()
//        return y
//    }
//    
//    private func resizeImage(_ image: UIImage, targetSize: CGSize) -> UIImage {
//        let size = image.size
//        let widthRatio = targetSize.width / size.width
//        let heightRatio = targetSize.height / size.height
//        let ratio = min(widthRatio, heightRatio)
//        let newSize = CGSize(width: size.width * ratio, height: size.height * ratio)
//        let rect = CGRect(origin: .zero, size: newSize)
//        
//        UIGraphicsBeginImageContextWithOptions(newSize, false, 1.0)
//        image.draw(in: rect)
//        let newImage = UIGraphicsGetImageFromCurrentImageContext()
//        UIGraphicsEndImageContext()
//        
//        return newImage ?? image
//    }
//    
//    // MARK: - Helper Functions
//    
//    private func formatDate(_ date: Date) -> String {
//        let fmt = DateFormatter()
//        fmt.dateStyle = .medium
//        fmt.timeStyle = .short
//        return fmt.string(from: date)
//    }
//    
//    private func formatMinutes(_ mins: Double) -> String {
//        if mins < 1 { return "< 1 min" }
//        if mins < 60 { return String(format: "%.0f min", mins) }
//        let hours = Int(mins) / 60
//        let remaining = Int(mins) % 60
//        if remaining == 0 {
//            return "\(hours)h"
//        }
//        return "\(hours)h \(remaining)m"
//    }
//}
//
//// MARK: - Extension to save PDF to device
//
//extension WorkOrderPDFService {
//    
//    /// Save PDF to device's Documents directory
//    func savePDFToDevice(data: Data, fileName: String) -> URL? {
//        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
//        let pdfURL = documentsPath.appendingPathComponent("\(fileName).pdf")
//        
//        do {
//            try data.write(to: pdfURL)
//            print("✅ PDF saved to: \(pdfURL.path)")
//            return pdfURL
//        } catch {
//            print("❌ Failed to save PDF: \(error.localizedDescription)")
//            return nil
//        }
//    }
//}
//
//  WorkOrderPDFService.swift
//  CAFMField
//
//  COMPLETELY REWRITTEN: Includes actual images (work request, before/after photos, signature)
//

import Foundation
import PDFKit
import UIKit
import FirebaseCore
import FirebaseFirestore

class WorkOrderPDFService {
    static let shared = WorkOrderPDFService()
    private init() {}
    
    // MARK: - Public Methods with Image Loading
    
    /// Generates a professional PDF for a completed work order with actual images
    func generatePDF(withImagesFor order: WorkOrder, workRequest: WorkRequest? = nil, kpiResult: KPIResult? = nil) async -> Data? {
        // First, download all images asynchronously
        var workRequestImages: [UIImage] = []
        var beforeImage: UIImage?
        var afterImages: [UIImage] = []
        var signatureImage: UIImage?
        
        // Download work request images
        if let wr = workRequest {
            for urlString in wr.imageUrls {
                if let image = await downloadImage(from: urlString) {
                    workRequestImages.append(image)
                }
            }
        }
        
        // Download before image
        if let beforeUrl = order.beforeImageUrl {
            beforeImage = await downloadImage(from: beforeUrl)
        }
        
        // Download after images
        for urlString in order.afterImageUrls {
            if let image = await downloadImage(from: urlString) {
                afterImages.append(image)
            }
        }
        
        // Download signature image
        if let sigUrl = order.signatureImageUrl {
            signatureImage = await downloadImage(from: sigUrl)
        }
        
        // Generate PDF with downloaded images
        return generatePDFWithImages(
            order: order,
            workRequest: workRequest,
            workRequestImages: workRequestImages,
            beforeImage: beforeImage,
            afterImages: afterImages,
            signatureImage: signatureImage,
            kpiResult: kpiResult
        )
    }
    
    // MARK: - Image Download Helper
    
    private func downloadImage(from urlString: String) async -> UIImage? {
        guard let url = URL(string: urlString) else { return nil }
        
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            return UIImage(data: data)
        } catch {
            print("❌ Failed to download image: \(error.localizedDescription)")
            return nil
        }
    }
    
    // MARK: - PDF Generation with Actual Images
    
    private func generatePDFWithImages(
        order: WorkOrder,
        workRequest: WorkRequest?,
        workRequestImages: [UIImage],
        beforeImage: UIImage?,
        afterImages: [UIImage],
        signatureImage: UIImage?,
        kpiResult: KPIResult?
    ) -> Data {
        let pageWidth: CGFloat = 612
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
            var pageNumber = 1
            
            // ── Header ──
            yPos = drawHeader(at: yPos, margin: margin, pageWidth: pageWidth)
            
            // ── Order Details Section ──
            yPos = drawOrderDetails(order: order, at: yPos, margin: margin, contentWidth: contentWidth)
            
            // ── Work Request Details (if available) ──
            if let wr = workRequest {
                let result = drawWorkRequestDetails(request: wr, at: yPos, margin: margin, contentWidth: contentWidth, context: context, pageHeight: pageHeight, pageNumber: &pageNumber)
                yPos = result.yPos
                pageNumber = result.pageNumber
            }
            
            // ── Description ──
            if !order.description.isEmpty {
                yPos = drawDescription(order.description, at: yPos, margin: margin, contentWidth: contentWidth)
            }
            
            // ── Timeline ──
            yPos = drawTimeline(order: order, at: yPos, margin: margin, contentWidth: contentWidth)
            
            // ── Checklist ──
            if !order.taskCompletions.isEmpty {
                let result = drawChecklist(order: order, at: yPos, margin: margin, contentWidth: contentWidth, context: context, pageHeight: pageHeight, pageNumber: &pageNumber)
                yPos = result.yPos
                pageNumber = result.pageNumber
            }
            
            // ── Work Request Images ──
            if !workRequestImages.isEmpty {
                let result = drawActualImages(title: "Work Request Photos", images: workRequestImages, at: yPos, margin: margin, contentWidth: contentWidth, context: context, pageHeight: pageHeight, pageNumber: &pageNumber)
                yPos = result.yPos
                pageNumber = result.pageNumber
            }
            
            // ── Before Image ──
            if let before = beforeImage {
                let result = drawSingleActualImage(title: "Before Work Photo", image: before, at: yPos, margin: margin, contentWidth: contentWidth, context: context, pageHeight: pageHeight, pageNumber: &pageNumber)
                yPos = result.yPos
                pageNumber = result.pageNumber
            }
            
            // ── After Images ──
            if !afterImages.isEmpty {
                let result = drawActualImages(title: "After Work Photos (\(afterImages.count))", images: afterImages, at: yPos, margin: margin, contentWidth: contentWidth, context: context, pageHeight: pageHeight, pageNumber: &pageNumber)
                yPos = result.yPos
                pageNumber = result.pageNumber
            }
            
            // ── KPI Section ──
            if let kpi = kpiResult {
                let result = drawKPISection(kpi: kpi, at: yPos, margin: margin, contentWidth: contentWidth, context: context, pageHeight: pageHeight, pageNumber: &pageNumber)
                yPos = result.yPos
                pageNumber = result.pageNumber
            }
            
            // ── Signature Section ──
            let result = drawActualSignatureSection(order: order, signatureImage: signatureImage, at: yPos, margin: margin, contentWidth: contentWidth, context: context, pageHeight: pageHeight, pageNumber: &pageNumber)
            yPos = result.yPos
            pageNumber = result.pageNumber
            
            // ── Footer ──
            drawFooter(at: pageHeight - margin, margin: margin, pageWidth: pageWidth, pageNumber: pageNumber)
        }
        
        return data
    }
    
    // MARK: - Drawing Helpers with Actual Images
    
    private func drawActualImages(title: String, images: [UIImage], at y: CGFloat, margin: CGFloat, contentWidth: CGFloat, context: UIGraphicsPDFRendererContext, pageHeight: CGFloat, pageNumber: inout Int) -> (yPos: CGFloat, pageNumber: Int) {
        var yPos = y
        var currentPageNumber = pageNumber
        
        // Check if we need a new page
        if yPos > pageHeight - 200 {
            context.beginPage()
            currentPageNumber += 1
            yPos = margin
            yPos = drawHeader(at: yPos, margin: margin, pageWidth: context.pdfContextBounds.width)
        }
        
        yPos = drawSectionTitle(title, at: yPos, x: margin)
        
        let imageWidth: CGFloat = 150
        let imageHeight: CGFloat = 150
        let spacing: CGFloat = 10
        var currentX = margin
        
        for image in images.prefix(6) { // Max 6 images per page
            let rect = CGRect(x: currentX, y: yPos, width: imageWidth, height: imageHeight)
            
            // Draw the actual image
            let scaledImage = resizeImage(image, targetSize: CGSize(width: imageWidth, height: imageHeight))
            scaledImage.draw(in: rect)
            
            // Add border
            let path = UIBezierPath(rect: rect)
            UIColor.systemGray3.setStroke()
            path.lineWidth = 1
            path.stroke()
            
            currentX += imageWidth + spacing
            if currentX + imageWidth > margin + contentWidth {
                currentX = margin
                yPos += imageHeight + spacing
            }
        }
        
        yPos += imageHeight + spacing
        return (yPos, currentPageNumber)
    }
    
    private func drawSingleActualImage(title: String, image: UIImage, at y: CGFloat, margin: CGFloat, contentWidth: CGFloat, context: UIGraphicsPDFRendererContext, pageHeight: CGFloat, pageNumber: inout Int) -> (yPos: CGFloat, pageNumber: Int) {
        var yPos = y
        var currentPageNumber = pageNumber
        
        // Check if we need a new page
        if yPos > pageHeight - 200 {
            context.beginPage()
            currentPageNumber += 1
            yPos = margin
            yPos = drawHeader(at: yPos, margin: margin, pageWidth: context.pdfContextBounds.width)
        }
        
        yPos = drawSectionTitle(title, at: yPos, x: margin)
        
        let imageWidth: CGFloat = 200
        let imageHeight: CGFloat = 200
        let rect = CGRect(x: margin, y: yPos, width: imageWidth, height: imageHeight)
        
        // Draw the actual image
        let scaledImage = resizeImage(image, targetSize: CGSize(width: imageWidth, height: imageHeight))
        scaledImage.draw(in: rect)
        
        // Add border
        let path = UIBezierPath(rect: rect)
        UIColor.systemGray3.setStroke()
        path.lineWidth = 1
        path.stroke()
        
        yPos += imageHeight + 16
        return (yPos, currentPageNumber)
    }
    
    private func drawActualSignatureSection(order: WorkOrder, signatureImage: UIImage?, at y: CGFloat, margin: CGFloat, contentWidth: CGFloat, context: UIGraphicsPDFRendererContext, pageHeight: CGFloat, pageNumber: inout Int) -> (yPos: CGFloat, pageNumber: Int) {
        var yPos = y
        var currentPageNumber = pageNumber
        
        // Check if we need a new page
        if yPos > pageHeight - 200 {
            context.beginPage()
            currentPageNumber += 1
            yPos = margin
            yPos = drawHeader(at: yPos, margin: margin, pageWidth: context.pdfContextBounds.width)
        }
        
        yPos = drawSectionTitle("Client Signature", at: yPos, x: margin)
        
        if let name = order.clientName {
            yPos = drawKeyValue("Signed by", name, at: yPos, x: margin, width: contentWidth)
        }
        if let signedAt = order.signedAt {
            yPos = drawKeyValue("Signed at", formatDate(signedAt), at: yPos, x: margin, width: contentWidth)
        }
        if let notes = order.signatureNotes, !notes.isEmpty {
            yPos = drawKeyValue("Notes", notes, at: yPos, x: margin, width: contentWidth)
        }
        
        // Draw signature image if available
        if let sigImage = signatureImage {
            let sigWidth: CGFloat = 250
            let sigHeight: CGFloat = 100
            let sigRect = CGRect(x: margin, y: yPos, width: sigWidth, height: sigHeight)
            
            let scaledImage = resizeImage(sigImage, targetSize: CGSize(width: sigWidth, height: sigHeight))
            scaledImage.draw(in: sigRect)
            
            let path = UIBezierPath(rect: sigRect)
            UIColor.systemGray3.setStroke()
            path.lineWidth = 1
            path.stroke()
            
            yPos += sigHeight + 16
        } else {
            // Placeholder if no signature
            let sigWidth: CGFloat = 200
            let sigHeight: CGFloat = 80
            let sigRect = CGRect(x: margin, y: yPos, width: sigWidth, height: sigHeight)
            let sigPath = UIBezierPath(rect: sigRect)
            UIColor.systemGray6.setFill()
            sigPath.fill()
            UIColor.systemGray3.setStroke()
            sigPath.lineWidth = 1
            sigPath.stroke()
            
            let sigLabelAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.italicSystemFont(ofSize: 10),
                .foregroundColor: UIColor.systemGray
            ]
            "Signature Area".draw(in: CGRect(x: margin + 60, y: yPos + 30, width: 80, height: 20), withAttributes: sigLabelAttrs)
            
            yPos += sigHeight + 16
        }
        
        return (yPos, currentPageNumber)
    }
    
    // MARK: - Drawing Helpers
    
    private func drawHeader(at y: CGFloat, margin: CGFloat, pageWidth: CGFloat) -> CGFloat {
        var yPos = y
        
        let headerAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 24, weight: .bold),
            .foregroundColor: UIColor.systemBlue
        ]
        let title = "WORK ORDER REPORT"
        title.draw(at: CGPoint(x: margin, y: yPos), withAttributes: headerAttrs)
        yPos += 36
        
        let subAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 14, weight: .medium),
            .foregroundColor: UIColor.secondaryLabel
        ]
        "CAFM Field Management System".draw(at: CGPoint(x: margin, y: yPos), withAttributes: subAttrs)
        yPos += 28
        
        yPos = drawDivider(at: yPos, x: margin, width: pageWidth - margin * 2)
        yPos += 16
        
        return yPos
    }
    
    private func drawOrderDetails(order: WorkOrder, at y: CGFloat, margin: CGFloat, contentWidth: CGFloat) -> CGFloat {
        var yPos = y
        
        yPos = drawSectionTitle("Order Details", at: yPos, x: margin)
        yPos = drawKeyValue("Order Number", order.orderNumber, at: yPos, x: margin, width: contentWidth)
        yPos = drawKeyValue("Status", order.status.rawValue, at: yPos, x: margin, width: contentWidth)
        yPos = drawKeyValue("Priority", order.priority.rawValue, at: yPos, x: margin, width: contentWidth)
        yPos = drawKeyValue("Asset", "\(order.assetName) (\(order.assetTag))", at: yPos, x: margin, width: contentWidth)
        yPos = drawKeyValue("Technician", order.technicianName, at: yPos, x: margin, width: contentWidth)
        yPos += 8
        
        return yPos
    }
    
    private func drawWorkRequestDetails(request: WorkRequest, at y: CGFloat, margin: CGFloat, contentWidth: CGFloat, context: UIGraphicsPDFRendererContext, pageHeight: CGFloat, pageNumber: inout Int) -> (yPos: CGFloat, pageNumber: Int) {
        var yPos = y
        var currentPageNumber = pageNumber
        
        if yPos > pageHeight - 200 {
            context.beginPage()
            currentPageNumber += 1
            yPos = margin
            yPos = drawHeader(at: yPos, margin: margin, pageWidth: context.pdfContextBounds.width)
        }
        
        yPos = drawSectionTitle("Work Request Details", at: yPos, x: margin)
        yPos = drawKeyValue("Request Number", request.requestNumber, at: yPos, x: margin, width: contentWidth)
        yPos = drawKeyValue("Tenant", request.tenantName, at: yPos, x: margin, width: contentWidth)
        yPos = drawKeyValue("Priority", request.priority.rawValue, at: yPos, x: margin, width: contentWidth)
        
        if let created = request.createdAt?.dateValue() {
            yPos = drawKeyValue("Submitted", formatDate(created), at: yPos, x: margin, width: contentWidth)
        }
        
        yPos = drawKeyValue("Description", request.description, at: yPos, x: margin, width: contentWidth)
        yPos += 8
        
        return (yPos, currentPageNumber)
    }
    
    private func drawDescription(_ text: String, at y: CGFloat, margin: CGFloat, contentWidth: CGFloat) -> CGFloat {
        var yPos = y
        yPos = drawSectionTitle("Description", at: yPos, x: margin)
        yPos = drawParagraph(text, at: yPos, x: margin, width: contentWidth)
        yPos += 8
        return yPos
    }
    
    private func drawTimeline(order: WorkOrder, at y: CGFloat, margin: CGFloat, contentWidth: CGFloat) -> CGFloat {
        var yPos = y
        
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
        
        return yPos
    }
    
    private func drawChecklist(order: WorkOrder, at y: CGFloat, margin: CGFloat, contentWidth: CGFloat, context: UIGraphicsPDFRendererContext, pageHeight: CGFloat, pageNumber: inout Int) -> (yPos: CGFloat, pageNumber: Int) {
        var yPos = y
        var currentPageNumber = pageNumber
        
        if yPos > pageHeight - 150 {
            context.beginPage()
            currentPageNumber += 1
            yPos = margin
            yPos = drawHeader(at: yPos, margin: margin, pageWidth: context.pdfContextBounds.width)
        }
        
        yPos = drawSectionTitle("Checklist: \(order.checklistName)", at: yPos, x: margin)
        
        for task in order.taskCompletions {
            let check = task.completed ? "✓" : "✗"
            let color: UIColor = task.completed ? .systemGreen : .systemRed
            let checkAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 12, weight: .bold),
                .foregroundColor: color
            ]
            let textAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 11),
                .foregroundColor: UIColor.label
            ]
            
            check.draw(at: CGPoint(x: margin + 4, y: yPos), withAttributes: checkAttrs)
            task.title.draw(at: CGPoint(x: margin + 28, y: yPos), withAttributes: textAttrs)
            yPos += 18
        }
        yPos += 8
        
        return (yPos, currentPageNumber)
    }
    
    private func drawKPISection(kpi: KPIResult, at y: CGFloat, margin: CGFloat, contentWidth: CGFloat, context: UIGraphicsPDFRendererContext, pageHeight: CGFloat, pageNumber: inout Int) -> (yPos: CGFloat, pageNumber: Int) {
        var yPos = y
        var currentPageNumber = pageNumber
        
        if yPos > pageHeight - 150 {
            context.beginPage()
            currentPageNumber += 1
            yPos = margin
            yPos = drawHeader(at: yPos, margin: margin, pageWidth: context.pdfContextBounds.width)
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
        
        return (yPos, currentPageNumber)
    }
    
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
    
    private func drawDivider(at y: CGFloat, x: CGFloat, width: CGFloat) -> CGFloat {
        let path = UIBezierPath()
        path.move(to: CGPoint(x: x, y: y))
        path.addLine(to: CGPoint(x: x + width, y: y))
        UIColor.separator.setStroke()
        path.lineWidth = 0.5
        path.stroke()
        return y
    }
    
    private func drawFooter(at y: CGFloat, margin: CGFloat, pageWidth: CGFloat, pageNumber: Int) {
        let footerAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 9),
            .foregroundColor: UIColor.tertiaryLabel
        ]
        let footerText = "Generated by CAFM Field on \(formatDate(Date())) — Page \(pageNumber)"
        let footerSize = footerText.size(withAttributes: footerAttrs)
        footerText.draw(at: CGPoint(x: (pageWidth - footerSize.width) / 2, y: y), withAttributes: footerAttrs)
    }
    
    private func resizeImage(_ image: UIImage, targetSize: CGSize) -> UIImage {
        let size = image.size
        let widthRatio = targetSize.width / size.width
        let heightRatio = targetSize.height / size.height
        let ratio = min(widthRatio, heightRatio)
        let newSize = CGSize(width: size.width * ratio, height: size.height * ratio)
        let rect = CGRect(origin: .zero, size: newSize)
        
        UIGraphicsBeginImageContextWithOptions(newSize, false, 1.0)
        image.draw(in: rect)
        let newImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        
        return newImage ?? image
    }
    
    // MARK: - Helper Functions
    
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
        if remaining == 0 {
            return "\(hours)h"
        }
        return "\(hours)h \(remaining)m"
    }
}

// MARK: - Extension to save PDF to device

extension WorkOrderPDFService {
    
    /// Save PDF to device's Documents directory
    func savePDFToDevice(data: Data, fileName: String) -> URL? {
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let pdfURL = documentsPath.appendingPathComponent("\(fileName).pdf")
        
        do {
            try data.write(to: pdfURL)
            print("✅ PDF saved to: \(pdfURL.path)")
            return pdfURL
        } catch {
            print("❌ Failed to save PDF: \(error.localizedDescription)")
            return nil
        }
    }
}
