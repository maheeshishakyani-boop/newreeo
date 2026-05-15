//
//import Foundation
//import CoreData
//
//// MARK: - Programmatic Core Data Model
///// Since .xcdatamodeld files must be created in Xcode GUI,
///// this class creates the Core Data model programmatically.
///// Use this INSTEAD of the .xcdatamodeld file approach.
/////
///// INSTRUCTIONS:
///// In Xcode, you have TWO options:
/////
///// OPTION A (Recommended - GUI):
/////   1. File → New → File → Core Data → Data Model
/////   2. Name it "CAFMField"
/////   3. Add entity "CachedWorkOrder" with attributes:
/////      - orderId: String
/////      - orderNumber: String
/////      - assetName: String
/////      - assetTag: String
/////      - orderDescription: String
/////      - priority: String
/////      - status: String
/////      - technicianName: String
/////      - assetLatitude: Double
/////      - assetLongitude: Double
/////      - checklistName: String
/////      - taskCompletionsData: Binary Data
/////      - cachedAt: Date
/////   4. Add entity "PendingUpdate" with attributes:
/////      - updateId: String
/////      - orderId: String
/////      - taskId: String
/////      - completed: Boolean
/////      - createdAt: Date
/////      - synced: Boolean
/////
///// OPTION B (Programmatic - use this file):
/////   Replace the CoreDataService init with ProgrammaticCoreData.createContainer()
/////
//
//class ProgrammaticCoreData {
//
//    static func createContainer() -> NSPersistentContainer {
//            let model = createModel()
//            let container = NSPersistentContainer(name: "CAFMFieldV2", managedObjectModel: model)
//     
//            container.loadPersistentStores { _, error in
//                if let error {
//                    print("Core Data V2 load error: \(error)")
//                }
//            }
//            container.viewContext.automaticallyMergesChangesFromParent = true
//            container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
//            return container
//        }
//     
//        private static func createModel() -> NSManagedObjectModel {
//            let model = NSManagedObjectModel()
//     
//            // MARK: CachedWorkOrder Entity (existing)
//            let cachedOrder = NSEntityDescription()
//            cachedOrder.name = "CachedWorkOrder"
//            cachedOrder.managedObjectClassName = NSStringFromClass(NSManagedObject.self)
//            cachedOrder.properties = [
//                makeAttribute("orderId", .stringAttributeType),
//                makeAttribute("orderNumber", .stringAttributeType),
//                makeAttribute("assetName", .stringAttributeType),
//                makeAttribute("assetTag", .stringAttributeType),
//                makeAttribute("orderDescription", .stringAttributeType),
//                makeAttribute("priority", .stringAttributeType),
//                makeAttribute("status", .stringAttributeType),
//                makeAttribute("technicianName", .stringAttributeType),
//                makeAttribute("assetLatitude", .doubleAttributeType),
//                makeAttribute("assetLongitude", .doubleAttributeType),
//                makeAttribute("checklistName", .stringAttributeType),
//                makeAttribute("taskCompletionsData", .binaryDataAttributeType, optional: true),
//                makeAttribute("cachedAt", .dateAttributeType),
//            ]
//     
//            // MARK: PendingUpdate Entity (existing)
//            let pendingUpdate = NSEntityDescription()
//            pendingUpdate.name = "PendingUpdate"
//            pendingUpdate.managedObjectClassName = NSStringFromClass(NSManagedObject.self)
//            pendingUpdate.properties = [
//                makeAttribute("updateId", .stringAttributeType),
//                makeAttribute("orderId", .stringAttributeType),
//                makeAttribute("taskId", .stringAttributeType),
//                makeAttribute("completed", .booleanAttributeType),
//                makeAttribute("createdAt", .dateAttributeType),
//                makeAttribute("synced", .booleanAttributeType),
//            ]
//     
//            // MARK: CachedWorkRequest Entity (NEW)
//            let cachedRequest = NSEntityDescription()
//            cachedRequest.name = "CachedWorkRequest"
//            cachedRequest.managedObjectClassName = NSStringFromClass(NSManagedObject.self)
//            cachedRequest.properties = [
//                makeAttribute("requestId", .stringAttributeType),
//                makeAttribute("requestNumber", .stringAttributeType),
//                makeAttribute("tenantName", .stringAttributeType),
//                makeAttribute("assetName", .stringAttributeType, optional: true),
//                makeAttribute("requestDescription", .stringAttributeType),
//                makeAttribute("priority", .stringAttributeType),
//                makeAttribute("status", .stringAttributeType),
//                makeAttribute("contractId", .stringAttributeType),
//                makeAttribute("cachedAt", .dateAttributeType),
//            ]
//     
//            // MARK: CachedInventoryItem Entity (NEW)
//            let cachedInventory = NSEntityDescription()
//            cachedInventory.name = "CachedInventoryItem"
//            cachedInventory.managedObjectClassName = NSStringFromClass(NSManagedObject.self)
//            cachedInventory.properties = [
//                makeAttribute("itemId", .stringAttributeType),
//                makeAttribute("name", .stringAttributeType),
//                makeAttribute("sku", .stringAttributeType),
//                makeAttribute("quantity", .integer32AttributeType),
//                makeAttribute("unit", .stringAttributeType),
//                makeAttribute("minimumStock", .integer32AttributeType),
//                makeAttribute("category", .stringAttributeType),
//                makeAttribute("location", .stringAttributeType),
//                makeAttribute("cachedAt", .dateAttributeType),
//            ]
//     
//            // MARK: CachedNotification Entity (NEW)
//            let cachedNotif = NSEntityDescription()
//            cachedNotif.name = "CachedNotification"
//            cachedNotif.managedObjectClassName = NSStringFromClass(NSManagedObject.self)
//            cachedNotif.properties = [
//                makeAttribute("notifId", .stringAttributeType),
//                makeAttribute("title", .stringAttributeType),
//                makeAttribute("message", .stringAttributeType),
//                makeAttribute("type", .stringAttributeType),
//                makeAttribute("isRead", .booleanAttributeType),
//                makeAttribute("cachedAt", .dateAttributeType),
//            ]
//     
//            // MARK: PendingApproval Entity (NEW - for offline approve/reject)
//            let pendingApproval = NSEntityDescription()
//            pendingApproval.name = "PendingApproval"
//            pendingApproval.managedObjectClassName = NSStringFromClass(NSManagedObject.self)
//            pendingApproval.properties = [
//                makeAttribute("approvalId", .stringAttributeType),
//                makeAttribute("requestId", .stringAttributeType),
//                makeAttribute("approved", .booleanAttributeType),
//                makeAttribute("comment", .stringAttributeType, optional: true),
//                makeAttribute("createdAt", .dateAttributeType),
//                makeAttribute("synced", .booleanAttributeType),
//            ]
//     
//            model.entities = [
//                cachedOrder,
//                pendingUpdate,
//                cachedRequest,
//                cachedInventory,
//                cachedNotif,
//                pendingApproval,
//            ]
//            return model
//        }
//     
//        private static func makeAttribute(_ name: String, _ type: NSAttributeType, optional: Bool = false) -> NSAttributeDescription {
//            let attr = NSAttributeDescription()
//            attr.name = name
//            attr.attributeType = type
//            attr.isOptional = optional
//            return attr
//        }
//    }
//     
//    // MARK: - CoreData Extensions for Supervisor Offline
//     
//    extension CoreDataService {
//     
//        // MARK: Cache Work Requests
//        func cacheWorkRequests(_ requests: [WorkRequest]) {
//            let ctx = context
//            let fetchReq: NSFetchRequest<NSFetchRequestResult> = NSFetchRequest(entityName: "CachedWorkRequest")
//            let deleteReq = NSBatchDeleteRequest(fetchRequest: fetchReq)
//            try? ctx.execute(deleteReq)
//     
//            for req in requests {
//                let cached = NSEntityDescription.insertNewObject(forEntityName: "CachedWorkRequest", into: ctx)
//                cached.setValue(req.id, forKey: "requestId")
//                cached.setValue(req.requestNumber, forKey: "requestNumber")
//                cached.setValue(req.tenantName, forKey: "tenantName")
//                cached.setValue(req.assetName, forKey: "assetName")
//                cached.setValue(req.description, forKey: "requestDescription")
//                cached.setValue(req.priority.rawValue, forKey: "priority")
//                cached.setValue(req.status.rawValue, forKey: "status")
//                cached.setValue(req.contractId, forKey: "contractId")
//                cached.setValue(Date(), forKey: "cachedAt")
//            }
//            save()
//        }
//     
//        // MARK: Cache Inventory
//        func cacheInventoryItems(_ items: [InventoryItem]) {
//            let ctx = context
//            let fetchReq: NSFetchRequest<NSFetchRequestResult> = NSFetchRequest(entityName: "CachedInventoryItem")
//            let deleteReq = NSBatchDeleteRequest(fetchRequest: fetchReq)
//            try? ctx.execute(deleteReq)
//     
//            for item in items {
//                let cached = NSEntityDescription.insertNewObject(forEntityName: "CachedInventoryItem", into: ctx)
//                cached.setValue(item.id, forKey: "itemId")
//                cached.setValue(item.name, forKey: "name")
//                cached.setValue(item.sku, forKey: "sku")
//                cached.setValue(item.quantity, forKey: "quantity")
//                cached.setValue(item.unit, forKey: "unit")
//                cached.setValue(item.minimumStock, forKey: "minimumStock")
//                cached.setValue(item.category, forKey: "category")
//                cached.setValue(item.location, forKey: "location")
//                cached.setValue(Date(), forKey: "cachedAt")
//            }
//            save()
//        }
//     
//        // MARK: Store Pending Approval (offline)
//        func storePendingApproval(requestId: String, approved: Bool, comment: String?) {
//            let pending = NSEntityDescription.insertNewObject(forEntityName: "PendingApproval", into: context)
//            pending.setValue(UUID().uuidString, forKey: "approvalId")
//            pending.setValue(requestId, forKey: "requestId")
//            pending.setValue(approved, forKey: "approved")
//            pending.setValue(comment, forKey: "comment")
//            pending.setValue(Date(), forKey: "createdAt")
//            pending.setValue(false, forKey: "synced")
//            save()
//        }
//     
//        // MARK: Get Pending Approvals
//        func getPendingApprovals() -> [(requestId: String, approved: Bool, comment: String?)] {
//            let request = NSFetchRequest<NSManagedObject>(entityName: "PendingApproval")
//            request.predicate = NSPredicate(format: "synced == NO")
//            request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: true)]
//     
//            guard let results = try? context.fetch(request) else { return [] }
//            return results.compactMap { obj in
//                guard let reqId = obj.value(forKey: "requestId") as? String else { return nil }
//                return (
//                    reqId,
//                    obj.value(forKey: "approved") as? Bool ?? false,
//                    obj.value(forKey: "comment") as? String
//                )
//            }
//        }
//     
//        func markAllApprovalsSynced() {
//            let request = NSFetchRequest<NSManagedObject>(entityName: "PendingApproval")
//            request.predicate = NSPredicate(format: "synced == NO")
//            guard let results = try? context.fetch(request) else { return }
//            for obj in results {
//                obj.setValue(true, forKey: "synced")
//            }
//            save()
//        }
//     
//        private func save() {
//            guard context.hasChanges else { return }
//            do {
//                try context.save()
//            } catch {
//                print("Core Data save error: \(error.localizedDescription)")
//            }
//        }
//}


