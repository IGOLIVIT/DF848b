//
//  RelicModel.swift
//  DF848b
//

import Foundation

enum RelicType: String, CaseIterable, Codable {
    case relicShard = "Relic Shard"
    case glyphSeal = "Glyph Seal"
    case starPetal = "Star Petal"
    
    var displayName: String {
        rawValue
    }
    
    var lore: String {
        switch self {
        case .relicShard:
            return "Fragments of ancient power, scattered across the gardens. Each shard pulses with residual energy from the first Orb travelers."
        case .glyphSeal:
            return "Mystical symbols that once sealed the gates between realms. Collecting them reveals hidden pathways in the deeper gardens."
        case .starPetal:
            return "Crystalline petals that fell from the cosmic trees. They grant the Orb enhanced perception of the garden's flow."
        }
    }
    
    var icon: String {
        switch self {
        case .relicShard: return "sparkles"
        case .glyphSeal: return "seal"
        case .starPetal: return "star.circle"
        }
    }
}

struct RelicCollection: Codable {
    var relicShards: Int = 0
    var glyphSeals: Int = 0
    var starPetals: Int = 0
    
    mutating func add(_ type: RelicType, count: Int = 1) {
        switch type {
        case .relicShard: relicShards += count
        case .glyphSeal: glyphSeals += count
        case .starPetal: starPetals += count
        }
    }
    
    func count(for type: RelicType) -> Int {
        switch type {
        case .relicShard: return relicShards
        case .glyphSeal: return glyphSeals
        case .starPetal: return starPetals
        }
    }
    
    var total: Int {
        relicShards + glyphSeals + starPetals
    }
}
