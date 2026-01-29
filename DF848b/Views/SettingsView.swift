//
//  SettingsView.swift
//  DF848b
//

import SwiftUI

struct SettingsView: View {
    @ObservedObject var progressManager = ProgressManager.shared
    @State private var showResetAlert = false
    
    var body: some View {
        ZStack {
            Color("AppBackground")
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    statisticsSection
                    
                    resetSection
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 100)
            }
        }
        .alert("Reset Progress", isPresented: $showResetAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Reset", role: .destructive) {
                progressManager.resetProgress()
            }
        } message: {
            Text("This will permanently delete all your progress. This action cannot be undone.")
        }
    }
    
    private var statisticsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Statistics")
                .font(.headline)
                .foregroundColor(Color("TextPrimary"))
            
            LazyVGrid(columns: [
                GridItem(.flexible(), spacing: 16),
                GridItem(.flexible(), spacing: 16)
            ], spacing: 16) {
                StatCard(
                    title: "Levels Completed",
                    value: "\(progressManager.totalLevelsCompleted)",
                    icon: "checkmark.circle.fill"
                )
                
                StatCard(
                    title: "Stars Earned",
                    value: "\(progressManager.totalStarsEarned)",
                    icon: "star.fill"
                )
                
                StatCard(
                    title: "Relics Collected",
                    value: "\(progressManager.relicCollection.total)",
                    icon: "sparkles"
                )
                
                StatCard(
                    title: "Best Streak",
                    value: "\(progressManager.bestStreak)",
                    icon: "flame.fill"
                )
            }
            
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Total Play Time")
                        .font(.subheadline)
                        .foregroundColor(Color("TextPrimary"))
                    
                    Spacer()
                    
                    Text(formatTime(progressManager.totalPlayTime))
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(Color("TextSecondary"))
                }
                
                HStack {
                    Text("Relic Shards")
                        .font(.subheadline)
                        .foregroundColor(Color("TextPrimary"))
                    
                    Spacer()
                    
                    Text("\(progressManager.relicCollection.relicShards)")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(Color("TextSecondary"))
                }
                
                HStack {
                    Text("Glyph Seals")
                        .font(.subheadline)
                        .foregroundColor(Color("TextPrimary"))
                    
                    Spacer()
                    
                    Text("\(progressManager.relicCollection.glyphSeals)")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(Color("TextSecondary"))
                }
                
                HStack {
                    Text("Star Petals")
                        .font(.subheadline)
                        .foregroundColor(Color("TextPrimary"))
                    
                    Spacer()
                    
                    Text("\(progressManager.relicCollection.starPetals)")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(Color("TextSecondary"))
                }
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color("SurfaceCard"))
            )
        }
    }
    
    private var resetSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Progress")
                .font(.headline)
                .foregroundColor(Color("TextPrimary"))
            
            SecondaryButton(title: "Reset Progress") {
                showResetAlert = true
            }
        }
    }
    
    private func formatTime(_ time: TimeInterval) -> String {
        let hours = Int(time) / 3600
        let minutes = (Int(time) % 3600) / 60
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
}
