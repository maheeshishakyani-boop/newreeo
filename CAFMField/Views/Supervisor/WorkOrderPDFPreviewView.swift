//
//
//import SwiftUI
//import PDFKit
//import FirebaseCore
//import FirebaseFirestore
//
//// MARK: - Share Sheet (UIActivityViewController wrapper)
//struct ShareSheet: UIViewControllerRepresentable {
//    let items: [Any]
//    
//    func makeUIViewController(context: Context) -> UIActivityViewController {
//        UIActivityViewController(activityItems: items, applicationActivities: nil)
//    }
//    
//    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
//}
//
//// MARK: - Work Order PDF Preview View
//struct WorkOrderPDFPreviewView: View {
//    let order: WorkOrder
//    let workRequest: WorkRequest?
//    let kpiConfigs: [KPIConfig]
//    @ObservedObject var vm: SupervisorViewModel
//    @Environment(\.dismiss) private var dismiss
//
//    @State private var pdfData: Data?
//    @State private var isLoading = true
//    @State private var showShareSheet = false
//    @State private var showDocumentPicker = false
//    @State private var tempFileURL: URL?
//    @State private var generationError: String?
//
//    private var kpiResult: KPIResult? {
//        guard order.status == .COMPLETED else { return nil }
//        return vm.evaluateKPI(for: order, configs: kpiConfigs)
//    }
//
//    var body: some View {
//        NavigationStack {
//            ZStack {
//                AppBackground()
//                if isLoading {
//                    loadingView
//                } else if let error = generationError {
//                    errorView(error)
//                } else if let data = pdfData {
//                    VStack(spacing: 0) {
//                        // Top metadata strip
//                        metadataStrip
//                        // PDF
//                        PDFKitView(data: data)
//                        // Bottom action bar
//                        bottomBar
//                    }
//                }
//            }
//            .navigationTitle("Work Order Report")
//            .navigationBarTitleDisplayMode(.inline)
//            .navAppearance()
//            .toolbar {
//                ToolbarItem(placement: .cancellationAction) {
//                    Button("Done") { dismiss() }
//                        .foregroundColor(AppTheme.primary)
//                        .fontWeight(.semibold)
//                }
//            }
//            .task { await generatePDF() }
//            .sheet(isPresented: $showShareSheet) {
//                if let data = pdfData { ShareSheet(items: [data]) }
//            }
//            .sheet(isPresented: $showDocumentPicker) {
//                if let url = tempFileURL { DocumentPickerView(url: url) }
//            }
//        }
//    }
//
//    private var metadataStrip: some View {
//        HStack(spacing: 12) {
//            ZStack {
//                RoundedRectangle(cornerRadius: 10)
//                    .fill(Color.ordStatusSoft(order.status))
//                    .frame(width: 40, height: 40)
//                Image(systemName: "doc.richtext.fill")
//                    .foregroundColor(Color.ordStatusColor(order.status))
//            }
//            VStack(alignment: .leading, spacing: 2) {
//                Text(order.orderNumber)
//                    .font(.subheadline.weight(.bold))
//                    .foregroundColor(AppTheme.textPrimary)
//                Text(order.assetName)
//                    .font(.caption)
//                    .foregroundColor(AppTheme.textSecondary)
//                    .lineLimit(1)
//            }
//            Spacer()
//            StatusBadge.forOrderStatus(order.status)
//        }
//        .padding(14)
//        .background(AppTheme.surface)
//        .overlay(Rectangle().fill(AppTheme.border).frame(height: 0.5), alignment: .bottom)
//    }
//
//    private var bottomBar: some View {
//        HStack(spacing: 12) {
//            Button { savePDFToFilesApp() } label: {
//                HStack(spacing: 6) {
//                    Image(systemName: "folder.badge.plus")
//                    Text("Save to Files").fontWeight(.semibold)
//                }
//                .font(.subheadline)
//                .foregroundColor(AppTheme.primary)
//                .frame(maxWidth: .infinity)
//                .frame(height: 48)
//                .background(AppTheme.primarySoft, in: RoundedRectangle(cornerRadius: 12))
//            }
//            Button { showShareSheet = true } label: {
//                HStack(spacing: 6) {
//                    Image(systemName: "square.and.arrow.up")
//                    Text("Share").fontWeight(.semibold)
//                }
//                .font(.subheadline)
//                .foregroundColor(.white)
//                .frame(maxWidth: .infinity)
//                .frame(height: 48)
//                .background(AppTheme.primary, in: RoundedRectangle(cornerRadius: 12))
//                .shadow(color: AppTheme.primary.opacity(0.3), radius: 6, y: 3)
//            }
//        }
//        .padding(.horizontal, 16)
//        .padding(.vertical, 12)
//        .background(AppTheme.surface)
//        .overlay(Rectangle().fill(AppTheme.border).frame(height: 0.5), alignment: .top)
//    }
//
//    private var loadingView: some View {
//        VStack(spacing: 16) {
//            Spacer()
//            ZStack {
//                Circle().fill(AppTheme.primarySoft).frame(width: 80, height: 80)
//                ProgressView().tint(AppTheme.primary).controlSize(.large)
//            }
//            Text("Generating PDF Report")
//                .font(.headline)
//                .foregroundColor(AppTheme.textPrimary)
//            Text("Downloading images and assembling document…")
//                .font(.subheadline)
//                .foregroundColor(AppTheme.textSecondary)
//                .multilineTextAlignment(.center)
//                .padding(.horizontal, 40)
//            Spacer()
//        }
//    }
//
//    private func errorView(_ error: String) -> some View {
//        VStack(spacing: 16) {
//            Spacer()
//            ZStack {
//                Circle().fill(AppTheme.dangerSoft).frame(width: 80, height: 80)
//                Image(systemName: "exclamationmark.triangle.fill")
//                    .font(.title)
//                    .foregroundColor(AppTheme.danger)
//            }
//            Text("Failed to Generate PDF")
//                .font(.headline)
//                .foregroundColor(AppTheme.textPrimary)
//            Text(error)
//                .font(.subheadline)
//                .foregroundColor(AppTheme.textSecondary)
//                .multilineTextAlignment(.center)
//                .padding(.horizontal, 40)
//            ThemedPrimaryButton(title: "Try Again", icon: "arrow.clockwise") {
//                Task { await generatePDF() }
//            }
//            .padding(.horizontal, 40)
//            Spacer()
//        }
//    }
//
//    private func generatePDF() async {
//        isLoading = true
//        generationError = nil
//        let result = await WorkOrderPDFService.shared.generatePDF(withImagesFor: order, workRequest: workRequest, kpiResult: kpiResult)
//        await MainActor.run {
//            if let data = result { pdfData = data }
//            else { generationError = "Could not download images or assemble PDF. Check your internet connection." }
//            isLoading = false
//        }
//    }
//
//    private func savePDFToFilesApp() {
//        guard let data = pdfData else { return }
//        let fileName = "\(order.orderNumber)_Report.pdf"
//        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
//        do {
//            try data.write(to: tempURL)
//            tempFileURL = tempURL
//            showDocumentPicker = true
//        } catch {
//            generationError = "Failed to prepare file: \(error.localizedDescription)"
//        }
//    }
//}
//
//// MARK: - Document Picker View
//struct DocumentPickerView: UIViewControllerRepresentable {
//    let url: URL
//    
//    func makeUIViewController(context: Context) -> UIDocumentPickerViewController {
//        let picker = UIDocumentPickerViewController(forExporting: [url], asCopy: true)
//        picker.shouldShowFileExtensions = true
//        picker.delegate = context.coordinator
//        return picker
//    }
//    
//    func updateUIViewController(_ uiViewController: UIDocumentPickerViewController, context: Context) {}
//    
//    func makeCoordinator() -> Coordinator { Coordinator(self) }
//    
//    class Coordinator: NSObject, UIDocumentPickerDelegate {
//        let parent: DocumentPickerView
//        init(_ parent: DocumentPickerView) { self.parent = parent }
//        
//        func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
//            UINotificationFeedbackGenerator().notificationOccurred(.success)
//            try? FileManager.default.removeItem(at: parent.url)
//        }
//        
//        func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
//            try? FileManager.default.removeItem(at: parent.url)
//        }
//    }
//}
//
//// MARK: - PDF Kit View
//struct PDFKitView: UIViewRepresentable {
//    let data: Data
//    
//    func makeUIView(context: Context) -> PDFView {
//        let pdfView = PDFView()
//        pdfView.autoScales = true
//        pdfView.displayMode = .singlePageContinuous
//        pdfView.displayDirection = .vertical
//        pdfView.backgroundColor = UIColor(AppTheme.background)
//        pdfView.pageShadowsEnabled = true
//        pdfView.document = PDFDocument(data: data)
//        return pdfView
//    }
//    
//    func updateUIView(_ pdfView: PDFView, context: Context) {
//        if pdfView.document == nil { pdfView.document = PDFDocument(data: data) }
//    }
//}

