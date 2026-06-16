import SwiftUI

struct GuidedInputView: View {
    @State private var draft = GuidedInputDraft()
    @State private var stepIndex = 0
    @State private var rentMode: RentInputMode = .total
    @State private var result: CalculatorResult?

    private var steps: [InputStep] {
        InputFlowFactory.steps(for: rentMode)
    }

    private var currentStep: InputStep {
        steps[min(stepIndex, steps.count - 1)]
    }

    private var currentValue: String {
        draft.value(for: currentStep.key)
    }

    private var isCurrentStepValid: Bool {
        !currentStep.required || draft.number(for: currentStep.key) > 0
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.paper.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 18) {
                        progress
                        questionCard

                        if let result {
                            ResultPreviewCard(result: result)
                                .transition(.scale.combined(with: .opacity))
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.vertical, 20)
                }
            }
            .navigationTitle("Haus Kaufen")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var progress: some View {
        ProgressView(value: Double(stepIndex + 1), total: Double(steps.count))
            .progressViewStyle(.linear)
            .accessibilityLabel("Fortschritt")
            .accessibilityValue("\(stepIndex + 1) von \(steps.count)")
    }

    private var questionCard: some View {
        VStack(spacing: 18) {
            VStack(spacing: 10) {
                Text(currentStep.question)
                    .font(.system(size: 34, weight: .black, design: .rounded))
                    .foregroundStyle(AppTheme.ink)
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.76)

                if currentStep.key == .rent || currentStep.key == .rentArea || currentStep.key == .rentPerSquareMeter {
                    Picker("Mieteingabe", selection: $rentMode) {
                        ForEach(RentInputMode.allCases) { mode in
                            Text(mode.label).tag(mode)
                        }
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: rentMode) { _, _ in
                        HapticClient.selectionTick()
                        stepIndex = min(stepIndex, steps.count - 1)
                    }
                }
            }

            KeypadValueDisplay(step: currentStep, value: currentValue)

            NumberPad(
                kind: currentStep.kind,
                onDigit: appendDigit,
                onDelete: deleteDigit,
                onClear: clearValue
            )

            HStack(spacing: 12) {
                Button {
                    guard stepIndex > 0 else { return }
                    HapticClient.validAdvance()
                    result = nil
                    stepIndex -= 1
                } label: {
                    Label("Zurueck", systemImage: "chevron.left")
                }
                .buttonStyle(SecondaryFlowButtonStyle())
                .disabled(stepIndex == 0)

                Button {
                    advance()
                } label: {
                    Label(stepIndex == steps.count - 1 ? "Auswerten" : "Weiter", systemImage: "arrow.right")
                        .labelStyle(.titleAndIcon)
                }
                .buttonStyle(PrimaryFlowButtonStyle())
                .disabled(!isCurrentStepValid)
            }
        }
        .padding(18)
        .background(AppTheme.card, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(.black.opacity(0.06))
        )
    }

    private func appendDigit(_ digit: String) {
        HapticClient.keypadTap()
        var next = draft.value(for: currentStep.key)
        switch currentStep.kind {
        case .decimal:
            next = appendDecimal(current: next, digit: digit)
        case .years:
            let raw = (next.filter(\.isNumber) + digit).prefix(2)
            let clamped = min(60, max(1, Int(raw) ?? 1))
            next = "\(clamped)"
        case .money, .area:
            let raw = String((next.filter(\.isNumber) + digit).prefix(currentStep.kind == .area ? 5 : 9))
            next = NumberFormatterHelpers.integerInput(Double(raw) ?? 0)
        }
        draft.setValue(next, for: currentStep.key)
        result = nil
    }

    private func appendDecimal(current: String, digit: String) -> String {
        if digit == "," {
            return current.contains(",") ? current : (current.isEmpty ? "0," : current + ",")
        }

        let parts = current.split(separator: ",", omittingEmptySubsequences: false)
        if current.contains(",") {
            let decimals = parts.count > 1 ? String(parts[1]) : ""
            guard decimals.count < 2 else { return current }
            return current + digit
        }

        let integer = String((current.filter(\.isNumber) + digit).prefix(4))
        return integer
    }

    private func deleteDigit() {
        HapticClient.keypadTap()
        let current = draft.value(for: currentStep.key)
        let next: String
        if currentStep.kind == .decimal {
            next = String(current.dropLast())
        } else {
            let raw = String(current.filter(\.isNumber).dropLast())
            next = currentStep.kind == .years ? raw : NumberFormatterHelpers.integerInput(Double(raw) ?? 0)
        }
        draft.setValue(next, for: currentStep.key)
        result = nil
    }

    private func clearValue() {
        HapticClient.keypadTap()
        draft.setValue(currentStep.key == .modernization ? "0" : "", for: currentStep.key)
        result = nil
    }

    private func advance() {
        guard isCurrentStepValid else {
            HapticClient.invalidAction()
            return
        }

        HapticClient.validAdvance()

        if stepIndex == steps.count - 1 {
            withAnimation(.spring(duration: 0.35)) {
                result = InvestmentCalculator.calculate(draft.calculatorInput())
            }
        } else {
            withAnimation(.snappy(duration: 0.2)) {
                stepIndex += 1
            }
        }
    }
}

