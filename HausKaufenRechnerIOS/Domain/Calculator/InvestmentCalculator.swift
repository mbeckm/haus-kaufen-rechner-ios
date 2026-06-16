import Foundation

enum InvestmentCalculator {
    static let msciReturn = 5.0
    static let specialRepaymentRate = 5.0
    static let exitCostRate = 2.0

    static func calculate(_ values: CalculatorInput) -> CalculatorResult {
        let tax = values.price * (values.taxRate / 100)
        let broker = values.price * (values.broker / 100)
        let notary = values.price * (values.notary / 100)
        let closing = tax + broker + notary
        let totalNeed = values.price + closing + values.modernization
        let loan = max(0, totalNeed - values.equity)
        let monthlyPayment = calculateAnnuityPayment(
            loan: loan,
            annualInterest: values.interest,
            years: values.loanYears
        )
        let monthlyInterest = loan * (values.interest / 100) / 12
        let vacancyCost = values.rent * (values.vacancy / 100)
        let monthlyCosts = values.nonRecoverable
            + values.management
            + values.reserve
            + values.extraMonthly
            + vacancyCost
        let projection = buildProjection(
            values: values,
            loan: loan,
            monthlyPayment: monthlyPayment,
            monthlyCosts: monthlyCosts
        )
        let monthlyLeft = projection.monthlyRows.first?.monthlyCashflow
            ?? values.rent - monthlyCosts - monthlyPayment
        let firstPayment = projection.monthlyRows.first?.payment ?? monthlyPayment
        let totalMonthlyCost = firstPayment + monthlyCosts
        let netRent = values.rent - monthlyCosts

        return CalculatorResult(
            tax: tax,
            brokerCost: broker,
            notaryCost: notary,
            closing: closing,
            extraPurchaseCosts: closing + values.modernization,
            totalNeed: totalNeed,
            loan: loan,
            monthlyPayment: monthlyPayment,
            monthlyInterest: monthlyInterest,
            vacancyCost: vacancyCost,
            monthlyCosts: monthlyCosts,
            totalMonthlyCost: totalMonthlyCost,
            netRent: netRent,
            monthlyLeft: monthlyLeft,
            balance10: projection.balance10,
            fullInterest: projection.fullInterest,
            payoffMonth: projection.payoffMonth,
            specialTotal: projection.specialTotal,
            surplusInvested: projection.surplusInvested,
            msciContributions: projection.msciContributions,
            subsidy: findSubsidyStats(projection.monthlyRows),
            beatsMsciYear: findMsciBeatYear(projection.timeline),
            timeline: projection.timeline
        )
    }

    static func calculateAnnuityPayment(
        loan: Double,
        annualInterest: Double,
        years: Double
    ) -> Double {
        guard loan > 0, years > 0 else { return 0 }
        let months = max(1, Int((years * 12).rounded()))
        let monthlyRate = annualInterest / 100 / 12
        guard monthlyRate != 0 else {
            return loan / Double(months)
        }
        let growth = pow(1 + monthlyRate, Double(months))
        return loan * (monthlyRate * growth) / (growth - 1)
    }

    static func compound(start: Double, yearlyPercent: Double, years: Double) -> Double {
        start * pow(1 + yearlyPercent / 100, years)
    }

