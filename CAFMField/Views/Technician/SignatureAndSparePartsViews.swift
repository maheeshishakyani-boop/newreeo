//
//import SwiftUI
//import PencilKit
//
//// MARK: - PencilKit Signature View (Simple version - keep as is)
//struct SignatureView: View {
//    let onSave: (UIImage, String, String?) -> Void
//    @Environment(\.dismiss) private var dismiss
//
//    @State private var canvasView = PKCanvasView()
//    @State private var clientName = ""
//    @State private var notes = ""
//
//    var body: some View {
//        NavigationStack {
//            VStack(spacing: 16) {
//                // Client info
//                VStack(alignment: .leading, spacing: 8) {
//                    Text("Client name")
//                        .font(.subheadline.weight(.medium))
//                        .foregroundStyle(.secondary)
//                    TextField("Full name", text: $clientName)
//                        .padding(12)
//                        .background(.quaternary.opacity(0.5), in: RoundedRectangle(cornerRadius: 10))
//
//                    Text("Notes (optional)")
//                        .font(.subheadline.weight(.medium))
//                        .foregroundStyle(.secondary)
//                    TextField("Additional notes", text: $notes)
//                        .padding(12)
//                        .background(.quaternary.opacity(0.5), in: RoundedRectangle(cornerRadius: 10))
//                }
//                .padding(.horizontal)
//
//                // Signature canvas
//                VStack(spacing: 8) {
//                    Text("Sign below")
//                        .font(.subheadline.weight(.medium))
//                        .foregroundStyle(.secondary)
//
//                    SimplePencilKitCanvasView(canvasView: $canvasView)
//                        .frame(height: 200)
//                        .background(.white)
//                        .clipShape(RoundedRectangle(cornerRadius: 16))
//                        .overlay(
//                            RoundedRectangle(cornerRadius: 16)
//                                .stroke(.secondary.opacity(0.3), lineWidth: 1)
//                        )
//                        .padding(.horizontal)
//                }
//
//                // Actions
//                HStack(spacing: 16) {
//                    Button {
//                        canvasView.drawing = PKDrawing()
//                    } label: {
//                        Label("Clear", systemImage: "trash")
//                            .frame(maxWidth: .infinity)
//                    }
//                    .buttonStyle(.bordered)
//
//                    Button {
//                        let image = canvasView.drawing.image(
//                            from: canvasView.bounds,
//                            scale: UIScreen.main.scale
//                        )
//                        onSave(image, clientName, notes.isEmpty ? nil : notes)
//                        dismiss()
//                    } label: {
//                        Label("Save", systemImage: "checkmark.circle.fill")
//                            .font(.headline)
//                            .frame(maxWidth: .infinity)
//                    }
//                    .buttonStyle(.borderedProminent)
//                    .disabled(clientName.isEmpty || canvasView.drawing.strokes.isEmpty)
//                }
//                .padding(.horizontal)
//
//                Spacer()
//            }
//            .padding(.top)
//            .navigationTitle("Client signature")
//            .navigationBarTitleDisplayMode(.inline)
//            .toolbar {
//                ToolbarItem(placement: .cancellationAction) {
//                    Button("Cancel") { dismiss() }
//                }
//            }
//        }
//    }
//}
//
//// MARK: - Simple PencilKit Canvas Wrapper (for SignatureView)
//struct SimplePencilKitCanvasView: UIViewRepresentable {
//    @Binding var canvasView: PKCanvasView
//
//    func makeUIView(context: Context) -> PKCanvasView {
//        canvasView.drawingPolicy = .anyInput
//        canvasView.tool = PKInkingTool(.pen, color: .black, width: 3)
//        canvasView.backgroundColor = .white
//        canvasView.isOpaque = false
//        return canvasView
//    }
//
//    func updateUIView(_ uiView: PKCanvasView, context: Context) {}
//}
//
//// MARK: - Spare Part Request Form
//struct SparePartRequestFormView: View {
//    @ObservedObject var vm: TechnicianViewModel
//    let order: WorkOrder
//    @Environment(\.dismiss) private var dismiss
//
//    @State private var itemName = ""
//    @State private var quantity = 1
//    @State private var notes = ""
//
//    var body: some View {
//        NavigationStack {
//            Form {
//                Section("Request details") {
//                    LabeledContent("Work order", value: order.orderNumber)
//
//                    TextField("Item name", text: $itemName)
//                    Stepper("Quantity: \(quantity)", value: $quantity, in: 1...100)
//                    TextField("Notes (optional)", text: $notes, axis: .vertical)
//                        .lineLimit(2...4)
//                }
//
//                Section("Previous requests") {
//                    if vm.sparePartsRequests.isEmpty {
//                        Text("No previous requests").foregroundStyle(.secondary).font(.caption)
//                    }
//                    ForEach(vm.sparePartsRequests) { req in
//                        HStack {
//                            VStack(alignment: .leading) {
//                                Text(req.itemName).font(.subheadline)
//                                Text("Qty: \(req.quantity)").font(.caption).foregroundStyle(.secondary)
//                            }
//                            Spacer()
//                            StatusBadge(req.status, color: req.status == "PENDING" ? .orange : req.status == "APPROVED" ? .green : .red)
//                        }
//                    }
//                }
//
//                Section {
//                    Button {
//                        Task {
//                            await vm.requestSparePart(workOrder: order, itemName: itemName, quantity: quantity, notes: notes.isEmpty ? nil : notes)
//                            dismiss()
//                        }
//                    } label: {
//                        Text("Submit request").frame(maxWidth: .infinity)
//                    }
//                    .buttonStyle(.borderedProminent)
//                    .disabled(itemName.isEmpty)
//                }
//            }
//            .navigationTitle("Spare parts")
//            .navigationBarTitleDisplayMode(.inline)
//            .toolbar {
//                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
//            }
//            .task {
//                await vm.loadSparePartsRequests(workOrderId: order.id ?? "")
//            }
//            .alert("Success", isPresented: $vm.showSuccess) { Button("OK") {} } message: { Text(vm.successMessage ?? "") }
//        }
//    }
//}
import SwiftUI
import PencilKit

