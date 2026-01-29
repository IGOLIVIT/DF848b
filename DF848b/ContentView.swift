//
//  ContentView.swift
//  DF848b
//

import SwiftUI

struct ContentView: View {
    @ObservedObject var progressManager = ProgressManager.shared
    @State private var selectedTab = 0
    
    var body: some View {
        Group {
            if !progressManager.hasCompletedOnboarding {
                OnboardingView(hasCompletedOnboarding: $progressManager.hasCompletedOnboarding)
            } else {
                mainAppView
            }
        }
    }
    
    private var mainAppView: some View {
        ZStack {
            Color("AppBackground")
                .ignoresSafeArea()
            
            Group {
                switch selectedTab {
                case 0:
                    HomeView()
                case 1:
                    LevelsView()
                case 2:
                    WorkshopView()
                case 3:
                    SettingsView()
                default:
                    HomeView()
                }
            }
            
            VStack {
                Spacer()
                customTabBar
            }
        }
    }
    
    private var customTabBar: some View {
        HStack(spacing: 0) {
            TabBarButton(icon: "house.fill", title: "Home", isSelected: selectedTab == 0) {
                selectedTab = 0
            }
            
            TabBarButton(icon: "square.grid.2x2", title: "Levels", isSelected: selectedTab == 1) {
                selectedTab = 1
            }
            
            TabBarButton(icon: "sparkles", title: "Workshop", isSelected: selectedTab == 2) {
                selectedTab = 2
            }
            
            TabBarButton(icon: "gearshape.fill", title: "Settings", isSelected: selectedTab == 3) {
                selectedTab = 3
            }
        }
        .frame(height: 80)
        .background(
            RoundedRectangle(cornerRadius: 0)
                .fill(Color("SurfaceCard"))
                .shadow(color: Color.black.opacity(0.2), radius: 10, y: -5)
        )
    }
}

struct TabBarButton: View {
    let icon: String
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 24))
                    .foregroundColor(isSelected ? Color("PrimaryAccent") : Color("TextSecondary"))
                
                Text(title)
                    .font(.caption2)
                    .foregroundColor(isSelected ? Color("PrimaryAccent") : Color("TextSecondary"))
            }
            .frame(maxWidth: .infinity)
        }
    }
}

#Preview {
    ContentView()
}
