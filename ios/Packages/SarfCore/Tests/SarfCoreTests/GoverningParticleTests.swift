// The governing particles: each one's Arabic and the mood it forces, typed out from meaning-service.js.

import Foundation
import Testing
@testable import SarfCore

@Suite("Governing particles")
struct GoverningParticleTests {
    /// لَنْ comes first and forces the naṣb; لَمْ forces the jazm.
    @Test func theTwoParticlesInRegistryOrder() {
        #expect(GoverningParticle.allCases == [.lan, .lam])
        #expect(GoverningParticle.lan.arabic == "لَنْ")
        #expect(GoverningParticle.lan.mood == .nasb)
        #expect(GoverningParticle.lam.arabic == "لَمْ")
        #expect(GoverningParticle.lam.mood == .jazm)
    }

    /// The marfūʿ is the muḍāriʿ with nothing before it, so no particle forces it.
    @Test func noParticleForcesTheMarfu() {
        #expect(GoverningParticle.allCases.allSatisfy { $0.mood != .raf })
    }

    /// Written the way the engine writes words, so a particle joined to a verb stays NFC.
    @Test func theArabicIsOneNFCWord() {
        for particle in GoverningParticle.allCases {
            let arabic = particle.arabic
            #expect(Array(arabic.unicodeScalars) == Array(arabic.precomposedStringWithCanonicalMapping.unicodeScalars),
                    "\(particle)")
            #expect(!arabic.contains(" "), "\(particle)")
        }
    }
}
