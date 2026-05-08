import Foundation
import FirebaseFirestore
@testable import CAFMField

// Shared test data factory.
// All tests import this file for consistent test fixtures.
// No Firebase connection required — pure in-memory structs.

struct MockData {

    // MARK: - Users

    static func makeSupervisor() -> AppUser {
        AppUser(
            email: "supervisor@test.com",
            firstName: "Alice",
            lastName: "Smith",
            phone: "0771234567",
            role: .supervisor,
            isAvailable: true,
            isActive: true
        )
    }

    static func makeTechnician(
        isAvailable: Bool = true,
        specialization: String = "Electrical"
    ) -> AppUser {
        AppUser(
            email: "tech@test.com",
            firstName: "Bob",
            lastName: "Jones",
            phone: "0777654321",
            role: .technician,
            specialization: specialization,
            isAvailable: isAvailable,
            isActive: true
        )
    }

    static func makeTenant(
        companyId: String = "C1",
        contractId: String = "CT1"
    ) -> AppUser {
        AppUser(
            email: "tenant@test.com",
            firstName: "Carol",
            lastName: "Lee",
            phone: "0779876543",
            role: .tenant,
            companyId: companyId,
            contractId: contractId,
            isAvailable: true,
            isActive: true
        )
    }

    // MARK: - Company

    static func makeCompany() -> Company {
        Company(
            companyName: "Test Corp",
            contactEmail: "info@test.com",
            contactPhone: "0112345678",
            address: "123 Main St",
            createdBy: "uid_supervisor"
        )
    }

    // MARK: - Contract

    static func makeContract(companyId: String = "C1") -> Contract {
        Contract(
            contractName: "Contract A",
            companyId: companyId,
            companyName: "Test Corp",
            startDate: Date(),
            endDate: Calendar.current.date(byAdding: .year, value: 1, to: Date())!,
            services: ["Electrical Systems", "Plumbing Systems"],
            status: "ACTIVE",
            createdBy: "uid_supervisor"
        )
    }

    // MARK: - Work Request

    static func makeWorkRequest(
        status: RequestStatus = .PENDING,
        priority: RequestPriority = .NORMAL,
        tenantId: String = "T1"
    ) -> WorkRequest {
        WorkRequest(
            requestNumber: "WR-001",
            tenantId: tenantId,
            tenantName: "Carol Lee",
            assetId: "A1",
            assetName: "HVAC Unit 1",
            assetTag: "TST-HVC-00001",
            contractId: "CT1",
            companyId: "C1",
            description: "Unit is not cooling properly.",
            priority: priority,
            status: status,
            imageUrls: []
        )
    }

    // MARK: - Work Order (base — not completed)
    // NOTE: Parameter order matches WorkOrder struct property declaration order exactly.
    // beforeImageUrl comes BEFORE afterImageUrls.
    // responseTimeMinutes / resolutionTimeMinutes come BEFORE totalHoldTimeMinutes.

    static func makeWorkOrder(
        status: OrderStatus = .ASSIGNED,
        priority: RequestPriority = .NORMAL
    ) -> WorkOrder {
        WorkOrder(
            orderNumber: "WO-001",
            workRequestId: "WR001",
            requestNumber: "WR-001",
            technicianId: "TECH1",
            technicianName: "Bob Jones",
            supervisorId: "SUP1",
            assetId: "A1",
            assetName: "HVAC Unit 1",
            assetTag: "TST-HVC-00001",
            assetLatitude: 6.9271,
            assetLongitude: 79.8612,
            contractId: "CT1",
            companyId: "C1",
            description: "Inspect and repair HVAC unit.",
            priority: priority,
            status: status,
            checklistId: "CL1",
            checklistName: "HVAC Inspection",
            taskCompletions: [
                TaskCompletion(id: "T1", title: "Check filters",      completed: false),
                TaskCompletion(id: "T2", title: "Check refrigerant",  completed: false)
            ],
            // Images — beforeImageUrl MUST come before afterImageUrls
            beforeImageUrl: nil,
            afterImageUrls: [],
            // Signature
            signatureImageUrl: nil,
            // KPI — responseTimeMinutes MUST come before totalHoldTimeMinutes
            responseTimeMinutes: nil,
            resolutionTimeMinutes: nil,
            totalHoldTimeMinutes: 0
        )
    }