private struct KeypadValueDisplay: View {
    var step: InputStep
    var value: String

    private var unit: String {
        switch step.kind {
        case .money: "EUR"
        case .area: "m2"
        case .decimal: "EUR/m2"
        case .years: "Jahre"
        }
    }

    var body: some View {
        VStack(spacing: 8) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(value.isEmpty ? step.placeholder : value)
                    .font(.system(size: 48, weight: .black, design: .rounded))
                    .foregroundStyle(value.isEmpty ? AppTheme.ink.opacity(0.18) : AppTheme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.45)
                    .monospacedDigit()

                Text(unit)
                    .font(.system(size: 17, weight: .heavy, design: .rounded))
                    .foregroundStyle(AppTheme.mutedInk)
            }
            .frame(maxWidth: .infinity, minHeight: 86)

            Text(step.label)
                .font(.subheadline.weight(.heavy))
                .foregroundStyle(AppTheme.mutedInk)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 18)
        .background(AppTheme.paper, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}

private struct NumberPad: View {
    var kind: InputKind
    var onDigit: (String) -> Void
    var onDelete: () -> Void
    var onClear: () -> Void

    private var keys: [String] {
        kind == .decimal
            ? ["1", "2", "3", "4", "5", "6", "7", "8", "9", ",", "0", "delete"]
            : ["1", "2", "3", "4", "5", "6", "7", "8", "9", "clear", "0", "delete"]
    }

    var body: some View {
        Grid(horizontalSpacing: 10, verticalSpacing: 10) {
            ForEach(0..<4, id: \.self) { row in
                GridRow {
                    ForEach(0..<3, id: \.self) { column in
                        let key = keys[row * 3 + column]
                        Button {
                            handle(key)
                        } label: {
                            label(for: key)
                                .frame(maxWidth: .infinity, minHeight: 58)
                        }
                        .buttonStyle(KeyButtonStyle(isUtility: key == "," || key == "clear" || key == "delete"))
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func label(for key: String) -> some View {
        switch key {
        case "delete":
            Image(systemName: "delete.left")
                .font(.title3.weight(.bold))
        case "clear":
            Text("C")
                .font(.title2.weight(.black))
        default:
            Text(key)
                .font(.title2.weight(.black))
        }
    }

    private func handle(_ key: String) {
        switch key {
        case "delete": onDelete()
        case "clear": onClear()
        default: onDigit(key)
        }
    }
}

private struct ResultPreviewCard: View {
    var result: CalculatorResult

    private var carries: Bool {
        result.monthlyLeft >= 0
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(carries ? "Wohnung traegt sich selbst" : "Wohnung traegt sich nicht selbst")
                .font(.title2.weight(.black))

            VStack(alignment: .leading, spacing: 4) {
                Text(carries ? "Ueberschuss pro Monat" : "Zuzahlung pro Monat")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.white.opacity(0.72))

                Text(NumberFormatterHelpers.euro(result.monthlyLeft, signed: true))
                    .font(.system(size: 42, weight: .black, design: .rounded))
                    .monospacedDigit()
            }

            Divider().overlay(.white.opacity(0.28))

            VStack(spacing: 8) {
                metric("Kredit am Start", result.loan)
                metric("Bankrate", result.monthlyPayment)
                metric("Laufende Kosten", result.monthlyCosts)
                metric("Restschuld nach 10 Jahren", result.balance10)
            }
        }
        .foregroundStyle(.white)
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(carries ? AppTheme.success : AppTheme.danger, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
    }

    private func metric(_ label: String, _ value: Double) -> some View {
        HStack {
            Text(label)
                .foregroundStyle(.white.opacity(0.72))
            Spacer()
            Text(NumberFormatterHelpers.euro(value))
                .fontWeight(.black)
                .monospacedDigit()
        }
        .font(.subheadline)
    }
}

private struct PrimaryFlowButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline.weight(.black))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(AppTheme.ink, in: Capsule())
            .opacity(configuration.isPressed ? 0.82 : 1)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
    }
}

private struct SecondaryFlowButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline.weight(.black))
            .foregroundStyle(AppTheme.ink.opacity(isEnabled ? 0.8 : 0.25))
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(AppTheme.paper, in: Capsule())
            .opacity(configuration.isPressed ? 0.82 : 1)
    }
}

private struct KeyButtonStyle: ButtonStyle {
    var isUtility: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(isUtility ? AppTheme.accent : AppTheme.ink)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(isUtility ? AppTheme.accent.opacity(0.10) : Color.black.opacity(0.045))
            )
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
    }
}

#Preview("Guided Input") {
    GuidedInputView()
}