// MARK: - Fixed Signature Capture View
// BUG FIX: The original view used canvasView.drawing.image() which gives
// incorrect bounds when the canvas hasn't been laid out yet. We now use
// UIGraphicsImageRenderer with drawHierarchy to capture exactly what's visible.
// Also fixed: the save button was disabled because canvasView.bounds was .zero
// at the time of the check — we now track stroke count via a @State flag.
struct FixedSignatureCaptureView: View {
    let onSave: (UIImage, String, String?) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var canvasView = PKCanvasView()
    @State private var clientName = ""
    @State private var notes = ""
    @State private var hasStrokes = false   // ← tracks if user drew anything
    @State private var canvasSize: CGSize = .zero

    private var canSave: Bool {
        !clientName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && hasStrokes
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollView {
                    VStack(spacing: 20) {
                        // Client info fields
                        VStack(alignment: .leading, spacing: 16) {
                            fieldSection(title: "Client Name *") {
                                TextField("Full name", text: $clientName)
                                    .padding(12)
                                    .background(Color(.tertiarySystemFill), in: RoundedRectangle(cornerRadius: 10))
                            }
                            fieldSection(title: "Notes (optional)") {
                                TextField("Additional notes", text: $notes, axis: .vertical)
                                    .lineLimit(2...4)
                                    .padding(12)
                                    .background(Color(.tertiarySystemFill), in: RoundedRectangle(cornerRadius: 10))
                            }
                        }
                        .padding(.horizontal, 20)

                        // Signature canvas
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Image(systemName: "signature")
                                    .font(.caption).foregroundStyle(.purple)
                                Text("Sign below")
                                    .font(.subheadline.weight(.medium))
                                Spacer()
                                if hasStrokes {
                                    Button {
                                        canvasView.drawing = PKDrawing()
                                        hasStrokes = false
                                    } label: {
                                        HStack(spacing: 4) {
                                            Image(systemName: "arrow.uturn.backward").font(.caption)
                                            Text("Clear").font(.caption.weight(.medium))
                                        }
                                        .foregroundStyle(.red)
                                        .padding(.horizontal, 10).padding(.vertical, 5)
                                        .background(Color.red.opacity(0.1), in: Capsule())
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal, 20)

                            // Canvas area
                            ZStack {
                                // White background (signature must be on white)
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(.white)
                                    .shadow(color: .black.opacity(0.08), radius: 8, y: 2)

                                SignatureCanvasViewFixed(
                                    canvasView: $canvasView,
                                    onStrokeChange: { hasStrokes = !canvasView.drawing.strokes.isEmpty }
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 14))

                                // Placeholder
                                if !hasStrokes {
                                    VStack(spacing: 8) {
                                        Image(systemName: "pencil.tip")
                                            .font(.system(size: 28, weight: .light))
                                            .foregroundStyle(Color(.systemGray3))
                                        Text("Sign here")
                                            .font(.caption)
                                            .foregroundStyle(Color(.systemGray3))
                                    }
                                    .allowsHitTesting(false)
                                }
                            }
                            .frame(height: 180)
                            .padding(.horizontal, 20)

                            // Signature line decoration
                            HStack {
                                Rectangle()
                                    .fill(Color(.systemGray4))
                                    .frame(height: 1)
                                    .padding(.horizontal, 30)
                            }
                            .padding(.horizontal, 20)
                            .padding(.top, -8)

                            Text("By signing, the client confirms the work has been completed satisfactorily.")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 24)
                        }
                    }
                    .padding(.top, 20)
                    .padding(.bottom, 20)
                }

                Divider()

                // Save button
                Button {
                    saveSignature()
                } label: {
                    HStack(spacing: 8) {
                        if !canSave {
                            Image(systemName: clientName.isEmpty ? "person.fill" : "pencil.tip")
                                .font(.body)
                        } else {
                            Image(systemName: "checkmark.circle.fill").font(.body)
                        }
                        Text(saveButtonLabel).font(.headline)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(canSave ? Color.purple : Color(.systemGray4), in: RoundedRectangle(cornerRadius: 14))
                    .foregroundStyle(canSave ? .white : Color(.systemGray))
                }
                .buttonStyle(.plain)
                .disabled(!canSave)
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                .padding(.bottom, 4)
            }
            .navigationTitle("Client Signature")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }

    private var saveButtonLabel: String {
        if clientName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return "Enter client name"
        } else if !hasStrokes {
            return "Draw signature to continue"
        } else {
            return "Save Signature"
        }
    }

    private func fieldSection<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.caption.weight(.medium)).foregroundStyle(.secondary)
            content()
        }
    }

    private func saveSignature() {
        guard canSave else { return }
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()

        // Render the canvas to a UIImage using the view hierarchy
        // This correctly captures what's actually drawn regardless of bounds timing
        let renderer = UIGraphicsImageRenderer(size: canvasView.bounds.size)
        let image = renderer.image { ctx in
            // White background
            UIColor.white.setFill()
            ctx.fill(CGRect(origin: .zero, size: canvasView.bounds.size))
            // Draw canvas content
            canvasView.drawHierarchy(in: canvasView.bounds, afterScreenUpdates: true)
        }

        onSave(image, clientName.trimmingCharacters(in: .whitespacesAndNewlines), notes.isEmpty ? nil : notes)
        dismiss()
    }
}