// ProgrammaticCoreData.swift
// CAFMField
//
// Builds the Core Data model entirely in code — no .xcdatamodeld file needed.
// Contains three entities:
//   1. CachedWorkOrder   — caches technician work orders for offline read
//   2. PendingUpdate     — stores checklist task completions made offline
//   3. PendingWorkRequest — NEW: stores tenant work requests made while offline

import CoreData

class ProgrammaticCoreData {

    static func createContainer() -> NSPersistentContainer {
        let model = NSManagedObjectModel()
        model.entities = [
            makeCachedWorkOrderEntity(),
            makePendingUpdateEntity(),
            makePendingWorkRequestEntity()   // ← NEW
        ]

        let container = NSPersistentContainer(name: "CAFMOfflineStore",
                                               managedObjectModel: model)

        // Allow lightweight migration so adding the new entity doesn't crash
        // an existing store that only has the old two entities.
        let storeURL = NSPersistentContainer
            .defaultDirectoryURL()
            .appendingPathComponent("CAFMOfflineStore.sqlite")

        let desc = NSPersistentStoreDescription(url: storeURL)
        desc.shouldMigrateStoreAutomatically = true
        desc.shouldInferMappingModelAutomatically = true
        container.persistentStoreDescriptions = [desc]

        container.loadPersistentStores { _, error in
            if let error = error {
                // Dev safety net: delete a corrupted / incompatible store and
                // let it recreate from scratch on next launch.
                print("⚠️ Core Data load error — wiping store: \(error)")
                try? FileManager.default.removeItem(at: storeURL)
                let shmURL = storeURL.appendingPathExtension("shm")
                let walURL = storeURL.appendingPathExtension("wal")
                try? FileManager.default.removeItem(at: shmURL)
                try? FileManager.default.removeItem(at: walURL)
            }
        }
        return container
    }

