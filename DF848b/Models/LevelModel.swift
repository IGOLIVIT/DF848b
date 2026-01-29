//
//  LevelModel.swift
//  DF848b
//

import Foundation
import CoreGraphics

struct LevelProgress: Codable, Identifiable {
    var id: Int
    var stars: Int = 0
    var bestTime: TimeInterval = 0
    var bestMoves: Int = 0
    var isUnlocked: Bool = false
    var relicsCollected: [RelicType: Int] = [:]
    
    init(id: Int, isUnlocked: Bool = false) {
        self.id = id
        self.isUnlocked = isUnlocked
    }
}

struct LevelObjective: Codable {
    var targetZone: Bool = true
    var relicCount: Int = 0
    var avoidVoid: Bool = false
    var timeLimit: TimeInterval? = nil
    var moveLimit: Int? = nil
    
    var description: String {
        var parts: [String] = []
        if targetZone {
            parts.append("Reach target zone")
        }
        if relicCount > 0 {
            parts.append("Collect \(relicCount) relic\(relicCount > 1 ? "s" : "")")
        }
        if avoidVoid {
            parts.append("Avoid void tiles")
        }
        if let timeLimit = timeLimit {
            parts.append("Finish in \(Int(timeLimit))s")
        }
        if let moveLimit = moveLimit {
            parts.append("Use ≤\(moveLimit) moves")
        }
        return parts.joined(separator: " • ")
    }
}

struct LevelLayout: Codable {
    var id: Int
    var difficulty: Difficulty
    var objective: LevelObjective
    var pegPositions: [CGPoint]
    var gatePositions: [CGPoint]
    var padPositions: [CGPoint]
    var wellPositions: [CGPoint]
    var targetZone: CGRect
    var voidTiles: [CGRect]
    var relicPositions: [CGPoint]
    var relicTypes: [RelicType]
    
    init(id: Int, difficulty: Difficulty, objective: LevelObjective) {
        self.id = id
        self.difficulty = difficulty
        self.objective = objective
        self.pegPositions = []
        self.gatePositions = []
        self.padPositions = []
        self.wellPositions = []
        self.targetZone = .zero
        self.voidTiles = []
        self.relicPositions = []
        self.relicTypes = []
    }
}
