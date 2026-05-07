import Foundation
import PDFKit
import UIKit
import FirebaseCore
import FirebaseFirestore

class WorkOrderPDFService {
    static let shared = WorkOrderPDFService()
    private let maxImageDimension: CGFloat = 800 // Optimized image size
    private let imageCompressionQuality: CGFloat = 0.7 // Balanced quality/size
    
    private init() {}
    
    // MARK: - Public Methods with Optimized Image Loading
    
    func generatePDF(withImagesFor order: WorkOrder, workRequest: WorkRequest? = nil, kpiResult: KPIResult? = nil) async -> Data? {
        // Use TaskGroup for parallel image downloads
        let images = await downloadAllImagesParallel(order: order, workRequest: workRequest)
        
        return generateProfessionalPDF(
            order: order,
            workRequest: workRequest,
            workRequestImages: images.workRequestImages,
            beforeImage: images.beforeImage,
            afterImages: images.afterImages,
            signatureImage: images.signatureImage,
            kpiResult: kpiResult
        )
    }
    
    // MARK: - Parallel Image Download
    
    private func downloadAllImagesParallel(order: WorkOrder, workRequest: WorkRequest?) async -> (
        workRequestImages: [UIImage],
        beforeImage: UIImage?,
        afterImages: [UIImage],
        signatureImage: UIImage?
    ) {
        async let workRequestImages = downloadMultipleImages(workRequest?.imageUrls ?? [])
        async let beforeImage = downloadSingleImage(order.beforeImageUrl)
        async let afterImages = downloadMultipleImages(order.afterImageUrls)
        async let signatureImage = downloadSingleImage(order.signatureImageUrl)
        
        return await (
            workRequestImages: workRequestImages,
            beforeImage: beforeImage,
            afterImages: afterImages,
            signatureImage: signatureImage
        )
    }
    
    private func downloadMultipleImages(_ urls: [String]) async -> [UIImage] {
        await withTaskGroup(of: UIImage?.self) { group in
            for urlString in urls {
                group.addTask {
                    await self.downloadOptimizedImage(from: urlString)
                }
            }
            
            var images: [UIImage] = []
            for await image in group {
                if let image = image {
                    images.append(image)
                }
            }
            return images
        }
    }
    
    private func downloadSingleImage(_ urlString: String?) async -> UIImage? {
        guard let urlString = urlString else { return nil }
        return await downloadOptimizedImage(from: urlString)
    }
    