// MARK: - Signature Canvas (Fixed)
struct SignatureCanvasViewFixed: UIViewRepresentable {
    @Binding var canvasView: PKCanvasView
    var onStrokeChange: () -> Void

    func makeUIView(context: Context) -> PKCanvasView {
        canvasView.drawingPolicy = .anyInput
        canvasView.tool = PKInkingTool(.pen, color: .black, width: 2.5)
        canvasView.backgroundColor = .white
        canvasView.isOpaque = true
        canvasView.delegate = context.coordinator
        return canvasView
    }

    func updateUIView(_ uiView: PKCanvasView, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    class Coordinator: NSObject, PKCanvasViewDelegate {
        let parent: SignatureCanvasViewFixed
        init(_ parent: SignatureCanvasViewFixed) { self.parent = parent }

        func canvasViewDrawingDidChange(_ canvasView: PKCanvasView) {
            DispatchQueue.main.async {
                self.parent.onStrokeChange()
            }
        }
    }
}

// MARK: - Spare Part Request Form View
struct SparePartRequestFormView: View {
    @ObservedObject var vm: TechnicianViewModel
    let order: WorkOrder
    @Environment(\.dismiss) private var dismiss

    @State private var itemName = ""
    @State private var quantity = 1
    @State private var notes = ""
    @State private var isSubmitting = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    LabeledContent("Work Order", value: order.orderNumber)
                    LabeledContent("Asset", value: order.assetName)
                } header: { Text("Work Order") }

                Section {
                    TextField("Item name", text: $itemName)
                    Stepper("Quantity: \(quantity)", value: $quantity, in: 1...100)
                    TextField("Notes (optional)", text: $notes, axis: .vertical)
                        .lineLimit(2...4)
                } header: { Text("Request Details") }

                Section {
                    if vm.sparePartsRequests.isEmpty {
                        Text("No previous requests").foregroundStyle(.secondary).font(.caption)
                    }
                    ForEach(vm.sparePartsRequests) { req in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(req.itemName).font(.subheadline)
                                Text("Qty: \(req.quantity)").font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            StatusBadge(req.status, color: req.status == "PENDING" ? .orange : req.status == "APPROVED" ? .green : .red)
                        }
                    }
                } header: { Text("Previous Requests") }

                Section {
                    Button {
                        isSubmitting = true
                        Task {
                            await vm.requestSparePart(
                                workOrder: order,
                                itemName: itemName,
                                quantity: quantity,
                                notes: notes.isEmpty ? nil : notes
                            )
                            isSubmitting = false
                            dismiss()
                        }
                    } label: {
                        HStack {
                            Spacer()
                            if isSubmitting {
                                ProgressView().tint(.white)
                            } else {
                                Text("Submit Request").font(.headline)
                            }
                            Spacer()
                        }
                    }
                    .listRowBackground(itemName.isEmpty ? Color(.systemGray4) : Color.orange)
                    .foregroundStyle(itemName.isEmpty ? Color(.systemGray) : .white)
                    .disabled(itemName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isSubmitting)
                }
            }
            .navigationTitle("Request Spare Parts")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .task { await vm.loadSparePartsRequests(workOrderId: order.id ?? "") }
            .alert("Success", isPresented: $vm.showSuccess) { Button("OK") {} } message: {
                Text(vm.successMessage ?? "")
            }
        }
    }
}
