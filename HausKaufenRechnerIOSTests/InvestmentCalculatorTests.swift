import XCTest
@testable import HausKaufenRechnerIOS

final class InvestmentCalculatorTests: XCTestCase {
    func testWebBaselineScenarioMatchesSourceModel() {
        let result = InvestmentCalculator.calculate(Self.baseline)

        XCTAssertEqual(result.closing, 34_710, accuracy: 0.01)
        XCTAssertEqual(result.loan, 334_710, accuracy: 0.01)
        XCTAssertEqual(result.monthlyPayment, 1_540.613178, accuracy: 0.000_001)
        XCTAssertEqual(result.monthlyCosts, 361.50, accuracy: 0.01)
        XCTAssertEqual(result.monthlyLeft, -852.113178, accuracy: 0.000_001)
        XCTAssertEqual(result.balance10, 260_992.822169, accuracy: 0.000_001)
        XCTAssertEqual(result.payoffMonth, 360)
        XCTAssertEqual(result.specialTotal, 0, accuracy: 0.01)
        XCTAssertEqual(result.msciContributions, 216_385.835552, accuracy: 0.000_001)
        XCTAssertEqual(result.beatsMsciYear, 0)
        XCTAssertEqual(result.property40.property, 860_179.878264, accuracy: 0.000_001)
        XCTAssertEqual(result.property40.msci, 883_932.524346, accuracy: 0.000_001)
    }

    func testPositiveCashflowUsesSpecialRepaymentAndInvestsRemainingSurplus() {
        var input = Self.baseline
        input.price = 180_000
        input.rent = 1_500
        input.equity = 50_000

        let result = InvestmentCalculator.calculate(input)

        XCTAssertEqual(result.loan, 150_826, accuracy: 0.01)
        XCTAssertEqual(result.monthlyLeft, 430.773585, accuracy: 0.000_001)
        XCTAssertEqual(result.payoffMonth, 151)
        XCTAssertEqual(result.specialTotal, 85_473.487384, accuracy: 0.000_001)
        XCTAssertEqual(result.surplusInvested, 632_573.116797, accuracy: 0.000_001)
        XCTAssertEqual(result.msciContributions, 0, accuracy: 0.01)
        XCTAssertEqual(result.subsidy.negativeMonths, 0)
        XCTAssertEqual(result.beatsMsciYear, 3)
        XCTAssertEqual(result.property40.property, 1_644_150.905468, accuracy: 0.000_001)
    }

    func testZeroInterestFallsBackToStraightLinePayment() {
        var input = Self.baseline
        input.interest = 0

        let result = InvestmentCalculator.calculate(input)

        XCTAssertEqual(result.monthlyPayment, 929.75, accuracy: 0.000_001)
        XCTAssertEqual(result.fullInterest, 0, accuracy: 0.01)
        XCTAssertEqual(result.payoffMonth, 339)
        XCTAssertEqual(result.specialTotal, 20_233.530620, accuracy: 0.000_001)
        XCTAssertEqual(result.subsidy.negativeMonths, 183)
        XCTAssertEqual(result.subsidy.firstPositiveMonth, 184)
    }

    func testRentEstimateUsesKnownCityAndConditionMultiplier() {
        XCTAssertEqual(
            RentEstimate.estimatePerSquareMeter(city: "Berlin", condition: .good),
            15.0,
            accuracy: 0.000_001
        )
        XCTAssertEqual(
            RentEstimate.estimatePerSquareMeter(city: "Unbekannt", condition: .luxury),
            12.6,
            accuracy: 0.000_001
        )
    }

    private static let baseline = CalculatorInput(
        price: 300_000,
        rent: 1_050,
        equity: 0,
        modernization: 0,
        loanYears: 30,
        taxRate: 6.0,
        interest: 3.7,
        broker: 3.57,
        notary: 2.0,
        nonRecoverable: 180,
        vacancy: 3,
        management: 30,
        reserve: 120,
        extraMonthly: 0,
        valueGrowth: 2.0,
        rentGrowth: 2.0,
        costGrowth: 2.0
    )
}

