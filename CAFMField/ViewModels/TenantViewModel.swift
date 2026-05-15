//
//
//import SwiftUI
//import FirebaseCore
//import FirebaseFirestore
//import FirebaseAuth
//import UIKit
//import Combine
//
//@MainActor
//class TenantViewModel: ObservableObject {
//
//    // MARK: - Published State
//    @Published var workRequests: [WorkRequest] = []
//    @Published var workOrders: [WorkOrder] = []
//    @Published var notifications: [AppNotification] = []
//    @Published var scannedAsset: Asset?
//
//    @Published var totalRequests = 0
//    @Published var approvedCount = 0
//    @Published var completedOrderCount = 0
//
//    @Published var isLoading = false
//    @Published var errorMessage: String?
//    @Published var showError = false
//    @Published var successMessage: String?
//    @Published var showSuccess = false
//
//    // MARK: - Privates
//    private let fs = FirestoreService.shared
//    private var notificationListener: Any?
//    private var notificationsStarted = false          // guard against duplicate listeners
//
//    private var uid: String { Auth.auth().currentUser?.uid ?? "" }
//
//    // MARK: - Dashboard
//    /// Loads work requests, then fetches associated work orders.
//    /// Stats are derived locally — no extra Firestore round-trips.
//    func loadDashboard() async {
//        await loadWorkRequests()
//
//        // Derive counts locally (fast, no network)
//        totalRequests  = workRequests.count
//        approvedCount  = workRequests.filter { $0.status == .APPROVED }.count
//
//        let requestIds = workRequests.compactMap { $0.id }
//        guard !requestIds.isEmpty else {
//            workOrders         = []
//            completedOrderCount = 0
//            return
//        }
//
//        do {
//            workOrders          = try await fs.fetchTenantWorkOrders(requestIds: requestIds)
//            completedOrderCount = workOrders.filter { $0.status == .COMPLETED }.count
//        } catch {
//            setError(error)
//        }
//    }
//
//    // MARK: - Work Requests
//    func loadWorkRequests() async {
//        do {
//            workRequests = try await fs.fetchTenantRequests(tenantId: uid)
//        } catch {
//            setError(error)
//        }
//    }
//
//    // MARK: - Notifications
//    /// Starts the real-time listener. Safe to call multiple times — only starts once.
//    func loadNotifications() {
//        guard !notificationsStarted else { return }
//        notificationsStarted = true
//        notificationListener = fs.listenToNotifications(userId: uid) { [weak self] notifs in
//            DispatchQueue.main.async {
//                self?.notifications = notifs
//            }
//        }
//    }
//
//    func markNotificationRead(_ notif: AppNotification) async {
//        guard let id = notif.id else { return }
//        try? await fs.markNotificationRead(id: id)
//    }
//
//    func markAllNotificationsRead() async {
//        await withTaskGroup(of: Void.self) { group in
//            for notif in notifications where !notif.isRead {
//                if let id = notif.id {
//                    group.addTask { [weak self] in
//                        guard let self else { return }
//                        try? await self.fs.markNotificationRead(id: id)
//                    }
//                }
//            }
//        }
//    }
//
//    func deleteNotification(_ notif: AppNotification) async {
//        guard let id = notif.id else { return }
//        try? await fs.deleteNotification(id: id)
//        notifications.removeAll { $0.id == id }
//    }
//
//    func clearAllNotifications() async {
//        let ids = notifications.compactMap { $0.id }
//        await withTaskGroup(of: Void.self) { group in
//            for id in ids {
//                group.addTask { [weak self] in
//                    guard let self else { return }
//                    try? await self.fs.deleteNotification(id: id)
//                }
//            }
//        }
//        notifications.removeAll()
//    }
//
//    // MARK: - QR Scan
//    func lookupAsset(byId assetId: String) async {
//        isLoading = true
//        do {
//            scannedAsset = try await fs.getAsset(id: assetId)
//            if scannedAsset == nil {
//                setErrorMsg("Asset not found. Please check the ID and try again.")
//            }
//        } catch {
//            setError(error)
//        }
//        isLoading = false
//    }
//
//    func lookupAssetFromQRImage(_ image: UIImage) async {
//        if let decoded = QRCodeService.shared.detectQRCode(in: image) {
//            await lookupAsset(byId: decoded)
//        } else {
//            setErrorMsg("Could not read QR code from image.")
//        }
//    }
//
//    // MARK: - Submit Work Request (Optimised)
//    /// Optimisations vs the original:
//    ///   1. User profile + counter fetched *concurrently* via `async let`.
//    ///   2. Multiple images uploaded *concurrently* via `withThrowingTaskGroup`.
//    ///   3. Stats updated locally after the request is persisted — no second
//    ///      `loadDashboard()` call that would issue extra Firestore queries.
////    func submitWorkRequest(
////        asset: Asset?,
////        description: String,
////        priority: RequestPriority,
////        images: [UIImage]
////    ) async {
////        isLoading = true
////        do {
////            // ── 1. Fetch user profile and counter in parallel ──────────────
////            async let userFetch = fs.getUser(uid: uid)
////            async let numFetch  = fs.getNextNumber(for: "workRequests")
////            let (user, num) = try await (userFetch, numFetch)
////
////            let reqNum = String(format: "WR-%03d", num)
////
////            // ── 2. Upload images concurrently ──────────────────────────────
////            var imageUrls: [String] = []
////            let imagesToUpload = Array(images.prefix(2))
////            if !imagesToUpload.isEmpty {
////                imageUrls = try await withThrowingTaskGroup(of: String.self) { group in
////                    for img in imagesToUpload {
////                        group.addTask {
////                            try await CloudinaryService.shared.uploadImage(
////                                img,
////                                folder: "work-requests/\(reqNum)"
////                            )
////                        }
////                    }
////                    var urls: [String] = []
////                    for try await url in group { urls.append(url) }
////                    return urls
////                }
////            }
////
////            // ── 3. Build and persist the request ──────────────────────────
////            let request = WorkRequest(
////                requestNumber: reqNum,
////                tenantId: uid,
////                tenantName: user?.fullName ?? "",
////                assetId: asset?.id,
////                assetName: asset?.name,
////                assetTag: asset?.assetTag,
////                contractId: asset?.contractId ?? user?.contractId ?? "",
////                companyId: asset?.companyId  ?? user?.companyId  ?? "",
////                description: description,
////                priority: priority,
////                status: .PENDING,
////                imageUrls: imageUrls
////            )
////            _ = try await fs.createWorkRequest(request)
////
////            // ── 4. Update local state without a full reload ────────────────
////            scannedAsset = nil
////            await loadWorkRequests()
////            totalRequests = workRequests.count
////            approvedCount = workRequests.filter { $0.status == .APPROVED }.count
////
////            setSuccess("Request \(reqNum) submitted!")
////
////        } catch {
////            setError(error)
////        }
////        isLoading = false
////    }
//    
//    // MARK: - Submit Work Request (FIXED - handles upload failures gracefully)
//    /// Submits a new work request. Image uploads are optional — if any fail,
//    /// the request is still created without those images.
//    func submitWorkRequest(
//        asset: Asset?,
//        description: String,
//        priority: RequestPriority,
//        images: [UIImage]
//    ) async {
//        isLoading = true
//        defer { isLoading = false }
//        
//        do {
//            // ── 1. Fetch user profile and counter in parallel ──────────────
//            async let userFetch = fs.getUser(uid: uid)
//            async let numFetch  = fs.getNextNumber(for: "workRequests")
//            let (user, num) = try await (userFetch, numFetch)
//            
//            let reqNum = String(format: "WR-%04d", num)
//            
//            // ── 2. Upload images concurrently with INDIVIDUAL error handling ──
//            var imageUrls: [String] = []
//            let imagesToUpload = Array(images.prefix(2))
//            
//            if !imagesToUpload.isEmpty {
//                // Use TaskGroup that DOES NOT throw - captures successes only
//                await withTaskGroup(of: String?.self) { group in
//                    for img in imagesToUpload {
//                        group.addTask {
//                            do {
//                                return try await CloudinaryService.shared.uploadImage(
//                                    img,
//                                    folder: "work-requests/\(reqNum)"
//                                )
//                            } catch {
//                                print("❌ Failed to upload image: \(error.localizedDescription)")
//                                return nil
//                            }
//                        }
//                    }
//                    
//                    for await url in group {
//                        if let url = url {
//                            imageUrls.append(url)
//                        }
//                    }
//                }
//                print("✅ Successfully uploaded \(imageUrls.count) of \(imagesToUpload.count) images")
//            }
//            
//            // ── 3. Build and persist the request (ALWAYS happens) ──────────
//            let request = WorkRequest(
//                requestNumber: reqNum,
//                tenantId: uid,
//                tenantName: user?.fullName ?? "Tenant",
//                assetId: asset?.id,
//                assetName: asset?.name,
//                assetTag: asset?.assetTag,
//                contractId: asset?.contractId ?? user?.contractId ?? "",
//                companyId: asset?.companyId  ?? user?.companyId  ?? "",
//                description: description,
//                priority: priority,
//                status: .PENDING,
//                imageUrls: imageUrls  // May be empty if all uploads failed
//            )
//            
//            let docId = try await fs.createWorkRequest(request)
//            print("✅ Work request created with ID: \(docId), images: \(imageUrls.count)")
//            
//            // ── 4. Update local state ───────────────────────────────────────
//            scannedAsset = nil
//            await loadWorkRequests()
//            totalRequests = workRequests.count
//            approvedCount = workRequests.filter { $0.status == .APPROVED }.count
//            
//            let imageCountMessage = imageUrls.count == 0 && imagesToUpload.count > 0
//                ? " (No photos uploaded due to connection issues)"
//                : ""
//            
//            setSuccess("Request \(reqNum) submitted!\(imageCountMessage)")
//            
//        } catch {
//            print("❌ Work request error: \(error)")
//            setError(error)
//        }
//    }
//    // MARK: - Work Order Lookup
//    func workOrder(for request: WorkRequest) -> WorkOrder? {
//        workOrders.first { $0.workRequestId == request.id }
//    }
//
//    // MARK: - Private Helpers
//    private func setError(_ error: Error) {
//        errorMessage = error.localizedDescription
//        showError    = true
//        print("❌ Tenant error: \(error.localizedDescription)")
//    }
//
//    private func setErrorMsg(_ msg: String) {
//        errorMessage = msg
//        showError    = true
//    }
//
//    private func setSuccess(_ msg: String) {
//        successMessage = msg
//        showSuccess    = true
//        print("✅ \(msg)")
//    }
//
//    deinit {
//        // Firebase listeners are reference-counted; dropping the handle removes it.
//        notificationListener = nil
//    }
//}

