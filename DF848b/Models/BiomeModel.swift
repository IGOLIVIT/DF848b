//
//  BiomeModel.swift
//  DF848b
//

import Foundation

enum Biome: String, CaseIterable, Identifiable {
    case cosmicHall = "Cosmic Hall"
    case neonRuins = "Neon Ruins"
    case frostPrism = "Frost Prism"
    case emberArchive = "Ember Archive"
    
    var id: String { rawValue }
    
    var displayName: String {
        rawValue
    }
    
    var description: String {
        switch self {
        case .cosmicHall:
            return "A vast chamber where stars are born. The first gardens discovered by the Orb."
        case .neonRuins:
            return "Ancient structures glowing with residual energy. The most challenging paths await here."
        case .frostPrism:
            return "Crystalline gardens where light refracts into impossible angles. Precision is key."
        case .emberArchive:
            return "A library of fire and knowledge. The final test for true masters."
        }
    }
    
    var unlockRequirement: Int {
        switch self {
        case .cosmicHall: return 0
        case .neonRuins: return 12
        case .frostPrism: return 24
        case .emberArchive: return 36
        }
    }
    
    var color: String {
        switch self {
        case .cosmicHall: return "PrimaryAccent"
        case .neonRuins: return "SecondaryAccent"
        case .frostPrism: return "PrimaryAccent"
        case .emberArchive: return "GlowGold"
        }
    }
}
