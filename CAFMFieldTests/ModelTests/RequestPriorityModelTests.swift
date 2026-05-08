import XCTest
@testable import CAFMField

final class RequestPriorityModelTests: XCTestCase {

    // MARK: - Raw values (used for Firestore serialization)

    func test_emergency_rawValue() {
        XCTAssertEqual(RequestPriority.EMERGENCY.rawValue, "EMERGENCY")
    }

    func test_urgent_rawValue() {
        XCTAssertEqual(RequestPriority.URGENT.rawValue, "URGENT")
    }

    func test_normal_rawValue() {
        XCTAssertEqual(RequestPriority.NORMAL.rawValue, "NORMAL")
    }

    // MARK: - Color helpers (used in UI badge rendering)

    func test_emergency_color_isRed() {
        XCTAssertEqual(RequestPriority.EMERGENCY.color, "red")
    }

    func test_urgent_color_isOrange() {
        XCTAssertEqual(RequestPriority.URGENT.color, "orange")
    }

    func test_normal_color_isGreen() {
        XCTAssertEqual(RequestPriority.NORMAL.color, "green")
    }

    // MARK: - Icon helpers (used in UI badge rendering)

    func test_emergency_icon() {
        XCTAssertEqual(RequestPriority.EMERGENCY.icon, "exclamationmark.triangle.fill")
    }

    func test_urgent_icon() {
        XCTAssertEqual(RequestPriority.URGENT.icon, "exclamationmark.circle.fill")
    }

    func test_normal_icon() {
        XCTAssertEqual(RequestPriority.NORMAL.icon, "info.circle.fill")
    }

    // MARK: - CaseIterable

    func test_allCases_countIsThree() {
        XCTAssertEqual(RequestPriority.allCases.count, 3)
    }

    // MARK: - Decoding from Firestore string

    func test_decodingFromValidString_succeeds() {
        XCTAssertEqual(RequestPriority(rawValue: "URGENT"), .URGENT)
    }

    func test_decodingFromInvalidString_returnsNil() {
        XCTAssertNil(RequestPriority(rawValue: "LOW"),
            "Unknown priority string should decode to nil")
    }
}