    private func downloadOptimizedImage(from urlString: String) async -> UIImage? {
        guard let url = URL(string: urlString) else { return nil }
        
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            guard let image = UIImage(data: data) else { return nil }
            
            // Optimize image size and quality
            return optimizeImage(image)
        } catch {
            print("❌ Failed to download image: \(error.localizedDescription)")
            return nil
        }
    }
    
    private func optimizeImage(_ image: UIImage) -> UIImage {
        let originalSize = image.size
        let scale = min(maxImageDimension / max(originalSize.width, originalSize.height), 1.0)
        
        if scale >= 1.0 {
            // If image is already small enough, just compress
            guard let compressedData = image.jpegData(compressionQuality: imageCompressionQuality),
                  let compressedImage = UIImage(data: compressedData) else {
                return image
            }
            return compressedImage
        }
        
        let newSize = CGSize(width: originalSize.width * scale, height: originalSize.height * scale)
        
        UIGraphicsBeginImageContextWithOptions(newSize, true, 1.0)
        image.draw(in: CGRect(origin: .zero, size: newSize))
        let resizedImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        
        guard let finalImage = resizedImage,
              let compressedData = finalImage.jpegData(compressionQuality: imageCompressionQuality),
              let optimizedImage = UIImage(data: compressedData) else {
            return image
        }
        
        return optimizedImage
    }
    
    // MARK: - Professional PDF Generation
    
    // MARK: - Professional PDF Generation

    private func generateProfessionalPDF(
        order: WorkOrder,
        workRequest: WorkRequest?,
        workRequestImages: [UIImage],
        beforeImage: UIImage?,
        afterImages: [UIImage],
        signatureImage: UIImage?,
        kpiResult: KPIResult?
    ) -> Data {
        let pageWidth: CGFloat = 612  // 8.5" x 11" at 72 DPI
        let pageHeight: CGFloat = 792
        let margin: CGFloat = 48
        let contentWidth = pageWidth - margin * 2
        
        let pdfMetaData = [
            kCGPDFContextCreator: "CAFM Field Management System",
            kCGPDFContextTitle: "Work Order Report - \(order.orderNumber)",
            kCGPDFContextAuthor: "CAFM Field",
            kCGPDFContextSubject: "Work Order Completion Report"
        ] as [String: Any]
        
        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = pdfMetaData
        
        let renderer = UIGraphicsPDFRenderer(
            bounds: CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight),
            format: format
        )
        
        let data = renderer.pdfData { context in
            context.beginPage()
            var yPos: CGFloat = margin
            var pageNumber = 1
            
            // Professional Header with Gradient Effect
            yPos = drawProfessionalHeader(at: yPos, margin: margin, pageWidth: pageWidth)
            
            // Order Information Card
            yPos = drawOrderCard(order: order, at: yPos, margin: margin, contentWidth: contentWidth)
            
            // Work Request Details
            if let wr = workRequest {
                let workRequestResult = drawWorkRequestCard(request: wr, at: yPos, margin: margin, contentWidth: contentWidth, context: context, pageHeight: pageHeight, pageNumber: &pageNumber)
                yPos = workRequestResult.yPos
                pageNumber = workRequestResult.pageNumber
            }
            
            // Description with styled background
            if !order.description.isEmpty {
                let descriptionResult = drawDescriptionCard(order.description, at: yPos, margin: margin, contentWidth: contentWidth, context: context, pageHeight: pageHeight, pageNumber: &pageNumber)
                yPos = descriptionResult.yPos
                pageNumber = descriptionResult.pageNumber
            }
            
            // Timeline with visual indicators
            let timelineResult = drawTimelineCard(order: order, at: yPos, margin: margin, contentWidth: contentWidth, context: context, pageHeight: pageHeight, pageNumber: &pageNumber)
            yPos = timelineResult.yPos
            pageNumber = timelineResult.pageNumber
            
            // Checklist with status indicators
            if !order.taskCompletions.isEmpty {
                let checklistResult = drawChecklistCard(order: order, at: yPos, margin: margin, contentWidth: contentWidth, context: context, pageHeight: pageHeight, pageNumber: &pageNumber)
                yPos = checklistResult.yPos
                pageNumber = checklistResult.pageNumber
            }
            
            // Work Request Images Gallery
            if !workRequestImages.isEmpty {
                let galleryResult = drawImageGallery(title: "Work Request Documentation", images: workRequestImages, at: yPos, margin: margin, contentWidth: contentWidth, context: context, pageHeight: pageHeight, pageNumber: &pageNumber)
                yPos = galleryResult.yPos
                pageNumber = galleryResult.pageNumber
            }
            
            // Before/After Comparison
            if let before = beforeImage {
                let comparisonResult = drawComparisonSection(beforeImage: before, afterImages: afterImages, at: yPos, margin: margin, contentWidth: contentWidth, context: context, pageHeight: pageHeight, pageNumber: &pageNumber)
                yPos = comparisonResult.yPos
                pageNumber = comparisonResult.pageNumber
            } else if !afterImages.isEmpty {
                let galleryResult = drawImageGallery(title: "After Work Photos", images: afterImages, at: yPos, margin: margin, contentWidth: contentWidth, context: context, pageHeight: pageHeight, pageNumber: &pageNumber)
                yPos = galleryResult.yPos
                pageNumber = galleryResult.pageNumber
            }
            
            // KPI Performance Dashboard
            if let kpi = kpiResult {
                let kpiResult_ = drawKPIDashboard(kpi: kpi, at: yPos, margin: margin, contentWidth: contentWidth, context: context, pageHeight: pageHeight, pageNumber: &pageNumber)
                yPos = kpiResult_.yPos
                pageNumber = kpiResult_.pageNumber
            }
            
            // Signature Section with stylized box
            let signatureResult = drawSignatureSection(order: order, signatureImage: signatureImage, at: yPos, margin: margin, contentWidth: contentWidth, context: context, pageHeight: pageHeight, pageNumber: &pageNumber)
            yPos = signatureResult.yPos
            pageNumber = signatureResult.pageNumber
            
            // Professional Footer
            drawProfessionalFooter(at: pageHeight - margin, margin: margin, pageWidth: pageWidth, pageNumber: pageNumber)
        }
        
        return data
    }
    
    // MARK: - Professional Drawing Components
    
    private func drawProfessionalHeader(at y: CGFloat, margin: CGFloat, pageWidth: CGFloat) -> CGFloat {
        var yPos = y
        
        // Header background bar
        let headerRect = CGRect(x: margin - 8, y: yPos - 12, width: pageWidth - (margin * 2) + 16, height: 80)
        UIColor.systemBlue.withAlphaComponent(0.1).setFill()
        UIBezierPath(roundedRect: headerRect, cornerRadius: 8).fill()
        
        let titleAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 28, weight: .heavy),
            .foregroundColor: UIColor.systemBlue
        ]
        let title = "WORK ORDER REPORT"
        title.draw(at: CGPoint(x: margin, y: yPos), withAttributes: titleAttrs)
        yPos += 38
        
        let subAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 13, weight: .medium),
            .foregroundColor: UIColor.secondaryLabel
        ]
        "CAFM Field Management System • Professional Work Order Documentation".draw(at: CGPoint(x: margin, y: yPos), withAttributes: subAttrs)
        yPos += 28
        
        yPos = drawDivider(at: yPos, x: margin, width: pageWidth - margin * 2, thickness: 2)
        yPos += 20
        
        return yPos
    }
    
    private func drawOrderCard(order: WorkOrder, at y: CGFloat, margin: CGFloat, contentWidth: CGFloat) -> CGFloat {
        var yPos = y
        
        // Card background
        let cardRect = CGRect(x: margin, y: yPos, width: contentWidth, height: 130)
        UIColor.secondarySystemBackground.setFill()
        UIBezierPath(roundedRect: cardRect, cornerRadius: 12).fill()
        
        yPos += 12
        yPos = drawSectionTitle("Order Information", at: yPos, x: margin + 12, withIcon: "doc.text.fill")
        
        let leftColumn = margin + 12
        let rightColumn = margin + contentWidth / 2 + 8
        
        yPos = drawKeyValueStyled("Order Number", order.orderNumber, at: yPos, x: leftColumn, width: contentWidth / 2 - 16)
        yPos = drawKeyValueStyled("Status", order.status.rawValue, at: yPos, x: rightColumn, width: contentWidth / 2 - 16, valueColor: order.status == .COMPLETED ? .systemGreen : .systemOrange)
        yPos = drawKeyValueStyled("Priority", order.priority.rawValue, at: yPos, x: leftColumn, width: contentWidth / 2 - 16)
        yPos = drawKeyValueStyled("Asset", "\(order.assetName) (\(order.assetTag))", at: yPos, x: rightColumn, width: contentWidth / 2 - 16)
        yPos = drawKeyValueStyled("Technician", order.technicianName, at: yPos, x: leftColumn, width: contentWidth / 2 - 16)
        
        return yPos + 16
    }
    
    private func drawWorkRequestCard(request: WorkRequest, at y: CGFloat, margin: CGFloat, contentWidth: CGFloat, context: UIGraphicsPDFRendererContext, pageHeight: CGFloat, pageNumber: inout Int) -> (yPos: CGFloat, pageNumber: Int) {
        var yPos = y
        var currentPageNumber = pageNumber
        
        if yPos > pageHeight - 150 {
            context.beginPage()
            currentPageNumber += 1
            yPos = margin
            yPos = drawProfessionalHeader(at: yPos, margin: margin, pageWidth: context.pdfContextBounds.width)
        }
        
        let cardRect = CGRect(x: margin, y: yPos, width: contentWidth, height: 130)
        UIColor.secondarySystemBackground.setFill()
        UIBezierPath(roundedRect: cardRect, cornerRadius: 12).fill()
        
        yPos += 12
        yPos = drawSectionTitle("Work Request Details", at: yPos, x: margin + 12, withIcon: "pencil.and.list.clipboard")
        
        let leftColumn = margin + 12
        let rightColumn = margin + contentWidth / 2 + 8
        
        yPos = drawKeyValueStyled("Request Number", request.requestNumber, at: yPos, x: leftColumn, width: contentWidth / 2 - 16)
        yPos = drawKeyValueStyled("Tenant", request.tenantName, at: yPos, x: rightColumn, width: contentWidth / 2 - 16)
        yPos = drawKeyValueStyled("Priority", request.priority.rawValue, at: yPos, x: leftColumn, width: contentWidth / 2 - 16)
        
        if let created = request.createdAt?.dateValue() {
            yPos = drawKeyValueStyled("Submitted", formatDate(created), at: yPos, x: rightColumn, width: contentWidth / 2 - 16)
        }
        
        return (yPos + 16, currentPageNumber)
    }
    
    private func drawDescriptionCard(_ text: String, at y: CGFloat, margin: CGFloat, contentWidth: CGFloat, context: UIGraphicsPDFRendererContext, pageHeight: CGFloat, pageNumber: inout Int) -> (yPos: CGFloat, pageNumber: Int) {
        var yPos = y
        var currentPageNumber = pageNumber
        
        if yPos > pageHeight - 150 {
            context.beginPage()
            currentPageNumber += 1
            yPos = margin
            yPos = drawProfessionalHeader(at: yPos, margin: margin, pageWidth: context.pdfContextBounds.width)
        }
        
        let descriptionHeight = calculateTextHeight(text, width: contentWidth - 24, font: UIFont.systemFont(ofSize: 11))
        let cardHeight = max(80, descriptionHeight + 40)
        
        let cardRect = CGRect(x: margin, y: yPos, width: contentWidth, height: cardHeight)
        UIColor.secondarySystemBackground.setFill()
        UIBezierPath(roundedRect: cardRect, cornerRadius: 12).fill()
        
        yPos += 12
        yPos = drawSectionTitle("Work Description", at: yPos, x: margin + 12, withIcon: "text.quote")
        
        let textRect = CGRect(x: margin + 12, y: yPos, width: contentWidth - 24, height: descriptionHeight)
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.lineSpacing = 4
        let attrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 11),
            .foregroundColor: UIColor.label,
            .paragraphStyle: paragraphStyle
        ]
        text.draw(in: textRect, withAttributes: attrs)
        
        return (yPos + descriptionHeight + 16, currentPageNumber)
    }
    
    private func drawTimelineCard(order: WorkOrder, at y: CGFloat, margin: CGFloat, contentWidth: CGFloat, context: UIGraphicsPDFRendererContext, pageHeight: CGFloat, pageNumber: inout Int) -> (yPos: CGFloat, pageNumber: Int) {
        var yPos = y
        var currentPageNumber = pageNumber
        
        if yPos > pageHeight - 150 {
            context.beginPage()
            currentPageNumber += 1
            yPos = margin
            yPos = drawProfessionalHeader(at: yPos, margin: margin, pageWidth: context.pdfContextBounds.width)
        }
        
        let cardRect = CGRect(x: margin, y: yPos, width: contentWidth, height: 140)
        UIColor.secondarySystemBackground.setFill()
        UIBezierPath(roundedRect: cardRect, cornerRadius: 12).fill()
        
        yPos += 12
        yPos = drawSectionTitle("Timeline", at: yPos, x: margin + 12, withIcon: "clock.fill")
        
        let leftColumn = margin + 12
        let rightColumn = margin + contentWidth / 2 + 8
        
        if let created = order.createdAt?.dateValue() {
            yPos = drawKeyValueStyled("Created", formatDate(created), at: yPos, x: leftColumn, width: contentWidth / 2 - 16)
        }
        if let started = order.startedAt {
            yPos = drawKeyValueStyled("Started", formatDate(started), at: yPos, x: rightColumn, width: contentWidth / 2 - 16)
        }
        if let completed = order.completedAt {
            yPos = drawKeyValueStyled("Completed", formatDate(completed), at: yPos, x: leftColumn, width: contentWidth / 2 - 16)
        }
        if let response = order.responseTimeMinutes {
            yPos = drawKeyValueStyled("Response Time", formatMinutes(response), at: yPos, x: rightColumn, width: contentWidth / 2 - 16, valueColor: (response <= 60) ? .systemGreen : .systemOrange)
        }
        if let resolution = order.resolutionTimeMinutes {
            yPos = drawKeyValueStyled("Resolution Time", formatMinutes(resolution), at: yPos, x: leftColumn, width: contentWidth / 2 - 16, valueColor: (resolution <= 120) ? .systemGreen : .systemOrange)
        }
        
        return (yPos + 16, currentPageNumber)
    }
    
    private func drawChecklistCard(order: WorkOrder, at y: CGFloat, margin: CGFloat, contentWidth: CGFloat, context: UIGraphicsPDFRendererContext, pageHeight: CGFloat, pageNumber: inout Int) -> (yPos: CGFloat, pageNumber: Int) {
        var yPos = y
        var currentPageNumber = pageNumber
        let tasksHeight = CGFloat(order.taskCompletions.count) * 22
        
        if yPos > pageHeight - 150 {
            context.beginPage()
            currentPageNumber += 1
            yPos = margin
            yPos = drawProfessionalHeader(at: yPos, margin: margin, pageWidth: context.pdfContextBounds.width)
        }
        
        let cardRect = CGRect(x: margin, y: yPos, width: contentWidth, height: tasksHeight + 50)
        UIColor.secondarySystemBackground.setFill()
        UIBezierPath(roundedRect: cardRect, cornerRadius: 12).fill()
        
        yPos += 12
        yPos = drawSectionTitle("Checklist: \(order.checklistName)", at: yPos, x: margin + 12, withIcon: "checklist")
        
        for task in order.taskCompletions {
            let checkSymbol = task.completed ? "✅" : "❌"
            let checkAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 14)
            ]
            let textAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 11),
                .foregroundColor: task.completed ? UIColor.label : UIColor.secondaryLabel,
                .strikethroughStyle: task.completed ? 0 : NSUnderlineStyle.single.rawValue
            ]
            
            checkSymbol.draw(at: CGPoint(x: margin + 12, y: yPos), withAttributes: checkAttrs)
            task.title.draw(at: CGPoint(x: margin + 36, y: yPos), withAttributes: textAttrs)
            yPos += 22
        }
        
        return (yPos + 16, currentPageNumber)
    }
    
    private func drawImageGallery(title: String, images: [UIImage], at y: CGFloat, margin: CGFloat, contentWidth: CGFloat, context: UIGraphicsPDFRendererContext, pageHeight: CGFloat, pageNumber: inout Int) -> (yPos: CGFloat, pageNumber: Int) {
        var yPos = y
        var currentPageNumber = pageNumber
        
        let imagesPerRow = 3
        let imageSize: CGFloat = (contentWidth - 40) / CGFloat(imagesPerRow)
        let rows = Int(ceil(Double(images.count) / Double(imagesPerRow)))
        let galleryHeight = CGFloat(rows) * (imageSize + 16) + 60
        
        if yPos + galleryHeight > pageHeight - 100 {
            context.beginPage()
            currentPageNumber += 1
            yPos = margin
            yPos = drawProfessionalHeader(at: yPos, margin: margin, pageWidth: context.pdfContextBounds.width)
        }
        
        let cardRect = CGRect(x: margin, y: yPos, width: contentWidth, height: galleryHeight)
        UIColor.secondarySystemBackground.setFill()
        UIBezierPath(roundedRect: cardRect, cornerRadius: 12).fill()
        
        yPos += 12
        yPos = drawSectionTitle(title, at: yPos, x: margin + 12, withIcon: "photo.fill")
        
        for (index, image) in images.prefix(9).enumerated() {
            let row = index / imagesPerRow
            let col = index % imagesPerRow
            let xPos = margin + 12 + CGFloat(col) * (imageSize + 8)
            let yPosImage = yPos + CGFloat(row) * (imageSize + 12)
            
            let rect = CGRect(x: xPos, y: yPosImage, width: imageSize, height: imageSize)
            
            // Draw rounded image
            let path = UIBezierPath(roundedRect: rect, cornerRadius: 8)
            UIColor.systemGray5.setFill()
            path.fill()
            
            let scaledImage = resizeImage(image, targetSize: CGSize(width: imageSize, height: imageSize))
            scaledImage.draw(in: rect)
            
            // Add border
            UIColor.systemGray3.setStroke()
            path.lineWidth = 1
            path.stroke()
        }
        
        yPos += CGFloat(rows) * (imageSize + 12) + 20
        return (yPos, currentPageNumber)
    }
    
    private func drawComparisonSection(beforeImage: UIImage, afterImages: [UIImage], at y: CGFloat, margin: CGFloat, contentWidth: CGFloat, context: UIGraphicsPDFRendererContext, pageHeight: CGFloat, pageNumber: inout Int) -> (yPos: CGFloat, pageNumber: Int) {
        var yPos = y
        var currentPageNumber = pageNumber
        
        let imageHeight: CGFloat = 200
        let galleryHeight = imageHeight + 80
        
        if yPos + galleryHeight > pageHeight - 100 {
            context.beginPage()
            currentPageNumber += 1
            yPos = margin
            yPos = drawProfessionalHeader(at: yPos, margin: margin, pageWidth: context.pdfContextBounds.width)
        }
        
        let cardRect = CGRect(x: margin, y: yPos, width: contentWidth, height: galleryHeight)
        UIColor.secondarySystemBackground.setFill()
        UIBezierPath(roundedRect: cardRect, cornerRadius: 12).fill()
        
        yPos += 12
        yPos = drawSectionTitle("Before & After Comparison", at: yPos, x: margin + 12, withIcon: "arrow.left.arrow.right")
        
        // Before Image
        let beforeRect = CGRect(x: margin + 12, y: yPos, width: (contentWidth - 32) / 2, height: imageHeight)
        let beforeLabel = "BEFORE"
        beforeLabel.draw(at: CGPoint(x: beforeRect.midX - 25, y: yPos - 16), withAttributes: [
            .font: UIFont.systemFont(ofSize: 10, weight: .bold),
            .foregroundColor: UIColor.systemOrange
        ])
        
        let beforePath = UIBezierPath(roundedRect: beforeRect, cornerRadius: 8)
        UIColor.systemGray5.setFill()
        beforePath.fill()
        resizeImage(beforeImage, targetSize: CGSize(width: beforeRect.width, height: beforeRect.height)).draw(in: beforeRect)
        beforePath.stroke()
        
        // After Image (first one if available)
        let afterRect = CGRect(x: margin + contentWidth / 2 + 4, y: yPos, width: (contentWidth - 32) / 2, height: imageHeight)
        let afterLabel = "AFTER"
        afterLabel.draw(at: CGPoint(x: afterRect.midX - 25, y: yPos - 16), withAttributes: [
            .font: UIFont.systemFont(ofSize: 10, weight: .bold),
            .foregroundColor: UIColor.systemGreen
        ])
        
        let afterPath = UIBezierPath(roundedRect: afterRect, cornerRadius: 8)
        UIColor.systemGray5.setFill()
        afterPath.fill()
        
        if let firstAfter = afterImages.first {
            resizeImage(firstAfter, targetSize: CGSize(width: afterRect.width, height: afterRect.height)).draw(in: afterRect)
        }
        afterPath.stroke()
        
        yPos += imageHeight + 30
        return (yPos, currentPageNumber)
    }
    
    private func drawKPIDashboard(kpi: KPIResult, at y: CGFloat, margin: CGFloat, contentWidth: CGFloat, context: UIGraphicsPDFRendererContext, pageHeight: CGFloat, pageNumber: inout Int) -> (yPos: CGFloat, pageNumber: Int) {
        var yPos = y
        var currentPageNumber = pageNumber
        
        if yPos > pageHeight - 150 {
            context.beginPage()
            currentPageNumber += 1
            yPos = margin
            yPos = drawProfessionalHeader(at: yPos, margin: margin, pageWidth: context.pdfContextBounds.width)
        }
        
        let cardRect = CGRect(x: margin, y: yPos, width: contentWidth, height: 120)
        let gradient = CAGradientLayer()
        gradient.colors = kpi.overallMet ?
            [UIColor.systemGreen.cgColor, UIColor.systemGreen.withAlphaComponent(0.7).cgColor] :
            [UIColor.systemOrange.cgColor, UIColor.systemOrange.withAlphaComponent(0.7).cgColor]
        
        UIColor.secondarySystemBackground.setFill()
        UIBezierPath(roundedRect: cardRect, cornerRadius: 12).fill()
        
        yPos += 12
        yPos = drawSectionTitle("Performance Metrics", at: yPos, x: margin + 12, withIcon: "gauge.medium")
        
        // Response Time Progress
        let responsePercent = min(CGFloat(kpi.responseTimeActual) / CGFloat(kpi.responseTimeTarget), 1.0)
        yPos = drawProgressBar(label: "Response Time", target: formatMinutes(kpi.responseTimeTarget), actual: formatMinutes(kpi.responseTimeActual), percent: responsePercent, at: yPos, margin: margin + 12, width: contentWidth - 24)
        
        // Resolution Time Progress
        let resolutionPercent = min(CGFloat(kpi.resolutionTimeActual) / CGFloat(kpi.resolutionTimeTarget), 1.0)
        yPos = drawProgressBar(label: "Resolution Time", target: formatMinutes(kpi.resolutionTimeTarget), actual: formatMinutes(kpi.resolutionTimeActual), percent: resolutionPercent, at: yPos, margin: margin + 12, width: contentWidth - 24)
        
        let statusText = kpi.overallMet ? "✓ KPI Requirements Satisfied" : "✗ KPI Requirements Not Met"
        let statusColor = kpi.overallMet ? UIColor.systemGreen : UIColor.systemRed
        let statusAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 12, weight: .bold),
            .foregroundColor: statusColor
        ]
        statusText.draw(at: CGPoint(x: margin + 12, y: yPos), withAttributes: statusAttrs)
        
        return (yPos + 30, currentPageNumber)
    }
    
    private func drawProgressBar(label: String, target: String, actual: String, percent: CGFloat, at y: CGFloat, margin: CGFloat, width: CGFloat) -> CGFloat {
        var yPos = y
        
        let labelAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 10, weight: .medium),
            .foregroundColor: UIColor.secondaryLabel
        ]
        "\(label):".draw(at: CGPoint(x: margin, y: yPos), withAttributes: labelAttrs)
        
        let valuesAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 10),
            .foregroundColor: UIColor.label
        ]
        "Target: \(target) • Actual: \(actual)".draw(at: CGPoint(x: margin + 80, y: yPos), withAttributes: valuesAttrs)
        
        yPos += 14
        
        let barWidth = width
        let barHeight: CGFloat = 8
        let backgroundRect = CGRect(x: margin, y: yPos, width: barWidth, height: barHeight)
        UIColor.systemGray5.setFill()
        UIBezierPath(roundedRect: backgroundRect, cornerRadius: 4).fill()
        
        let fillRect = CGRect(x: margin, y: yPos, width: barWidth * percent, height: barHeight)
        let fillColor = percent >= 1.0 ? UIColor.systemGreen : (percent >= 0.8 ? UIColor.systemYellow : UIColor.systemRed)
        fillColor.setFill()
        UIBezierPath(roundedRect: fillRect, cornerRadius: 4).fill()
        
        return yPos + barHeight + 12
    }
    
    private func drawSignatureSection(order: WorkOrder, signatureImage: UIImage?, at y: CGFloat, margin: CGFloat, contentWidth: CGFloat, context: UIGraphicsPDFRendererContext, pageHeight: CGFloat, pageNumber: inout Int) -> (yPos: CGFloat, pageNumber: Int) {
        var yPos = y
        var currentPageNumber = pageNumber
        
        if yPos > pageHeight - 200 {
            context.beginPage()
            currentPageNumber += 1
            yPos = margin
            yPos = drawProfessionalHeader(at: yPos, margin: margin, pageWidth: context.pdfContextBounds.width)
        }
        
        let cardRect = CGRect(x: margin, y: yPos, width: contentWidth, height: 180)
        UIColor.secondarySystemBackground.setFill()
        UIBezierPath(roundedRect: cardRect, cornerRadius: 12).fill()
        
        yPos += 12
        yPos = drawSectionTitle("Customer Authorization", at: yPos, x: margin + 12, withIcon: "signature")
        
        if let name = order.clientName {
            yPos = drawKeyValueStyled("Signed By", name, at: yPos, x: margin + 12, width: contentWidth - 24)
        }
        if let signedAt = order.signedAt {
            yPos = drawKeyValueStyled("Date", formatDate(signedAt), at: yPos, x: margin + 12, width: contentWidth - 24)
        }
        
        yPos += 8
        
        let sigWidth: CGFloat = 250
        let sigHeight: CGFloat = 60
        let sigRect = CGRect(x: margin + 12, y: yPos, width: sigWidth, height: sigHeight)
        
        let sigPath = UIBezierPath(roundedRect: sigRect, cornerRadius: 8)
        UIColor.systemGray6.setFill()
        sigPath.fill()
        UIColor.systemGray3.setStroke()
        sigPath.lineWidth = 1
        sigPath.stroke()
        
        if let sigImage = signatureImage {
            let scaledImage = resizeImage(sigImage, targetSize: CGSize(width: sigWidth, height: sigHeight))
            scaledImage.draw(in: sigRect)
        } else {
            let placeholderAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.italicSystemFont(ofSize: 11),
                .foregroundColor: UIColor.systemGray
            ]
            "Customer Signature".draw(in: CGRect(x: margin + 12 + 60, y: yPos + 20, width: 130, height: 20), withAttributes: placeholderAttrs)
        }
        
        return (yPos + sigHeight + 20, currentPageNumber)
    }
    
    private func drawProfessionalFooter(at y: CGFloat, margin: CGFloat, pageWidth: CGFloat, pageNumber: Int) {
        let footerAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 8),
            .foregroundColor: UIColor.tertiaryLabel
        ]
        
        let leftText = "CAFM Field Management System"
        leftText.draw(at: CGPoint(x: margin, y: y), withAttributes: footerAttrs)
        
        let centerText = "Generated on \(formatDate(Date()))"
        let centerSize = centerText.size(withAttributes: footerAttrs)
        centerText.draw(at: CGPoint(x: (pageWidth - centerSize.width) / 2, y: y), withAttributes: footerAttrs)
        
        let rightText = "Page \(pageNumber)"
        let rightSize = rightText.size(withAttributes: footerAttrs)
        rightText.draw(at: CGPoint(x: pageWidth - margin - rightSize.width, y: y), withAttributes: footerAttrs)
    }
    
    // MARK: - Helper Drawing Methods
    
    private func drawSectionTitle(_ title: String, at y: CGFloat, x: CGFloat, withIcon icon: String? = nil) -> CGFloat {
        let attrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 14, weight: .semibold),
            .foregroundColor: UIColor.label
        ]
        
        if let icon = icon {
            let iconAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 14),
                .foregroundColor: UIColor.systemBlue
            ]
            let iconString = NSAttributedString(string: "\(icon) ", attributes: iconAttrs)
            let titleString = NSAttributedString(string: title, attributes: attrs)
            let combined = NSMutableAttributedString()
            combined.append(iconString)
            combined.append(titleString)
            combined.draw(at: CGPoint(x: x, y: y))
        } else {
            title.draw(at: CGPoint(x: x, y: y), withAttributes: attrs)
        }
        
        return y + 22
    }
    
    private func drawKeyValueStyled(_ key: String, _ value: String, at y: CGFloat, x: CGFloat, width: CGFloat, valueColor: UIColor? = nil) -> CGFloat {
        let keyAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 10, weight: .medium),
            .foregroundColor: UIColor.secondaryLabel
        ]
        let valAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 10, weight: .regular),
            .foregroundColor: valueColor ?? UIColor.label
        ]
        
        key.draw(at: CGPoint(x: x, y: y), withAttributes: keyAttrs)
        value.draw(in: CGRect(x: x + 110, y: y, width: width - 110, height: 20), withAttributes: valAttrs)
        return y + 18
    }
    
    private func drawDivider(at y: CGFloat, x: CGFloat, width: CGFloat, thickness: CGFloat = 0.5) -> CGFloat {
        let path = UIBezierPath()
        path.move(to: CGPoint(x: x, y: y))
        path.addLine(to: CGPoint(x: x + width, y: y))
        UIColor.separator.setStroke()
        path.lineWidth = thickness
        path.stroke()
        return y
    }
    
    private func calculateTextHeight(_ text: String, width: CGFloat, font: UIFont) -> CGFloat {
        let attributes: [NSAttributedString.Key: Any] = [.font: font]
        let size = (text as NSString).boundingRect(
            with: CGSize(width: width, height: .greatestFiniteMagnitude),
            options: .usesLineFragmentOrigin,
            attributes: attributes,
            context: nil
        )
        return ceil(size.height)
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
        if remaining == 0 { return "\(hours)h" }
        return "\(hours)h \(remaining)m"
    }
}

// MARK: - Save to Device Extension

extension WorkOrderPDFService {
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
