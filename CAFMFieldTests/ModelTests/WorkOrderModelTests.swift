import XCTest
@testable import CAFMField

final class WorkOrderModelTests: XCTestCase {

    // MARK: - allTasksCompleted
    // Tests the computed property that checks whether every task in
    // taskCompletions has completed == true.

    func test_allTasksCompleted_returnsFalse_whenNoneCompleted() {
        let order = MockData.makeWorkOrder()
        XCTAssertFalse(order.allTasksCompleted,
            "A brand-new work order should have no tasks completed")
    }

    func test_allTasksCompleted_returnsTrue_whenAllCompleted() {
        // Rebuild with all tasks marked complete.
        // beforeImageUrl MUST come before afterImageUrls in the init.
        let order = WorkOrder(
            orderNumber: "WO-001",
            workRequestId: "WR001",
            requestNumber: "WR-001",
            technicianId: "T1",
            technicianName: "Tech",
            supervisorId: "S1",
            assetId: "A1",
            assetName: "Asset",
            assetTag: "TAG-001",
            assetLatitude: 0,
            assetLongitude: 0,
            contractId: "CT1",
            companyId: "C1",
            description: "Test",
            priority: .NORMAL,
            status: .IN_PROGRESS,
            checklistId: "CL1",
            checklistName: "CL",
            taskCompletions: [
                TaskCompletion(id: "T1", title: "Check filters",     completed: true),
                TaskCompletion(id: "T2", title: "Check refrigerant", completed: true)
            ],
            beforeImageUrl: nil,      // ← before afterImageUrls
            afterImageUrls: [],
            signatureImageUrl: nil,
            responseTimeMinutes: nil, // ← before totalHoldTimeMinutes
            resolutionTimeMinutes: nil,
            totalHoldTimeMinutes: 0
        )
        XCTAssertTrue(order.allTasksCompleted,
            "All tasks completed should return true")
    }

    func test_allTasksCompleted_returnsFalse_whenPartiallyCompleted() {
        let order = WorkOrder(
            orderNumber: "WO-MIX",
            workRequestId: "WR001",
            requestNumber: "WR-001",
            technicianId: "T1",
            technicianName: "Tech",
            supervisorId: "S1",
            assetId: "A1",
            assetName: "Asset",
            assetTag: "TAG-001",
            assetLatitude: 0,
            assetLongitude: 0,
            contractId: "CT1",
            companyId: "C1",
            description: "Test",
            priority: .NORMAL,
            status: .IN_PROGRESS,
            checklistId: "CL1",
            checklistName: "CL",
            taskCompletions: [
                TaskCompletion(id: "T1", title: "Step 1", completed: true),
                TaskCompletion(id: "T2", title: "Step 2", completed: false) // ← not done
            ],
            beforeImageUrl: nil,
            afterImageUrls: [],
            signatureImageUrl: nil,
            responseTimeMinutes: nil,
            resolutionTimeMinutes: nil,
            totalHoldTimeMinutes: 0
        )
        XCTAssertFalse(order.allTasksCompleted,
            "Partial completion should return false")
    }

    func test_allTasksCompleted_returnsFalse_whenNoTasks() {
        // The property uses allSatisfy on an empty array which returns true,
        // but the guard !taskCompletions.isEmpty short-circuits it to false.
        let order = WorkOrder(
            orderNumber: "WO-EMPTY",
            workRequestId: "WR001",
            requestNumber: "WR-001",
            technicianId: "T1",
            technicianName: "Tech",
            supervisorId: "S1",
            assetId: "A1",
            assetName: "Asset",
            assetTag: "TAG-001",
            assetLatitude: 0,
            assetLongitude: 0,
            contractId: "CT1",
            companyId: "C1",
            description: "Test",
            priority: .NORMAL,
            status: .ASSIGNED,
            checklistId: "CL1",
            checklistName: "CL",
            taskCompletions: [],       // ← empty
            beforeImageUrl: nil,
            afterImageUrls: [],
            signatureImageUrl: nil,
            responseTimeMinutes: nil,
            resolutionTimeMinutes: nil,
            totalHoldTimeMinutes: 0
        )
        XCTAssertFalse(order.allTasksCompleted,
            "Empty task list should return false, not vacuously true")
    }

    // MARK: - canComplete
    // canComplete requires: allTasksCompleted AND beforeImageUrl != nil
    // AND afterImageUrls not empty AND signatureImageUrl != nil

