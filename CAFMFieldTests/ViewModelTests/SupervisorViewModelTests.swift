//
//  SupervisorViewModelTests.swift
//  CAFMField
//
//  Created by maheeshi on 2026-05-07.
//

import XCTest
@testable import CAFMField

/// Tests that do NOT touch Firebase — only in-memory state mutations.
@MainActor
final class SupervisorViewModelTests: XCTestCase {

    var vm: SupervisorViewModel!

    override func setUp() {
        super.setUp()
        vm = SupervisorViewModel()
    }

    override func tearDown() {
        vm = nil
        super.tearDown()
    }

    // MARK: - Initial state

    func test_initialState_companiesIsEmpty() {
        XCTAssertTrue(vm.companies.isEmpty)
    }

    func test_initialState_contractsIsEmpty() {
        XCTAssertTrue(vm.contracts.isEmpty)
    }

    func test_initialState_isLoadingIsFalse() {
        XCTAssertFalse(vm.isLoading)
    }

    func test_initialState_showErrorIsFalse() {
        XCTAssertFalse(vm.showError)
    }

    func test_initialState_pendingCountIsZero() {
        XCTAssertEqual(vm.pendingCount, 0)
    }

    // MARK: - Contract stats (contract-scoped dashboard)

    func test_loadContractStats_returnsZeroTupleOnError() async {
        // No Firebase connection in tests — expect (0,0,0)
        let stats = await vm.loadContractStats(contractId: "NON_EXISTENT_ID")
        XCTAssertEqual(stats.workRequests, 0)
        XCTAssertEqual(stats.workOrders, 0)
        XCTAssertEqual(stats.assets, 0)
    }

    // MARK: - KPI defaults

    func test_kpiConfigDefaults_haveThreePriorities() {
        let defaults = KPIConfig.defaults
        XCTAssertEqual(defaults.count, 3)
        let priorities = defaults.map { $0.priority }
        XCTAssertTrue(priorities.contains("EMERGENCY"))
        XCTAssertTrue(priorities.contains("URGENT"))
        XCTAssertTrue(priorities.contains("NORMAL"))
    }

    func test_kpiConfigDefaults_emergencyResponseIs15Min() {
        let emergency = KPIConfig.defaults.first { $0.priority == "EMERGENCY" }!
        XCTAssertEqual(emergency.responseTimeMinutes, 15, accuracy: 0.01)
    }

    func test_kpiConfigDefaults_urgentResolutionIs240Min() {
        let urgent = KPIConfig.defaults.first { $0.priority == "URGENT" }!
        XCTAssertEqual(urgent.resolutionTimeMinutes, 240, accuracy: 0.01)
    }

    // MARK: - evaluateKPI (extensive coverage in KPIEvaluationTests)

    func test_evaluateKPI_withEmptyConfigs_doesNotCrash() {
        let order = MockData.makeCompletedWorkOrder(responseMinutes: 30, resolutionMinutes: 120)
        let result = vm.evaluateKPI(for: order, configs: [])
        XCTAssertNotNil(result)
    }

    // MARK: - Work request filtering helpers (via in-memory arrays)

    func test_pendingRequests_countMatchesFilter() {
        vm.workRequests = [
            MockData.makeWorkRequest(status: .PENDING),
            MockData.makeWorkRequest(status: .PENDING),
            MockData.makeWorkRequest(status: .APPROVED)
        ]
        let pending = vm.workRequests.filter { $0.status == .PENDING }
        XCTAssertEqual(pending.count, 2)
    }

    func test_approvedRequests_countMatchesFilter() {
        vm.workRequests = [
            MockData.makeWorkRequest(status: .PENDING),
            MockData.makeWorkRequest(status: .APPROVED),
            MockData.makeWorkRequest(status: .APPROVED)
        ]
        let approved = vm.workRequests.filter { $0.status == .APPROVED }
        XCTAssertEqual(approved.count, 2)
    }
}
