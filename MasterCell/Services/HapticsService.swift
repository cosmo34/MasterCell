import UIKit

enum HapticsService {
    private static let light = UIImpactFeedbackGenerator(style: .light)
    private static let medium = UIImpactFeedbackGenerator(style: .medium)
    private static let heavy = UIImpactFeedbackGenerator(style: .heavy)

    static func merge() {
        medium.prepare()
        medium.impactOccurred(intensity: 0.9)
    }

    static func select() {
        light.prepare()
        light.impactOccurred(intensity: 0.5)
    }

    static func defeat() {
        heavy.prepare()
        heavy.impactOccurred()
    }

    static func waveComplete() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }
}
