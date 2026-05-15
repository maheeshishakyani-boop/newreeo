//
//import Foundation
//import Network
//import Combine
///// Monitors network connectivity to enable offline mode for technicians.
///// When offline, work order data is served from Core Data cache.
///// When connectivity returns, pending updates are synced to Firestore.
//class NetworkMonitor: ObservableObject {
//    static let shared = NetworkMonitor()
//    private let monitor = NWPathMonitor()
//    private let queue = DispatchQueue(label: "NetworkMonitor")
//
//    @Published var isConnected = true
//    @Published var connectionType: NWInterface.InterfaceType?
//
//    private init() {
//        monitor.pathUpdateHandler = { [weak self] path in
//            DispatchQueue.main.async {
//                self?.isConnected = path.status == .satisfied
//                self?.connectionType = path.availableInterfaces.first?.type
//
//                // Auto-sync when coming back online
//                if path.status == .satisfied {
//                    Task { await self?.syncPendingUpdates() }
//                }
//            }
//        }
//        monitor.start(queue: queue)
//    }
//
//    /// Syncs any pending offline changes to Firestore
//    func syncPendingUpdates() async {
//        let pending = CoreDataService.shared.getPendingUpdates()
//        guard !pending.isEmpty else { return }
//
//        for update in pending {
//            do {
//                // Fetch current order to get latest task completions
//                let orders = try await FirestoreService.shared.fetchWorkOrders()
//                guard let order = orders.first(where: { $0.id == update.orderId }) else { continue }
//
//                var completions = order.taskCompletions
//                if let idx = completions.firstIndex(where: { $0.id == update.taskId }) {
//                    completions[idx].completed = update.completed
//                    completions[idx].completedAt = update.completed ? Date() : nil
//                }
//
//                let encoded = completions.map { tc -> [String: Any] in
//                    var d: [String: Any] = ["id": tc.id, "title": tc.title, "completed": tc.completed]
//                    if let ca = tc.completedAt { d["completedAt"] = ca }
//                    return d
//                }
//                try await FirestoreService.shared.updateWorkOrder(id: update.orderId, data: ["taskCompletions": encoded])
//            } catch {
//                print("Sync failed for order \(update.orderId): \(error)")
//                return // Stop syncing on first failure, retry later
//            }
//        }
//
//        CoreDataService.shared.markAllPendingSynced()
//        print("✅ Synced \(pending.count) pending updates")
//    }
//
//    deinit {
//        monitor.cancel()
//    }
//    
//    
//    func syncPendingApprovals() async {
//        let pending = CoreDataService.shared.getPendingApprovals()
//        guard !pending.isEmpty else { return }
//
//        for approval in pending {
//            do {
//                let status: RequestStatus = approval.approved ? .APPROVED : .REJECTED
//                try await FirestoreService.shared.updateWorkRequestStatus(
//                    id: approval.requestId,
//                    status: status,
//                    reviewedBy: "offline-sync",
//                    comment: approval.comment ?? ""
//                )
//            } catch {
//                print("Approval sync failed for \(approval.requestId): \(error)")
//                return
//            }
//        }
//
//        CoreDataService.shared.markAllApprovalsSynced()
//        print("✅ Synced \(pending.count) pending approvals")
//    }
//
//}


// NetworkMonitor.swift
// CAFMField
//
// Monitors real network connectivity using NWPathMonitor.
// When connectivity returns it automatically syncs:
//   • Pending technician task-completion updates
//   • Pending tenant work requests (NEW)
//
// DEBUG builds expose a simulateOffline toggle so you can test
// offline behaviour in the Xcode Simulator without disconnecting
// your Mac from the internet.

import Foundation
import Network
import Combine
import UIKit

class NetworkMonitor: ObservableObject {

    static let shared = NetworkMonitor()

    // ── Published state ──────────────────────────────────────────────
    @Published var isConnected: Bool = true
    @Published var connectionType: NWInterface.InterfaceType?
    /// Set to true in DEBUG to simulate offline mode in the Simulator.
    @Published var simulateOffline: Bool = false {
        didSet {
            // When toggled to false (simulate going online), trigger sync.
            if !simulateOffline {
                Task { await triggerSync() }
            }
        }
    }

    /// Effective connectivity — respects the debug toggle.
    var effectivelyConnected: Bool { isConnected && !simulateOffline }

    // ── Private ──────────────────────────────────────────────────────
    private let monitor = NWPathMonitor()
    private let queue   = DispatchQueue(label: "NetworkMonitor")

    private init() {
        monitor.pathUpdateHandler = { [weak self] path in
            DispatchQueue.main.async {
                let connected = path.status == .satisfied
                self?.isConnected = connected
                self?.connectionType = path.availableInterfaces.first?.type
                if connected {
                    Task { await self?.triggerSync() }
                }
            }
        }
        monitor.start(queue: queue)
    }

    deinit { monitor.cancel() }

    // ── Sync orchestrator ─────────────────────────────────────────────

    /// Called whenever connectivity is restored (real or simulated).
    func triggerSync() async {
        guard effectivelyConnected else { return }
        await syncPendingWorkRequests()  // tenant offline queue (NEW)
        await syncPendingUpdates()        // technician task completions
    }

    // ══════════════════════════════════════════════════════════════════
    // MARK: Sync — Tenant pending work requests (NEW)
    // ══════════════════════════════════════════════════════════════════

