//
//  WorkshopView.swift
//  DF848b
//

import SwiftUI

struct WorkshopView: View {
    @ObservedObject var progressManager = ProgressManager.shared
    @State private var selectedSection = 0
    
    var body: some View {
        ZStack {
            Color("AppBackground")
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    sectionSelector
                    
                    if selectedSection == 0 {
                        orbCustomization
                    } else if selectedSection == 1 {
                        biomePreview
                    } else {
                        relicCodex
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 100)
            }
        }
    }
    
    private var sectionSelector: some View {
        HStack(spacing: 12) {
            SectionButton(title: "Orb", isSelected: selectedSection == 0) {
                selectedSection = 0
            }
            
            SectionButton(title: "Biomes", isSelected: selectedSection == 1) {
                selectedSection = 1
            }
            
            SectionButton(title: "Codex", isSelected: selectedSection == 2) {
                selectedSection = 2
            }
        }
    }
    
    private var orbCustomization: some View {
        VStack(alignment: .leading, spacing: 24) {
            Text("Orb Aura Styles")
                .font(.headline)
                .foregroundColor(Color("TextPrimary"))
            
            VStack(spacing: 16) {
                ForEach(0..<3) { style in
                    HStack {
                        AstraOrbView(size: 60, style: style)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Style \(style + 1)")
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundColor(Color("TextPrimary"))
                            
                            Text(style == 0 ? "Default" : style == 1 ? "Unlock: 50 relics" : "Unlock: 150 relics")
                                .font(.caption)
                                .foregroundColor(Color("TextSecondary"))
                        }
                        
                        Spacer()
                        
                        if style == 0 || (style == 1 && progressManager.relicCollection.total >= 50) || (style == 2 && progressManager.relicCollection.total >= 150) {
                            Button(action: {
                                progressManager.orbAuraStyle = style
                                progressManager.saveProgress()
                            }) {
                                Image(systemName: progressManager.orbAuraStyle == style ? "checkmark.circle.fill" : "circle")
                                    .foregroundColor(progressManager.orbAuraStyle == style ? Color("PrimaryAccent") : Color("TextSecondary"))
                            }
                        } else {
                            Image(systemName: "lock.fill")
                                .foregroundColor(Color("TextSecondary"))
                        }
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color("SurfaceCard"))
                    )
                }
            }
        }
    }
    
    private var biomePreview: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Biome Gallery")
                .font(.headline)
                .foregroundColor(Color("TextPrimary"))
            
            ForEach(Biome.allCases) { biome in
                let isUnlocked = progressManager.totalStarsEarned >= biome.unlockRequirement
                BiomeCard(biome: biome, isUnlocked: isUnlocked) {
                    // Preview action
                }
            }
        }
    }
    
    private var relicCodex: some View {
        VStack(alignment: .leading, spacing: 24) {
            Text("Relic Codex")
                .font(.headline)
                .foregroundColor(Color("TextPrimary"))
            
            VStack(spacing: 16) {
                ForEach(RelicType.allCases, id: \.self) { relic in
                    HStack(alignment: .top, spacing: 16) {
                        Image(systemName: relic.icon)
                            .font(.title2)
                            .foregroundColor(Color("GlowGold"))
                            .frame(width: 40)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text(relic.displayName)
                                    .font(.headline)
                                    .foregroundColor(Color("TextPrimary"))
                                
                                Spacer()
                                
                                Text("\(progressManager.relicCollection.count(for: relic))")
                                    .font(.subheadline)
                                    .foregroundColor(Color("TextSecondary"))
                            }
                            
                            Text(relic.lore)
                                .font(.caption)
                                .foregroundColor(Color("TextSecondary"))
                                .fixedSize(horizontal: false, vertical: true)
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
        }
    }
}

struct SectionButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(isSelected ? Color("TextPrimary") : Color("TextSecondary"))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(isSelected ? Color("PrimaryAccent").opacity(0.3) : Color("SurfaceCard"))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(isSelected ? Color("PrimaryAccent") : Color.clear, lineWidth: 2)
                )
        }
    }
}