    // MARK: - Entity 1: CachedWorkOrder (unchanged)

    private static func makeCachedWorkOrderEntity() -> NSEntityDescription {
        let entity = NSEntityDescription()
        entity.name = "CachedWorkOrder"
        entity.managedObjectClassName = NSStringFromClass(NSManagedObject.self)

        entity.properties = buildAttributes([
            ("orderId",              .stringAttributeType,  nil),
            ("orderNumber",          .stringAttributeType,  nil),
            ("assetName",            .stringAttributeType,  ""),
            ("assetTag",             .stringAttributeType,  ""),
            ("orderDescription",     .stringAttributeType,  ""),
            ("priority",             .stringAttributeType,  "NORMAL"),
            ("status",               .stringAttributeType,  "ASSIGNED"),
            ("technicianName",       .stringAttributeType,  ""),
            ("assetLatitude",        .doubleAttributeType,  0.0),
            ("assetLongitude",       .doubleAttributeType,  0.0),
            ("checklistName",        .stringAttributeType,  ""),
            ("taskCompletionsData",  .binaryDataAttributeType, nil),
            ("cachedAt",             .dateAttributeType,    nil),
        ])
        return entity
    }

    // MARK: - Entity 2: PendingUpdate (unchanged)

    private static func makePendingUpdateEntity() -> NSEntityDescription {
        let entity = NSEntityDescription()
        entity.name = "PendingUpdate"
        entity.managedObjectClassName = NSStringFromClass(NSManagedObject.self)

        entity.properties = buildAttributes([
            ("updateId",   .stringAttributeType,  nil),
            ("orderId",    .stringAttributeType,  nil),
            ("taskId",     .stringAttributeType,  nil),
            ("completed",  .booleanAttributeType, false),
            ("createdAt",  .dateAttributeType,    nil),
            ("synced",     .booleanAttributeType, false),
        ])
        return entity
    }

