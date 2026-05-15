
import SwiftUI
import PhotosUI

// MARK: - Status Badge
struct StatusBadge: View {
    let text:  String
    let color: Color
    var soft:  Color? = nil

    init(_ text: String, color: Color = AppTheme.primary, soft: Color? = nil) {
        self.text  = text
        self.color = color
        self.soft  = soft
    }

    var body: some View {
        Text(text)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(soft ?? color.opacity(0.12), in: Capsule())
            .foregroundColor(color)
            .accessibilityLabel("Status: \(text)")
            .accessibilityAddTraits(.isStaticText)
    }

    static func forRequestStatus(_ status: RequestStatus) -> StatusBadge {
        switch status {
        case .PENDING:  return StatusBadge("Pending",  color: AppTheme.warning, soft: AppTheme.warningSoft)
        case .APPROVED: return StatusBadge("Approved", color: AppTheme.success, soft: AppTheme.successSoft)
        case .REJECTED: return StatusBadge("Rejected", color: AppTheme.danger,  soft: AppTheme.dangerSoft)
        }
    }

    static func forOrderStatus(_ status: OrderStatus) -> StatusBadge {
        switch status {
        case .ASSIGNED:    return StatusBadge("Assigned",    color: AppTheme.primary,  soft: AppTheme.primarySoft)
        case .IN_PROGRESS: return StatusBadge("In Progress", color: AppTheme.warning,  soft: AppTheme.warningSoft)
        case .ON_HOLD:     return StatusBadge("On Hold",     color: AppTheme.purple,   soft: AppTheme.purpleSoft)
        case .COMPLETED:   return StatusBadge("Completed",   color: AppTheme.success,  soft: AppTheme.successSoft)
        case .CANCELLED:   return StatusBadge("Cancelled",   color: AppTheme.danger,   soft: AppTheme.dangerSoft)
        }
    }
}

// MARK: - Priority Badge
struct PriorityBadge: View {
    let priority: RequestPriority

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: priority.icon)
                .font(.caption2)
                .accessibilityHidden(true)
            Text(priority.rawValue)
                .font(.caption.weight(.semibold))
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(Color.priSoft(priority), in: Capsule())
        .foregroundColor(Color.priColor(priority))
        .accessibilityLabel("Priority: \(priority.rawValue)")
        .accessibilityAddTraits(.isStaticText)
    }
}

// MARK: - Stat Card
struct StatCard: View {
    let title: String
    let value: Int
    let icon:  String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
                .accessibilityHidden(true)
            Text("\(value)")
                .font(.title.bold())
                .foregroundColor(AppTheme.textPrimary)
            Text(title)
                .font(.caption)
                .foregroundColor(AppTheme.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .appCard()
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title): \(value)")
    }
}

// MARK: - Section Header
struct SectionHeader: View {
    let title:    String
    var action:   String?
    var onAction: (() -> Void)?

    var body: some View {
        HStack {
            Text(title)
                .font(.headline)
                .foregroundColor(AppTheme.textPrimary)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            if let action, let onAction {
                Button(action, action: onAction)
                    .font(.subheadline)
                    .foregroundColor(AppTheme.primary)
                    .frame(minHeight: AppTheme.minTouchTarget)
                    .accessibilityHint("Activates \(action.lowercased())")
            }
        }
        .padding(.horizontal)
    }
}

// MARK: - Image Picker
struct ImagePicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    var onPick: ((UIImage) -> Void)?
    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> PHPickerViewController {
        var config         = PHPickerConfiguration()
        config.selectionLimit = 1
        config.filter      = .images
        let picker         = PHPickerViewController(configuration: config)
        picker.delegate    = context.coordinator
        return picker
    }
    func updateUIViewController(_ uvc: PHPickerViewController, context: Context) {}
    func makeCoordinator() -> Coordinator { Coordinator(self) }

    class Coordinator: NSObject, PHPickerViewControllerDelegate {
        let parent: ImagePicker
        init(_ parent: ImagePicker) { self.parent = parent }

        func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
            parent.dismiss()
            guard let provider = results.first?.itemProvider,
                  provider.canLoadObject(ofClass: UIImage.self) else { return }
            provider.loadObject(ofClass: UIImage.self) { image, _ in
                DispatchQueue.main.async {
                    if let img = image as? UIImage {
                        self.parent.image = img
                        self.parent.onPick?(img)
                        UIAccessibility.post(
                            notification: .announcement,
                            argument: "Photo selected"
                        )
                    }
                }
            }
        }
    }
}

// MARK: - Remote Image
struct RemoteImage: View {
    let url: String?
    var altText: String = "Attached photo"

    var body: some View {
        if let urlStr = url, let u = URL(string: urlStr) {
            AsyncImage(url: u) { phase in
                switch phase {
                case .success(let img):
                    img.resizable().aspectRatio(contentMode: .fill)
                        .accessibilityLabel(altText)
                case .failure:
                    Image(systemName: "photo")
                        .foregroundColor(AppTheme.textTertiary)
                        .accessibilityLabel("Image failed to load")
                case .empty:
                    ProgressView().tint(AppTheme.primary)
                        .accessibilityLabel("Loading image")
                @unknown default:
                    EmptyView()
                }
            }
        } else {
            Image(systemName: "photo")
                .foregroundColor(AppTheme.textTertiary)
                .accessibilityLabel("No image available")
        }
    }
}

// MARK: - Empty State (legacy alias → uses AppEmptyState)
struct EmptyStateView: View {
    let icon:     String
    let title:    String
    let subtitle: String
    var body: some View {
        AppEmptyState(icon: icon, title: title, subtitle: subtitle)
    }
}

// MARK: - Loading Overlay (original location — do NOT also define in View+Extensions)
struct LoadingOverlay: ViewModifier {
    let isLoading: Bool

    func body(content: Content) -> some View {
        content
            .overlay {
                if isLoading {
                    ZStack {
                        Color.black.opacity(0.15).ignoresSafeArea()
                        ProgressView()
                            .controlSize(.large)
                            .tint(AppTheme.primary)
                            .padding(24)
                            .background(
                                AppTheme.surface,
                                in: RoundedRectangle(cornerRadius: 16)
                            )
                            .shadow(radius: 12)
                    }
                    .accessibilityLabel("Loading, please wait")
                    .accessibilityAddTraits(.updatesFrequently)
                }
            }
            .onChange(of: isLoading) { loading in
                if loading {
                    UIAccessibility.post(
                        notification: .announcement,
                        argument: "Loading"
                    )
                }
            }
    }
}

extension View {
    func loadingOverlay(_ isLoading: Bool) -> some View {
        modifier(LoadingOverlay(isLoading: isLoading))
    }
}
