import Foundation

enum InputKind {
    case money
    case area
    case decimal
    case years
}

struct InputStep: Identifiable, Equatable {
    var id: Key { key }
    var key: Key
    var label: String
    var question: String
    var kind: InputKind
    var placeholder: String
    var required: Bool

    enum Key: String {
        case price
        case modernization
        case rent
        case rentArea
        case rentPerSquareMeter
        case equity
        case loanYears
    }
}

enum RentInputMode: String, CaseIterable, Identifiable {
    case total
    case squareMeter

    var id: String { rawValue }

    var label: String {
        switch self {
        case .total: "Gesamt"
        case .squareMeter: "m2-Rechnung"
        }
    }
}

enum InputFlowFactory {
    static func steps(for rentMode: RentInputMode) -> [InputStep] {
        [
            InputStep(key: .price, label: "Kaufpreis", question: "Was kostet die Wohnung?", kind: .money, placeholder: "300.000", required: true),
            InputStep(key: .modernization, label: "Modernisierung", question: "Modernisierung?", kind: .money, placeholder: "0", required: false)
        ]
        + rentSteps(for: rentMode)
        + [
            InputStep(key: .equity, label: "Eigenkapital", question: "Wie viel Eigenkapital?", kind: .money, placeholder: "0", required: false),
            InputStep(key: .loanYears, label: "Kreditlaufzeit", question: "Kreditlaufzeit?", kind: .years, placeholder: "30", required: true)
        ]
    }

    private static func rentSteps(for rentMode: RentInputMode) -> [InputStep] {
        switch rentMode {
        case .total:
            [
                InputStep(key: .rent, label: "Kaltmiete pro Monat", question: "Kaltmiete pro Monat?", kind: .money, placeholder: "1.050", required: true)
            ]
        case .squareMeter:
            [
                InputStep(key: .rentArea, label: "Wohnflaeche", question: "Wie viel Wohnflaeche?", kind: .area, placeholder: "70", required: true),
                InputStep(key: .rentPerSquareMeter, label: "Miete pro m2", question: "Miete pro m2?", kind: .decimal, placeholder: "15,00", required: true)
            ]
        }
    }
}

struct GuidedInputDraft: Equatable {
    var price = ""
    var modernization = "0"
    var rent = ""
    var rentArea = ""
    var rentPerSquareMeter = ""
    var equity = ""
    var loanYears = "30"

    func value(for key: InputStep.Key) -> String {
        switch key {
        case .price: price
        case .modernization: modernization
        case .rent: rent
        case .rentArea: rentArea
        case .rentPerSquareMeter: rentPerSquareMeter
        case .equity: equity
        case .loanYears: loanYears
        }
    }

    mutating func setValue(_ value: String, for key: InputStep.Key) {
        switch key {
        case .price: price = value
        case .modernization: modernization = value
        case .rent: rent = value
        case .rentArea:
            rentArea = value
            updateDerivedRent()
        case .rentPerSquareMeter:
            rentPerSquareMeter = value
            updateDerivedRent()
        case .equity: equity = value
        case .loanYears: loanYears = value
        }
    }

    func number(for key: InputStep.Key) -> Double {
        NumberFormatterHelpers.formNumber(value(for: key))
    }

    func calculatorInput() -> CalculatorInput {
        var input = CalculatorInput.webDefaults
        input.price = number(for: .price)
        input.modernization = number(for: .modernization)
        input.rent = number(for: .rent)
        input.equity = number(for: .equity)
        input.loanYears = number(for: .loanYears)
        return input
    }

    private mutating func updateDerivedRent() {
        let area = number(for: .rentArea)
        let rentPerSquareMeter = number(for: .rentPerSquareMeter)
        guard area > 0, rentPerSquareMeter > 0 else {
            rent = ""
            return
        }
        rent = NumberFormatterHelpers.integerInput(area * rentPerSquareMeter)
    }
}

enum NumberFormatterHelpers {
    static func formNumber(_ input: String) -> Double {
        let cleaned = input
            .replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: "EUR", with: "")
            .replacingOccurrences(of: "%", with: "")
            .replacingOccurrences(of: ".", with: "")
            .replacingOccurrences(of: ",", with: ".")
        return Double(cleaned) ?? 0
    }

    static func integerInput(_ value: Double) -> String {
        guard value > 0 else { return "" }
        return integerFormatter.string(from: NSNumber(value: value.rounded())) ?? "\(Int(value.rounded()))"
    }

    static func euro(_ value: Double, signed: Bool = false) -> String {
        let amount = abs(value)
        let formatted = currencyFormatter.string(from: NSNumber(value: amount)) ?? "\(Int(amount.rounded())) EUR"
        guard signed else { return formatted }
        if value > 0 { return "+\(formatted)" }
        if value < 0 { return "-\(formatted)" }
        return formatted
    }

    static let integerFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: "de_DE")
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 0
        return formatter
    }()

    private static let currencyFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: "de_DE")
        formatter.numberStyle = .currency
        formatter.currencyCode = "EUR"
        formatter.maximumFractionDigits = 0
        return formatter
    }()
}