    // MARK: - Entity 3: PendingWorkRequest (NEW)
    //
    // Stores a tenant work request that was created while the device was offline.
    // When internet returns, NetworkMonitor syncs these to Firestore.

    private static func makePendingWorkRequestEntity() -> NSEntityDescription {
        let entity = NSEntityDescription()
        entity.name = "PendingWorkRequest"
        entity.managedObjectClassName = NSStringFromClass(NSManagedObject.self)

        entity.properties = buildAttributes([
            // Unique local ID (UUID string)
            ("localId",          .stringAttributeType,  nil),
            // Who submitted it
            ("tenantId",         .stringAttributeType,  nil),
            ("tenantName",       .stringAttributeType,  ""),
            // Asset information (may be empty if QR lookup also failed offline)
            ("assetId",          .stringAttributeType,  ""),
            ("assetName",        .stringAttributeType,  ""),
            ("assetTag",         .stringAttributeType,  ""),
            // Contract / company (populated from logged-in user profile)
            ("contractId",       .stringAttributeType,  ""),
            ("companyId",        .stringAttributeType,  ""),
            // Request body
            ("descriptionText",  .stringAttributeType,  ""),
            ("priority",         .stringAttributeType,  "NORMAL"),
            // Images encoded as JSON array of base-64 JPEG strings
            // Format: Data from JSONEncoder.encode([String]) where each String is base64
            ("imagesJsonData",   .binaryDataAttributeType, nil),
            // Metadata
            ("createdAt",        .dateAttributeType,    nil),
            ("synced",           .booleanAttributeType, false),
        ])
        return entity
    }

    // MARK: - Helper

    private static func buildAttributes(
        _ specs: [(String, NSAttributeType, Any?)]
    ) -> [NSAttributeDescription] {
        specs.map { name, type, defaultValue in
            let attr = NSAttributeDescription()
            attr.name = name
            attr.attributeType = type
            attr.isOptional = (defaultValue == nil)
            if let d = defaultValue { attr.defaultValue = d }
            return attr
        }
    }
}
