import Foundation
#if canImport(UIKit)
import UIKit
#endif

final class KidsHaptics {
    static let shared = KidsHaptics()

    var isEnabled: Bool {
        get {
            if UserDefaults.standard.object(forKey: "TreehouseEscape.haptics") == nil { return true }
            return UserDefaults.standard.bool(forKey: "TreehouseEscape.haptics")
        }
        set {
            UserDefaults.standard.set(newValue, forKey: "TreehouseEscape.haptics")
        }
    }

    private init() {}

    func pop() {
        #if canImport(UIKit)
        guard isEnabled else { return }
        let gen = UIImpactFeedbackGenerator(style: .light)
        gen.prepare()
        gen.impactOccurred(intensity: 0.75)
        #endif
    }

    func tick() {
        #if canImport(UIKit)
        guard isEnabled else { return }
        let gen = UISelectionFeedbackGenerator()
        gen.prepare()
        gen.selectionChanged()
        #endif
    }

    func cheer() {
        #if canImport(UIKit)
        guard isEnabled else { return }
        let gen = UINotificationFeedbackGenerator()
        gen.prepare()
        gen.notificationOccurred(.success)
        #endif
    }

    func boing() {
        #if canImport(UIKit)
        guard isEnabled else { return }
        let gen = UINotificationFeedbackGenerator()
        gen.prepare()
        gen.notificationOccurred(.warning)
        #endif
    }
}
