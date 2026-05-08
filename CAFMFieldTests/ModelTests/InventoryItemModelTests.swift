import XCTest
@testable import CAFMField

final class InventoryItemModelTests: XCTestCase {

    // MARK: - isLowStock
    // Tests the computed property: quantity <= minimumStock

    func test_isLowStock_returnsTrue_whenQuantityEqualsMinimum() {
        let item = MockData.makeInventoryItem(quantity: 5, minimumStock: 5)
        XCTAssertTrue(item.isLowStock,
            "Quantity equal to minimum should be considered low stock")
    }

    func test_isLowStock_returnsTrue_whenQuantityBelowMinimum() {
        let item = MockData.makeInventoryItem(quantity: 2, minimumStock: 5)
        XCTAssertTrue(item.isLowStock)
    }

    func test_isLowStock_returnsFalse_whenQuantityAboveMinimum() {
        let item = MockData.makeInventoryItem(quantity: 10, minimumStock: 5)
        XCTAssertFalse(item.isLowStock,
            "Quantity above minimum should not be low stock")
    }

    func test_isLowStock_returnsTrue_whenBothAreZero() {
        // 0 <= 0 → true (zero stock = at minimum)
        let item = MockData.makeInventoryItem(quantity: 0, minimumStock: 0)
        XCTAssertTrue(item.isLowStock)
    }

    // MARK: - Default values

    func test_defaultUnit_isPcs() {
        let item = InventoryItem(
            name: "Bolt",
            sku: "BLT-001",
            quantity: 100,
            category: "Hardware",
            location: "Shelf A",
            createdBy: "uid"
        )
        XCTAssertEqual(item.unit, "pcs",
            "Default unit should be 'pcs'")
    }

    func test_defaultMinimumStock_isFive() {
        let item = InventoryItem(
            name: "Bolt",
            sku: "BLT-001",
            quantity: 100,
            category: "Hardware",
            location: "Shelf A",
            createdBy: "uid"
        )
        XCTAssertEqual(item.minimumStock, 5,
            "Default minimumStock should be 5")
    }
}
