import XCTest
@testable import CAFMField

final class ContractAndCompanyTests: XCTestCase {

    // MARK: - Contract

    func test_contract_servicesArray_isPreserved() {
        let services = ["Electrical Systems", "Plumbing Systems"]
        let contract = Contract(
            contractName: "Test Contract",
            companyId: "C1",
            companyName: "Test Corp",
            startDate: Date(),
            endDate: Date(),
            services: services,
            status: "ACTIVE",
            createdBy: "uid"
        )
        XCTAssertEqual(contract.services, services,
            "Services array should be stored exactly as provided")
    }

    func test_contract_status_isActive() {
        let contract = MockData.makeContract()
        XCTAssertEqual(contract.status, "ACTIVE")
    }

    func test_contract_endDate_isAfterStartDate() {
        let contract = MockData.makeContract()
        XCTAssertGreaterThan(contract.endDate, contract.startDate,
            "endDate should always come after startDate")
    }

    func test_contract_emptyServices_isAllowed() {
        let contract = Contract(
            contractName: "Empty Services",
            companyId: "C1",
            companyName: "Corp",
            startDate: Date(),
            endDate: Date(),
            services: [],
            status: "ACTIVE",
            createdBy: "uid"
        )
        XCTAssertTrue(contract.services.isEmpty)
    }

    // MARK: - Company

    func test_company_companyName_isSet() {
        let company = MockData.makeCompany()
        XCTAssertEqual(company.companyName, "Test Corp")
    }

    func test_company_contactEmail_isNotEmpty() {
        let company = MockData.makeCompany()
        XCTAssertFalse(company.contactEmail.isEmpty)
    }
}
