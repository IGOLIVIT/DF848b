//
//  HomeView.swift
//  DF848b
//

import SwiftUI

struct HomeView: View {
    @ObservedObject var progressManager = ProgressManager.shared
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                heroCard
                
                difficultySelector
                
                dailyChallengeCard
                
                biomesSection
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
            .padding(.bottom, 100)
        }
    }
    
    private var heroCard: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24)
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color("SurfaceCard"),
                            Color("SurfaceCard").opacity(0.8)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    Color("PrimaryAccent").opacity(0.5),
                                    Color("SecondaryAccent").opacity(0.3)
                                ]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 2
                        )
                )
            
            HStack {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Continue Journey")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(Color("TextPrimary"))
                    
                    Text("Master the gardens")
                        .font(.subheadline)
                        .foregroundColor(Color("TextSecondary"))
                }
                
                Spacer()
                
                FloatingOrbView()
            }
            .padding(24)
        }
        .frame(height: 160)
    }
    
    private var difficultySelector: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Difficulty")
                .font(.headline)
                .foregroundColor(Color("TextPrimary"))
            
            HStack(spacing: 12) {
                ForEach(Difficulty.allCases, id: \.self) { difficulty in
                    Button(action: {
                        progressManager.selectedDifficulty = difficulty
                        progressManager.saveProgress()
                    }) {
                        Text(difficulty.displayName)
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(
                                progressManager.selectedDifficulty == difficulty ?
                                Color("TextPrimary") : Color("TextSecondary")
                            )
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(
                                        progressManager.selectedDifficulty == difficulty ?
                                        Color(difficulty.color).opacity(0.3) :
                                        Color("SurfaceCard")
                                    )
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(
                                        progressManager.selectedDifficulty == difficulty ?
                                        Color(difficulty.color) : Color.clear,
                                        lineWidth: 2
                                    )
                            )
                    }
                }
            }
        }
    }
    
    private var dailyChallengeCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Daily Challenge")
                    .font(.headline)
                    .foregroundColor(Color("TextPrimary"))
                
                Spacer()
                
                Image(systemName: "calendar")
                    .foregroundColor(Color("GlowGold"))
            }
            
            Text("Level \(progressManager.dailyChallengeLevel)")
                .font(.subheadline)
                .foregroundColor(Color("TextSecondary"))
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color("SurfaceCard"))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color("GlowGold").opacity(0.3), lineWidth: 1)
                )
        )
    }
    
    private var biomesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Biomes")
                .font(.headline)
                .foregroundColor(Color("TextPrimary"))
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(Biome.allCases) { biome in
                        let isUnlocked = progressManager.totalStarsEarned >= biome.unlockRequirement
                        BiomeCard(biome: biome, isUnlocked: isUnlocked) {
                            // Preview action
                        }
                        .frame(width: 280)
                    }
                }
            }
        }
    }
    
}
