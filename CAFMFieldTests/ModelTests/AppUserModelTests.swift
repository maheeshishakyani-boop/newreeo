import XCTest
@testable import CAFMField

final class AppUserModelTests: XCTestCase {

    // MARK: - fullName
    // Tests the computed property "firstName + lastName"

    func test_fullName_combinesFirstAndLastName() {
        let user = MockData.makeTechnician()
        XCTAssertEqual(user.fullName, "Bob Jones",
            "fullName should join firstName and lastName with a space")
    }

    func test_fullName_withSupervisor() {
        let user = MockData.makeSupervisor()
        XCTAssertEqual(user.fullName, "Alice Smith")
    }

    // MARK: - UserRole raw values
    // Tests that roles serialize to the correct Firestore strings

    func test_supervisorRole_rawValue() {
        XCTAssertEqual(UserRole.supervisor.rawValue, "supervisor")
    }

    func test_technicianRole_rawValue() {
        XCTAssertEqual(UserRole.technician.rawValue, "technician")
    }

    func test_tenantRole_rawValue() {
        XCTAssertEqual(UserRole.tenant.rawValue, "tenant")
    }

    // MARK: - Role decoding
    // Tests that roles can be created from their raw string (Firestore decode)

    func test_roleDecoding_validString_succeeds() {
        XCTAssertEqual(UserRole(rawValue: "technician"), .technician)
        XCTAssertEqual(UserRole(rawValue: "supervisor"), .supervisor)
        XCTAssertEqual(UserRole(rawValue: "tenant"),     .tenant)
    }

    func test_roleDecoding_invalidString_returnsNil() {
        XCTAssertNil(UserRole(rawValue: "admin"),
            "Unknown role strings should decode to nil")
    }

    // MARK: - Default values
    // Tests that AppUser initializes with sensible defaults

    func test_isAvailable_defaultsToTrue() {
        let user = AppUser(
            email: "x@test.com",
            firstName: "X",
            lastName: "Y",
            phone: "07700000000",
            role: .technician
        )
        XCTAssertTrue(user.isAvailable)
    }

    func test_isActive_defaultsToTrue() {
        let user = AppUser(
            email: "x@test.com",
            firstName: "X",
            lastName: "Y",
            phone: "07700000000",
            role: .technician
        )
        XCTAssertTrue(user.isActive)
    }

    // MARK: - Optional fields

    func test_specialization_isNilByDefault_forSupervisor() {
        let user = MockData.makeSupervisor()
        XCTAssertNil(user.specialization)
    }

    func test_specialization_canBeSet_forTechnician() {
        let user = MockData.makeTechnician(specialization: "Plumbing")
        XCTAssertEqual(user.specialization, "Plumbing")
    }

    func test_companyId_isSetOnTenant() {
        let tenant = MockData.makeTenant(companyId: "COMP_42")
        XCTAssertEqual(tenant.companyId, "COMP_42")
    }

    func test_contractId_isSetOnTenant() {
        let tenant = MockData.makeTenant(contractId: "CTR_99")
        XCTAssertEqual(tenant.contractId, "CTR_99")
    }
}