// TenantViewModel.swift
// CAFMField
//
// All tenant business logic.
// submitWorkRequest now checks NetworkMonitor.shared.effectivelyConnected:
//   • Online  → existing Cloudinary + Firestore flow
//   • Offline → saves to Core Data; syncs automatically when internet returns

import SwiftUI
import FirebaseCore
import FirebaseFirestore
import FirebaseAuth
import UIKit
import Combine

@MainActor
class TenantViewModel: ObservableObject {

    // ── Published state ──────────────────────────────────────────────
    @Published var workRequests: [WorkRequest] = []
    @Published var workOrders:   [WorkOrder]   = []
    @Published var notifications: [AppNotification] = []
    @Published var scannedAsset: Asset?

    @Published var totalRequests     = 0
    @Published var approvedCount     = 0
    @Published var completedOrderCount = 0

    @Published var isLoading   = false
    @Published var errorMessage: String?
    @Published var showError   = false
    @Published var successMessage: String?
    @Published var showSuccess = false

    /// Count of requests saved locally but not yet uploaded.
    @Published var pendingOfflineCount: Int = 0

    // ── Private ──────────────────────────────────────────────────────
    private let fs = FirestoreService.shared
    private var notificationListener: Any?
    private var notificationsStarted = false
    private var syncObserver: AnyCancellable?

