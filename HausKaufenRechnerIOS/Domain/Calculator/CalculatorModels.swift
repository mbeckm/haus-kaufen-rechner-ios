import Foundation

struct CalculatorInput: Equatable {
    var price: Double
    var rent: Double
    var equity: Double
    var modernization: Double
    var loanYears: Double
    var taxRate: Double
    var interest: Double
    var broker: Double
    var notary: Double
    var nonRecoverable: Double
    var vacancy: Double
    var management: Double
    var reserve: Double
    var extraMonthly: Double
    var valueGrowth: Double
    var rentGrowth: Double
    var costGrowth: Double

    static let webDefaults = CalculatorInput(
        price: 0,
        rent: 0,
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

struct CalculatorResult: Equatable {
    var tax: Double
    var brokerCost: Double
    var notaryCost: Double
    var closing: Double
    var extraPurchaseCosts: Double
    var totalNeed: Double
    var loan: Double
    var monthlyPayment: Double
    var monthlyInterest: Double
    var vacancyCost: Double
    var monthlyCosts: Double
    var totalMonthlyCost: Double
    var netRent: Double
    var monthlyLeft: Double
    var balance10: Double
    var fullInterest: Double
    var payoffMonth: Int
    var specialTotal: Double
    var surplusInvested: Double
    var msciContributions: Double
    var subsidy: SubsidyStats
    var beatsMsciYear: Int
    var timeline: [ProjectionRow]

    var property40: ProjectionRow {
        timeline.last ?? .empty
    }
}

struct SubsidyStats: Equatable {
    var total: Double
    var negativeMonths: Int
    var firstPositiveMonth: Int

    var positiveYearText: String {
        guard negativeMonths > 0 else { return "sofort" }
        guard firstPositiveMonth > 0 else { return "40+ Jahre" }
        let years = Int(ceil(Double(firstPositiveMonth) / 12.0))
        return years == 1 ? "1 Jahr" : "\(years) Jahre"
    }
}

struct ProjectionRow: Equatable, Identifiable {
    var id: Int { year }
    var year: Int
    var property: Double
    var msci: Double
    var propertyValue: Double
    var propertyValueAfterSale: Double
    var exitCosts: Double
    var debtFreeCapital: Double
    var investedSurplus: Double
    var cashFlow: Double
    var cumulativeDeficit: Double
    var cumulativeSurplus: Double
    var principalPaid: Double
    var propertyGrowth: Double
    var balance: Double
    var specialTotal: Double
    var monthlyCashflow: Double

    static let empty = ProjectionRow(
        year: 0,
        property: 0,
        msci: 0,
        propertyValue: 0,
        propertyValueAfterSale: 0,
        exitCosts: 0,
        debtFreeCapital: 0,
        investedSurplus: 0,
        cashFlow: 0,
        cumulativeDeficit: 0,
        cumulativeSurplus: 0,
        principalPaid: 0,
        propertyGrowth: 0,
        balance: 0,
        specialTotal: 0,
        monthlyCashflow: 0
    )
}

struct MonthlyProjectionRow: Equatable {
    var month: Int
    var year: Double
    var balance: Double
    var payment: Double
    var rent: Double
    var costs: Double
    var monthlyCashflow: Double
    var cumulativeDeficit: Double
    var cumulativeSurplus: Double
    var specialTotal: Double
    var investedSurplus: Double
    var msciWealth: Double
}

