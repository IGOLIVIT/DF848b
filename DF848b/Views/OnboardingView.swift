//
//  OnboardingView.swift
//  DF848b
//

import SwiftUI

struct OnboardingView: View {
    @Binding var hasCompletedOnboarding: Bool
    @State private var currentPage = 0
    
    var body: some View {
        ZStack {
            Color("AppBackground")
                .ignoresSafeArea()
            
            TabView(selection: $currentPage) {
                OnboardingPage(
                    title: "Guide the Orb through kinetic gardens",
                    orbSize: 120,
                    pageIndex: 0
                )
                .tag(0)
                
                OnboardingPage(
                    title: "Unlock relics, master the gates",
                    orbSize: 120,
                    pageIndex: 1
                )
                .tag(1)
                
                OnboardingPage(
                    title: "Choose your path. Beat all tiers.",
                    orbSize: 120,
                    pageIndex: 2
                )
                .tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            
            VStack {
                Spacer()
                
                HStack(spacing: 8) {
                    ForEach(0..<3) { index in
                        Circle()
                            .fill(index == currentPage ? Color("PrimaryAccent") : Color("TextSecondary").opacity(0.3))
                            .frame(width: 8, height: 8)
                    }
                }
                .padding(.bottom, 40)
                
                GlowButton(title: currentPage == 2 ? "Start" : "Continue") {
                    if currentPage == 2 {
                        hasCompletedOnboarding = true
                    } else {
                        withAnimation {
                            currentPage += 1
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            }
        }
    }
}

struct OnboardingPage: View {
    let title: String
    let orbSize: CGFloat
    let pageIndex: Int
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                gradient: Gradient(colors: [
                    Color("AppBackground"),
                    Color("SurfaceCard").opacity(0.3),
                    Color("AppBackground")
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            // Subtle particles
            ForEach(0..<20, id: \.self) { index in
                Circle()
                    .fill(Color("PrimaryAccent").opacity(0.2))
                    .frame(width: 3, height: 3)
                    .position(
                        x: CGFloat.random(in: 0...400),
                        y: CGFloat.random(in: 0...800)
                    )
                    .opacity(0.3)
            }
            
            VStack(spacing: 40) {
                Spacer()
                
                FloatingOrbView()
                    .padding(.bottom, 40)
                
                Text(title)
                    .font(.title)
                    .fontWeight(.semibold)
                    .foregroundColor(Color("TextPrimary"))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                
                Spacer()
            }
        }
    }
}
