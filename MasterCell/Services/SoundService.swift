import AudioToolbox

/// Sons système légers (MVP sans assets audio externes).
enum SoundService {
    static func playMerge(level: Int) {
        let base: SystemSoundID = 1104
        AudioServicesPlaySystemSound(base + SystemSoundID(min(level, 3)))
    }

    static func playTap() {
        AudioServicesPlaySystemSound(1105)
    }

    static func playWaveComplete() {
        AudioServicesPlaySystemSound(1025)
    }

    static func playDefeat() {
        AudioServicesPlaySystemSound(1053)
    }
}