import SwiftUI
import PDFKit
import FirebaseCore
import FirebaseFirestore

// MARK: - Share Sheet
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

// MARK: - Work Order PDF Preview
struct WorkOrderPDFPreviewView: View {
    let order:       WorkOrder
    let workRequest: WorkRequest?
    let kpiConfigs:  [KPIConfig]
    @ObservedObject var vm: SupervisorViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var pdfData:            Data?
    @State private var isLoading           = true
    @State private var showShareSheet      = false
    @State private var showDocumentPicker  = false
    @State private var tempFileURL:        URL?
    @State private var generationError:    String?

    private var kpiResult: KPIResult? {
        guard order.status == .COMPLETED else { return nil }
        return vm.evaluateKPI(for: order, configs: kpiConfigs)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()
                if isLoading {
                    loadingView
                } else if let error = generationError {
                    errorView(error)
                } else if let data = pdfData {
                    VStack(spacing: 0) {
                        metadataStrip
                        PDFKitView(data: data)
                        bottomBar
                    }
                }
            }
            .navigationTitle("Work Order Report")
            .navigationBarTitleDisplayMode(.inline)
            .navAppearance()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                        .foregroundColor(AppTheme.primary)
                        .fontWeight(.semibold)
                        .accessibilityLabel("Close PDF preview")
                }
            }
            .task { await generatePDF() }
            .sheet(isPresented: $showShareSheet) {
                if let data = pdfData { ShareSheet(items: [data]) }
            }
            .sheet(isPresented: $showDocumentPicker) {
                if let url = tempFileURL { DocumentPickerView(url: url) }
            }
        }
    }

    // MARK: - Metadata Strip
    private var metadataStrip: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.ordStatusSoft(order.status))
                    .frame(width: 40, height: 40)
                Image(systemName: "doc.richtext.fill")
                    .foregroundColor(Color.ordStatusColor(order.status))
                    .accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(order.orderNumber)
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(AppTheme.textPrimary)
                Text(order.assetName)
                    .font(.caption)
                    .foregroundColor(AppTheme.textSecondary)
                    .lineLimit(1)
            }
            Spacer()
            StatusBadge.forOrderStatus(order.status)
        }
        .padding(14)
        .background(AppTheme.surface)
        .overlay(
            Rectangle().fill(AppTheme.border).frame(height: 0.5),
            alignment: .bottom
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel(
            "Work order \(order.orderNumber), asset \(order.assetName), status \(order.status.rawValue.lowercased())"
        )
    }

    // MARK: - Bottom Bar
    private var bottomBar: some View {
        HStack(spacing: 12) {
            Button { savePDFToFilesApp() } label: {
                HStack(spacing: 6) {
                    Image(systemName: "folder.badge.plus").accessibilityHidden(true)
                    Text("Save to Files").fontWeight(.semibold)
                }
                .font(.subheadline)
                .foregroundColor(AppTheme.primary)
                .frame(maxWidth: .infinity)
                .frame(height: 48)
                .background(AppTheme.primarySoft, in: RoundedRectangle(cornerRadius: 12))
            }
            .accessibilityLabel("Save PDF to Files")
            .accessibilityHint("Saves the report PDF to the Files app on your device")

            Button { showShareSheet = true } label: {
                HStack(spacing: 6) {
                    Image(systemName: "square.and.arrow.up").accessibilityHidden(true)
                    Text("Share").fontWeight(.semibold)
                }
                .font(.subheadline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 48)
                .background(AppTheme.primary, in: RoundedRectangle(cornerRadius: 12))
                .shadow(color: AppTheme.primary.opacity(0.3), radius: 6, y: 3)
            }
            .accessibilityLabel("Share PDF report")
            .accessibilityHint("Opens the share sheet to send or export the PDF")
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(AppTheme.surface)
        .overlay(
            Rectangle().fill(AppTheme.border).frame(height: 0.5),
            alignment: .top
        )
    }

    // MARK: - Loading View
    private var loadingView: some View {
        VStack(spacing: 16) {
            Spacer()
            ZStack {
                Circle().fill(AppTheme.primarySoft).frame(width: 80, height: 80)
                ProgressView().tint(AppTheme.primary).controlSize(.large)
            }
            .accessibilityHidden(true)
            Text("Generating PDF Report")
                .font(.headline)
                .foregroundColor(AppTheme.textPrimary)
            Text("Downloading images and assembling document…")
                .font(.subheadline)
                .foregroundColor(AppTheme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            Spacer()
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Generating PDF report, please wait")
        .accessibilityAddTraits(.updatesFrequently)
    }

    // MARK: - Error View
    private func errorView(_ error: String) -> some View {
        VStack(spacing: 16) {
            Spacer()
            ZStack {
                Circle().fill(AppTheme.dangerSoft).frame(width: 80, height: 80)
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.title)
                    .foregroundColor(AppTheme.danger)
                    .accessibilityHidden(true)
            }
            Text("Failed to Generate PDF")
                .font(.headline)
                .foregroundColor(AppTheme.textPrimary)
            Text(error)
                .font(.subheadline)
                .foregroundColor(AppTheme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            ThemedPrimaryButton(title: "Try Again", icon: "arrow.clockwise") {
                Task { await generatePDF() }
            }
            .padding(.horizontal, 40)
            .accessibilityHint("Attempts to generate the PDF report again")
            Spacer()
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("PDF generation failed. \(error). Activate Try Again button to retry.")
    }

    // MARK: - Actions
    private func generatePDF() async {
        isLoading       = true
        generationError = nil
        UIAccessibility.post(notification: .announcement, argument: "Generating PDF report")
        let result = await WorkOrderPDFService.shared.generatePDF(
            withImagesFor: order,
            workRequest:   workRequest,
            kpiResult:     kpiResult
        )
        await MainActor.run {
            if let data = result {
                pdfData = data
                UIAccessibility.post(
                    notification: .announcement,
                    argument: "PDF report ready for \(order.orderNumber)"
                )
            } else {
                generationError = "Could not download images or assemble PDF. Check your internet connection."
                UIAccessibility.post(
                    notification: .announcement,
                    argument: "PDF generation failed. Check your internet connection."
                )
            }
            isLoading = false
        }
    }

    private func savePDFToFilesApp() {
        guard let data = pdfData else { return }
        let fileName = "\(order.orderNumber)_Report.pdf"
        let tempURL  = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
        do {
            try data.write(to: tempURL)
            tempFileURL       = tempURL
            showDocumentPicker = true
        } catch {
            generationError = "Failed to prepare file: \(error.localizedDescription)"
        }
    }
}

// MARK: - Document Picker
struct DocumentPickerView: UIViewControllerRepresentable {
    let url: URL
    func makeUIViewController(context: Context) -> UIDocumentPickerViewController {
        let picker = UIDocumentPickerViewController(forExporting: [url], asCopy: true)
        picker.shouldShowFileExtensions = true
        picker.delegate = context.coordinator
        return picker
    }
    func updateUIViewController(_ uiViewController: UIDocumentPickerViewController, context: Context) {}
    func makeCoordinator() -> Coordinator { Coordinator(self) }

    class Coordinator: NSObject, UIDocumentPickerDelegate {
        let parent: DocumentPickerView
        init(_ parent: DocumentPickerView) { self.parent = parent }
        func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            UIAccessibility.post(notification: .announcement, argument: "PDF saved to Files")
            try? FileManager.default.removeItem(at: parent.url)
        }
        func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
            try? FileManager.default.removeItem(at: parent.url)
        }
    }
}

// MARK: - PDF Kit View
struct PDFKitView: UIViewRepresentable {
    let data: Data
    func makeUIView(context: Context) -> PDFView {
        let pdfView                = PDFView()
        pdfView.autoScales         = true
        pdfView.displayMode        = .singlePageContinuous
        pdfView.displayDirection   = .vertical
        pdfView.backgroundColor    = UIColor(AppTheme.background)
        pdfView.pageShadowsEnabled = true
        pdfView.document           = PDFDocument(data: data)
        return pdfView
    }
    func updateUIView(_ pdfView: PDFView, context: Context) {
        if pdfView.document == nil {
            pdfView.document = PDFDocument(data: data)
        }
    }
}