    private static func buildProjection(
        values: CalculatorInput,
        loan: Double,
        monthlyPayment: Double,
        monthlyCosts: Double
    ) -> (
        timeline: [ProjectionRow],
        monthlyRows: [MonthlyProjectionRow],
        balance10: Double,
        fullInterest: Double,
        payoffMonth: Int,
        specialTotal: Double,
        surplusInvested: Double,
        msciContributions: Double
    ) {
        let maxMonths = 40 * 12
        let monthlyRate = values.interest / 100 / 12
        let monthlyReturn = pow(1 + msciReturn / 100, 1.0 / 12.0) - 1
        let annualSpecialLimit = loan * (specialRepaymentRate / 100)
        var balance = loan
        var fullInterest = 0.0
        var specialTotal = 0.0
        var specialThisYear = 0.0
        var investedSurplus = 0.0
        var surplusInvested = 0.0
        var msciWealth = values.equity
        var msciContributions = 0.0
        var cumulativeDeficit = 0.0
        var cumulativeSurplus = 0.0
        var cashFlow = 0.0
        var balance10 = loan
        var payoffMonth = loan > 0 ? 0 : 0
        var monthlyRows: [MonthlyProjectionRow] = []
        var timeline: [ProjectionRow] = []

        let initialMonthlyCashflow = values.rent - monthlyCosts - (loan > 0 ? monthlyPayment : 0)
        timeline.append(makeProjectionRow(
            year: 0,
            values: values,
            loan: loan,
            balance: balance,
            investedSurplus: investedSurplus,
            msciWealth: msciWealth,
            cumulativeDeficit: cumulativeDeficit,
            cumulativeSurplus: cumulativeSurplus,
            cashFlow: cashFlow,
            specialTotal: specialTotal,
            monthlyCashflow: initialMonthlyCashflow
        ))

        for month in 1...maxMonths {
            if (month - 1) % 12 == 0 {
                specialThisYear = 0
            }

            investedSurplus *= 1 + monthlyReturn
            msciWealth *= 1 + monthlyReturn

            let years = Double(month - 1) / 12.0
            let rent = compound(start: values.rent, yearlyPercent: values.rentGrowth, years: years)
            let costs = compound(start: monthlyCosts, yearlyPercent: values.costGrowth, years: years)
            var payment = 0.0

            if balance > 0 {
                let interestPart = balance * monthlyRate
                let amountDue = balance + interestPart
                payment = min(monthlyPayment, amountDue)
                fullInterest += interestPart
                balance = max(0, amountDue - payment)
                if balance == 0, payoffMonth == 0 {
                    payoffMonth = month
                }
            }

            let monthlyCashflow = rent - costs - payment
            cashFlow += monthlyCashflow

            if monthlyCashflow < 0 {
                let deficit = abs(monthlyCashflow)
                cumulativeDeficit += deficit
                msciWealth += deficit
                msciContributions += deficit
            } else {
                var remainingSurplus = monthlyCashflow
                cumulativeSurplus += monthlyCashflow

                if balance > 0, annualSpecialLimit > 0 {
                    let specialRoom = max(0, annualSpecialLimit - specialThisYear)
                    let specialPayment = min(remainingSurplus, specialRoom, balance)
                    balance = max(0, balance - specialPayment)
                    specialThisYear += specialPayment
                    specialTotal += specialPayment
                    remainingSurplus -= specialPayment
                    if balance == 0, payoffMonth == 0 {
                        payoffMonth = month
                    }
                }

                if remainingSurplus > 0 {
                    investedSurplus += remainingSurplus
                    surplusInvested += remainingSurplus
                }
            }

            monthlyRows.append(MonthlyProjectionRow(
                month: month,
                year: Double(month) / 12.0,
                balance: balance,
                payment: payment,
                rent: rent,
                costs: costs,
                monthlyCashflow: monthlyCashflow,
                cumulativeDeficit: cumulativeDeficit,
                cumulativeSurplus: cumulativeSurplus,
                specialTotal: specialTotal,
                investedSurplus: investedSurplus,
                msciWealth: msciWealth
            ))

            if month == 120 {
                balance10 = balance
            }

            if month % 12 == 0 {
                timeline.append(makeProjectionRow(
                    year: month / 12,
                    values: values,
                    loan: loan,
                    balance: balance,
                    investedSurplus: investedSurplus,
                    msciWealth: msciWealth,
                    cumulativeDeficit: cumulativeDeficit,
                    cumulativeSurplus: cumulativeSurplus,
                    cashFlow: cashFlow,
                    specialTotal: specialTotal,
                    monthlyCashflow: monthlyCashflow
                ))
            }
        }

        if loan > 0, payoffMonth == 0 {
            payoffMonth = maxMonths
        }

        return (
            timeline,
            monthlyRows,
            balance10,
            fullInterest,
            payoffMonth,
            specialTotal,
            surplusInvested,
            msciContributions
        )
    }

    private static func makeProjectionRow(
        year: Int,
        values: CalculatorInput,
        loan: Double,
        balance: Double,
        investedSurplus: Double,
        msciWealth: Double,
        cumulativeDeficit: Double,
        cumulativeSurplus: Double,
        cashFlow: Double,
        specialTotal: Double,
        monthlyCashflow: Double
    ) -> ProjectionRow {
        let yearDouble = Double(year)
        let propertyValue = compound(
            start: values.price,
            yearlyPercent: values.valueGrowth,
            years: yearDouble
        )
        let exitCosts = propertyValue * (exitCostRate / 100)
        let propertyValueAfterSale = propertyValue - exitCosts
        let debtFreeCapital = propertyValueAfterSale - balance
        let propertyWealth = debtFreeCapital + investedSurplus

        return ProjectionRow(
            year: year,
            property: propertyWealth,
            msci: max(0, msciWealth),
            propertyValue: propertyValue,
            propertyValueAfterSale: propertyValueAfterSale,
            exitCosts: exitCosts,
            debtFreeCapital: debtFreeCapital,
            investedSurplus: investedSurplus,
            cashFlow: cashFlow,
            cumulativeDeficit: cumulativeDeficit,
            cumulativeSurplus: cumulativeSurplus,
            principalPaid: max(0, loan - balance),
            propertyGrowth: propertyValue - values.price,
            balance: balance,
            specialTotal: specialTotal,
            monthlyCashflow: monthlyCashflow
        )
    }

    private static func findSubsidyStats(_ monthlyRows: [MonthlyProjectionRow]) -> SubsidyStats {
        var total = 0.0
        var negativeMonths = 0
        var firstPositiveMonth = 0

        for row in monthlyRows {
            if row.monthlyCashflow >= 0 {
                firstPositiveMonth = row.month
                break
            }
            total += abs(row.monthlyCashflow)
            negativeMonths = row.month
        }

        if negativeMonths == 0 {
            return SubsidyStats(total: 0, negativeMonths: 0, firstPositiveMonth: 1)
        }

        if firstPositiveMonth == 0 {
            return SubsidyStats(total: total, negativeMonths: negativeMonths, firstPositiveMonth: 0)
        }

        return SubsidyStats(
            total: total,
            negativeMonths: negativeMonths,
            firstPositiveMonth: firstPositiveMonth
        )
    }

    private static func findMsciBeatYear(_ timeline: [ProjectionRow]) -> Int {
        for row in timeline where row.year > 0 && row.property >= row.msci {
            return row.year
        }
        return 0
    }
}

