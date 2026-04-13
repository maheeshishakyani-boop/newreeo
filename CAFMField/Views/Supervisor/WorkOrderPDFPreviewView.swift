////////
////////  WorkOrderPDFPreviewView.swift
////////  CAFMField
////////
////////  Created by maheeshi on 18/01/1405 AP.
////////
//////
////////
////////  WorkOrderPDFView.swift
////////  CAFMField
////////
////////  Location: Views/Supervisor/WorkOrderPDFView.swift
////////
//////
//////import SwiftUI
//////import PDFKit
//////import FirebaseCore
//////import FirebaseFirestore
//////
//////struct WorkOrderPDFPreviewView: View {
//////    let order: WorkOrder
//////    let kpiConfigs: [KPIConfig]
//////    @ObservedObject var vm: SupervisorViewModel
//////    @Environment(\.dismiss) private var dismiss
//////
//////    @State private var pdfData: Data?
//////    @State private var showShareSheet = false
//////
//////    private var kpiResult: KPIResult {
//////        vm.evaluateKPI(for: order, configs: kpiConfigs)
//////    }
//////
//////    var body: some View {
//////        NavigationStack {
//////            VStack(spacing: 0) {
//////                if let data = pdfData {
//////                    PDFKitView(data: data)
//////                        .ignoresSafeArea(edges: .bottom)
//////                } else {
//////                    VStack(spacing: 16) {
//////                        Spacer()
//////                        ProgressView()
//////                            .controlSize(.large)
//////                        Text("Generating PDF…")
//////                            .font(.subheadline)
//////                            .foregroundStyle(.secondary)
//////                        Spacer()
//////                    }
//////                }
//////            }
//////            .navigationTitle("Work Order PDF")
//////            .navigationBarTitleDisplayMode(.inline)
//////            .toolbar {
//////                ToolbarItem(placement: .cancellationAction) {
//////                    Button("Done") { dismiss() }
//////                }
//////                ToolbarItem(placement: .primaryAction) {
//////                    HStack(spacing: 12) {
//////                        Button {
//////                            savePDFToFiles()
//////                        } label: {
//////                            Image(systemName: "square.and.arrow.down")
//////                        }
//////                        .disabled(pdfData == nil)
//////
//////                        Button {
//////                            showShareSheet = true
//////                        } label: {
//////                            Image(systemName: "square.and.arrow.up")
//////                        }
//////                        .disabled(pdfData == nil)
//////                    }
//////                }
//////            }
//////            .task {
//////                pdfData = WorkOrderPDFService.shared.generatePDF(
//////                    for: order,
//////                    kpiResult: order.status == .COMPLETED ? kpiResult : nil
//////                )
//////            }
//////            .sheet(isPresented: $showShareSheet) {
//////                if let data = pdfData {
//////                    ShareSheet(items: [data])
//////                }
//////            }
//////        }
//////    }
//////
//////    private func savePDFToFiles() {
//////        guard let data = pdfData else { return }
//////        let fileName = "\(order.orderNumber)_Report.pdf"
//////        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
//////        do {
//////            try data.write(to: tempURL)
//////            let controller = UIDocumentInteractionController(url: tempURL)
//////            controller.name = fileName
//////
//////            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
//////               let rootVC = windowScene.windows.first?.rootViewController {
//////                controller.presentPreview(animated: true)
//////            }
//////        } catch {
//////            print("Failed to save PDF: \(error)")
//////        }
//////        UINotificationFeedbackGenerator().notificationOccurred(.success)
//////    }
//////}
//////
//////// MARK: - PDFKit View
//////
//////struct PDFKitView: UIViewRepresentable {
//////    let data: Data
//////
//////    func makeUIView(context: Context) -> PDFView {
//////        let pdfView = PDFView()
//////        pdfView.autoScales = true
//////        pdfView.displayMode = .singlePageContinuous
//////        pdfView.displayDirection = .vertical
//////        pdfView.document = PDFDocument(data: data)
//////        return pdfView
//////    }
//////
//////    func updateUIView(_ pdfView: PDFView, context: Context) {
//////        if pdfView.document == nil {
//////            pdfView.document = PDFDocument(data: data)
//////        }
//////    }
//////}
////
//////
//////  WorkOrderPDFPreviewView.swift
//////  CAFMField
//////
//////  UPDATED: Proper PDF saving to device
//////
////
////import SwiftUI
////import PDFKit
////import FirebaseCore
////import FirebaseFirestore
////
////struct WorkOrderPDFPreviewView: View {
////    let order: WorkOrder
////    let workRequest: WorkRequest?
////    let kpiConfigs: [KPIConfig]
////    @ObservedObject var vm: SupervisorViewModel
////    @Environment(\.dismiss) private var dismiss
////
////    @State private var pdfData: Data?
////    @State private var showShareSheet = false
////    @State private var showSaveSuccess = false
////    @State private var saveError: String?
////
////    private var kpiResult: KPIResult? {
////        guard order.status == .COMPLETED else { return nil }
////        return vm.evaluateKPI(for: order, configs: kpiConfigs)
////    }
////
////    var body: some View {
////        NavigationStack {
////            VStack(spacing: 0) {
////                if let data = pdfData {
////                    PDFKitView(data: data)
////                        .ignoresSafeArea(edges: .bottom)
////                } else {
////                    VStack(spacing: 16) {
////                        Spacer()
////                        ProgressView()
////                            .controlSize(.large)
////                        Text("Generating PDF…")
////                            .font(.subheadline)
////                            .foregroundStyle(.secondary)
////                        Spacer()
////                    }
////                }
////            }
////            .navigationTitle("Work Order PDF")
////            .navigationBarTitleDisplayMode(.inline)
////            .toolbar {
////                ToolbarItem(placement: .cancellationAction) {
////                    Button("Done") { dismiss() }
////                }
////                ToolbarItem(placement: .primaryAction) {
////                    HStack(spacing: 12) {
////                        // Save to Files button
////                        Button {
////                            savePDFToFiles()
////                        } label: {
////                            Image(systemName: "folder.badge.plus")
////                        }
////                        .disabled(pdfData == nil)
////                        
////                        // Share button
////                        Button {
////                            showShareSheet = true
////                        } label: {
////                            Image(systemName: "square.and.arrow.up")
////                        }
////                        .disabled(pdfData == nil)
////                    }
////                }
////            }
////            .task {
////                generatePDF()
////            }
////            .sheet(isPresented: $showShareSheet) {
////                if let data = pdfData {
////                    ShareSheet(items: [data])
////                }
////            }
////            .alert("Success", isPresented: $showSaveSuccess) {
////                Button("OK", role: .cancel) { }
////            } message: {
////                Text("PDF saved to Documents folder")
////            }
////            .alert("Error", isPresented: .constant(saveError != nil)) {
////                Button("OK") { saveError = nil }
////            } message: {
////                Text(saveError ?? "")
////            }
////        }
////    }
////    
////    private func generatePDF() {
////        pdfData = WorkOrderPDFService.shared.generatePDF(
////            for: order,
////            workRequest: workRequest,
////            kpiResult: kpiResult
////        )
////    }
////    
////    private func savePDFToFiles() {
////        guard let data = pdfData else { return }
////        
////        let fileName = "\(order.orderNumber)_\(formatDateForFilename(Date()))"
////        
////        if let savedURL = WorkOrderPDFService.shared.savePDFToDevice(data: data, fileName: fileName) {
////            showSaveSuccess = true
////            UINotificationFeedbackGenerator().notificationOccurred(.success)
////            
////            // Also show where it was saved
////            print("PDF saved to: \(savedURL.path)")
////        } else {
////            saveError = "Failed to save PDF. Please try again."
////            UINotificationFeedbackGenerator().notificationOccurred(.error)
////        }
////    }
////    
////    private func formatDateForFilename(_ date: Date) -> String {
////        let fmt = DateFormatter()
////        fmt.dateFormat = "yyyyMMdd_HHmmss"
////        return fmt.string(from: date)
////    }
////}
////
////// MARK: - PDFKit View
////
////struct PDFKitView: UIViewRepresentable {
////    let data: Data
////
////    func makeUIView(context: Context) -> PDFView {
////        let pdfView = PDFView()
////        pdfView.autoScales = true
////        pdfView.displayMode = .singlePageContinuous
////        pdfView.displayDirection = .vertical
////        pdfView.document = PDFDocument(data: data)
////        return pdfView
////    }
////
////    func updateUIView(_ pdfView: PDFView, context: Context) {
////        if pdfView.document == nil {
////            pdfView.document = PDFDocument(data: data)
////        }
////    }
////}
////
////// MARK: - Note: ShareSheet is already defined elsewhere in your project
////// If not, uncomment the code below:
////
/////*
////struct ShareSheet: UIViewControllerRepresentable {
////    let items: [Any]
////    
////    func makeUIViewController(context: Context) -> UIActivityViewController {
////        let controller = UIActivityViewController(activityItems: items, applicationActivities: nil)
////        return controller
////    }
////    
////    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
////}
////*/
//
//
////
////  WorkOrderPDFPreviewView.swift
////  CAFMField
////
////  UPDATED: Async PDF generation with actual images
////
//
//import SwiftUI
//import PDFKit
//import FirebaseCore
//import FirebaseFirestore
//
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
//    @State private var showSaveSuccess = false
//    @State private var saveError: String?
//    @State private var generationError: String?
//
//    private var kpiResult: KPIResult? {
//        guard order.status == .COMPLETED else { return nil }
//        return vm.evaluateKPI(for: order, configs: kpiConfigs)
//    }
//
//    var body: some View {
//        NavigationStack {
//            VStack(spacing: 0) {
//                if isLoading {
//                    VStack(spacing: 16) {
//                        Spacer()
//                        ProgressView()
//                            .controlSize(.large)
//                        Text("Downloading images and generating PDF...")
//                            .font(.subheadline)
//                            .foregroundStyle(.secondary)
//                        Text("This may take a moment")
//                            .font(.caption)
//                            .foregroundStyle(.tertiary)
//                        Spacer()
//                    }
//                } else if let error = generationError {
//                    VStack(spacing: 16) {
//                        Spacer()
//                        Image(systemName: "exclamationmark.triangle.fill")
//                            .font(.system(size: 48))
//                            .foregroundStyle(.orange)
//                        Text("Failed to generate PDF")
//                            .font(.headline)
//                        Text(error)
//                            .font(.caption)
//                            .foregroundStyle(.secondary)
//                            .multilineTextAlignment(.center)
//                        Button("Try Again") {
//                            Task { await generatePDF() }
//                        }
//                        .buttonStyle(.borderedProminent)
//                        Spacer()
//                    }
//                    .padding()
//                } else if let data = pdfData {
//                    PDFKitView(data: data)
//                        .ignoresSafeArea(edges: .bottom)
//                }
//            }
//            .navigationTitle("Work Order PDF")
//            .navigationBarTitleDisplayMode(.inline)
//            .toolbar {
//                ToolbarItem(placement: .cancellationAction) {
//                    Button("Done") { dismiss() }
//                }
//                ToolbarItem(placement: .primaryAction) {
//                    HStack(spacing: 12) {
//                        Button {
//                            savePDFToFiles()
//                        } label: {
//                            Image(systemName: "folder.badge.plus")
//                        }
//                        .disabled(pdfData == nil || isLoading)
//                        
//                        Button {
//                            showShareSheet = true
//                        } label: {
//                            Image(systemName: "square.and.arrow.up")
//                        }
//                        .disabled(pdfData == nil || isLoading)
//                    }
//                }
//            }
//            .task {
//                await generatePDF()
//            }
//            .sheet(isPresented: $showShareSheet) {
//                if let data = pdfData {
//                    ShareSheet(items: [data])
//                }
//            }
//            .alert("Success", isPresented: $showSaveSuccess) {
//                Button("OK", role: .cancel) { }
//            } message: {
//                Text("PDF saved to Documents folder")
//            }
//            .alert("Error", isPresented: .constant(saveError != nil)) {
//                Button("OK") { saveError = nil }
//            } message: {
//                Text(saveError ?? "")
//            }
//        }
//    }
//    
//    private func generatePDF() async {
//        isLoading = true
//        generationError = nil
//        
//        let result = await WorkOrderPDFService.shared.generatePDF(withImagesFor: order, workRequest: workRequest, kpiResult: kpiResult)
//        
//        await MainActor.run {
//            if let data = result {
//                pdfData = data
//                generationError = nil
//            } else {
//                generationError = "Failed to download images or generate PDF"
//            }
//            isLoading = false
//        }
//    }
//    
////    private func savePDFToFiles() {
////        guard let data = pdfData else { return }
////        
////        let fileName = "\(order.orderNumber)_\(formatDateForFilename(Date()))"
////        
////        if let savedURL = WorkOrderPDFService.shared.savePDFToDevice(data: data, fileName: fileName) {
////            showSaveSuccess = true
////            UINotificationFeedbackGenerator().notificationOccurred(.success)
////            print("PDF saved to: \(savedURL.path)")
////        } else {
////            saveError = "Failed to save PDF. Please try again."
////            UINotificationFeedbackGenerator().notificationOccurred(.error)
////        }
////    }
//    
//   
//
//// MARK: - PDFKit View
//
//struct PDFKitView: UIViewRepresentable {
//    let data: Data
//
//    func makeUIView(context: Context) -> PDFView {
//        let pdfView = PDFView()
//        pdfView.autoScales = true
//        pdfView.displayMode = .singlePageContinuous
//        pdfView.displayDirection = .vertical
//        pdfView.document = PDFDocument(data: data)
//        return pdfView
//    }
//
//    func updateUIView(_ pdfView: PDFView, context: Context) {
//        if pdfView.document == nil {
//            pdfView.document = PDFDocument(data: data)
//        }
//    }
//}
//
//  WorkOrderPDFPreviewView.swift
//  CAFMField
//
//  UPDATED: Save PDF to Files app
//

