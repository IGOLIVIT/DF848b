//
//  LevelsView.swift
//  DF848b
//

import SwiftUI

struct LevelsView: View {
    @ObservedObject var progressManager = ProgressManager.shared
    @State private var selectedLevel: LevelProgress?
    
    var body: some View {
        ZStack {
            Color("AppBackground")
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    difficultyHeader
                    
                    levelsGrid
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 100)
            }
        }
        .sheet(item: $selectedLevel) { level in
            LevelDetailsView(
                level: level,
                difficulty: progressManager.selectedDifficulty,
                onDismiss: { selectedLevel = nil }
            )
        }
    }
    
    private var difficultyHeader: some View {
        HStack {
            Text(progressManager.selectedDifficulty.displayName)
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(Color("TextPrimary"))
            
            Spacer()
            
            Menu {
                ForEach(Difficulty.allCases, id: \.self) { difficulty in
                    Button(action: {
                        progressManager.selectedDifficulty = difficulty
                        progressManager.saveProgress()
                    }) {
                        HStack {
                            Text(difficulty.displayName)
                            if progressManager.selectedDifficulty == difficulty {
                                Image(systemName: "checkmark")
                            }
                        }
                    }
                }
            } label: {
                Image(systemName: "chevron.down")
                    .foregroundColor(Color("PrimaryAccent"))
            }
        }
    }
    
    private var levelsGrid: some View {
        let levels = progressManager.levelProgress[progressManager.selectedDifficulty] ?? []
        
        return LazyVGrid(columns: [
            GridItem(.flexible(), spacing: 16),
            GridItem(.flexible(), spacing: 16),
            GridItem(.flexible(), spacing: 16)
        ], spacing: 16) {
            ForEach(levels) { level in
                LevelCell(level: level, difficulty: progressManager.selectedDifficulty) {
                    selectedLevel = level
                }
            }
        }
    }
}

struct LevelDetailsView: View {
    let level: LevelProgress
    let difficulty: Difficulty
    var onDismiss: () -> Void
    @State private var showGame = false
    
    private var levelFactory: LevelFactory { LevelFactory.shared }
    
    var body: some View {
        ZStack {
            Color("AppBackground")
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    VStack(spacing: 12) {
                        Text("Level \(level.id)")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(Color("TextPrimary"))
                        
                        HStack(spacing: 4) {
                            ForEach(0..<3, id: \.self) { index in
                                Image(systemName: index < level.stars ? "star.fill" : "star")
                                    .foregroundColor(index < level.stars ? Color("GlowGold") : Color("TextSecondary"))
                            }
                        }
                    }
                    .padding(.top, 20)
                    
                    if let layout = levelFactory.getLayout(difficulty: difficulty, levelId: level.id) {
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Objectives")
                                .font(.headline)
                                .foregroundColor(Color("TextPrimary"))
                            
                            Text(layout.objective.description)
                                .font(.subheadline)
                                .foregroundColor(Color("TextSecondary"))
                                .padding()
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color("SurfaceCard"))
                                )
                        }
                        
                        if level.bestTime > 0 {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Best Time: \(Int(level.bestTime))s")
                                    .font(.subheadline)
                                    .foregroundColor(Color("TextSecondary"))
                                
                                if level.bestMoves > 0 {
                                    Text("Best Moves: \(level.bestMoves)")
                                        .font(.subheadline)
                                        .foregroundColor(Color("TextSecondary"))
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    
                    Spacer(minLength: 24)
                    
                    GlowButton(title: "Play") {
                        showGame = true
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 40)
                }
                .padding(.horizontal, 20)
            }
            
            VStack {
                HStack {
                    Spacer()
                    Button {
                        onDismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .foregroundColor(Color("TextSecondary"))
                    }
                    .padding(.trailing, 20)
                    .padding(.top, 16)
                }
                Spacer()
            }
        }
        .fullScreenCover(isPresented: $showGame) {
            GameContainerView(difficulty: difficulty, levelId: level.id)
        }
    }
}
