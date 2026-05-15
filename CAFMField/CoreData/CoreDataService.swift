//
//import Foundation
//import CoreData
//
//// MARK: - Core Data Manager
///// Provides offline caching for technician work orders.
///// When the device is offline, work orders are stored locally and synced when connectivity returns.
//class CoreDataService {
//    static let shared = CoreDataService()
//
//    let container: NSPersistentContainer
//
//    private init() {
//        // Use programmatic model (no .xcdatamodeld file needed)
//        container = ProgrammaticCoreData.createContainer()
//    }
//
//    var context: NSManagedObjectContext { container.viewContext }
//
//    // MARK: - Cache Work Orders
//    func cacheWorkOrders(_ orders: [WorkOrder]) {
//        let ctx = context
//        // Clear old cache
//        let fetchRequest: NSFetchRequest<NSFetchRequestResult> = NSFetchRequest(entityName: "CachedWorkOrder")
//        let deleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)
//        try? ctx.execute(deleteRequest)
//
//        // Insert new data
//        for order in orders {
//            let cached = NSEntityDescription.insertNewObject(forEntityName: "CachedWorkOrder", into: ctx)
//            cached.setValue(order.id, forKey: "orderId")
//            cached.setValue(order.orderNumber, forKey: "orderNumber")
//            cached.setValue(order.assetName, forKey: "assetName")
//            cached.setValue(order.assetTag, forKey: "assetTag")
//            cached.setValue(order.description, forKey: "orderDescription")
//            cached.setValue(order.priority.rawValue, forKey: "priority")
//            cached.setValue(order.status.rawValue, forKey: "status")
//            cached.setValue(order.technicianName, forKey: "technicianName")
//            cached.setValue(order.assetLatitude, forKey: "assetLatitude")
//            cached.setValue(order.assetLongitude, forKey: "assetLongitude")
//            cached.setValue(order.checklistName, forKey: "checklistName")
//
//            // Encode task completions as JSON
//            if let data = try? JSONEncoder().encode(order.taskCompletions) {
//                cached.setValue(data, forKey: "taskCompletionsData")
//            }
//
//            cached.setValue(Date(), forKey: "cachedAt")
//        }
//
//        save()
//    }
//
//    // MARK: - Retrieve Cached Orders
//    func getCachedWorkOrders() -> [CachedOrderData] {
//        let request = NSFetchRequest<NSManagedObject>(entityName: "CachedWorkOrder")
//        request.sortDescriptors = [NSSortDescriptor(key: "cachedAt", ascending: false)]
//
//        guard let results = try? context.fetch(request) else { return [] }
//
//        return results.compactMap { obj in
//            guard let orderId = obj.value(forKey: "orderId") as? String,
//                  let orderNumber = obj.value(forKey: "orderNumber") as? String else { return nil }
//
//            var tasks: [TaskCompletion] = []
//            if let data = obj.value(forKey: "taskCompletionsData") as? Data {
//                tasks = (try? JSONDecoder().decode([TaskCompletion].self, from: data)) ?? []
//            }
//
//            return CachedOrderData(
//                orderId: orderId,
//                orderNumber: orderNumber,
//                assetName: obj.value(forKey: "assetName") as? String ?? "",
//                assetTag: obj.value(forKey: "assetTag") as? String ?? "",
//                description: obj.value(forKey: "orderDescription") as? String ?? "",
//                priority: obj.value(forKey: "priority") as? String ?? "NORMAL",
//                status: obj.value(forKey: "status") as? String ?? "ASSIGNED",
//                technicianName: obj.value(forKey: "technicianName") as? String ?? "",
//                assetLatitude: obj.value(forKey: "assetLatitude") as? Double ?? 0,
//                assetLongitude: obj.value(forKey: "assetLongitude") as? Double ?? 0,
//                checklistName: obj.value(forKey: "checklistName") as? String ?? "",
//                taskCompletions: tasks,
//                cachedAt: obj.value(forKey: "cachedAt") as? Date ?? Date()
//            )
//        }
//    }
//
//    // MARK: - Store Pending Task Update (offline)
//    func storePendingTaskUpdate(orderId: String, taskId: String, completed: Bool) {
//        let pending = NSEntityDescription.insertNewObject(forEntityName: "PendingUpdate", into: context)
//        pending.setValue(UUID().uuidString, forKey: "updateId")
//        pending.setValue(orderId, forKey: "orderId")
//        pending.setValue(taskId, forKey: "taskId")
//        pending.setValue(completed, forKey: "completed")
//        pending.setValue(Date(), forKey: "createdAt")
//        pending.setValue(false, forKey: "synced")
//        save()
//    }
//
//    // MARK: - Get Pending Updates
//    func getPendingUpdates() -> [(orderId: String, taskId: String, completed: Bool)] {
//        let request = NSFetchRequest<NSManagedObject>(entityName: "PendingUpdate")
//        request.predicate = NSPredicate(format: "synced == NO")
//        request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: true)]
//
//        guard let results = try? context.fetch(request) else { return [] }
//        return results.compactMap { obj in
//            guard let orderId = obj.value(forKey: "orderId") as? String,
//                  let taskId = obj.value(forKey: "taskId") as? String else { return nil }
//            return (orderId, taskId, obj.value(forKey: "completed") as? Bool ?? false)
//        }
//    }
//
//    // MARK: - Mark Updates as Synced
//    func markAllPendingSynced() {
//        let request = NSFetchRequest<NSManagedObject>(entityName: "PendingUpdate")
//        request.predicate = NSPredicate(format: "synced == NO")
//        guard let results = try? context.fetch(request) else { return }
//        for obj in results {
//            obj.setValue(true, forKey: "synced")
//        }
//        save()
//    }
//
//    // MARK: - Clear Cache
//    func clearAllCache() {
//        for entity in ["CachedWorkOrder", "PendingUpdate"] {
//            let fetch = NSFetchRequest<NSFetchRequestResult>(entityName: entity)
//            let delete = NSBatchDeleteRequest(fetchRequest: fetch)
//            try? context.execute(delete)
//        }
//        save()
//    }
//
//    private func save() {
//        guard context.hasChanges else { return }
//        do {
//            try context.save()
//        } catch {
//            print("Core Data save error: \(error.localizedDescription)")
//        }
//    }
//}
//
//// MARK: - Cached Data Struct
//struct CachedOrderData: Identifiable {
//    var id: String { orderId }
//    let orderId: String
//    let orderNumber: String
//    let assetName: String
//    let assetTag: String
//    let description: String
//    let priority: String
//    let status: String
//    let technicianName: String
//    let assetLatitude: Double
//    let assetLongitude: Double
//    let checklistName: String
//    let taskCompletions: [TaskCompletion]
//    let cachedAt: Date
//}