    func test_canComplete_returnsTrue_whenAllConditionsMet() {
        // beforeImageUrl MUST come before afterImageUrls
        let order = WorkOrder(
            orderNumber: "WO-001",
            workRequestId: "WR001",
            requestNumber: "WR-001",
            technicianId: "T1",
            technicianName: "Tech",
            supervisorId: "S1",
            assetId: "A1",
            assetName: "Asset",
            assetTag: "TAG",
            assetLatitude: 0,
            assetLongitude: 0,
            contractId: "CT1",
            companyId: "C1",
            description: "Test",
            priority: .NORMAL,
            status: .IN_PROGRESS,
            checklistId: "CL1",
            checklistName: "CL",
            taskCompletions: [
                TaskCompletion(id: "T1", title: "Task", completed: true)
            ],
            beforeImageUrl: "https://example.com/before.jpg", // ← before afterImageUrls
            afterImageUrls: ["https://example.com/after.jpg"],
            signatureImageUrl: "https://example.com/sig.jpg",
            responseTimeMinutes: nil,
            resolutionTimeMinutes: nil,
            totalHoldTimeMinutes: 0
        )
        XCTAssertTrue(order.canComplete)
    }

    func test_canComplete_returnsFalse_withoutBeforeImage() {
        let order = WorkOrder(
            orderNumber: "WO-001",
            workRequestId: "WR001",
            requestNumber: "WR-001",
            technicianId: "T1",
            technicianName: "Tech",
            supervisorId: "S1",
            assetId: "A1",
            assetName: "Asset",
            assetTag: "TAG",
            assetLatitude: 0,
            assetLongitude: 0,
            contractId: "CT1",
            companyId: "C1",
            description: "Test",
            priority: .NORMAL,
            status: .IN_PROGRESS,
            checklistId: "CL1",
            checklistName: "CL",
            taskCompletions: [
                TaskCompletion(id: "T1", title: "Task", completed: true)
            ],
            beforeImageUrl: nil,       // ← missing, so canComplete = false
            afterImageUrls: ["https://example.com/after.jpg"],
            signatureImageUrl: "https://example.com/sig.jpg",
            responseTimeMinutes: nil,
            resolutionTimeMinutes: nil,
            totalHoldTimeMinutes: 0
        )
        XCTAssertFalse(order.canComplete)
    }

    func test_canComplete_returnsFalse_withoutAfterImages() {
        let order = WorkOrder(
            orderNumber: "WO-001",
            workRequestId: "WR001",
            requestNumber: "WR-001",
            technicianId: "T1",
            technicianName: "Tech",
            supervisorId: "S1",
            assetId: "A1",
            assetName: "Asset",
            assetTag: "TAG",
            assetLatitude: 0,
            assetLongitude: 0,
            contractId: "CT1",
            companyId: "C1",
            description: "Test",
            priority: .NORMAL,
            status: .IN_PROGRESS,
            checklistId: "CL1",
            checklistName: "CL",
            taskCompletions: [
                TaskCompletion(id: "T1", title: "Task", completed: true)
            ],
            beforeImageUrl: "https://example.com/before.jpg",
            afterImageUrls: [],        // ← empty, so canComplete = false
            signatureImageUrl: "https://example.com/sig.jpg",
            responseTimeMinutes: nil,
            resolutionTimeMinutes: nil,
            totalHoldTimeMinutes: 0
        )
        XCTAssertFalse(order.canComplete)
    }

    func test_canComplete_returnsFalse_withoutSignature() {
        let order = WorkOrder(
            orderNumber: "WO-001",
            workRequestId: "WR001",
            requestNumber: "WR-001",
            technicianId: "T1",
            technicianName: "Tech",
            supervisorId: "S1",
            assetId: "A1",
            assetName: "Asset",
            assetTag: "TAG",
            assetLatitude: 0,
            assetLongitude: 0,
            contractId: "CT1",
            companyId: "C1",
            description: "Test",
            priority: .NORMAL,
            status: .IN_PROGRESS,
            checklistId: "CL1",
            checklistName: "CL",
            taskCompletions: [
                TaskCompletion(id: "T1", title: "Task", completed: true)
            ],
            beforeImageUrl: "https://example.com/before.jpg",
            afterImageUrls: ["https://example.com/after.jpg"],
            signatureImageUrl: nil,    // ← missing, so canComplete = false
            responseTimeMinutes: nil,
            resolutionTimeMinutes: nil,
            totalHoldTimeMinutes: 0
        )
        XCTAssertFalse(order.canComplete)
    }

    // MARK: - OrderStatus raw values

    func test_orderStatus_allRawValues() {
        XCTAssertEqual(OrderStatus.ASSIGNED.rawValue,     "ASSIGNED")
        XCTAssertEqual(OrderStatus.IN_PROGRESS.rawValue,  "IN_PROGRESS")
        XCTAssertEqual(OrderStatus.ON_HOLD.rawValue,      "ON_HOLD")
        XCTAssertEqual(OrderStatus.COMPLETED.rawValue,    "COMPLETED")
        XCTAssertEqual(OrderStatus.CANCELLED.rawValue,    "CANCELLED")
    }

    func test_orderStatus_allCasesCount() {
        XCTAssertEqual(OrderStatus.allCases.count, 5)
    }
}
