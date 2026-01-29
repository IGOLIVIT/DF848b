//
//  StatCard.swift
//  DF848b
//

import SwiftUI

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(Color("PrimaryAccent"))
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(Color("TextPrimary"))
            
            Text(title)
                .font(.caption)
                .foregroundColor(Color("TextSecondary"))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color("SurfaceCard"))
        )
    }
}
