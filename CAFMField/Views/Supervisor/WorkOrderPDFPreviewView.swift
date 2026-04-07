//
//  WorkOrderPDFPreviewView.swift
//  CAFMField
//
//  Created by maheeshi on 18/01/1405 AP.
//

//
//  WorkOrderPDFView.swift
//  CAFMField
//
//  Location: Views/Supervisor/WorkOrderPDFView.swift
//

import SwiftUI
import PDFKit
import FirebaseCore
import FirebaseFirestore

struct WorkOrderPDFPreviewView: View {
    let order: WorkOrder
    let kpiConfigs: [KPIConfig]
    @ObservedObject var vm: SupervisorViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var pdfData: Data?
    @State private var showShareSheet = false

    private var kpiResult: KPIResult {
        vm.evaluateKPI(for: order, configs: kpiConfigs)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if let data = pdfData {
                    PDFKitView(data: data)
                        .ignoresSafeArea(edges: .bottom)
                } else {
                    VStack(spacing: 16) {
                        Spacer()
                        ProgressView()
                            .controlSize(.large)
                        Text("Generating PDF…")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Spacer()
                    }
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
                        Button {
                            savePDFToFiles()
                        } label: {
                            Image(systemName: "square.and.arrow.down")
                        }
                        .disabled(pdfData == nil)

                        Button {
                            showShareSheet = true
                        } label: {
                            Image(systemName: "square.and.arrow.up")
                        }
                        .disabled(pdfData == nil)
                    }
                }
            }
            .task {
                pdfData = WorkOrderPDFService.shared.generatePDF(
                    for: order,
                    kpiResult: order.status == .COMPLETED ? kpiResult : nil
                )
            }
            .sheet(isPresented: $showShareSheet) {
                if let data = pdfData {
                    ShareSheet(items: [data])
                }
            }
        }
    }

    private func savePDFToFiles() {
        guard let data = pdfData else { return }
        let fileName = "\(order.orderNumber)_Report.pdf"
        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
        do {
            try data.write(to: tempURL)
            let controller = UIDocumentInteractionController(url: tempURL)
            controller.name = fileName

            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let rootVC = windowScene.windows.first?.rootViewController {
                controller.presentPreview(animated: true)
            }
        } catch {
            print("Failed to save PDF: \(error)")
        }
        UINotificationFeedbackGenerator().notificationOccurred(.success)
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
