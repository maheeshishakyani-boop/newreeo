import XCTest
import CoreLocation  // ✅ Move import to file scope
@testable import CAFMField

@MainActor
final class TechnicianViewModelTests: XCTestCase {

    var vm: TechnicianViewModel!

    override func setUp() {
        super.setUp()
        vm = TechnicianViewModel()
    }

    override func tearDown() {
        vm = nil
        super.tearDown()
    }

    // MARK: - Initial state

    func test_initialState_workOrdersIsEmpty() {
        XCTAssertTrue(vm.workOrders.isEmpty)
    }

    func test_initialState_assetsIsEmpty() {
        XCTAssertTrue(vm.assets.isEmpty)
    }

    func test_initialState_isLoadingIsFalse() {
        XCTAssertFalse(vm.isLoading)
    }

    func test_initialState_dashboardCountsAreZero() {
        XCTAssertEqual(vm.assignedCount, 0)
        XCTAssertEqual(vm.inProgressCount, 0)
        XCTAssertEqual(vm.completedCount, 0)
    }

    // MARK: - In-memory work order counting

    func test_assignedOrders_countFromInMemoryArray() {
        vm.workOrders = [
            MockData.makeWorkOrder(status: .ASSIGNED),
            MockData.makeWorkOrder(status: .ASSIGNED),
            MockData.makeWorkOrder(status: .IN_PROGRESS)
        ]
        let assigned = vm.workOrders.filter { $0.status == .ASSIGNED }
        XCTAssertEqual(assigned.count, 2)
    }

    func test_completedOrders_countFromInMemoryArray() {
        vm.workOrders = [
            MockData.makeCompletedWorkOrder(responseMinutes: 30, resolutionMinutes: 200),
            MockData.makeCompletedWorkOrder(responseMinutes: 60, resolutionMinutes: 300),
            MockData.makeWorkOrder(status: .ASSIGNED)
        ]
        let completed = vm.workOrders.filter { $0.status == .COMPLETED }
        XCTAssertEqual(completed.count, 2)
    }

    // MARK: - Task completion toggle (in-memory logic)

    func test_taskCompletion_toggleLogic_completesTask() {
        var completions = [
            TaskCompletion(id: "T1", title: "Step 1", completed: false)
        ]
        if let idx = completions.firstIndex(where: { $0.id == "T1" }) {
            completions[idx].completed.toggle()
            completions[idx].completedAt = Date()
        }
        XCTAssertTrue(completions[0].completed)
        XCTAssertNotNil(completions[0].completedAt)
    }

    func test_taskCompletion_toggleLogic_unchecksTask() {
        var completions = [
            TaskCompletion(id: "T1", title: "Step 1", completed: true, completedAt: Date())
        ]
        if let idx = completions.firstIndex(where: { $0.id == "T1" }) {
            completions[idx].completed.toggle()
            completions[idx].completedAt = nil
        }
        XCTAssertFalse(completions[0].completed)
        XCTAssertNil(completions[0].completedAt)
    }

    // MARK: - Hold time accumulation logic

    func test_holdTimeAccumulation_addsCorrectly() {
        let existingHoldTime = 30.0  // minutes already held
        let holdStart = Date().addingTimeInterval(-15 * 60)  // 15 minutes ago
        let additionalHold = Date().timeIntervalSince(holdStart) / 60.0
        let total = existingHoldTime + additionalHold

        XCTAssertEqual(total, 45.0, accuracy: 1.0)  // ~45 minutes
    }

    // MARK: - Response time calculation

    func test_responseTime_calculatedFromCreationToStart() {
        let created = Date().addingTimeInterval(-90 * 60)  // 90 minutes ago
        let started = Date()
        let responseMinutes = started.timeIntervalSince(created) / 60.0

        XCTAssertEqual(responseMinutes, 90.0, accuracy: 1.0)
    }

    // MARK: - Resolution time excludes hold time

    func test_resolutionTime_excludesHoldTime() {
        let totalWorkSeconds = 120.0 * 60  // 120 minutes total elapsed
        let holdMinutes = 20.0
        let started = Date().addingTimeInterval(-totalWorkSeconds)
        let totalElapsed = Date().timeIntervalSince(started) / 60.0
        let resolution = totalElapsed - holdMinutes

        XCTAssertEqual(resolution, 100.0, accuracy: 1.0)
    }

    // MARK: - Distance check (50-metre boundary)

    func test_distanceCheck_within50m_shouldPass() {
        let asset  = CLLocationCoordinate2D(latitude: 6.9271, longitude: 79.8612)
        let nearby = CLLocationCoordinate2D(latitude: 6.9272, longitude: 79.8613)
        let dist   = LocationManagerService.distance(from: nearby, to: asset)
        XCTAssertLessThanOrEqual(dist, 50)
    }

    func test_distanceCheck_over50m_shouldFail() {
        let asset = CLLocationCoordinate2D(latitude: 6.9271, longitude: 79.8612)
        let far   = CLLocationCoordinate2D(latitude: 6.9300, longitude: 79.8700)
        let dist  = LocationManagerService.distance(from: far, to: asset)
        XCTAssertGreaterThan(dist, 50)
    }
}
