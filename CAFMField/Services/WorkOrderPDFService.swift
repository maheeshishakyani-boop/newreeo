//import Foundation
//import PDFKit
//import UIKit
//import FirebaseCore
//import FirebaseFirestore
//
//class WorkOrderPDFService {
//    static let shared = WorkOrderPDFService()
//    private let maxImageDimension: CGFloat = 800 // Optimized image size
//    private let imageCompressionQuality: CGFloat = 0.7 // Balanced quality/size
//    
//    private init() {}
//    
//    // MARK: - Public Methods with Optimized Image Loading
//    
//    func generatePDF(withImagesFor order: WorkOrder, workRequest: WorkRequest? = nil, kpiResult: KPIResult? = nil) async -> Data? {
//        // Use TaskGroup for parallel image downloads
//        let images = await downloadAllImagesParallel(order: order, workRequest: workRequest)
//        
//        return generateProfessionalPDF(
//            order: order,
//            workRequest: workRequest,
//            workRequestImages: images.workRequestImages,
//            beforeImage: images.beforeImage,
//            afterImages: images.afterImages,
//            signatureImage: images.signatureImage,
//            kpiResult: kpiResult
//        )
//    }
//    
//    // MARK: - Parallel Image Download
//    
//    private func downloadAllImagesParallel(order: WorkOrder, workRequest: WorkRequest?) async -> (
//        workRequestImages: [UIImage],
//        beforeImage: UIImage?,
//        afterImages: [UIImage],
//        signatureImage: UIImage?
//    ) {
//        async let workRequestImages = downloadMultipleImages(workRequest?.imageUrls ?? [])
//        async let beforeImage = downloadSingleImage(order.beforeImageUrl)
//        async let afterImages = downloadMultipleImages(order.afterImageUrls)
//        async let signatureImage = downloadSingleImage(order.signatureImageUrl)
//        
//        return await (
//            workRequestImages: workRequestImages,
//            beforeImage: beforeImage,
//            afterImages: afterImages,
//            signatureImage: signatureImage
//        )
//    }
//    
//    private func downloadMultipleImages(_ urls: [String]) async -> [UIImage] {
//        await withTaskGroup(of: UIImage?.self) { group in
//            for urlString in urls {
//                group.addTask {
//                    await self.downloadOptimizedImage(from: urlString)
//                }
//            }
//            
//            var images: [UIImage] = []
//            for await image in group {
//                if let image = image {
//                    images.append(image)
//                }
//            }
//            return images
//        }
//    }
//    
//    private func downloadSingleImage(_ urlString: String?) async -> UIImage? {
//        guard let urlString = urlString else { return nil }
//        return await downloadOptimizedImage(from: urlString)
//    }
//    
//    private func downloadOptimizedImage(from urlString: String) async -> UIImage? {
//        guard let url = URL(string: urlString) else { return nil }
//        
//        do {
//            let (data, _) = try await URLSession.shared.data(from: url)
//            guard let image = UIImage(data: data) else { return nil }
//            
//            // Optimize image size and quality
//            return optimizeImage(image)
//        } catch {
//            print("❌ Failed to download image: \(error.localizedDescription)")
//            return nil
//        }
//    }
//    
//    private func optimizeImage(_ image: UIImage) -> UIImage {
//        let originalSize = image.size
//        let scale = min(maxImageDimension / max(originalSize.width, originalSize.height), 1.0)
//        
//        if scale >= 1.0 {
//            // If image is already small enough, just compress
//            guard let compressedData = image.jpegData(compressionQuality: imageCompressionQuality),
//                  let compressedImage = UIImage(data: compressedData) else {
//                return image
//            }
//            return compressedImage
//        }
//        
//        let newSize = CGSize(width: originalSize.width * scale, height: originalSize.height * scale)
//        
//        UIGraphicsBeginImageContextWithOptions(newSize, true, 1.0)
//        image.draw(in: CGRect(origin: .zero, size: newSize))
//        let resizedImage = UIGraphicsGetImageFromCurrentImageContext()
//        UIGraphicsEndImageContext()
//        
//        guard let finalImage = resizedImage,
//              let compressedData = finalImage.jpegData(compressionQuality: imageCompressionQuality),
//              let optimizedImage = UIImage(data: compressedData) else {
//            return image
//        }
//        
//        return optimizedImage
//    }
//    
//    // MARK: - Professional PDF Generation
//    
//    // MARK: - Professional PDF Generation
//
//    private func generateProfessionalPDF(
//        order: WorkOrder,
//        workRequest: WorkRequest?,
//        workRequestImages: [UIImage],
//        beforeImage: UIImage?,
//        afterImages: [UIImage],
//        signatureImage: UIImage?,
//        kpiResult: KPIResult?
//    ) -> Data {
//        let pageWidth: CGFloat = 612  // 8.5" x 11" at 72 DPI
//        let pageHeight: CGFloat = 792
//        let margin: CGFloat = 48
//        let contentWidth = pageWidth - margin * 2
//        
//        let pdfMetaData = [
//            kCGPDFContextCreator: "CAFM Field Management System",
//            kCGPDFContextTitle: "Work Order Report - \(order.orderNumber)",
//            kCGPDFContextAuthor: "CAFM Field",
//            kCGPDFContextSubject: "Work Order Completion Report"
//        ] as [String: Any]
//        
//        let format = UIGraphicsPDFRendererFormat()
//        format.documentInfo = pdfMetaData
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
//            // Professional Header with Gradient Effect
//            yPos = drawProfessionalHeader(at: yPos, margin: margin, pageWidth: pageWidth)
//            
//            // Order Information Card
//            yPos = drawOrderCard(order: order, at: yPos, margin: margin, contentWidth: contentWidth)
//            
//            // Work Request Details
//            if let wr = workRequest {
//                let workRequestResult = drawWorkRequestCard(request: wr, at: yPos, margin: margin, contentWidth: contentWidth, context: context, pageHeight: pageHeight, pageNumber: &pageNumber)
//                yPos = workRequestResult.yPos
//                pageNumber = workRequestResult.pageNumber
//            }
//            
//            // Description with styled background
//            if !order.description.isEmpty {
//                let descriptionResult = drawDescriptionCard(order.description, at: yPos, margin: margin, contentWidth: contentWidth, context: context, pageHeight: pageHeight, pageNumber: &pageNumber)
//                yPos = descriptionResult.yPos
//                pageNumber = descriptionResult.pageNumber
//            }
//            
//            // Timeline with visual indicators
//            let timelineResult = drawTimelineCard(order: order, at: yPos, margin: margin, contentWidth: contentWidth, context: context, pageHeight: pageHeight, pageNumber: &pageNumber)
//            yPos = timelineResult.yPos
//            pageNumber = timelineResult.pageNumber
//            
//            // Checklist with status indicators
//            if !order.taskCompletions.isEmpty {
//                let checklistResult = drawChecklistCard(order: order, at: yPos, margin: margin, contentWidth: contentWidth, context: context, pageHeight: pageHeight, pageNumber: &pageNumber)
//                yPos = checklistResult.yPos
//                pageNumber = checklistResult.pageNumber
//            }
//            
//            // Work Request Images Gallery
//            if !workRequestImages.isEmpty {
//                let galleryResult = drawImageGallery(title: "Work Request Documentation", images: workRequestImages, at: yPos, margin: margin, contentWidth: contentWidth, context: context, pageHeight: pageHeight, pageNumber: &pageNumber)
//                yPos = galleryResult.yPos
//                pageNumber = galleryResult.pageNumber
//            }
//            
//            // Before/After Comparison
//            if let before = beforeImage {
//                let comparisonResult = drawComparisonSection(beforeImage: before, afterImages: afterImages, at: yPos, margin: margin, contentWidth: contentWidth, context: context, pageHeight: pageHeight, pageNumber: &pageNumber)
//                yPos = comparisonResult.yPos
//                pageNumber = comparisonResult.pageNumber
//            } else if !afterImages.isEmpty {
//                let galleryResult = drawImageGallery(title: "After Work Photos", images: afterImages, at: yPos, margin: margin, contentWidth: contentWidth, context: context, pageHeight: pageHeight, pageNumber: &pageNumber)
//                yPos = galleryResult.yPos
//                pageNumber = galleryResult.pageNumber
//            }
//            
//            // KPI Performance Dashboard
//            if let kpi = kpiResult {
//                let kpiResult_ = drawKPIDashboard(kpi: kpi, at: yPos, margin: margin, contentWidth: contentWidth, context: context, pageHeight: pageHeight, pageNumber: &pageNumber)
//                yPos = kpiResult_.yPos
//                pageNumber = kpiResult_.pageNumber
//            }
//            
//            // Signature Section with stylized box
//            let signatureResult = drawSignatureSection(order: order, signatureImage: signatureImage, at: yPos, margin: margin, contentWidth: contentWidth, context: context, pageHeight: pageHeight, pageNumber: &pageNumber)
//            yPos = signatureResult.yPos
//            pageNumber = signatureResult.pageNumber
//            
//            // Professional Footer
//            drawProfessionalFooter(at: pageHeight - margin, margin: margin, pageWidth: pageWidth, pageNumber: pageNumber)
//        }
//        
//        return data
//    }
//    
//    // MARK: - Professional Drawing Components
//    
//    private func drawProfessionalHeader(at y: CGFloat, margin: CGFloat, pageWidth: CGFloat) -> CGFloat {
//        var yPos = y
//        
//        // Header background bar
//        let headerRect = CGRect(x: margin - 8, y: yPos - 12, width: pageWidth - (margin * 2) + 16, height: 80)
//        UIColor.systemBlue.withAlphaComponent(0.1).setFill()
//        UIBezierPath(roundedRect: headerRect, cornerRadius: 8).fill()
//        
//        let titleAttrs: [NSAttributedString.Key: Any] = [
//            .font: UIFont.systemFont(ofSize: 28, weight: .heavy),
//            .foregroundColor: UIColor.systemBlue
//        ]
//        let title = "WORK ORDER REPORT"
//        title.draw(at: CGPoint(x: margin, y: yPos), withAttributes: titleAttrs)
//        yPos += 38
//        
//        let subAttrs: [NSAttributedString.Key: Any] = [
//            .font: UIFont.systemFont(ofSize: 13, weight: .medium),
//            .foregroundColor: UIColor.secondaryLabel
//        ]
//        "CAFM Field Management System • Professional Work Order Documentation".draw(at: CGPoint(x: margin, y: yPos), withAttributes: subAttrs)
//        yPos += 28
//        
//        yPos = drawDivider(at: yPos, x: margin, width: pageWidth - margin * 2, thickness: 2)
//        yPos += 20
//        
//        return yPos
//    }
//    
//    private func drawOrderCard(order: WorkOrder, at y: CGFloat, margin: CGFloat, contentWidth: CGFloat) -> CGFloat {
//        var yPos = y
//        
//        // Card background
//        let cardRect = CGRect(x: margin, y: yPos, width: contentWidth, height: 130)
//        UIColor.secondarySystemBackground.setFill()
//        UIBezierPath(roundedRect: cardRect, cornerRadius: 12).fill()
//        
//        yPos += 12
//        yPos = drawSectionTitle("Order Information", at: yPos, x: margin + 12, withIcon: "doc.text.fill")
//        
//        let leftColumn = margin + 12
//        let rightColumn = margin + contentWidth / 2 + 8
//        
//        yPos = drawKeyValueStyled("Order Number", order.orderNumber, at: yPos, x: leftColumn, width: contentWidth / 2 - 16)
//        yPos = drawKeyValueStyled("Status", order.status.rawValue, at: yPos, x: rightColumn, width: contentWidth / 2 - 16, valueColor: order.status == .COMPLETED ? .systemGreen : .systemOrange)
//        yPos = drawKeyValueStyled("Priority", order.priority.rawValue, at: yPos, x: leftColumn, width: contentWidth / 2 - 16)
//        yPos = drawKeyValueStyled("Asset", "\(order.assetName) (\(order.assetTag))", at: yPos, x: rightColumn, width: contentWidth / 2 - 16)
//        yPos = drawKeyValueStyled("Technician", order.technicianName, at: yPos, x: leftColumn, width: contentWidth / 2 - 16)
//        
//        return yPos + 16
//    }
//    
//    private func drawWorkRequestCard(request: WorkRequest, at y: CGFloat, margin: CGFloat, contentWidth: CGFloat, context: UIGraphicsPDFRendererContext, pageHeight: CGFloat, pageNumber: inout Int) -> (yPos: CGFloat, pageNumber: Int) {
//        var yPos = y
//        var currentPageNumber = pageNumber
//        
//        if yPos > pageHeight - 150 {
//            context.beginPage()
//            currentPageNumber += 1
//            yPos = margin
//            yPos = drawProfessionalHeader(at: yPos, margin: margin, pageWidth: context.pdfContextBounds.width)
//        }
//        
//        let cardRect = CGRect(x: margin, y: yPos, width: contentWidth, height: 130)
//        UIColor.secondarySystemBackground.setFill()
//        UIBezierPath(roundedRect: cardRect, cornerRadius: 12).fill()
//        
//        yPos += 12
//        yPos = drawSectionTitle("Work Request Details", at: yPos, x: margin + 12, withIcon: "pencil.and.list.clipboard")
//        
//        let leftColumn = margin + 12
//        let rightColumn = margin + contentWidth / 2 + 8
//        
//        yPos = drawKeyValueStyled("Request Number", request.requestNumber, at: yPos, x: leftColumn, width: contentWidth / 2 - 16)
//        yPos = drawKeyValueStyled("Tenant", request.tenantName, at: yPos, x: rightColumn, width: contentWidth / 2 - 16)
//        yPos = drawKeyValueStyled("Priority", request.priority.rawValue, at: yPos, x: leftColumn, width: contentWidth / 2 - 16)
//        
//        if let created = request.createdAt?.dateValue() {
//            yPos = drawKeyValueStyled("Submitted", formatDate(created), at: yPos, x: rightColumn, width: contentWidth / 2 - 16)
//        }
//        
//        return (yPos + 16, currentPageNumber)
//    }
//    
//    private func drawDescriptionCard(_ text: String, at y: CGFloat, margin: CGFloat, contentWidth: CGFloat, context: UIGraphicsPDFRendererContext, pageHeight: CGFloat, pageNumber: inout Int) -> (yPos: CGFloat, pageNumber: Int) {
//        var yPos = y
//        var currentPageNumber = pageNumber
//        
//        if yPos > pageHeight - 150 {
//            context.beginPage()
//            currentPageNumber += 1
//            yPos = margin
//            yPos = drawProfessionalHeader(at: yPos, margin: margin, pageWidth: context.pdfContextBounds.width)
//        }
//        
//        let descriptionHeight = calculateTextHeight(text, width: contentWidth - 24, font: UIFont.systemFont(ofSize: 11))
//        let cardHeight = max(80, descriptionHeight + 40)
//        
//        let cardRect = CGRect(x: margin, y: yPos, width: contentWidth, height: cardHeight)
//        UIColor.secondarySystemBackground.setFill()
//        UIBezierPath(roundedRect: cardRect, cornerRadius: 12).fill()
//        
//        yPos += 12
//        yPos = drawSectionTitle("Work Description", at: yPos, x: margin + 12, withIcon: "text.quote")
//        
//        let textRect = CGRect(x: margin + 12, y: yPos, width: contentWidth - 24, height: descriptionHeight)
//        let paragraphStyle = NSMutableParagraphStyle()
//        paragraphStyle.lineSpacing = 4
//        let attrs: [NSAttributedString.Key: Any] = [
//            .font: UIFont.systemFont(ofSize: 11),
//            .foregroundColor: UIColor.label,
//            .paragraphStyle: paragraphStyle
//        ]
//        text.draw(in: textRect, withAttributes: attrs)
//        
//        return (yPos + descriptionHeight + 16, currentPageNumber)
//    }
//    
//    private func drawTimelineCard(order: WorkOrder, at y: CGFloat, margin: CGFloat, contentWidth: CGFloat, context: UIGraphicsPDFRendererContext, pageHeight: CGFloat, pageNumber: inout Int) -> (yPos: CGFloat, pageNumber: Int) {
//        var yPos = y
//        var currentPageNumber = pageNumber
//        
//        if yPos > pageHeight - 150 {
//            context.beginPage()
//            currentPageNumber += 1
//            yPos = margin
//            yPos = drawProfessionalHeader(at: yPos, margin: margin, pageWidth: context.pdfContextBounds.width)
//        }
//        
//        let cardRect = CGRect(x: margin, y: yPos, width: contentWidth, height: 140)
//        UIColor.secondarySystemBackground.setFill()
//        UIBezierPath(roundedRect: cardRect, cornerRadius: 12).fill()
//        
//        yPos += 12
//        yPos = drawSectionTitle("Timeline", at: yPos, x: margin + 12, withIcon: "clock.fill")
//        
//        let leftColumn = margin + 12
//        let rightColumn = margin + contentWidth / 2 + 8
//        
//        if let created = order.createdAt?.dateValue() {
//            yPos = drawKeyValueStyled("Created", formatDate(created), at: yPos, x: leftColumn, width: contentWidth / 2 - 16)
//        }
//        if let started = order.startedAt {
//            yPos = drawKeyValueStyled("Started", formatDate(started), at: yPos, x: rightColumn, width: contentWidth / 2 - 16)
//        }
//        if let completed = order.completedAt {
//            yPos = drawKeyValueStyled("Completed", formatDate(completed), at: yPos, x: leftColumn, width: contentWidth / 2 - 16)
//        }
//        if let response = order.responseTimeMinutes {
//            yPos = drawKeyValueStyled("Response Time", formatMinutes(response), at: yPos, x: rightColumn, width: contentWidth / 2 - 16, valueColor: (response <= 60) ? .systemGreen : .systemOrange)
//        }
//        if let resolution = order.resolutionTimeMinutes {
//            yPos = drawKeyValueStyled("Resolution Time", formatMinutes(resolution), at: yPos, x: leftColumn, width: contentWidth / 2 - 16, valueColor: (resolution <= 120) ? .systemGreen : .systemOrange)
//        }
//        
//        return (yPos + 16, currentPageNumber)
//    }
//    
//    private func drawChecklistCard(order: WorkOrder, at y: CGFloat, margin: CGFloat, contentWidth: CGFloat, context: UIGraphicsPDFRendererContext, pageHeight: CGFloat, pageNumber: inout Int) -> (yPos: CGFloat, pageNumber: Int) {
//        var yPos = y
//        var currentPageNumber = pageNumber
//        let tasksHeight = CGFloat(order.taskCompletions.count) * 22
//        
//        if yPos > pageHeight - 150 {
//            context.beginPage()
//            currentPageNumber += 1
//            yPos = margin
//            yPos = drawProfessionalHeader(at: yPos, margin: margin, pageWidth: context.pdfContextBounds.width)
//        }
//        
//        let cardRect = CGRect(x: margin, y: yPos, width: contentWidth, height: tasksHeight + 50)
//        UIColor.secondarySystemBackground.setFill()
//        UIBezierPath(roundedRect: cardRect, cornerRadius: 12).fill()
//        
//        yPos += 12
//        yPos = drawSectionTitle("Checklist: \(order.checklistName)", at: yPos, x: margin + 12, withIcon: "checklist")
//        
//        for task in order.taskCompletions {
//            let checkSymbol = task.completed ? "✅" : "❌"
//            let checkAttrs: [NSAttributedString.Key: Any] = [
//                .font: UIFont.systemFont(ofSize: 14)
//            ]
//            let textAttrs: [NSAttributedString.Key: Any] = [
//                .font: UIFont.systemFont(ofSize: 11),
//                .foregroundColor: task.completed ? UIColor.label : UIColor.secondaryLabel,
//                .strikethroughStyle: task.completed ? 0 : NSUnderlineStyle.single.rawValue
//            ]
//            
//            checkSymbol.draw(at: CGPoint(x: margin + 12, y: yPos), withAttributes: checkAttrs)
//            task.title.draw(at: CGPoint(x: margin + 36, y: yPos), withAttributes: textAttrs)
//            yPos += 22
//        }
//        
//        return (yPos + 16, currentPageNumber)
//    }
//    
//    private func drawImageGallery(title: String, images: [UIImage], at y: CGFloat, margin: CGFloat, contentWidth: CGFloat, context: UIGraphicsPDFRendererContext, pageHeight: CGFloat, pageNumber: inout Int) -> (yPos: CGFloat, pageNumber: Int) {
//        var yPos = y
//        var currentPageNumber = pageNumber
//        
//        let imagesPerRow = 3
//        let imageSize: CGFloat = (contentWidth - 40) / CGFloat(imagesPerRow)
//        let rows = Int(ceil(Double(images.count) / Double(imagesPerRow)))
//        let galleryHeight = CGFloat(rows) * (imageSize + 16) + 60
//        
//        if yPos + galleryHeight > pageHeight - 100 {
//            context.beginPage()
//            currentPageNumber += 1
//            yPos = margin
//            yPos = drawProfessionalHeader(at: yPos, margin: margin, pageWidth: context.pdfContextBounds.width)
//        }
//        
//        let cardRect = CGRect(x: margin, y: yPos, width: contentWidth, height: galleryHeight)
//        UIColor.secondarySystemBackground.setFill()
//        UIBezierPath(roundedRect: cardRect, cornerRadius: 12).fill()
//        
//        yPos += 12
//        yPos = drawSectionTitle(title, at: yPos, x: margin + 12, withIcon: "photo.fill")
//        
//        for (index, image) in images.prefix(9).enumerated() {
//            let row = index / imagesPerRow
//            let col = index % imagesPerRow
//            let xPos = margin + 12 + CGFloat(col) * (imageSize + 8)
//            let yPosImage = yPos + CGFloat(row) * (imageSize + 12)
//            
//            let rect = CGRect(x: xPos, y: yPosImage, width: imageSize, height: imageSize)
//            
//            // Draw rounded image
//            let path = UIBezierPath(roundedRect: rect, cornerRadius: 8)
//            UIColor.systemGray5.setFill()
//            path.fill()
//            
//            let scaledImage = resizeImage(image, targetSize: CGSize(width: imageSize, height: imageSize))
//            scaledImage.draw(in: rect)
//            
//            // Add border
//            UIColor.systemGray3.setStroke()
//            path.lineWidth = 1
//            path.stroke()
//        }
//        
//        yPos += CGFloat(rows) * (imageSize + 12) + 20
//        return (yPos, currentPageNumber)
//    }
//    
//    private func drawComparisonSection(beforeImage: UIImage, afterImages: [UIImage], at y: CGFloat, margin: CGFloat, contentWidth: CGFloat, context: UIGraphicsPDFRendererContext, pageHeight: CGFloat, pageNumber: inout Int) -> (yPos: CGFloat, pageNumber: Int) {
//        var yPos = y
//        var currentPageNumber = pageNumber
//        
//        let imageHeight: CGFloat = 200
//        let galleryHeight = imageHeight + 80
//        
//        if yPos + galleryHeight > pageHeight - 100 {
//            context.beginPage()
//            currentPageNumber += 1
//            yPos = margin
//            yPos = drawProfessionalHeader(at: yPos, margin: margin, pageWidth: context.pdfContextBounds.width)
//        }
//        
//        let cardRect = CGRect(x: margin, y: yPos, width: contentWidth, height: galleryHeight)
//        UIColor.secondarySystemBackground.setFill()
//        UIBezierPath(roundedRect: cardRect, cornerRadius: 12).fill()
//        
//        yPos += 12
//        yPos = drawSectionTitle("Before & After Comparison", at: yPos, x: margin + 12, withIcon: "arrow.left.arrow.right")
//        
//        // Before Image
//        let beforeRect = CGRect(x: margin + 12, y: yPos, width: (contentWidth - 32) / 2, height: imageHeight)
//        let beforeLabel = "BEFORE"
//        beforeLabel.draw(at: CGPoint(x: beforeRect.midX - 25, y: yPos - 16), withAttributes: [
//            .font: UIFont.systemFont(ofSize: 10, weight: .bold),
//            .foregroundColor: UIColor.systemOrange
//        ])
//        
//        let beforePath = UIBezierPath(roundedRect: beforeRect, cornerRadius: 8)
//        UIColor.systemGray5.setFill()
//        beforePath.fill()
//        resizeImage(beforeImage, targetSize: CGSize(width: beforeRect.width, height: beforeRect.height)).draw(in: beforeRect)
//        beforePath.stroke()
//        
//        // After Image (first one if available)
//        let afterRect = CGRect(x: margin + contentWidth / 2 + 4, y: yPos, width: (contentWidth - 32) / 2, height: imageHeight)
//        let afterLabel = "AFTER"
//        afterLabel.draw(at: CGPoint(x: afterRect.midX - 25, y: yPos - 16), withAttributes: [
//            .font: UIFont.systemFont(ofSize: 10, weight: .bold),
//            .foregroundColor: UIColor.systemGreen
//        ])
//        
//        let afterPath = UIBezierPath(roundedRect: afterRect, cornerRadius: 8)
//        UIColor.systemGray5.setFill()
//        afterPath.fill()
//        
//        if let firstAfter = afterImages.first {
//            resizeImage(firstAfter, targetSize: CGSize(width: afterRect.width, height: afterRect.height)).draw(in: afterRect)
//        }
//        afterPath.stroke()
//        
//        yPos += imageHeight + 30
//        return (yPos, currentPageNumber)
//    }
//    
//    private func drawKPIDashboard(kpi: KPIResult, at y: CGFloat, margin: CGFloat, contentWidth: CGFloat, context: UIGraphicsPDFRendererContext, pageHeight: CGFloat, pageNumber: inout Int) -> (yPos: CGFloat, pageNumber: Int) {
//        var yPos = y
//        var currentPageNumber = pageNumber
//        
//        if yPos > pageHeight - 150 {
//            context.beginPage()
//            currentPageNumber += 1
//            yPos = margin
//            yPos = drawProfessionalHeader(at: yPos, margin: margin, pageWidth: context.pdfContextBounds.width)
//        }
//        
//        let cardRect = CGRect(x: margin, y: yPos, width: contentWidth, height: 120)
//        let gradient = CAGradientLayer()
//        gradient.colors = kpi.overallMet ?
//            [UIColor.systemGreen.cgColor, UIColor.systemGreen.withAlphaComponent(0.7).cgColor] :
//            [UIColor.systemOrange.cgColor, UIColor.systemOrange.withAlphaComponent(0.7).cgColor]
//        
//        UIColor.secondarySystemBackground.setFill()
//        UIBezierPath(roundedRect: cardRect, cornerRadius: 12).fill()
//        
//        yPos += 12
//        yPos = drawSectionTitle("Performance Metrics", at: yPos, x: margin + 12, withIcon: "gauge.medium")
//        
//        // Response Time Progress
//        let responsePercent = min(CGFloat(kpi.responseTimeActual) / CGFloat(kpi.responseTimeTarget), 1.0)
//        yPos = drawProgressBar(label: "Response Time", target: formatMinutes(kpi.responseTimeTarget), actual: formatMinutes(kpi.responseTimeActual), percent: responsePercent, at: yPos, margin: margin + 12, width: contentWidth - 24)
//        
//        // Resolution Time Progress
//        let resolutionPercent = min(CGFloat(kpi.resolutionTimeActual) / CGFloat(kpi.resolutionTimeTarget), 1.0)
//        yPos = drawProgressBar(label: "Resolution Time", target: formatMinutes(kpi.resolutionTimeTarget), actual: formatMinutes(kpi.resolutionTimeActual), percent: resolutionPercent, at: yPos, margin: margin + 12, width: contentWidth - 24)
//        
//        let statusText = kpi.overallMet ? "✓ KPI Requirements Satisfied" : "✗ KPI Requirements Not Met"
//        let statusColor = kpi.overallMet ? UIColor.systemGreen : UIColor.systemRed
//        let statusAttrs: [NSAttributedString.Key: Any] = [
//            .font: UIFont.systemFont(ofSize: 12, weight: .bold),
//            .foregroundColor: statusColor
//        ]
//        statusText.draw(at: CGPoint(x: margin + 12, y: yPos), withAttributes: statusAttrs)
//        
//        return (yPos + 30, currentPageNumber)
//    }
//    
//    private func drawProgressBar(label: String, target: String, actual: String, percent: CGFloat, at y: CGFloat, margin: CGFloat, width: CGFloat) -> CGFloat {
//        var yPos = y
//        
//        let labelAttrs: [NSAttributedString.Key: Any] = [
//            .font: UIFont.systemFont(ofSize: 10, weight: .medium),
//            .foregroundColor: UIColor.secondaryLabel
//        ]
//        "\(label):".draw(at: CGPoint(x: margin, y: yPos), withAttributes: labelAttrs)
//        
//        let valuesAttrs: [NSAttributedString.Key: Any] = [
//            .font: UIFont.systemFont(ofSize: 10),
//            .foregroundColor: UIColor.label
//        ]
//        "Target: \(target) • Actual: \(actual)".draw(at: CGPoint(x: margin + 80, y: yPos), withAttributes: valuesAttrs)
//        
//        yPos += 14
//        
//        let barWidth = width
//        let barHeight: CGFloat = 8
//        let backgroundRect = CGRect(x: margin, y: yPos, width: barWidth, height: barHeight)
//        UIColor.systemGray5.setFill()
//        UIBezierPath(roundedRect: backgroundRect, cornerRadius: 4).fill()
//        
//        let fillRect = CGRect(x: margin, y: yPos, width: barWidth * percent, height: barHeight)
//        let fillColor = percent >= 1.0 ? UIColor.systemGreen : (percent >= 0.8 ? UIColor.systemYellow : UIColor.systemRed)
//        fillColor.setFill()
//        UIBezierPath(roundedRect: fillRect, cornerRadius: 4).fill()
//        
//        return yPos + barHeight + 12
//    }
//    
//    private func drawSignatureSection(order: WorkOrder, signatureImage: UIImage?, at y: CGFloat, margin: CGFloat, contentWidth: CGFloat, context: UIGraphicsPDFRendererContext, pageHeight: CGFloat, pageNumber: inout Int) -> (yPos: CGFloat, pageNumber: Int) {
//        var yPos = y
//        var currentPageNumber = pageNumber
//        
//        if yPos > pageHeight - 200 {
//            context.beginPage()
//            currentPageNumber += 1
//            yPos = margin
//            yPos = drawProfessionalHeader(at: yPos, margin: margin, pageWidth: context.pdfContextBounds.width)
//        }
//        
//        let cardRect = CGRect(x: margin, y: yPos, width: contentWidth, height: 180)
//        UIColor.secondarySystemBackground.setFill()
//        UIBezierPath(roundedRect: cardRect, cornerRadius: 12).fill()
//        
//        yPos += 12
//        yPos = drawSectionTitle("Customer Authorization", at: yPos, x: margin + 12, withIcon: "signature")
//        
//        if let name = order.clientName {
//            yPos = drawKeyValueStyled("Signed By", name, at: yPos, x: margin + 12, width: contentWidth - 24)
//        }
//        if let signedAt = order.signedAt {
//            yPos = drawKeyValueStyled("Date", formatDate(signedAt), at: yPos, x: margin + 12, width: contentWidth - 24)
//        }
//        
//        yPos += 8
//        
//        let sigWidth: CGFloat = 250
//        let sigHeight: CGFloat = 60
//        let sigRect = CGRect(x: margin + 12, y: yPos, width: sigWidth, height: sigHeight)
//        
//        let sigPath = UIBezierPath(roundedRect: sigRect, cornerRadius: 8)
//        UIColor.systemGray6.setFill()
//        sigPath.fill()
//        UIColor.systemGray3.setStroke()
//        sigPath.lineWidth = 1
//        sigPath.stroke()
//        
//        if let sigImage = signatureImage {
//            let scaledImage = resizeImage(sigImage, targetSize: CGSize(width: sigWidth, height: sigHeight))
//            scaledImage.draw(in: sigRect)
//        } else {
//            let placeholderAttrs: [NSAttributedString.Key: Any] = [
//                .font: UIFont.italicSystemFont(ofSize: 11),
//                .foregroundColor: UIColor.systemGray
//            ]
//            "Customer Signature".draw(in: CGRect(x: margin + 12 + 60, y: yPos + 20, width: 130, height: 20), withAttributes: placeholderAttrs)
//        }
//        
//        return (yPos + sigHeight + 20, currentPageNumber)
//    }
//    
//    private func drawProfessionalFooter(at y: CGFloat, margin: CGFloat, pageWidth: CGFloat, pageNumber: Int) {
//        let footerAttrs: [NSAttributedString.Key: Any] = [
//            .font: UIFont.systemFont(ofSize: 8),
//            .foregroundColor: UIColor.tertiaryLabel
//        ]
//        
//        let leftText = "CAFM Field Management System"
//        leftText.draw(at: CGPoint(x: margin, y: y), withAttributes: footerAttrs)
//        
//        let centerText = "Generated on \(formatDate(Date()))"
//        let centerSize = centerText.size(withAttributes: footerAttrs)
//        centerText.draw(at: CGPoint(x: (pageWidth - centerSize.width) / 2, y: y), withAttributes: footerAttrs)
//        
//        let rightText = "Page \(pageNumber)"
//        let rightSize = rightText.size(withAttributes: footerAttrs)
//        rightText.draw(at: CGPoint(x: pageWidth - margin - rightSize.width, y: y), withAttributes: footerAttrs)
//    }
//    
//    // MARK: - Helper Drawing Methods
//    
//    private func drawSectionTitle(_ title: String, at y: CGFloat, x: CGFloat, withIcon icon: String? = nil) -> CGFloat {
//        let attrs: [NSAttributedString.Key: Any] = [
//            .font: UIFont.systemFont(ofSize: 14, weight: .semibold),
//            .foregroundColor: UIColor.label
//        ]
//        
//        if let icon = icon {
//            let iconAttrs: [NSAttributedString.Key: Any] = [
//                .font: UIFont.systemFont(ofSize: 14),
//                .foregroundColor: UIColor.systemBlue
//            ]
//            let iconString = NSAttributedString(string: "\(icon) ", attributes: iconAttrs)
//            let titleString = NSAttributedString(string: title, attributes: attrs)
//            let combined = NSMutableAttributedString()
//            combined.append(iconString)
//            combined.append(titleString)
//            combined.draw(at: CGPoint(x: x, y: y))
//        } else {
//            title.draw(at: CGPoint(x: x, y: y), withAttributes: attrs)
//        }
//        
//        return y + 22
//    }
//    
//    private func drawKeyValueStyled(_ key: String, _ value: String, at y: CGFloat, x: CGFloat, width: CGFloat, valueColor: UIColor? = nil) -> CGFloat {
//        let keyAttrs: [NSAttributedString.Key: Any] = [
//            .font: UIFont.systemFont(ofSize: 10, weight: .medium),
//            .foregroundColor: UIColor.secondaryLabel
//        ]
//        let valAttrs: [NSAttributedString.Key: Any] = [
//            .font: UIFont.systemFont(ofSize: 10, weight: .regular),
//            .foregroundColor: valueColor ?? UIColor.label
//        ]
//        
//        key.draw(at: CGPoint(x: x, y: y), withAttributes: keyAttrs)
//        value.draw(in: CGRect(x: x + 110, y: y, width: width - 110, height: 20), withAttributes: valAttrs)
//        return y + 18
//    }
//    
//    private func drawDivider(at y: CGFloat, x: CGFloat, width: CGFloat, thickness: CGFloat = 0.5) -> CGFloat {
//        let path = UIBezierPath()
//        path.move(to: CGPoint(x: x, y: y))
//        path.addLine(to: CGPoint(x: x + width, y: y))
//        UIColor.separator.setStroke()
//        path.lineWidth = thickness
//        path.stroke()
//        return y
//    }
//    
//    private func calculateTextHeight(_ text: String, width: CGFloat, font: UIFont) -> CGFloat {
//        let attributes: [NSAttributedString.Key: Any] = [.font: font]
//        let size = (text as NSString).boundingRect(
//            with: CGSize(width: width, height: .greatestFiniteMagnitude),
//            options: .usesLineFragmentOrigin,
//            attributes: attributes,
//            context: nil
//        )
//        return ceil(size.height)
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
//        if remaining == 0 { return "\(hours)h" }
//        return "\(hours)h \(remaining)m"
//    }
//}
//
//// MARK: - Save to Device Extension
//
//extension WorkOrderPDFService {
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

