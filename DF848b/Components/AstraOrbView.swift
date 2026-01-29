//
//  AstraOrbView.swift
//  DF848b
//

import SwiftUI

struct AstraOrbView: View {
    var size: CGFloat = 80
    var style: Int = 0
    @State private var pulse: CGFloat = 1.0
    @State private var rotation: Double = 0
    
    var body: some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        gradient: Gradient(colors: [
                            Color("PrimaryAccent").opacity(0.8),
                            Color("SecondaryAccent").opacity(0.4),
                            Color("PrimaryAccent").opacity(0.2)
                        ]),
                        center: .topLeading,
                        startRadius: 0,
                        endRadius: size * 0.8
                    )
                )
                .frame(width: size, height: size)
                .overlay(
                    Circle()
                        .stroke(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    Color("GlowGold").opacity(0.6),
                                    Color("PrimaryAccent").opacity(0.8)
                                ]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 3
                        )
                )
                .shadow(color: Color("PrimaryAccent").opacity(0.6), radius: 20, x: 0, y: 0)
                .scaleEffect(pulse)
                .rotationEffect(.degrees(rotation))
            
            Circle()
                .fill(Color("GlowGold").opacity(0.3))
                .frame(width: size * 0.3, height: size * 0.3)
                .offset(x: -size * 0.15, y: -size * 0.15)
                .blur(radius: 4)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
                pulse = 1.1
            }
            withAnimation(.linear(duration: 8.0).repeatForever(autoreverses: false)) {
                rotation = 360
            }
        }
    }
}

struct FloatingOrbView: View {
    @State private var offset: CGFloat = 0
    
    var body: some View {
        AstraOrbView(size: 100)
            .offset(y: offset)
            .onAppear {
                withAnimation(.easeInOut(duration: 3.0).repeatForever(autoreverses: true)) {
                    offset = -20
                }
            }
    }
}
