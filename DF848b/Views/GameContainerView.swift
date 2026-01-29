//
//  GameContainerView.swift
//  DF848b
//

import SwiftUI
import SpriteKit
import Combine

struct GameContainerView: View {
    let difficulty: Difficulty
    let levelId: Int
    @Environment(\.dismiss) var dismiss
    @StateObject private var gameState = GameState()
    @State private var showPause = false
    @State private var showResults = false
    @State private var launchAngle: Double = 0
    @State private var launchPower: Double = 0.5
    @State private var hasLaunched = false
    @State private var canUsePulse = false
    @State private var hasUsedPulse = false
    @State private var collectedRelics: [RelicType: Int] = [:]
    @State private var startTime: Date?
    @State private var moveCount = 0
    @State private var gameScene: PegGardenScene?
    
    var body: some View {
        ZStack {
            Color("AppBackground")
                .ignoresSafeArea()
            
            if let layout = LevelFactory.shared.getLayout(difficulty: difficulty, levelId: levelId) {
                GeometryReader { geometry in
                    let scene = gameScene ?? createScene(size: geometry.size, layout: layout)
                    ZStack {
                        SpriteView(scene: scene)
                            .ignoresSafeArea()
                            .allowsHitTesting(hasLaunched)
                            .onAppear {
                                if gameScene == nil {
                                    gameScene = scene as? PegGardenScene
                                }
                            }
                        
                        VStack(spacing: 0) {
                            gameHUD(layout: layout)
                            
                            Spacer()
                            
                            if !hasLaunched {
                                launchControls
                            } else if canUsePulse && !hasUsedPulse {
                                pulseButton
                            }
                        }
                        .padding()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .contentShape(Rectangle())
                        .allowsHitTesting(true)
                        .zIndex(1)
                    }
                }
            }
            
            if showPause {
                pauseOverlay
            }
            
            if showResults {
                resultsOverlay
            }
        }
        .onAppear {
            startTime = Date()
        }
        .onChange(of: hasLaunched) { launched in
            if launched {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                    canUsePulse = true
                }
            }
        }
    }
    
    private func createScene(size: CGSize, layout: LevelLayout) -> SKScene {
        let scene = PegGardenScene(size: size, layout: layout)
        scene.gameState = gameState
        scene.onRelicCollected = { relicType in
            collectedRelics[relicType, default: 0] += 1
            canUsePulse = true
        }
        scene.onTargetReached = {
            endLevel(success: true)
        }
        scene.onVoidHit = {
            endLevel(success: false)
        }
        gameScene = scene
        return scene
    }
    
    private func gameHUD(layout: LevelLayout) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Level \(levelId): \(layout.objective.description.components(separatedBy: " • ").first ?? "")")
                    .font(.headline)
                    .foregroundColor(Color("TextPrimary"))
                
                if layout.objective.relicCount > 0 {
                    Text("Relics: \(collectedRelics.values.reduce(0, +))/\(layout.objective.relicCount)")
                        .font(.caption)
                        .foregroundColor(Color("TextSecondary"))
                }
            }
            
            Spacer()
            
            Button(action: {
                showPause = true
            }) {
                Image(systemName: "pause.circle.fill")
                    .font(.title)
                    .foregroundColor(Color("TextPrimary"))
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color("SurfaceCard").opacity(0.9))
        )
    }
    
    private var launchControls: some View {
        VStack(spacing: 16) {
            Text("Set angle and power, then tap Launch. Guide the orb to the green zone.")
                .font(.subheadline)
                .foregroundColor(Color("TextSecondary"))
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Launch Angle")
                    .font(.caption)
                    .foregroundColor(Color("TextSecondary"))
                
                Slider(value: $launchAngle, in: -45...45)
                    .tint(Color("PrimaryAccent"))
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Launch Power")
                    .font(.caption)
                    .foregroundColor(Color("TextSecondary"))
                
                Slider(value: $launchPower, in: 0.3...1.0)
                    .tint(Color("SecondaryAccent"))
            }
            
            GlowButton(title: "Launch") {
                hasLaunched = true
                moveCount += 1
                gameScene?.launchOrb(angle: launchAngle, power: launchPower)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color("SurfaceCard").opacity(0.95))
        )
    }
    
    private var pulseButton: some View {
        VStack(spacing: 8) {
            Text("Stuck? Tap Pulse to nudge the orb")
                .font(.caption)
                .foregroundColor(Color("TextSecondary"))
            GlowButton(title: "Pulse", action: {
                hasUsedPulse = true
                gameScene?.usePulse()
            }, color: "GlowGold")
        }
        .padding(.horizontal)
    }
    
    private var pauseOverlay: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
                Text("Paused")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(Color("TextPrimary"))
                
                GlowButton(title: "Resume") {
                    showPause = false
                }
                
                SecondaryButton(title: "Restart") {
                    showPause = false
                    resetLevel()
                }
                
                SecondaryButton(title: "Exit") {
                    dismiss()
                }
            }
            .padding(32)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color("SurfaceCard"))
            )
            .padding(40)
        }
    }
    
    private var resultsOverlay: some View {
        ZStack {
            Color.black.opacity(0.8)
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                Text(gameState.levelCompleted ? "Level Complete!" : "Level Failed")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(Color("TextPrimary"))
                
                if gameState.levelCompleted {
                    StarsView(stars: calculateStars(layout: LevelFactory.shared.getLayout(difficulty: difficulty, levelId: levelId)!))
                    
                    if !collectedRelics.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Relics Collected:")
                                .font(.headline)
                                .foregroundColor(Color("TextPrimary"))
                            
                            ForEach(Array(collectedRelics.keys), id: \.self) { relic in
                                HStack {
                                    Text(relic.displayName)
                                    Spacer()
                                    Text("\(collectedRelics[relic] ?? 0)")
                                }
                                .foregroundColor(Color("TextSecondary"))
                            }
                        }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color("SurfaceCard"))
                        )
                    }
                }
                
                HStack(spacing: 16) {
                    if gameState.levelCompleted {
                        GlowButton(title: "Next Level") {
                            dismiss()
                        }
                    }
                    
                    SecondaryButton(title: "Replay") {
                        resetLevel()
                        showResults = false
                    }
                    
                    SecondaryButton(title: "Levels") {
                        dismiss()
                    }
                }
            }
            .padding(32)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color("SurfaceCard"))
            )
            .padding(40)
        }
    }
    
    private func endLevel(success: Bool) {
        if showResults { return }
        showResults = true
        gameState.levelCompleted = success
        if success {
            let time = startTime.map { Date().timeIntervalSince($0) } ?? 0
            let stars = calculateStars(layout: LevelFactory.shared.getLayout(difficulty: difficulty, levelId: levelId)!)
            
            ProgressManager.shared.updateLevelProgress(
                difficulty: difficulty,
                levelId: levelId,
                stars: stars,
                time: time,
                moves: moveCount,
                relics: collectedRelics
            )
        }
    }
    
    private func calculateStars(layout: LevelLayout) -> Int {
        var stars = 1
        
        if collectedRelics.values.reduce(0, +) >= layout.objective.relicCount {
            stars = 2
        }
        
        if let timeLimit = layout.objective.timeLimit,
           let start = startTime,
           Date().timeIntervalSince(start) <= timeLimit {
            stars = 3
        } else if let moveLimit = layout.objective.moveLimit,
                  moveCount <= moveLimit {
            stars = 3
        }
        
        return stars
    }
    
    private func resetLevel() {
        hasLaunched = false
        canUsePulse = false
        hasUsedPulse = false
        collectedRelics = [:]
        moveCount = 0
        startTime = Date()
        gameState.levelCompleted = false
        gameScene?.resetLevel()
        showResults = false
    }
}

final class GameState: ObservableObject {
    @Published var levelCompleted = false
}

struct StarsView: View {
    let stars: Int
    @State private var revealedStars: [Bool] = [false, false, false]
    
    var body: some View {
        HStack(spacing: 12) {
            ForEach(0..<3) { index in
                Image(systemName: revealedStars[index] ? "star.fill" : "star")
                    .font(.title)
                    .foregroundColor(revealedStars[index] ? Color("GlowGold") : Color("TextSecondary"))
                    .scaleEffect(revealedStars[index] ? 1.2 : 1.0)
            }
        }
        .onAppear {
            for i in 0..<min(stars, 3) {
                DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.3) {
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
                        revealedStars[i] = true
                    }
                }
            }
        }
    }
}
