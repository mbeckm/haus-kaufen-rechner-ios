import UIKit

enum HapticClient {
    static func keypadTap() {
        impact(.light)
    }

    static func validAdvance() {
        impact(.light)
    }

    static func selectionTick() {
        impact(.light)
    }

    static func savedDealSuccess() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    static func invalidAction() {
        UINotificationFeedbackGenerator().notificationOccurred(.warning)
    }

    private static func impact(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
        UIImpactFeedbackGenerator(style: style).impactOccurred()
    }
}

