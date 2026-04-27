import Foundation

extension ParallaxVault {
    private var hapticsKey: String { "auric.settings.haptics" }
    private var sfxKey: String { "auric.settings.sfx" }

    var isHapticsAwakened: Bool {
        get {
            if omen.object(forKey: hapticsKey) == nil { return true }
            return omen.bool(forKey: hapticsKey)
        }
        set { omen.set(newValue, forKey: hapticsKey) }
    }

    var isSfxAwakened: Bool {
        get {
            if omen.object(forKey: sfxKey) == nil { return true }
            return omen.bool(forKey: sfxKey)
        }
        set { omen.set(newValue, forKey: sfxKey) }
    }
}