import SwiftUI
import PDFKit
import FirebaseCore
import FirebaseFirestore

struct WorkOrderPDFPreviewView: View {
    let order: WorkOrder
    let workRequest: WorkRequest?
    let kpiConfigs: [KPIConfig]
    @ObservedObject var vm: SupervisorViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var pdfData: Data?
    @State private var isLoading = true
    @State private var showShareSheet = false
    @State private var showSaveSuccess = false
    @State private var saveError: String?
    @State private var generationError: String?
    @State private var showDocumentPicker = false
    @State private var tempFileURL: URL?

    private var kpiResult: KPIResult? {
        guard order.status == .COMPLETED else { return nil }
        return vm.evaluateKPI(for: order, configs: kpiConfigs)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if isLoading {
                    VStack(spacing: 16) {
                        Spacer()
                        ProgressView()
                            .controlSize(.large)
                        Text("Downloading images and generating PDF...")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Text("This may take a moment")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                        Spacer()
                    }
                } else if let error = generationError {
                    VStack(spacing: 16) {
                        Spacer()
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.system(size: 48))
                            .foregroundStyle(.orange)
                        Text("Failed to generate PDF")
                            .font(.headline)
                        Text(error)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                        Button("Try Again") {
                            Task { await generatePDF() }
                        }
                        .buttonStyle(.borderedProminent)
                        Spacer()
                    }
                    .padding()
                } else if let data = pdfData {
                    PDFKitView(data: data)
                        .ignoresSafeArea(edges: .bottom)
                }
            }
            .navigationTitle("Work Order PDF")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
                ToolbarItem(placement: .primaryAction) {
                    HStack(spacing: 12) {
                        // Save to Files button
                        Button {
                            savePDFToFilesApp()
                        } label: {
                            Label("Save", systemImage: "folder.badge.plus")
                        }
                        .disabled(pdfData == nil || isLoading)
                        
                        // Share button
                        Button {
                            showShareSheet = true
                        } label: {
                            Image(systemName: "square.and.arrow.up")
                        }
                        .disabled(pdfData == nil || isLoading)
                    }
                }
            }
            .task {
                await generatePDF()
            }
            .sheet(isPresented: $showShareSheet) {
                if let data = pdfData {
                    ShareSheet(items: [data])
                }
            }
            .sheet(isPresented: $showDocumentPicker) {
                if let url = tempFileURL {
                    DocumentPickerView(url: url)
                }
            }
            .alert("Success", isPresented: $showSaveSuccess) {
                Button("OK", role: .cancel) { }
            } message: {
                Text("PDF saved successfully to Files app")
            }
            .alert("Error", isPresented: .constant(saveError != nil)) {
                Button("OK") { saveError = nil }
            } message: {
                Text(saveError ?? "")
            }
        }
    }
    
    private func generatePDF() async {
        isLoading = true
        generationError = nil
        
        let result = await WorkOrderPDFService.shared.generatePDF(withImagesFor: order, workRequest: workRequest, kpiResult: kpiResult)
        
        await MainActor.run {
            if let data = result {
                pdfData = data
                generationError = nil
            } else {
                generationError = "Failed to download images or generate PDF"
            }
            isLoading = false
        }
    }
    
    private func savePDFToFilesApp() {
        guard let data = pdfData else { return }
        
        let fileName = "\(order.orderNumber)_\(formatDateForFilename(Date())).pdf"
        
        // Create a temporary file URL
        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
        
        do {
            // Write data to temporary file
            try data.write(to: tempURL)
            tempFileURL = tempURL
            showDocumentPicker = true
        } catch {
            saveError = "Failed to prepare file: \(error.localizedDescription)"
            UINotificationFeedbackGenerator().notificationOccurred(.error)
        }
    }
    
    private func formatDateForFilename(_ date: Date) -> String {
        let fmt = DateFormatter()
        fmt.dateFormat = "yyyyMMdd_HHmmss"
        return fmt.string(from: date)
    }
}

