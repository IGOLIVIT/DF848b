//
//  LevelFactory.swift
//  DF848b
//

import Foundation
import CoreGraphics

class LevelFactory {
    static let shared = LevelFactory()
    
    private var layouts: [String: LevelLayout] = [:]
    
    private let designWidth: CGFloat = 390
    private let designHeight: CGFloat = 844
    private var targetZoneRect: CGRect {
        CGRect(x: designWidth * 0.4, y: designHeight - 80, width: 100, height: 60)
    }
    
    private init() {
        generateAllLevels()
    }
    
    func getLayout(difficulty: Difficulty, levelId: Int) -> LevelLayout? {
        let key = "\(difficulty.rawValue)-\(levelId)"
        return layouts[key]
    }
    
    private func generateAllLevels() {
        // Calm difficulty - 12 levels
        for i in 1...12 {
            let layout = generateCalmLevel(id: i)
            layouts["\(Difficulty.calm.rawValue)-\(i)"] = layout
        }
        
        // Skilled difficulty - 12 levels
        for i in 1...12 {
            let layout = generateSkilledLevel(id: i)
            layouts["\(Difficulty.skilled.rawValue)-\(i)"] = layout
        }
        
        // Expert difficulty - 12 levels
        for i in 1...12 {
            let layout = generateExpertLevel(id: i)
            layouts["\(Difficulty.expert.rawValue)-\(i)"] = layout
        }
    }
    