import Foundation
import PDFKit
import UIKit
import FirebaseCore
import FirebaseFirestore

class WorkOrderPDFService {
    static let shared = WorkOrderPDFService()
    private let maxImageDimension: CGFloat = 1000
    private let imageCompressionQuality: CGFloat = 0.75

    // MARK: - Design Tokens
    private let primaryBlue   = UIColor(red: 0/255,   green: 102/255, blue: 255/255, alpha: 1)
    private let successGreen  = UIColor(red: 16/255,  green: 185/255, blue: 129/255, alpha: 1)
    private let warningOrange = UIColor(red: 245/255, green: 158/255, blue: 11/255,  alpha: 1)
    private let dangerRed     = UIColor(red: 239/255, green: 68/255,  blue: 80/255,  alpha: 1)
    private let labelColor    = UIColor.label
    private let secondaryLabel = UIColor.secondaryLabel
    private let surfaceBg     = UIColor.secondarySystemBackground
    private let separatorColor = UIColor.separator

    private init() {}

    // MARK: - Public Entry Point

    func generatePDF(withImagesFor order: WorkOrder,
                     workRequest: WorkRequest? = nil,
                     kpiResult: KPIResult? = nil) async -> Data? {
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
        async let beforeImage       = downloadSingleImage(order.beforeImageUrl)
        async let afterImages       = downloadMultipleImages(order.afterImageUrls)
        async let signatureImage    = downloadSingleImage(order.signatureImageUrl)
        return await (workRequestImages, beforeImage, afterImages, signatureImage)
    }

