//
//  KPIEvaluationTests.swift
//  CAFMField
//
//  Created by maheeshi on 2026-05-07.
//

import XCTest
@testable import CAFMField

/// Tests SupervisorViewModel.evaluateKPI() — pure logic, no Firebase needed.
@MainActor
final class KPIEvaluationTests: XCTestCase {

    var vm: SupervisorViewModel!

    override func setUp() {
        super.setUp()
        vm = SupervisorViewModel()
    }

    override func tearDown() {
        vm = nil
        super.tearDown()
    }

    // MARK: - Both targets met

    func test_evaluateKPI_bothMet_returnsOverallMet() {
        let order = MockData.makeCompletedWorkOrder(responseMinutes: 100, resolutionMinutes: 500)
        let config = MockData.makeKPIConfig(priority: "NORMAL", responseMins: 240, resolutionMins: 1440)

        let result = vm.evaluateKPI(for: order, configs: [config])

        XCTAssertTrue(result.responseTimeMet)
        XCTAssertTrue(result.resolutionTimeMet)
        XCTAssertTrue(result.overallMet)
    }

    // MARK: - Response time exceeded

    func test_evaluateKPI_responseExceeded_returnsOverallNotMet() {
        let order = MockData.makeCompletedWorkOrder(responseMinutes: 300, resolutionMinutes: 500)
        let config = MockData.makeKPIConfig(priority: "NORMAL", responseMins: 240, resolutionMins: 1440)

        let result = vm.evaluateKPI(for: order, configs: [config])

        XCTAssertFalse(result.responseTimeMet)
        XCTAssertTrue(result.resolutionTimeMet)
        XCTAssertFalse(result.overallMet)
    }

    // MARK: - Resolution time exceeded

    func test_evaluateKPI_resolutionExceeded_returnsOverallNotMet() {
        let order = MockData.makeCompletedWorkOrder(responseMinutes: 50, resolutionMinutes: 1500)
        let config = MockData.makeKPIConfig(priority: "NORMAL", responseMins: 240, resolutionMins: 1440)

        let result = vm.evaluateKPI(for: order, configs: [config])

        XCTAssertTrue(result.responseTimeMet)
        XCTAssertFalse(result.resolutionTimeMet)
        XCTAssertFalse(result.overallMet)
    }

    // MARK: - Both exceeded

    func test_evaluateKPI_bothExceeded_returnsOverallNotMet() {
        let order = MockData.makeCompletedWorkOrder(responseMinutes: 500, resolutionMinutes: 2000)
        let config = MockData.makeKPIConfig(priority: "NORMAL", responseMins: 240, resolutionMins: 1440)

        let result = vm.evaluateKPI(for: order, configs: [config])

        XCTAssertFalse(result.responseTimeMet)
        XCTAssertFalse(result.resolutionTimeMet)
        XCTAssertFalse(result.overallMet)
    }

    // MARK: - Exact boundary (equal = met)

    func test_evaluateKPI_exactlyAtTarget_isMet() {
        let order = MockData.makeCompletedWorkOrder(responseMinutes: 240, resolutionMinutes: 1440)
        let config = MockData.makeKPIConfig(priority: "NORMAL", responseMins: 240, resolutionMins: 1440)

        let result = vm.evaluateKPI(for: order, configs: [config])

        XCTAssertTrue(result.responseTimeMet)
        XCTAssertTrue(result.resolutionTimeMet)
        XCTAssertTrue(result.overallMet)
    }

    // MARK: - Emergency priority config matching

    func test_evaluateKPI_picksCorrectConfigForPriority() {
        let emergencyOrder = MockData.makeCompletedWorkOrder(
            responseMinutes: 10,
            resolutionMinutes: 50,
            priority: .EMERGENCY
        )
        let normalConfig    = MockData.makeKPIConfig(priority: "NORMAL",    responseMins: 240,  resolutionMins: 1440)
        let emergencyConfig = MockData.makeKPIConfig(priority: "EMERGENCY", responseMins: 15,   resolutionMins: 60)

        let result = vm.evaluateKPI(for: emergencyOrder, configs: [normalConfig, emergencyConfig])

        XCTAssertEqual(result.config?.priority, "EMERGENCY")
        XCTAssertTrue(result.responseTimeMet)
        XCTAssertTrue(result.resolutionTimeMet)
    }

    // MARK: - No matching config → treated as met (infinity target)

    func test_evaluateKPI_noMatchingConfig_treatedAsMet() {
        let order = MockData.makeCompletedWorkOrder(responseMinutes: 999, resolutionMinutes: 9999)
        let result = vm.evaluateKPI(for: order, configs: [])

        XCTAssertNil(result.config)
        XCTAssertTrue(result.overallMet)
    }

    // MARK: - Actual time accessors

    func test_kpiResult_responseTimeActual_matchesOrder() {
        let order = MockData.makeCompletedWorkOrder(responseMinutes: 45, resolutionMinutes: 200)
        let config = MockData.makeKPIConfig(responseMins: 240, resolutionMins: 1440)
        let result = vm.evaluateKPI(for: order, configs: [config])

        XCTAssertEqual(result.responseTimeActual, 45, accuracy: 0.01)
    }

    func test_kpiResult_resolutionTimeActual_matchesOrder() {
        let order = MockData.makeCompletedWorkOrder(responseMinutes: 45, resolutionMinutes: 200)
        let config = MockData.makeKPIConfig(responseMins: 240, resolutionMins: 1440)
        let result = vm.evaluateKPI(for: order, configs: [config])

        XCTAssertEqual(result.resolutionTimeActual, 200, accuracy: 0.01)
    }
}
