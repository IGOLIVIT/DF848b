//
//  Difficulty.swift
//  DF848b
//

import Foundation

enum Difficulty: String, CaseIterable, Codable {
    case calm = "Calm"
    case skilled = "Skilled"
    case expert = "Expert"
    
    var displayName: String {
        rawValue
    }
    
    var color: String {
        switch self {
        case .calm: return "PrimaryAccent"
        case .skilled: return "SecondaryAccent"
        case .expert: return "GlowGold"
        }
    }
}