    private func downloadMultipleImages(_ urls: [String]) async -> [UIImage] {
        await withTaskGroup(of: UIImage?.self) { group in
            for urlString in urls {
                group.addTask { await self.downloadOptimizedImage(from: urlString) }
            }
            var images: [UIImage] = []
            for await image in group {
                if let image = image { images.append(image) }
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
            return optimizeImage(image)
        } catch {
            print("❌ Failed to download image: \(error.localizedDescription)")
            return nil
        }
    }

    private func optimizeImage(_ image: UIImage) -> UIImage {
        let originalSize = image.size
        let scale = min(maxImageDimension / max(originalSize.width, originalSize.height), 1.0)
        let newSize = scale >= 1.0 ? originalSize :
            CGSize(width: originalSize.width * scale, height: originalSize.height * scale)
        let renderer = UIGraphicsImageRenderer(size: newSize)
        let resized = renderer.image { _ in image.draw(in: CGRect(origin: .zero, size: newSize)) }
        guard let data = resized.jpegData(compressionQuality: imageCompressionQuality),
              let final = UIImage(data: data) else { return image }
        return final
    }

    // MARK: - PDF Generation

    private func generateProfessionalPDF(
        order: WorkOrder,
        workRequest: WorkRequest?,
        workRequestImages: [UIImage],
        beforeImage: UIImage?,
        afterImages: [UIImage],
        signatureImage: UIImage?,
        kpiResult: KPIResult?
    ) -> Data {
        let pageWidth:    CGFloat = 612
        let pageHeight:   CGFloat = 792
        let margin:       CGFloat = 40
        let contentWidth: CGFloat = pageWidth - margin * 2

        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = [
            kCGPDFContextCreator  as String: "CAFM Field Management System",
            kCGPDFContextTitle    as String: "Work Order Report – \(order.orderNumber)",
            kCGPDFContextAuthor   as String: "CAFM Field",
            kCGPDFContextSubject  as String: "Work Order Completion Report"
        ]

        let renderer = UIGraphicsPDFRenderer(
            bounds: CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight),
            format: format
        )

        return renderer.pdfData { ctx in
            // ── Page state ──
            var yPos:       CGFloat = margin
            var pageNumber: Int     = 1

            func newPageIfNeeded(neededHeight: CGFloat) {
                if yPos + neededHeight > pageHeight - margin - 36 {
                    drawFooter(pageNumber: pageNumber, margin: margin, pageWidth: pageWidth, pageHeight: pageHeight)
                    ctx.beginPage()
                    pageNumber += 1
                    yPos = drawHeader(at: margin, margin: margin, pageWidth: pageWidth)
                }
            }

            ctx.beginPage()
            yPos = drawHeader(at: yPos, margin: margin, pageWidth: pageWidth)

            // ── Order Information ──
            let orderCardH = orderCardHeight(order: order)
            newPageIfNeeded(neededHeight: orderCardH)
            yPos = drawOrderCard(order: order, at: yPos, margin: margin, contentWidth: contentWidth)
            yPos += 12

            // ── Work Request ──
            if let wr = workRequest {
                let wrH = workRequestCardHeight(request: wr)
                newPageIfNeeded(neededHeight: wrH)
                yPos = drawWorkRequestCard(request: wr, at: yPos, margin: margin, contentWidth: contentWidth)
                yPos += 12
            }

            // ── Description ──
            if !order.description.isEmpty {
                let descH = calculateTextHeight(order.description,
                                                width: contentWidth - 32,
                                                font: .systemFont(ofSize: 11)) + 56
                newPageIfNeeded(neededHeight: descH)
                yPos = drawDescriptionCard(order.description, at: yPos, margin: margin, contentWidth: contentWidth)
                yPos += 12
            }

            // ── Timeline ──
            let tlH: CGFloat = 180
            newPageIfNeeded(neededHeight: tlH)
            yPos = drawTimelineCard(order: order, at: yPos, margin: margin, contentWidth: contentWidth)
            yPos += 12

            // ── Checklist ──
            if !order.taskCompletions.isEmpty {
                let clH = CGFloat(order.taskCompletions.count) * 24 + 56
                newPageIfNeeded(neededHeight: clH)
                yPos = drawChecklistCard(order: order, at: yPos, margin: margin, contentWidth: contentWidth)
                yPos += 12
            }

            // ── Work Request Images ──
            if !workRequestImages.isEmpty {
                let gH = galleryHeight(count: workRequestImages.count, contentWidth: contentWidth)
                newPageIfNeeded(neededHeight: gH)
                yPos = drawImageGallery(title: "Work Request Documentation",
                                        images: workRequestImages,
                                        at: yPos, margin: margin, contentWidth: contentWidth)
                yPos += 12
            }

            // ── Before / After ──
            if beforeImage != nil || !afterImages.isEmpty {
                let compH: CGFloat = 310
                newPageIfNeeded(neededHeight: compH)
                yPos = drawBeforeAfterSection(beforeImage: beforeImage,
                                              afterImages: afterImages,
                                              at: yPos, margin: margin, contentWidth: contentWidth)
                yPos += 12
            }

            // ── KPI Dashboard ──
            if let kpi = kpiResult {
                let kpiH: CGFloat = kpiBoardHeight()
                newPageIfNeeded(neededHeight: kpiH)
                yPos = drawKPIDashboard(kpi: kpi, at: yPos, margin: margin, contentWidth: contentWidth)
                yPos += 12
            }

            // ── Signature ──
            let sigH: CGFloat = 220
            newPageIfNeeded(neededHeight: sigH)
            yPos = drawSignatureSection(order: order, signatureImage: signatureImage,
                                        at: yPos, margin: margin, contentWidth: contentWidth)

            // Final footer
            drawFooter(pageNumber: pageNumber, margin: margin, pageWidth: pageWidth, pageHeight: pageHeight)
        }
    }