    // MARK: - Work Order (completed, with KPI times set)

    static func makeCompletedWorkOrder(
        responseMinutes: Double,
        resolutionMinutes: Double,
        priority: RequestPriority = .NORMAL
    ) -> WorkOrder {
        WorkOrder(
            orderNumber: "WO-DONE",
            workRequestId: "WR001",
            requestNumber: "WR-001",
            technicianId: "TECH1",
            technicianName: "Bob Jones",
            supervisorId: "SUP1",
            assetId: "A1",
            assetName: "HVAC Unit 1",
            assetTag: "TST-HVC-00001",
            assetLatitude: 6.9271,
            assetLongitude: 79.8612,
            contractId: "CT1",
            companyId: "C1",
            description: "Inspect and repair HVAC unit.",
            priority: priority,
            status: .COMPLETED,
            checklistId: "CL1",
            checklistName: "HVAC Inspection",
            taskCompletions: [
                TaskCompletion(id: "T1", title: "Check filters",     completed: true),
                TaskCompletion(id: "T2", title: "Check refrigerant", completed: true)
            ],
            // Images — beforeImageUrl MUST come before afterImageUrls
            beforeImageUrl: "https://example.com/before.jpg",
            afterImageUrls: ["https://example.com/after.jpg"],
            // Signature
            signatureImageUrl: "https://example.com/sig.jpg",
            clientName: "Test Client",
            // KPI — responseTimeMinutes MUST come before totalHoldTimeMinutes
            responseTimeMinutes: responseMinutes,
            resolutionTimeMinutes: resolutionMinutes,
            totalHoldTimeMinutes: 0,
            // Timestamps
            startedAt: Date().addingTimeInterval(-resolutionMinutes * 60),
            completedAt: Date()
        )
    }

    // MARK: - KPI Config

    static func makeKPIConfig(
        priority: String = "NORMAL",
        responseMins: Double = 240,
        resolutionMins: Double = 1440
    ) -> KPIConfig {
        KPIConfig(
            priority: priority,
            responseTimeMinutes: responseMins,
            resolutionTimeMinutes: resolutionMins,
            createdBy: "uid_supervisor"
        )
    }

    // MARK: - Checklist

    static func makeChecklist() -> Checklist {
        Checklist(
            name: "HVAC Inspection",
            tasks: [
                ChecklistTask(id: "T1", title: "Check filters",    order: 0),
                ChecklistTask(id: "T2", title: "Check refrigerant", order: 1),
                ChecklistTask(id: "T3", title: "Test thermostat",   order: 2)
            ],
            createdBy: "uid_supervisor"
        )
    }

    // MARK: - Inventory Item

    static func makeInventoryItem(
        quantity: Int = 10,
        minimumStock: Int = 5
    ) -> InventoryItem {
        InventoryItem(
            name: "Air Filter",
            sku: "AF-001",
            quantity: quantity,
            unit: "pcs",
            minimumStock: minimumStock,
            category: "HVAC Parts",
            location: "Warehouse A",
            createdBy: "uid_supervisor"
        )
    }

    // MARK: - Spare Parts Request

    static func makeSparePartsRequest(status: String = "PENDING") -> SparePartsRequest {
        SparePartsRequest(
            workOrderId: "WO001",
            orderNumber: "WO-001",
            technicianId: "TECH1",
            technicianName: "Bob Jones",
            itemName: "Air Filter",
            quantity: 2,
            notes: "Need for HVAC unit",
            status: status
        )
    }
}