    func syncPendingWorkRequests() async {
        let pending = CoreDataService.shared.getPendingWorkRequests()
        guard !pending.isEmpty else { return }

        print("🔄 Syncing \(pending.count) pending work request(s) to Firebase…")

        for item in pending {
            do {
                // 1. Resolve the tenant user profile to get a fresh name,
                //    contractId, and companyId (in case they were empty offline).
                var tenantName  = item.tenantName
                var contractId  = item.contractId
                var companyId   = item.companyId

                if let profile = try? await FirestoreService.shared.getUser(uid: item.tenantId) {
                    tenantName = profile.fullName
                    if contractId.isEmpty { contractId = profile.contractId ?? "" }
                    if companyId.isEmpty  { companyId  = profile.companyId  ?? "" }
                }

                // 2. Resolve the asset (if a QR was scanned offline we only have assetId).
                var assetName = item.assetName
                var assetTag  = item.assetTag
                let assetId   = item.assetId.isEmpty ? nil : item.assetId

                if let aid = assetId, (assetName.isEmpty || assetTag.isEmpty) {
                    if let asset = try? await FirestoreService.shared.getAsset(id: aid) {
                        assetName = asset.name
                        assetTag  = asset.assetTag
                        if contractId.isEmpty { contractId = asset.contractId }
                        if companyId.isEmpty  { companyId  = asset.companyId  }
                    }
                }

                // 3. Upload images to Cloudinary (concurrently).
                //    Each item.imageDataList entry is raw JPEG Data.
                let tempRequestNumber = "TEMP-\(item.localId.prefix(6).uppercased())"
                var uploadedUrls: [String] = []

                await withTaskGroup(of: String?.self) { group in
                    for data in item.imageDataList.prefix(2) {
                        group.addTask {
                            guard let img = UIImage(data: data) else { return nil }
                            return try? await CloudinaryService.shared
                                .uploadImage(img, folder: "work-requests/\(tempRequestNumber)")
                        }
                    }
                    for await url in group {
                        if let url { uploadedUrls.append(url) }
                    }
                }

                // 4. Get a real sequential request number from the Firestore counter.
                let num    = try await FirestoreService.shared.getNextNumber(for: "workRequests")
                let reqNum = String(format: "WR-%04d", num)

                // 5. Build and persist the WorkRequest document.
                let priority = RequestPriority(rawValue: item.priority) ?? .NORMAL
                let request  = WorkRequest(
                    requestNumber: reqNum,
                    tenantId:      item.tenantId,
                    tenantName:    tenantName,
                    assetId:       assetId,
                    assetName:     assetName.isEmpty ? nil : assetName,
                    assetTag:      assetTag.isEmpty  ? nil : assetTag,
                    contractId:    contractId,
                    companyId:     companyId,
                    description:   item.description,
                    priority:      priority,
                    status:        .PENDING,
                    imageUrls:     uploadedUrls
                )

                _ = try await FirestoreService.shared.createWorkRequest(request)

                // 6. Mark the local record as synced.
                CoreDataService.shared.markWorkRequestSynced(localId: item.localId)

                print("✅ Synced offline work request \(item.localId) → \(reqNum)")

                // 7. Post a local notification so the UI can refresh.
                await MainActor.run {
                    NotificationCenter.default.post(
                        name: .offlineWorkRequestSynced,
                        object: nil,
                        userInfo: ["requestNumber": reqNum]
                    )
                }

            } catch {
                // Stop on first failure — retry on next connectivity event.
                print("❌ Sync failed for \(item.localId): \(error.localizedDescription)")
                return
            }
        }

        print("✅ All pending work requests synced.")
    }

    // ══════════════════════════════════════════════════════════════════
    // MARK: Sync — Technician task completions (existing)
    // ══════════════════════════════════════════════════════════════════

    func syncPendingUpdates() async {
        let pending = CoreDataService.shared.getPendingUpdates()
        guard !pending.isEmpty else { return }

        for update in pending {
            do {
                let orders = try await FirestoreService.shared.fetchWorkOrders()
                guard let order = orders.first(where: { $0.id == update.orderId })
                else { continue }

                var completions = order.taskCompletions
                if let idx = completions.firstIndex(where: { $0.id == update.taskId }) {
                    completions[idx].completed   = update.completed
                    completions[idx].completedAt = update.completed ? Date() : nil
                }

                let encoded = completions.map { tc -> [String: Any] in
                    var d: [String: Any] = [
                        "id": tc.id, "title": tc.title, "completed": tc.completed
                    ]
                    if let ca = tc.completedAt { d["completedAt"] = ca }
                    return d
                }

                try await FirestoreService.shared
                    .updateWorkOrder(id: update.orderId, data: ["taskCompletions": encoded])
            } catch {
                print("❌ Task-update sync failed for \(update.orderId): \(error)")
                return
            }
        }

        CoreDataService.shared.markAllPendingSynced()
        print("✅ Synced \(pending.count) pending task update(s).")
    }

    func syncPendingApprovals() async {
        let pending = CoreDataService.shared.getPendingApprovals()
        guard !pending.isEmpty else { return }

        for approval in pending {
            do {
                let status: RequestStatus = approval.approved ? .APPROVED : .REJECTED
                try await FirestoreService.shared.updateWorkRequestStatus(
                    id: approval.requestId,
                    status: status,
                    reviewedBy: "offline-sync",
                    comment: approval.comment ?? ""
                )
            } catch {
                print("❌ Approval sync failed for \(approval.requestId): \(error)")
                return
            }
        }
        CoreDataService.shared.markAllApprovalsSynced()
    }
}

// MARK: - Notification name

extension Notification.Name {
    /// Posted on the main thread after an offline work request is successfully
    /// uploaded to Firebase.  Observe this to refresh the tenant request list.
    static let offlineWorkRequestSynced = Notification.Name("offlineWorkRequestSynced")
}