// CoreDataService.swift
// CAFMField
//
// Manages three offline stores:
//   • CachedWorkOrder     — technician work-order read cache
//   • PendingUpdate       — technician task-completion offline queue
//   • PendingWorkRequest  — tenant work-request offline queue (NEW)

import Foundation
import CoreData

// MARK: - Cached work order data (unchanged)

struct CachedOrderData: Identifiable {
    var id: String { orderId }
    let orderId: String
    let orderNumber: String
    let assetName: String
    let assetTag: String
    let description: String
    let priority: String
    let status: String
    let technicianName: String
    let assetLatitude: Double
    let assetLongitude: Double
    let checklistName: String
    let taskCompletions: [TaskCompletion]
    let cachedAt: Date
}

// MARK: - Pending work request data (NEW)

struct PendingWorkRequestData: Identifiable {
    var id: String { localId }
    let localId: String
    let tenantId: String
    let tenantName: String
    let assetId: String
    let assetName: String
    let assetTag: String
    let contractId: String
    let companyId: String
    let description: String
    let priority: String           // "NORMAL" | "URGENT" | "EMERGENCY"
    let imageDataList: [Data]      // Raw JPEG data for each photo
    let createdAt: Date
}

// MARK: - CoreDataService

class CoreDataService {
    static let shared = CoreDataService()
    let container: NSPersistentContainer

    private init() {
        container = ProgrammaticCoreData.createContainer()
    }

    var context: NSManagedObjectContext { container.viewContext }

    // ══════════════════════════════════════════════════════════════════
    // MARK: Work-order cache (existing — unchanged)
    // ══════════════════════════════════════════════════════════════════

    func cacheWorkOrders(_ orders: [WorkOrder]) {
        let ctx = context
        let fetchRequest: NSFetchRequest<NSFetchRequestResult> =
            NSFetchRequest(entityName: "CachedWorkOrder")
        let deleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)
        try? ctx.execute(deleteRequest)