    private var uid: String { Auth.auth().currentUser?.uid ?? "" }

    init() {
        // Refresh pendingOfflineCount and listen for sync completions.
        refreshPendingCount()
        syncObserver = NotificationCenter.default
            .publisher(for: .offlineWorkRequestSynced)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.refreshPendingCount()
                Task { await self?.loadWorkRequests() }
            }
    }

    // ── Dashboard ────────────────────────────────────────────────────

    func loadDashboard() async {
        await loadWorkRequests()
        totalRequests  = workRequests.count
        approvedCount  = workRequests.filter { $0.status == .APPROVED }.count
        let requestIds = workRequests.compactMap { $0.id }
        guard !requestIds.isEmpty else {
            workOrders = []; completedOrderCount = 0; return
        }
        do {
            workOrders = try await fs.fetchTenantWorkOrders(requestIds: requestIds)
            completedOrderCount = workOrders.filter { $0.status == .COMPLETED }.count
        } catch { setError(error) }
    }

    // ── Work Requests ────────────────────────────────────────────────

    func loadWorkRequests() async {
        do {
            workRequests = try await fs.fetchTenantRequests(tenantId: uid)
        } catch { setError(error) }
    }

    // ── Notifications ────────────────────────────────────────────────

    func loadNotifications() {
        guard !notificationsStarted else { return }
        notificationsStarted = true
        notificationListener = fs.listenToNotifications(userId: uid) { [weak self] notifs in
            DispatchQueue.main.async { self?.notifications = notifs }
        }
    }

    func markNotificationRead(_ notif: AppNotification) async {
        guard let id = notif.id else { return }
        try? await fs.markNotificationRead(id: id)
    }

    func markAllNotificationsRead() async {
        await withTaskGroup(of: Void.self) { group in
            for notif in notifications where !notif.isRead {
                if let id = notif.id {
                    group.addTask { [weak self] in
                        try? await self?.fs.markNotificationRead(id: id)
                    }
                }
            }
        }
    }

    func deleteNotification(_ notif: AppNotification) async {
        guard let id = notif.id else { return }
        try? await fs.deleteNotification(id: id)
        notifications.removeAll { $0.id == id }
    }

    func clearAllNotifications() async {
        let ids = notifications.compactMap { $0.id }
        await withTaskGroup(of: Void.self) { group in
            for id in ids {
                group.addTask { [weak self] in
                    try? await self?.fs.deleteNotification(id: id)
                }
            }
        }
        notifications.removeAll()
    }

    // ── QR Scan ──────────────────────────────────────────────────────

    func lookupAsset(byId assetId: String) async {
        isLoading = true
        do {
            scannedAsset = try await fs.getAsset(id: assetId)
            if scannedAsset == nil {
                setErrorMsg("Asset not found. Please check the QR code and try again.")
            }
        } catch {
            // When offline, we still let the user proceed with nil asset.
            // The form and offline save handle asset == nil gracefully.
            if !NetworkMonitor.shared.effectivelyConnected {
                setErrorMsg("You are offline. QR recognised but asset details unavailable — your request will still be saved and submitted when you reconnect.")
            } else {
                setError(error)
            }
        }
        isLoading = false
    }

    func lookupAssetFromQRImage(_ image: UIImage) async {
        if let decoded = QRCodeService.shared.detectQRCode(in: image) {
            await lookupAsset(byId: decoded)
        } else {
            setErrorMsg("Could not read QR code from image.")
        }
    }

    // ══════════════════════════════════════════════════════════════════
    // MARK: Submit Work Request — Offline-aware (UPDATED)
    // ══════════════════════════════════════════════════════════════════

    func submitWorkRequest(
        asset:       Asset?,
        description: String,
        priority:    RequestPriority,
        images:      [UIImage]
    ) async {
        isLoading = true
        defer { isLoading = false }

        let trimmed = description.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            setErrorMsg("Please describe the issue before submitting.")
            return
        }

        // ── Offline path ──────────────────────────────────────────────
        if !NetworkMonitor.shared.effectivelyConnected {
            await saveWorkRequestOffline(
                asset:       asset,
                description: trimmed,
                priority:    priority,
                images:      images
            )
            return
        }

        // ── Online path (existing logic) ──────────────────────────────
        do {
            async let userFetch = fs.getUser(uid: uid)
            async let numFetch  = fs.getNextNumber(for: "workRequests")
            let (user, num)     = try await (userFetch, numFetch)
            let reqNum          = String(format: "WR-%04d", num)

            var imageUrls: [String] = []
            await withTaskGroup(of: String?.self) { group in
                for img in images.prefix(2) {
                    group.addTask {
                        return try? await CloudinaryService.shared
                            .uploadImage(img, folder: "work-requests/\(reqNum)")
                    }
                }
                for await url in group { if let url { imageUrls.append(url) } }
            }

            let request = WorkRequest(
                requestNumber: reqNum,
                tenantId:      uid,
                tenantName:    user?.fullName ?? "Tenant",
                assetId:       asset?.id,
                assetName:     asset?.name,
                assetTag:      asset?.assetTag,
                contractId:    asset?.contractId ?? user?.contractId ?? "",
                companyId:     asset?.companyId  ?? user?.companyId  ?? "",
                description:   trimmed,
                priority:      priority,
                status:        .PENDING,
                imageUrls:     imageUrls
            )

            _ = try await fs.createWorkRequest(request)
            scannedAsset = nil
            await loadWorkRequests()
            totalRequests  = workRequests.count
            approvedCount  = workRequests.filter { $0.status == .APPROVED }.count
            setSuccess("Request \(reqNum) submitted!")

        } catch {
            // Network failed mid-flight — fall back to offline save.
            print("⚠️ Online submit failed, falling back to offline save: \(error)")
            await saveWorkRequestOffline(
                asset:       asset,
                description: trimmed,
                priority:    priority,
                images:      images
            )
        }
    }

    // ══════════════════════════════════════════════════════════════════
    // MARK: Save to Core Data when offline (NEW)
    // ══════════════════════════════════════════════════════════════════

    private func saveWorkRequestOffline(
        asset:       Asset?,
        description: String,
        priority:    RequestPriority,
        images:      [UIImage]
    ) async {
        // Get whatever user data we have cached / from Auth profile.
        let profile = try? await fs.getUser(uid: uid)
        let tenantName  = profile?.fullName ?? ""
        let contractId  = asset?.contractId ?? profile?.contractId ?? ""
        let companyId   = asset?.companyId  ?? profile?.companyId  ?? ""

        // Encode images as JPEG Data (max 2 photos, 70% quality).
        let imageDataList: [Data] = images.prefix(2).compactMap {
            $0.jpegData(compressionQuality: 0.7)
        }

        let localId = UUID().uuidString

        CoreDataService.shared.storePendingWorkRequest(
            localId:       localId,
            tenantId:      uid,
            tenantName:    tenantName,
            assetId:       asset?.id      ?? "",
            assetName:     asset?.name    ?? "",
            assetTag:      asset?.assetTag ?? "",
            contractId:    contractId,
            companyId:     companyId,
            description:   description,
            priority:      priority.rawValue,
            imageDataList: imageDataList
        )

        refreshPendingCount()
        scannedAsset = nil

        let imageNote = imageDataList.isEmpty ? "" : " (\(imageDataList.count) photo(s) saved)"
        setSuccess("Saved offline\(imageNote) — will upload automatically when you reconnect.")
    }

    // ── Helpers ───────────────────────────────────────────────────────

    /// Re-read the Core Data count so the UI badge stays accurate.
    func refreshPendingCount() {
        pendingOfflineCount = CoreDataService.shared.pendingWorkRequestCount()
    }

    /// Manually trigger a sync attempt (e.g. from pull-to-refresh).
    func syncOfflineRequests() async {
        await NetworkMonitor.shared.syncPendingWorkRequests()
        refreshPendingCount()
        await loadWorkRequests()
    }

    func workOrder(for request: WorkRequest) -> WorkOrder? {
        workOrders.first { $0.workRequestId == request.id }
    }

    private func setError(_ error: Error) {
        errorMessage = error.localizedDescription; showError = true
    }
    private func setErrorMsg(_ msg: String) {
        errorMessage = msg; showError = true
    }
    private func setSuccess(_ msg: String) {
        successMessage = msg; showSuccess = true
    }

    deinit { notificationListener = nil }
}