// MARK: - Document Picker View for saving to Files app

struct DocumentPickerView: UIViewControllerRepresentable {
    let url: URL
    
    func makeUIViewController(context: Context) -> UIDocumentPickerViewController {
        let picker = UIDocumentPickerViewController(forExporting: [url], asCopy: true)
        picker.allowsMultipleSelection = false
        picker.shouldShowFileExtensions = true
        picker.delegate = context.coordinator
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIDocumentPickerViewController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIDocumentPickerDelegate {
        let parent: DocumentPickerView
        
        init(_ parent: DocumentPickerView) {
            self.parent = parent
        }
        
        func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
            // File was saved by the user
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            print("✅ File saved to: \(urls.first?.path ?? "unknown")")
            
            // Clean up temp file
            try? FileManager.default.removeItem(at: parent.url)
        }
        
        func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
            // Clean up temp file
            try? FileManager.default.removeItem(at: parent.url)
        }
    }
}

// MARK: - PDFKit View

struct PDFKitView: UIViewRepresentable {
    let data: Data

    func makeUIView(context: Context) -> PDFView {
        let pdfView = PDFView()
        pdfView.autoScales = true
        pdfView.displayMode = .singlePageContinuous
        pdfView.displayDirection = .vertical
        pdfView.document = PDFDocument(data: data)
        return pdfView
    }

    func updateUIView(_ pdfView: PDFView, context: Context) {
        if pdfView.document == nil {
            pdfView.document = PDFDocument(data: data)
        }
    }
}

// MARK: - Note: ShareSheet is already defined elsewhere in your project
// Do NOT redeclare it here. It should be available from a shared location.