        for order in orders {
            let cached = NSEntityDescription
                .insertNewObject(forEntityName: "CachedWorkOrder", into: ctx)
            cached.setValue(order.id,            forKey: "orderId")
            cached.setValue(order.orderNumber,   forKey: "orderNumber")
            cached.setValue(order.assetName,     forKey: "assetName")
            cached.setValue(order.assetTag,      forKey: "assetTag")
            cached.setValue(order.description,   forKey: "orderDescription")
            cached.setValue(order.priority.rawValue, forKey: "priority")
            cached.setValue(order.status.rawValue,   forKey: "status")
            cached.setValue(order.technicianName,    forKey: "technicianName")
            cached.setValue(order.assetLatitude,     forKey: "assetLatitude")
            cached.setValue(order.assetLongitude,    forKey: "assetLongitude")
            cached.setValue(order.checklistName,     forKey: "checklistName")
            if let data = try? JSONEncoder().encode(order.taskCompletions) {
                cached.setValue(data, forKey: "taskCompletionsData")
            }
            cached.setValue(Date(), forKey: "cachedAt")
        }
        save()
    }

    func getCachedWorkOrders() -> [CachedOrderData] {
        let request = NSFetchRequest<NSManagedObject>(entityName: "CachedWorkOrder")
        request.sortDescriptors = [NSSortDescriptor(key: "cachedAt", ascending: false)]
        guard let results = try? context.fetch(request) else { return [] }
        return results.compactMap { obj in
            guard
                let orderId = obj.value(forKey: "orderId") as? String,
                let orderNumber = obj.value(forKey: "orderNumber") as? String
            else { return nil }
            var tasks: [TaskCompletion] = []
            if let data = obj.value(forKey: "taskCompletionsData") as? Data {
                tasks = (try? JSONDecoder().decode([TaskCompletion].self, from: data)) ?? []
            }
            return CachedOrderData(
                orderId: orderId,
                orderNumber: orderNumber,
                assetName:     obj.value(forKey: "assetName")    as? String ?? "",
                assetTag:      obj.value(forKey: "assetTag")     as? String ?? "",
                description:   obj.value(forKey: "orderDescription") as? String ?? "",
                priority:      obj.value(forKey: "priority")     as? String ?? "NORMAL",
                status:        obj.value(forKey: "status")       as? String ?? "ASSIGNED",
                technicianName: obj.value(forKey: "technicianName") as? String ?? "",
                assetLatitude:  obj.value(forKey: "assetLatitude")  as? Double ?? 0,
                assetLongitude: obj.value(forKey: "assetLongitude") as? Double ?? 0,
                checklistName:  obj.value(forKey: "checklistName")  as? String ?? "",
                taskCompletions: tasks,
                cachedAt: obj.value(forKey: "cachedAt") as? Date ?? Date()
            )
        }
    }

    // ══════════════════════════════════════════════════════════════════
    // MARK: Pending task-completion updates (existing — unchanged)
    // ══════════════════════════════════════════════════════════════════

    func storePendingTaskUpdate(orderId: String, taskId: String, completed: Bool) {
        let pending = NSEntityDescription
            .insertNewObject(forEntityName: "PendingUpdate", into: context)
        pending.setValue(UUID().uuidString, forKey: "updateId")
        pending.setValue(orderId,    forKey: "orderId")
        pending.setValue(taskId,     forKey: "taskId")
        pending.setValue(completed,  forKey: "completed")
        pending.setValue(Date(),     forKey: "createdAt")
        pending.setValue(false,      forKey: "synced")
        save()
    }

    func getPendingUpdates() -> [(orderId: String, taskId: String, completed: Bool)] {
        let request = NSFetchRequest<NSManagedObject>(entityName: "PendingUpdate")
        request.predicate = NSPredicate(format: "synced == NO")
        request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: true)]
        guard let results = try? context.fetch(request) else { return [] }
        return results.compactMap { obj in
            guard
                let orderId = obj.value(forKey: "orderId") as? String,
                let taskId  = obj.value(forKey: "taskId")  as? String
            else { return nil }
            return (orderId, taskId, obj.value(forKey: "completed") as? Bool ?? false)
        }
    }

    func markAllPendingSynced() {
        let request = NSFetchRequest<NSManagedObject>(entityName: "PendingUpdate")
        request.predicate = NSPredicate(format: "synced == NO")
        guard let results = try? context.fetch(request) else { return }
        for obj in results { obj.setValue(true, forKey: "synced") }
        save()
    }

    // Stub for NetworkMonitor backward-compat
    func getPendingApprovals() -> [(requestId: String, approved: Bool, comment: String?)] { [] }
    func markAllApprovalsSynced() {}

    // ══════════════════════════════════════════════════════════════════
    // MARK: Pending work requests — TENANT OFFLINE QUEUE (NEW)
    // ══════════════════════════════════════════════════════════════════

    /// Save a work request locally when the device has no internet.
    /// `imageDataList` contains raw JPEG Data for each photo the tenant chose.
    func storePendingWorkRequest(
        localId:       String,
        tenantId:      String,
        tenantName:    String,
        assetId:       String,
        assetName:     String,
        assetTag:      String,
        contractId:    String,
        companyId:     String,
        description:   String,
        priority:      String,
        imageDataList: [Data]
    ) {
        let obj = NSEntityDescription
            .insertNewObject(forEntityName: "PendingWorkRequest", into: context)
        obj.setValue(localId,     forKey: "localId")
        obj.setValue(tenantId,    forKey: "tenantId")
        obj.setValue(tenantName,  forKey: "tenantName")
        obj.setValue(assetId,     forKey: "assetId")
        obj.setValue(assetName,   forKey: "assetName")
        obj.setValue(assetTag,    forKey: "assetTag")
        obj.setValue(contractId,  forKey: "contractId")
        obj.setValue(companyId,   forKey: "companyId")
        obj.setValue(description, forKey: "descriptionText")
        obj.setValue(priority,    forKey: "priority")
        obj.setValue(Date(),      forKey: "createdAt")
        obj.setValue(false,       forKey: "synced")

        // Encode image data array as JSON (array of base-64 strings)
        let base64List = imageDataList.map { $0.base64EncodedString() }
        if let encoded = try? JSONEncoder().encode(base64List) {
            obj.setValue(encoded, forKey: "imagesJsonData")
        }
        save()
        print("✅ Offline: saved pending work request \(localId)")
    }

    /// Return all unsynced pending work requests (oldest first for processing order).
    func getPendingWorkRequests() -> [PendingWorkRequestData] {
        let request = NSFetchRequest<NSManagedObject>(entityName: "PendingWorkRequest")
        request.predicate = NSPredicate(format: "synced == NO")
        request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: true)]
        guard let results = try? context.fetch(request) else { return [] }

        return results.compactMap { obj in
            guard
                let localId   = obj.value(forKey: "localId")   as? String,
                let tenantId  = obj.value(forKey: "tenantId")  as? String
            else { return nil }

            // Decode images back from base-64 JSON
            var imageDataList: [Data] = []
            if let raw = obj.value(forKey: "imagesJsonData") as? Data,
               let base64List = try? JSONDecoder().decode([String].self, from: raw) {
                imageDataList = base64List.compactMap { Data(base64Encoded: $0) }
            }

            return PendingWorkRequestData(
                localId:      localId,
                tenantId:     tenantId,
                tenantName:   obj.value(forKey: "tenantName")     as? String ?? "",
                assetId:      obj.value(forKey: "assetId")        as? String ?? "",
                assetName:    obj.value(forKey: "assetName")      as? String ?? "",
                assetTag:     obj.value(forKey: "assetTag")       as? String ?? "",
                contractId:   obj.value(forKey: "contractId")     as? String ?? "",
                companyId:    obj.value(forKey: "companyId")      as? String ?? "",
                description:  obj.value(forKey: "descriptionText") as? String ?? "",
                priority:     obj.value(forKey: "priority")       as? String ?? "NORMAL",
                imageDataList: imageDataList,
                createdAt:    obj.value(forKey: "createdAt")      as? Date ?? Date()
            )
        }
    }

    /// Mark a single pending request as synced (called after successful Firebase write).
    func markWorkRequestSynced(localId: String) {
        let request = NSFetchRequest<NSManagedObject>(entityName: "PendingWorkRequest")
        request.predicate = NSPredicate(format: "localId == %@", localId)
        guard let obj = (try? context.fetch(request))?.first else { return }
        obj.setValue(true, forKey: "synced")
        save()
        print("✅ Synced & marked: \(localId)")
    }

    /// How many work requests are still waiting to sync.
    func pendingWorkRequestCount() -> Int {
        let request = NSFetchRequest<NSManagedObject>(entityName: "PendingWorkRequest")
        request.predicate = NSPredicate(format: "synced == NO")
        return (try? context.count(for: request)) ?? 0
    }

    // ══════════════════════════════════════════════════════════════════
    // MARK: Cache clearing
    // ══════════════════════════════════════════════════════════════════

    func clearAllCache() {
        for entity in ["CachedWorkOrder", "PendingUpdate"] {
            let fetch = NSFetchRequest<NSFetchRequestResult>(entityName: entity)
            let delete = NSBatchDeleteRequest(fetchRequest: fetch)
            try? context.execute(delete)
        }
        save()
    }

    // ══════════════════════════════════════════════════════════════════
    // MARK: Private
    // ══════════════════════════════════════════════════════════════════

    private func save() {
        guard context.hasChanges else { return }
        do {
            try context.save()
        } catch {
            print("❌ Core Data save error: \(error.localizedDescription)")
        }
    }
}
