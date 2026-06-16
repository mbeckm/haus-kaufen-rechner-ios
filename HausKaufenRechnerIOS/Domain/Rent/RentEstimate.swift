import Foundation

enum RentCondition: String, CaseIterable, Identifiable {
    case basic
    case normal
    case good
    case veryGood = "very-good"
    case luxury

    var id: String { rawValue }

    var label: String {
        switch self {
        case .basic: "Einfach"
        case .normal: "Normal"
        case .good: "Gut"
        case .veryGood: "Sehr gut"
        case .luxury: "Luxus"
        }
    }

    var multiplier: Double {
        switch self {
        case .basic: 0.92
        case .normal: 1.0
        case .good: 1.07
        case .veryGood: 1.14
        case .luxury: 1.2
        }
    }
}

struct RentEstimateLocation: Equatable {
    var city: String
    var base: Double
    var known: Bool
}

enum RentEstimate {
    static let defaultBaseRent = 10.5

    static let cityBaseRents: [String: Double] = [
        "muenchen": 19.0,
        "frankfurt am main": 15.5,
        "frankfurt": 15.5,
        "berlin": 14.0,
        "stuttgart": 14.0,
        "hamburg": 13.5,
        "koeln": 13.0,
        "duesseldorf": 12.5,
        "wiesbaden": 12.0,
        "bonn": 11.5,
        "muenster": 11.5,
        "nuernberg": 11.0,
        "karlsruhe": 11.0,
        "augsburg": 11.0,
        "mannheim": 10.5,
        "hannover": 10.0,
        "bremen": 9.5,
        "leipzig": 9.0,
        "dresden": 9.0,
        "dortmund": 8.5,
        "bielefeld": 8.5,
        "essen": 8.0,
        "bochum": 8.0,
        "wuppertal": 8.0,
        "moenchengladbach": 8.0,
        "duisburg": 7.5,
        "gelsenkirchen": 7.0,
        "chemnitz": 7.0
    ]

    static func estimatePerSquareMeter(
        city: String,
        condition: RentCondition
    ) -> Double {
        let location = location(for: city)
        return roundToTenCents(location.base * condition.multiplier)
    }

    static func location(for city: String) -> RentEstimateLocation {
        let normalized = normalizeCity(city)
        if let base = cityBaseRents[normalized] {
            return RentEstimateLocation(city: city, base: base, known: true)
        }
        let plausibleCity = city.count <= 40 && city.rangeOfCharacter(from: .decimalDigits) == nil
            ? city
            : ""
        return RentEstimateLocation(city: plausibleCity, base: defaultBaseRent, known: false)
    }

    static func roundToTenCents(_ value: Double) -> Double {
        (value * 10).rounded() / 10
    }

    private static func normalizeCity(_ city: String) -> String {
        city
            .lowercased()
            .replacingOccurrences(of: "ß", with: "ss")
            .replacingOccurrences(of: "ä", with: "ae")
            .replacingOccurrences(of: "ö", with: "oe")
            .replacingOccurrences(of: "ü", with: "ue")
            .folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "de_DE"))
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