    private func generateCalmLevel(id: Int) -> LevelLayout {
        let screenWidth: CGFloat = 390
        let screenHeight: CGFloat = 844
        
        var layout = LevelLayout(
            id: id,
            difficulty: .calm,
            objective: LevelObjective(
                targetZone: true,
                relicCount: id <= 4 ? 1 : id <= 8 ? 2 : 3,
                avoidVoid: false,
                timeLimit: nil,
                moveLimit: nil
            )
        )
        
        // Obstacles block direct drop: orb launches at center top, target at center bottom.
        switch id {
        case 1:
            layout.pegPositions = [
                CGPoint(x: screenWidth * 0.5, y: screenHeight * 0.78),
                CGPoint(x: screenWidth * 0.35, y: screenHeight * 0.62),
                CGPoint(x: screenWidth * 0.65, y: screenHeight * 0.62),
                CGPoint(x: screenWidth * 0.5, y: screenHeight * 0.45),
                CGPoint(x: screenWidth * 0.25, y: screenHeight * 0.32),
                CGPoint(x: screenWidth * 0.75, y: screenHeight * 0.32)
            ]
            layout.targetZone = targetZoneRect
            layout.relicPositions = [CGPoint(x: screenWidth * 0.5, y: screenHeight * 0.55)]
            layout.relicTypes = [.relicShard]
            
        case 2:
            layout.pegPositions = [
                CGPoint(x: screenWidth * 0.4, y: screenHeight * 0.75),
                CGPoint(x: screenWidth * 0.6, y: screenHeight * 0.75),
                CGPoint(x: screenWidth * 0.5, y: screenHeight * 0.58),
                CGPoint(x: screenWidth * 0.28, y: screenHeight * 0.42),
                CGPoint(x: screenWidth * 0.72, y: screenHeight * 0.42),
                CGPoint(x: screenWidth * 0.5, y: screenHeight * 0.28)
            ]
            layout.gatePositions = [CGPoint(x: screenWidth * 0.5, y: screenHeight * 0.5)]
            layout.targetZone = targetZoneRect
            layout.relicPositions = [
                CGPoint(x: screenWidth * 0.35, y: screenHeight * 0.5),
                CGPoint(x: screenWidth * 0.65, y: screenHeight * 0.5)
            ]
            layout.relicTypes = [.relicShard, .relicShard]
            
        case 3:
            layout.pegPositions = [
                CGPoint(x: screenWidth * 0.5, y: screenHeight * 0.8),
                CGPoint(x: screenWidth * 0.3, y: screenHeight * 0.65),
                CGPoint(x: screenWidth * 0.7, y: screenHeight * 0.65),
                CGPoint(x: screenWidth * 0.4, y: screenHeight * 0.5),
                CGPoint(x: screenWidth * 0.6, y: screenHeight * 0.5),
                CGPoint(x: screenWidth * 0.5, y: screenHeight * 0.35),
                CGPoint(x: screenWidth * 0.2, y: screenHeight * 0.22),
                CGPoint(x: screenWidth * 0.8, y: screenHeight * 0.22)
            ]
            layout.padPositions = [CGPoint(x: screenWidth * 0.5, y: screenHeight * 0.15)]
            layout.targetZone = targetZoneRect
            layout.relicPositions = [
                CGPoint(x: screenWidth * 0.4, y: screenHeight * 0.42),
                CGPoint(x: screenWidth * 0.6, y: screenHeight * 0.42)
            ]
            layout.relicTypes = [.relicShard, .glyphSeal]
            
        case 4:
            layout.pegPositions = [
                CGPoint(x: screenWidth * 0.45, y: screenHeight * 0.78),
                CGPoint(x: screenWidth * 0.55, y: screenHeight * 0.78),
                CGPoint(x: screenWidth * 0.35, y: screenHeight * 0.62),
                CGPoint(x: screenWidth * 0.65, y: screenHeight * 0.62),
                CGPoint(x: screenWidth * 0.5, y: screenHeight * 0.48),
                CGPoint(x: screenWidth * 0.22, y: screenHeight * 0.35),
                CGPoint(x: screenWidth * 0.78, y: screenHeight * 0.35)
            ]
            layout.gatePositions = [
                CGPoint(x: screenWidth * 0.5, y: screenHeight * 0.55),
                CGPoint(x: screenWidth * 0.5, y: screenHeight * 0.25)
            ]
            layout.targetZone = targetZoneRect
            layout.relicPositions = [
                CGPoint(x: screenWidth * 0.3, y: screenHeight * 0.5),
                CGPoint(x: screenWidth * 0.7, y: screenHeight * 0.5),
                CGPoint(x: screenWidth * 0.5, y: screenHeight * 0.3)
            ]
            layout.relicTypes = [.relicShard, .glyphSeal, .starPetal]
            
        default:
            let row1Y = screenHeight * 0.78
            let row2Y = screenHeight * 0.6
            let row3Y = screenHeight * 0.42
            let row4Y = screenHeight * 0.25
            layout.pegPositions = [
                CGPoint(x: screenWidth * 0.5, y: row1Y),
                CGPoint(x: screenWidth * 0.35, y: row2Y),
                CGPoint(x: screenWidth * 0.65, y: row2Y),
                CGPoint(x: screenWidth * 0.25, y: row3Y),
                CGPoint(x: screenWidth * 0.5, y: row3Y),
                CGPoint(x: screenWidth * 0.75, y: row3Y),
                CGPoint(x: screenWidth * 0.4, y: row4Y),
                CGPoint(x: screenWidth * 0.6, y: row4Y)
            ]
            if id >= 6 {
                layout.gatePositions.append(CGPoint(x: screenWidth * 0.5, y: screenHeight * 0.5))
            }
            if id >= 8 {
                layout.padPositions.append(CGPoint(x: screenWidth * 0.3, y: screenHeight * 0.35))
                layout.padPositions.append(CGPoint(x: screenWidth * 0.7, y: screenHeight * 0.35))
            }
            layout.targetZone = targetZoneRect
            let relicCount = min(id, 3)
            for i in 0..<relicCount {
                let types: [RelicType] = [.relicShard, .glyphSeal, .starPetal]
                layout.relicPositions.append(CGPoint(x: screenWidth * (0.3 + CGFloat(i) * 0.2), y: screenHeight * (0.45 - CGFloat(i) * 0.05)))
                layout.relicTypes.append(types[i % types.count])
            }
        }
        
        return layout
    }
    
