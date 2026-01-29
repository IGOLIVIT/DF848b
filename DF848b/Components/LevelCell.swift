//
//  LevelCell.swift
//  DF848b
//

import SwiftUI

struct LevelCell: View {
    let level: LevelProgress
    let difficulty: Difficulty
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(level.isUnlocked ? Color("SurfaceCard") : Color("SurfaceCard").opacity(0.3))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(level.isUnlocked ? Color(difficulty.color).opacity(0.5) : Color("TextSecondary").opacity(0.2), lineWidth: 2)
                    )
                
                VStack(spacing: 8) {
                    Text("\(level.id)")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(level.isUnlocked ? Color("TextPrimary") : Color("TextSecondary"))
                    
                    HStack(spacing: 4) {
                        ForEach(0..<3) { index in
                            Image(systemName: index < level.stars ? "star.fill" : "star")
                                .font(.caption)
                                .foregroundColor(index < level.stars ? Color("GlowGold") : Color("TextSecondary"))
                        }
                    }
                    
                    if !level.isUnlocked {
                        Image(systemName: "lock.fill")
                            .font(.caption)
                            .foregroundColor(Color("TextSecondary"))
                    }
                }
            }
            .aspectRatio(1, contentMode: .fit)
        }
        .buttonStyle(PlainButtonStyle())
        .disabled(!level.isUnlocked)
    }
}
