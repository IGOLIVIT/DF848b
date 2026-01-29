//
//  BiomeCard.swift
//  DF848b
//

import SwiftUI

struct BiomeCard: View {
    let biome: Biome
    let isUnlocked: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text(biome.displayName)
                        .font(.headline)
                        .foregroundColor(Color("TextPrimary"))
                    
                    Spacer()
                    
                    if isUnlocked {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(Color("GlowGold"))
                    } else {
                        Image(systemName: "lock.fill")
                            .foregroundColor(Color("TextSecondary"))
                    }
                }
                
                Text(biome.description)
                    .font(.caption)
                    .foregroundColor(Color("TextSecondary"))
                    .lineLimit(2)
                
                if !isUnlocked {
                    Text("Unlock: \(biome.unlockRequirement) stars")
                        .font(.caption2)
                        .foregroundColor(Color("TextSecondary"))
                }
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color("SurfaceCard"))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color(biome.color).opacity(isUnlocked ? 0.5 : 0.2), lineWidth: 2)
                    )
            )
            .opacity(isUnlocked ? 1.0 : 0.6)
        }
        .buttonStyle(PlainButtonStyle())
    }
}