    private func generateSkilledLevel(id: Int) -> LevelLayout {
        let screenWidth: CGFloat = 390
        let screenHeight: CGFloat = 844
        
        var layout = LevelLayout(
            id: id,
            difficulty: .skilled,
            objective: LevelObjective(
                targetZone: true,
                relicCount: 2,
                avoidVoid: id >= 6,
                timeLimit: id >= 9 ? 60 : nil,
                moveLimit: id >= 8 ? 5 : nil
            )
        )
        
        layout.pegPositions = [
            CGPoint(x: screenWidth * 0.5, y: screenHeight * 0.8),
            CGPoint(x: screenWidth * 0.35, y: screenHeight * 0.65),
            CGPoint(x: screenWidth * 0.65, y: screenHeight * 0.65),
            CGPoint(x: screenWidth * 0.5, y: screenHeight * 0.5),
            CGPoint(x: screenWidth * 0.22, y: screenHeight * 0.38),
            CGPoint(x: screenWidth * 0.78, y: screenHeight * 0.38),
            CGPoint(x: screenWidth * 0.4, y: screenHeight * 0.25),
            CGPoint(x: screenWidth * 0.6, y: screenHeight * 0.25)
        ]
        if id >= 3 {
            layout.gatePositions.append(CGPoint(x: screenWidth * 0.5, y: screenHeight * 0.57))
        }
        if id >= 4 {
            layout.gatePositions.append(CGPoint(x: screenWidth * 0.5, y: screenHeight * 0.32))
        }
        if id >= 5 {
            layout.padPositions.append(CGPoint(x: screenWidth * 0.3, y: screenHeight * 0.2))
            layout.padPositions.append(CGPoint(x: screenWidth * 0.7, y: screenHeight * 0.2))
        }
        if id >= 6 {
            layout.voidTiles.append(CGRect(x: screenWidth * 0.15, y: screenHeight * 0.35, width: 55, height: 45))
            layout.voidTiles.append(CGRect(x: screenWidth * 0.68, y: screenHeight * 0.35, width: 55, height: 45))
        }
        if id >= 8 {
            layout.wellPositions.append(CGPoint(x: screenWidth * 0.5, y: screenHeight * 0.45))
        }
        layout.targetZone = targetZoneRect
        
        let relicCount = min(id + 1, 3)
        for i in 0..<relicCount {
            let types: [RelicType] = [.glyphSeal, .starPetal, .relicShard]
            layout.relicPositions.append(CGPoint(
                x: screenWidth * (0.25 + CGFloat(i) * 0.25),
                y: screenHeight * (0.35 - CGFloat(i % 2) * 0.1)
            ))
            layout.relicTypes.append(types[i % types.count])
        }
        
        return layout
    }
    
    private func generateExpertLevel(id: Int) -> LevelLayout {
        let screenWidth: CGFloat = 390
        let screenHeight: CGFloat = 844
        
        var layout = LevelLayout(
            id: id,
            difficulty: .expert,
            objective: LevelObjective(
                targetZone: true,
                relicCount: 3,
                avoidVoid: true,
                timeLimit: 45,
                moveLimit: 4
            )
        )
        
        layout.pegPositions = [
            CGPoint(x: screenWidth * 0.5, y: screenHeight * 0.82),
            CGPoint(x: screenWidth * 0.38, y: screenHeight * 0.7),
            CGPoint(x: screenWidth * 0.62, y: screenHeight * 0.7),
            CGPoint(x: screenWidth * 0.5, y: screenHeight * 0.58),
            CGPoint(x: screenWidth * 0.28, y: screenHeight * 0.48),
            CGPoint(x: screenWidth * 0.72, y: screenHeight * 0.48),
            CGPoint(x: screenWidth * 0.4, y: screenHeight * 0.36),
            CGPoint(x: screenWidth * 0.6, y: screenHeight * 0.36),
            CGPoint(x: screenWidth * 0.5, y: screenHeight * 0.24),
            CGPoint(x: screenWidth * 0.25, y: screenHeight * 0.14),
            CGPoint(x: screenWidth * 0.75, y: screenHeight * 0.14)
        ]
        layout.gatePositions = [
            CGPoint(x: screenWidth * 0.5, y: screenHeight * 0.64),
            CGPoint(x: screenWidth * 0.5, y: screenHeight * 0.42),
            CGPoint(x: screenWidth * 0.5, y: screenHeight * 0.19)
        ]
        layout.padPositions = [
            CGPoint(x: screenWidth * 0.25, y: screenHeight * 0.3),
            CGPoint(x: screenWidth * 0.75, y: screenHeight * 0.3),
            CGPoint(x: screenWidth * 0.5, y: screenHeight * 0.12)
        ]
        layout.wellPositions = [
            CGPoint(x: screenWidth * 0.4, y: screenHeight * 0.52),
            CGPoint(x: screenWidth * 0.6, y: screenHeight * 0.52)
        ]
        layout.voidTiles = [
            CGRect(x: screenWidth * 0.08, y: screenHeight * 0.38, width: 52, height: 48),
            CGRect(x: screenWidth * 0.72, y: screenHeight * 0.38, width: 52, height: 48),
            CGRect(x: screenWidth * 0.4, y: screenHeight * 0.22, width: 52, height: 48)
        ]
        layout.targetZone = targetZoneRect
        
        layout.relicPositions = [
            CGPoint(x: screenWidth * 0.25, y: screenHeight * 0.4),
            CGPoint(x: screenWidth * 0.5, y: screenHeight * 0.35),
            CGPoint(x: screenWidth * 0.75, y: screenHeight * 0.4)
        ]
        layout.relicTypes = [.starPetal, .glyphSeal, .relicShard]
        
        return layout
    }
}