    // MARK: - Header & Footer

    @discardableResult
    private func drawHeader(at y: CGFloat, margin: CGFloat, pageWidth: CGFloat) -> CGFloat {
        var yPos = y

        // Blue accent bar on left edge
        let accentRect = CGRect(x: 0, y: 0, width: 4, height: 90)
        primaryBlue.setFill()
        UIBezierPath(rect: accentRect).fill()

        // Tinted background strip
        let bgRect = CGRect(x: 0, y: 0, width: pageWidth, height: 90)
        primaryBlue.withAlphaComponent(0.06).setFill()
        UIBezierPath(rect: bgRect).fill()

        // Title
        let titleAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 22, weight: .heavy),
            .foregroundColor: primaryBlue
        ]
        "WORK ORDER REPORT".draw(at: CGPoint(x: margin, y: yPos), withAttributes: titleAttrs)
        yPos += 30

        // Subtitle
        let subAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 10, weight: .medium),
            .foregroundColor: secondaryLabel
        ]
        "CAFM Field Management System  •  Professional Work Order Documentation"
            .draw(at: CGPoint(x: margin, y: yPos), withAttributes: subAttrs)
        yPos += 22

        // Divider
        drawHorizontalLine(x: margin, y: yPos, width: pageWidth - margin * 2, color: primaryBlue.withAlphaComponent(0.3), thickness: 1.5)
        yPos += 14

        return yPos
    }

    private func drawFooter(pageNumber: Int, margin: CGFloat, pageWidth: CGFloat, pageHeight: CGFloat) {
        let y = pageHeight - margin + 8
        drawHorizontalLine(x: margin, y: y - 10, width: pageWidth - margin * 2, color: separatorColor, thickness: 0.5)

        let attrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 8),
            .foregroundColor: secondaryLabel
        ]
        let left = "CAFM Field Management System"
        left.draw(at: CGPoint(x: margin, y: y), withAttributes: attrs)

        let center = "Generated \(formatDate(Date()))"
        let cSize  = center.size(withAttributes: attrs)
        center.draw(at: CGPoint(x: (pageWidth - cSize.width) / 2, y: y), withAttributes: attrs)

        let right = "Page \(pageNumber)"
        let rSize = right.size(withAttributes: attrs)
        right.draw(at: CGPoint(x: pageWidth - margin - rSize.width, y: y), withAttributes: attrs)
    }

    // MARK: - Order Card

    private func orderCardHeight(order: WorkOrder) -> CGFloat { 190 }

    private func drawOrderCard(order: WorkOrder, at y: CGFloat, margin: CGFloat, contentWidth: CGFloat) -> CGFloat {
        var yPos = y
        let cardH: CGFloat = orderCardHeight(order: order)

        drawCard(rect: CGRect(x: margin, y: yPos, width: contentWidth, height: cardH))
        drawCardSectionTitle("Order Information", iconSystemName: "doc.text.fill",
                             at: yPos + 12, x: margin + 14, contentWidth: contentWidth)
        yPos += 40

        // Rows: full width so values never clip
        let rows: [(String, String, UIColor?)] = [
            ("Order Number",  order.orderNumber,                nil),
            ("Status",        order.status.rawValue,
             order.status == .COMPLETED ? successGreen : warningOrange),
            ("Priority",      order.priority.rawValue,          priorityColor(order.priority)),
            ("Asset",         "\(order.assetName) (\(order.assetTag))", nil),
            ("Technician",    order.technicianName,             nil)
        ]

        for (label, value, color) in rows {
            yPos = drawFullWidthRow(label: label, value: value, valueColor: color,
                                    at: yPos, x: margin + 14, width: contentWidth - 28)
        }

        return yPos + 10
    }

    // MARK: - Work Request Card

    private func workRequestCardHeight(request: WorkRequest) -> CGFloat { 160 }

    private func drawWorkRequestCard(request: WorkRequest, at y: CGFloat, margin: CGFloat, contentWidth: CGFloat) -> CGFloat {
        var yPos = y
        let cardH = workRequestCardHeight(request: request)

        drawCard(rect: CGRect(x: margin, y: yPos, width: contentWidth, height: cardH))
        drawCardSectionTitle("Work Request Details", iconSystemName: "list.clipboard",
                             at: yPos + 12, x: margin + 14, contentWidth: contentWidth)
        yPos += 40

        var rows: [(String, String, UIColor?)] = [
            ("Request Number", request.requestNumber, nil),
            ("Tenant",         request.tenantName,    nil),
            ("Priority",       request.priority.rawValue, priorityColor(request.priority))
        ]
        if let created = request.createdAt?.dateValue() {
            rows.append(("Submitted", formatDate(created), nil))
        }

        for (label, value, color) in rows {
            yPos = drawFullWidthRow(label: label, value: value, valueColor: color,
                                    at: yPos, x: margin + 14, width: contentWidth - 28)
        }

        return yPos + 10
    }

    // MARK: - Description Card

    private func drawDescriptionCard(_ text: String, at y: CGFloat, margin: CGFloat, contentWidth: CGFloat) -> CGFloat {
        var yPos = y
        let textH = calculateTextHeight(text, width: contentWidth - 32, font: .systemFont(ofSize: 11))
        let cardH = textH + 56

        drawCard(rect: CGRect(x: margin, y: yPos, width: contentWidth, height: cardH))
        drawCardSectionTitle("Work Description", iconSystemName: "text.quote",
                             at: yPos + 12, x: margin + 14, contentWidth: contentWidth)
        yPos += 40

        let paraStyle = NSMutableParagraphStyle()
        paraStyle.lineSpacing = 3
        let attrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 11),
            .foregroundColor: labelColor,
            .paragraphStyle: paraStyle
        ]
        let textRect = CGRect(x: margin + 14, y: yPos, width: contentWidth - 28, height: textH)
        text.draw(in: textRect, withAttributes: attrs)

        return yPos + textH + 6
    }

    // MARK: - Timeline Card

    private func drawTimelineCard(order: WorkOrder, at y: CGFloat, margin: CGFloat, contentWidth: CGFloat) -> CGFloat {
        var yPos = y

        // Build rows first to compute height
        var rows: [(String, String, UIColor?)] = []
        if let created = order.createdAt?.dateValue() {
            rows.append(("Created", formatDate(created), nil))
        }
        if let started = order.startedAt {
            rows.append(("Started", formatDate(started), nil))
        }
        if let completed = order.completedAt {
            rows.append(("Completed", formatDate(completed), successGreen))
        }
        if let response = order.responseTimeMinutes {
            rows.append(("Response Time", formatMinutes(response),
                         response <= 60 ? successGreen : warningOrange))
        }
        if let resolution = order.resolutionTimeMinutes {
            rows.append(("Resolution Time", formatMinutes(resolution),
                         resolution <= 240 ? successGreen : warningOrange))
        }
        if order.totalHoldTimeMinutes > 0 {
            rows.append(("Hold Time", formatMinutes(order.totalHoldTimeMinutes), warningOrange))
        }

        let cardH = CGFloat(rows.count) * 22 + 52
        drawCard(rect: CGRect(x: margin, y: yPos, width: contentWidth, height: cardH))
        drawCardSectionTitle("Timeline", iconSystemName: "clock",
                             at: yPos + 12, x: margin + 14, contentWidth: contentWidth)
        yPos += 40

        for (label, value, color) in rows {
            yPos = drawFullWidthRow(label: label, value: value, valueColor: color,
                                    at: yPos, x: margin + 14, width: contentWidth - 28)
        }

        return yPos + 10
    }

    // MARK: - Checklist Card

    private func drawChecklistCard(order: WorkOrder, at y: CGFloat, margin: CGFloat, contentWidth: CGFloat) -> CGFloat {
        var yPos = y
        let cardH = CGFloat(order.taskCompletions.count) * 24 + 56

        drawCard(rect: CGRect(x: margin, y: yPos, width: contentWidth, height: cardH))
        drawCardSectionTitle("Checklist: \(order.checklistName)", iconSystemName: "checklist",
                             at: yPos + 12, x: margin + 14, contentWidth: contentWidth)
        yPos += 40

        for task in order.taskCompletions {
            // Draw circle bullet
            let circleRect = CGRect(x: margin + 14, y: yPos + 2, width: 14, height: 14)
            let circlePath = UIBezierPath(ovalIn: circleRect)
            if task.completed {
                successGreen.setFill()
                circlePath.fill()
                // Checkmark inside
                let checkAttrs: [NSAttributedString.Key: Any] = [
                    .font: UIFont.systemFont(ofSize: 8, weight: .bold),
                    .foregroundColor: UIColor.white
                ]
                "✓".draw(at: CGPoint(x: circleRect.minX + 2, y: circleRect.minY + 1), withAttributes: checkAttrs)
            } else {
                UIColor.systemGray4.setStroke()
                circlePath.lineWidth = 1
                circlePath.stroke()
            }

            let textAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 11),
                .foregroundColor: task.completed ? labelColor : secondaryLabel
            ]
            task.title.draw(at: CGPoint(x: margin + 34, y: yPos + 2), withAttributes: textAttrs)
            yPos += 24
        }

        return yPos + 12
    }

    // MARK: - Image Gallery

    private func galleryHeight(count: Int, contentWidth: CGFloat) -> CGFloat {
        let imagesPerRow = 3
        let imageSize: CGFloat = (contentWidth - 32 - CGFloat(imagesPerRow - 1) * 8) / CGFloat(imagesPerRow)
        let rows = Int(ceil(Double(min(count, 9)) / Double(imagesPerRow)))
        return CGFloat(rows) * (imageSize + 10) + 60
    }

    private func drawImageGallery(title: String, images: [UIImage],
                                   at y: CGFloat, margin: CGFloat, contentWidth: CGFloat) -> CGFloat {
        var yPos = y
        let imagesPerRow = 3
        let gap: CGFloat = 8
        let imageSize: CGFloat = (contentWidth - 28 - CGFloat(imagesPerRow - 1) * gap) / CGFloat(imagesPerRow)
        let limited = Array(images.prefix(9))
        let rows = Int(ceil(Double(limited.count) / Double(imagesPerRow)))
        let cardH = CGFloat(rows) * (imageSize + gap) - gap + 56

        drawCard(rect: CGRect(x: margin, y: yPos, width: contentWidth, height: cardH))
        drawCardSectionTitle(title, iconSystemName: "photo.on.rectangle",
                             at: yPos + 12, x: margin + 14, contentWidth: contentWidth)
        yPos += 42

        for (index, image) in limited.enumerated() {
            let row = index / imagesPerRow
            let col = index % imagesPerRow
            let xPos = margin + 14 + CGFloat(col) * (imageSize + gap)
            let yPosImg = yPos + CGFloat(row) * (imageSize + gap)
            let rect = CGRect(x: xPos, y: yPosImg, width: imageSize, height: imageSize)

            let path = UIBezierPath(roundedRect: rect, cornerRadius: 6)
            path.addClip()
            let scaled = aspectFillImage(image, in: rect)
            scaled.draw(in: rect)
            UIGraphicsGetCurrentContext()?.resetClip()

            UIColor.systemGray3.setStroke()
            path.lineWidth = 0.5
            path.stroke()
        }

        yPos += CGFloat(rows) * (imageSize + gap) - gap + 14
        return yPos
    }

    // MARK: - Before / After Section

    private func drawBeforeAfterSection(beforeImage: UIImage?, afterImages: [UIImage],
                                         at y: CGFloat, margin: CGFloat, contentWidth: CGFloat) -> CGFloat {
        var yPos = y
        let imageH: CGFloat  = 200
        let labelH: CGFloat  = 20
        let padding: CGFloat = 14
        let cardH: CGFloat   = imageH + labelH + padding * 2 + 40

        drawCard(rect: CGRect(x: margin, y: yPos, width: contentWidth, height: cardH))
        drawCardSectionTitle("Before & After Comparison", iconSystemName: "arrow.left.arrow.right",
                             at: yPos + 12, x: margin + 14, contentWidth: contentWidth)
        yPos += 40

        let halfW = (contentWidth - 28 - 8) / 2
        let leftX  = margin + 14
        let rightX = margin + 14 + halfW + 8

        // "BEFORE" label
        let beforeLabelAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 10, weight: .bold),
            .foregroundColor: warningOrange
        ]
        let afterLabelAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 10, weight: .bold),
            .foregroundColor: successGreen
        ]

        "BEFORE".draw(at: CGPoint(x: leftX, y: yPos), withAttributes: beforeLabelAttrs)
        "AFTER".draw(at: CGPoint(x: rightX, y: yPos), withAttributes: afterLabelAttrs)
        yPos += labelH

        // Before image
        let beforeRect = CGRect(x: leftX, y: yPos, width: halfW, height: imageH)
        drawImageSlot(image: beforeImage, in: beforeRect, placeholder: "No Before Photo")

        // After image
        let afterRect = CGRect(x: rightX, y: yPos, width: halfW, height: imageH)
        drawImageSlot(image: afterImages.first, in: afterRect, placeholder: "No After Photo")

        yPos += imageH + padding

        // Extra after images if any
        if afterImages.count > 1 {
            yPos += 6
            let extras = Array(afterImages.dropFirst().prefix(3))
            let miniW = (contentWidth - 28 - CGFloat(extras.count - 1) * 8) / CGFloat(extras.count)
            for (i, img) in extras.enumerated() {
                let rect = CGRect(x: leftX + CGFloat(i) * (miniW + 8), y: yPos, width: miniW, height: miniW * 0.6)
                drawImageSlot(image: img, in: rect, placeholder: "")
            }
            yPos += miniW * 0.6 + 14
        }

        return yPos
    }

    private func drawImageSlot(image: UIImage?, in rect: CGRect, placeholder: String) {
        let path = UIBezierPath(roundedRect: rect, cornerRadius: 8)
        UIColor.systemGray5.setFill()
        path.fill()

        if let img = image {
            let ctx = UIGraphicsGetCurrentContext()
            ctx?.saveGState()
            path.addClip()
            aspectFillImage(img, in: rect).draw(in: rect)
            ctx?.restoreGState()
        } else if !placeholder.isEmpty {
            let pAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 10),
                .foregroundColor: secondaryLabel
            ]
            let pSize = placeholder.size(withAttributes: pAttrs)
            placeholder.draw(at: CGPoint(x: rect.midX - pSize.width / 2,
                                         y: rect.midY - pSize.height / 2),
                             withAttributes: pAttrs)
        }

        UIColor.systemGray3.setStroke()
        path.lineWidth = 0.5
        path.stroke()
    }

    // MARK: - KPI Dashboard

    private func kpiBoardHeight() -> CGFloat { 230 }

    private func drawKPIDashboard(kpi: KPIResult, at y: CGFloat, margin: CGFloat, contentWidth: CGFloat) -> CGFloat {
        var yPos = y
        let cardH = kpiBoardHeight()

        drawCard(rect: CGRect(x: margin, y: yPos, width: contentWidth, height: cardH))

        // Colored left accent based on pass/fail
        let accentColor = kpi.overallMet ? successGreen : dangerRed
        let accentRect  = CGRect(x: margin, y: yPos, width: 4, height: cardH)
        accentColor.setFill()
        UIBezierPath(roundedRect: accentRect, cornerRadius: 2).fill()

        drawCardSectionTitle("Performance Metrics", iconSystemName: "gauge",
                             at: yPos + 12, x: margin + 18, contentWidth: contentWidth)
        yPos += 40

        // Overall verdict badge
        let verdict     = kpi.overallMet ? "✓  KPI TARGETS MET" : "✗  KPI TARGETS NOT MET"
        let verdictColor = kpi.overallMet ? successGreen : dangerRed
        let verdictAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 11, weight: .bold),
            .foregroundColor: UIColor.white
        ]
        let verdictSize  = verdict.size(withAttributes: verdictAttrs)
        let badgeRect    = CGRect(x: margin + 14, y: yPos, width: verdictSize.width + 24, height: 24)
        verdictColor.setFill()
        UIBezierPath(roundedRect: badgeRect, cornerRadius: 6).fill()
        verdict.draw(at: CGPoint(x: badgeRect.minX + 12, y: badgeRect.minY + 5), withAttributes: verdictAttrs)
        yPos += 36

        // Separator
        drawHorizontalLine(x: margin + 14, y: yPos, width: contentWidth - 28, color: separatorColor, thickness: 0.5)
        yPos += 10

        // Response time bar
        let responsePercent = kpi.responseTimeTarget > 0
            ? min(kpi.responseTimeActual / kpi.responseTimeTarget, 1.5) : 1.0
        let responseMet = kpi.responseTimeMet
        yPos = drawKPIMetricRow(
            label:   "Response Time",
            target:  formatMinutes(kpi.responseTimeTarget),
            actual:  formatMinutes(kpi.responseTimeActual),
            percent: CGFloat(responsePercent),
            met:     responseMet,
            at:      yPos, margin: margin + 14, width: contentWidth - 28
        )
        yPos += 8

        // Resolution time bar
        let resolutionPercent = kpi.resolutionTimeTarget > 0
            ? min(kpi.resolutionTimeActual / kpi.resolutionTimeTarget, 1.5) : 1.0
        let resolutionMet = kpi.resolutionTimeMet
        yPos = drawKPIMetricRow(
            label:   "Resolution Time",
            target:  formatMinutes(kpi.resolutionTimeTarget),
            actual:  formatMinutes(kpi.resolutionTimeActual),
            percent: CGFloat(resolutionPercent),
            met:     resolutionMet,
            at:      yPos, margin: margin + 14, width: contentWidth - 28
        )

        return yPos + 14
    }

    private func drawKPIMetricRow(label: String, target: String, actual: String,
                                   percent: CGFloat, met: Bool,
                                   at y: CGFloat, margin: CGFloat, width: CGFloat) -> CGFloat {
        var yPos = y
        let metColor = met ? successGreen : dangerRed

        // Row header
        let labelAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 10, weight: .semibold),
            .foregroundColor: labelColor
        ]
        let statusAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 9, weight: .bold),
            .foregroundColor: metColor
        ]
        label.draw(at: CGPoint(x: margin, y: yPos), withAttributes: labelAttrs)
        let statusText = met ? "On Target" : "Exceeded"
        let statusSize = statusText.size(withAttributes: statusAttrs)
        statusText.draw(at: CGPoint(x: margin + width - statusSize.width, y: yPos), withAttributes: statusAttrs)
        yPos += 16

        // Target / Actual values
        let valAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 9),
            .foregroundColor: secondaryLabel
        ]
        "Target: \(target)   •   Actual: \(actual)".draw(at: CGPoint(x: margin, y: yPos), withAttributes: valAttrs)
        yPos += 14

        // Progress bar
        let barH: CGFloat = 10
        let bgRect = CGRect(x: margin, y: yPos, width: width, height: barH)
        UIColor.systemGray5.setFill()
        UIBezierPath(roundedRect: bgRect, cornerRadius: 5).fill()

        // Fill — capped at 100% visually
        let fillW = min(width * percent / 1.5, width)
        if fillW > 0 {
            let fillRect = CGRect(x: margin, y: yPos, width: fillW, height: barH)
            metColor.setFill()
            UIBezierPath(roundedRect: fillRect, cornerRadius: 5).fill()
        }

        // Target marker at 2/3 of bar (represents 100% of target)
        let markerX = margin + width * (1.0 / 1.5)
        let markerPath = UIBezierPath()
        markerPath.move(to: CGPoint(x: markerX, y: yPos - 2))
        markerPath.addLine(to: CGPoint(x: markerX, y: yPos + barH + 2))
        UIColor.systemGray.setStroke()
        markerPath.lineWidth = 1.5
        markerPath.setLineDash([3, 2], count: 2, phase: 0)
        markerPath.stroke()
        markerPath.setLineDash(nil, count: 0, phase: 0)

        yPos += barH + 6

        // Percentage label
        let pctAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 9),
            .foregroundColor: secondaryLabel
        ]
        let pctText = "\(Int(percent * 100))% of target"
        let pctSize = pctText.size(withAttributes: pctAttrs)
        pctText.draw(at: CGPoint(x: margin + width - pctSize.width, y: yPos), withAttributes: pctAttrs)
        yPos += 14

        return yPos
    }

    // MARK: - Signature Section

    private func drawSignatureSection(order: WorkOrder, signatureImage: UIImage?,
                                       at y: CGFloat, margin: CGFloat, contentWidth: CGFloat) -> CGFloat {
        var yPos = y
        let sigH: CGFloat  = 80
        let cardH: CGFloat = sigH + 100

        drawCard(rect: CGRect(x: margin, y: yPos, width: contentWidth, height: cardH))
        drawCardSectionTitle("Customer Authorization", iconSystemName: "signature",
                             at: yPos + 12, x: margin + 14, contentWidth: contentWidth)
        yPos += 40

        if let name = order.clientName {
            yPos = drawFullWidthRow(label: "Signed By", value: name, valueColor: nil,
                                    at: yPos, x: margin + 14, width: contentWidth - 28)
        }
        if let signedAt = order.signedAt {
            yPos = drawFullWidthRow(label: "Date", value: formatDate(signedAt), valueColor: nil,
                                    at: yPos, x: margin + 14, width: contentWidth - 28)
        }

        yPos += 8

        // Signature box
        let sigRect = CGRect(x: margin + 14, y: yPos, width: 280, height: sigH)
        let sigPath = UIBezierPath(roundedRect: sigRect, cornerRadius: 8)
        UIColor.systemGray6.setFill()
        sigPath.fill()
        UIColor.systemGray3.setStroke()
        sigPath.lineWidth = 0.75
        sigPath.stroke()

        if let sig = signatureImage {
            let ctx = UIGraphicsGetCurrentContext()
            ctx?.saveGState()
            sigPath.addClip()
            let scaledSig = aspectFitImage(sig, in: sigRect)
            scaledSig.draw(in: sigRect)
            ctx?.restoreGState()
        } else {
            let plAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.italicSystemFont(ofSize: 11),
                .foregroundColor: secondaryLabel
            ]
            let plText = "Customer Signature"
            let plSize = plText.size(withAttributes: plAttrs)
            plText.draw(at: CGPoint(x: sigRect.midX - plSize.width / 2,
                                    y: sigRect.midY - plSize.height / 2),
                        withAttributes: plAttrs)
        }

        return yPos + sigH + 18
    }

    // MARK: - Shared Drawing Helpers

    /// Draws a card background with subtle shadow simulation
    private func drawCard(rect: CGRect) {
        // Shadow layer (simulated with semi-transparent rect offset)
        let shadowRect = CGRect(x: rect.minX + 1, y: rect.minY + 2,
                                width: rect.width, height: rect.height)
        UIColor.black.withAlphaComponent(0.05).setFill()
        UIBezierPath(roundedRect: shadowRect, cornerRadius: 12).fill()

        // Card face
        surfaceBg.setFill()
        UIBezierPath(roundedRect: rect, cornerRadius: 12).fill()

        // Subtle border
        separatorColor.withAlphaComponent(0.4).setStroke()
        let borderPath = UIBezierPath(roundedRect: rect.insetBy(dx: 0.25, dy: 0.25), cornerRadius: 12)
        borderPath.lineWidth = 0.5
        borderPath.stroke()
    }

    /// Section title inside a card — uses a real colored dot instead of SF Symbol name string
    private func drawCardSectionTitle(_ title: String, iconSystemName: String,
                                       at y: CGFloat, x: CGFloat, contentWidth: CGFloat) {
        // Colored accent dot (replaces broken SF Symbol rendering)
        let dotRect = CGRect(x: x, y: y + 3, width: 8, height: 8)
        primaryBlue.setFill()
        UIBezierPath(ovalIn: dotRect).fill()

        let attrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 13, weight: .semibold),
            .foregroundColor: labelColor
        ]
        title.draw(at: CGPoint(x: x + 14, y: y), withAttributes: attrs)

        // Thin divider under title
        drawHorizontalLine(x: x, y: y + 20,
                           width: contentWidth - 28,
                           color: separatorColor.withAlphaComponent(0.4), thickness: 0.5)
    }

    /// Full-width label → value row (value wraps, never clips)
    @discardableResult
    private func drawFullWidthRow(label: String, value: String, valueColor: UIColor?,
                                   at y: CGFloat, x: CGFloat, width: CGFloat) -> CGFloat {
        let keyAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 10, weight: .medium),
            .foregroundColor: secondaryLabel
        ]
        let valAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 10),
            .foregroundColor: valueColor ?? labelColor
        ]

        let keyW: CGFloat = 120
        let valW          = width - keyW - 8

        label.draw(at: CGPoint(x: x, y: y + 2), withAttributes: keyAttrs)

        let valH = calculateTextHeight(value, width: valW, font: .systemFont(ofSize: 10))
        let valRect = CGRect(x: x + keyW, y: y, width: valW, height: max(valH, 16))
        value.draw(in: valRect, withAttributes: valAttrs)

        return y + max(valH, 18) + 4
    }

    private func drawHorizontalLine(x: CGFloat, y: CGFloat, width: CGFloat, color: UIColor, thickness: CGFloat) {
        let path = UIBezierPath()
        path.move(to: CGPoint(x: x, y: y))
        path.addLine(to: CGPoint(x: x + width, y: y))
        color.setStroke()
        path.lineWidth = thickness
        path.stroke()
    }

    // MARK: - Image Utilities

    /// Aspect-fill: fills rect, cropping excess
    private func aspectFillImage(_ image: UIImage, in rect: CGRect) -> UIImage {
        let size = image.size
        let wRatio = rect.width  / size.width
        let hRatio = rect.height / size.height
        let ratio  = max(wRatio, hRatio)
        let newW   = size.width  * ratio
        let newH   = size.height * ratio
        let xOff   = (newW - rect.width)  / 2
        let yOff   = (newH - rect.height) / 2
        let drawRect = CGRect(x: -xOff, y: -yOff, width: newW, height: newH)
        let renderer = UIGraphicsImageRenderer(size: rect.size)
        return renderer.image { _ in image.draw(in: drawRect) }
    }

    /// Aspect-fit: fits image inside rect without cropping
    private func aspectFitImage(_ image: UIImage, in rect: CGRect) -> UIImage {
        let size   = image.size
        let ratio  = min(rect.width / size.width, rect.height / size.height)
        let newSize = CGSize(width: size.width * ratio, height: size.height * ratio)
        let renderer = UIGraphicsImageRenderer(size: rect.size)
        return renderer.image { _ in
            let origin = CGPoint(x: (rect.width - newSize.width) / 2,
                                 y: (rect.height - newSize.height) / 2)
            image.draw(in: CGRect(origin: origin, size: newSize))
        }
    }

    // MARK: - Text / Color Helpers

    private func calculateTextHeight(_ text: String, width: CGFloat, font: UIFont) -> CGFloat {
        let attrs: [NSAttributedString.Key: Any] = [.font: font]
        let size = (text as NSString).boundingRect(
            with: CGSize(width: width, height: .greatestFiniteMagnitude),
            options: .usesLineFragmentOrigin,
            attributes: attrs,
            context: nil
        )
        return ceil(size.height)
    }

    private func priorityColor(_ priority: RequestPriority) -> UIColor {
        switch priority {
        case .EMERGENCY: return dangerRed
        case .URGENT:    return warningOrange
        case .NORMAL:    return successGreen
        }
    }

    private func formatDate(_ date: Date) -> String {
        let fmt = DateFormatter()
        fmt.dateStyle = .medium
        fmt.timeStyle = .short
        return fmt.string(from: date)
    }

    private func formatMinutes(_ mins: Double) -> String {
        if mins < 1   { return "< 1 min" }
        if mins < 60  { return String(format: "%.0f min", mins) }
        let hours     = Int(mins) / 60
        let remaining = Int(mins) % 60
        return remaining == 0 ? "\(hours)h" : "\(hours)h \(remaining)m"
    }
}

// MARK: - Save to Device

extension WorkOrderPDFService {
    func savePDFToDevice(data: Data, fileName: String) -> URL? {
        let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let pdfURL    = documents.appendingPathComponent("\(fileName).pdf")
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
