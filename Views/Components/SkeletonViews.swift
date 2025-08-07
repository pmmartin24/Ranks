import SwiftUI

// MARK: - Shimmer Effect
struct ShimmerView: View {
    @State private var isAnimating = false
    
    var body: some View {
        LinearGradient(
            gradient: Gradient(colors: [
                Color.gray.opacity(0.3),
                Color.gray.opacity(0.1),
                Color.gray.opacity(0.3)
            ]),
            startPoint: .leading,
            endPoint: .trailing
        )
        .mask(
            Rectangle()
                .fill(
                    LinearGradient(
                        gradient: Gradient(stops: [
                            .init(color: .clear, location: 0),
                            .init(color: .black, location: 0.3),
                            .init(color: .black, location: 0.7),
                            .init(color: .clear, location: 1)
                        ]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .offset(x: isAnimating ? 200 : -200)
        )
        .onAppear {
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: false)) {
                isAnimating = true
            }
        }
    }
}

// MARK: - Skeleton Player Card
struct SkeletonPlayerCard: View {
    var body: some View {
        VStack(spacing: 12) {
            // Player header skeleton
            HStack(spacing: 12) {
                HStack(spacing: 8) {
                    // Rank placeholder
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: 30, height: 20)
                        .overlay(ShimmerView())
                    
                    // Avatar placeholder
                    Circle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: 30, height: 30)
                        .overlay(ShimmerView())
                    
                    // Name and team placeholder
                    VStack(alignment: .leading, spacing: 2) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.gray.opacity(0.3))
                            .frame(width: 120, height: 16)
                            .overlay(ShimmerView())
                        
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.gray.opacity(0.3))
                            .frame(width: 80, height: 12)
                            .overlay(ShimmerView())
                    }
                }
                
                Spacer()
                
                // Stats placeholder
                VStack(alignment: .trailing, spacing: 2) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: 40, height: 16)
                        .overlay(ShimmerView())
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: 60, height: 12)
                        .overlay(ShimmerView())
                }
            }
            
            // AI Summary skeleton
            SkeletonAISummary()
            
            // Stat Insight skeleton
            SkeletonStatInsight()
            
            // Market Data skeleton
            SkeletonMarketData()
        }
        .padding(12)
        .background(Color(red: 0.098, green: 0.098, blue: 0.098))
        .cornerRadius(12)
        .padding(.horizontal, 6)
    }
}

// MARK: - Skeleton AI Summary
struct SkeletonAISummary: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                // Perplexity logo placeholder
                Circle()
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: 16, height: 16)
                    .overlay(ShimmerView())
                
                Text("powered by")
                    .font(.caption2)
                    .foregroundColor(.gray)
                
                Spacer()
            }
            
            // Summary text placeholders
            VStack(alignment: .leading, spacing: 4) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.gray.opacity(0.3))
                    .frame(height: 12)
                    .overlay(ShimmerView())
                
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.gray.opacity(0.3))
                    .frame(height: 12)
                    .overlay(ShimmerView())
                
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: 200, height: 12)
                    .overlay(ShimmerView())
            }
        }
        .padding(8)
        .background(Color.black.opacity(0.2))
        .cornerRadius(8)
    }
}

// MARK: - Skeleton Stat Insight
struct SkeletonStatInsight: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("AI Breakdown")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                
                Spacer()
                
                // Perplexity logo placeholder
                Circle()
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: 16, height: 16)
                    .overlay(ShimmerView())
            }
            
            // Insight text placeholder
            RoundedRectangle(cornerRadius: 4)
                .fill(Color.gray.opacity(0.3))
                .frame(height: 40)
                .overlay(ShimmerView())
        }
        .padding(8)
        .background(Color.black.opacity(0.2))
        .cornerRadius(8)
    }
}

// MARK: - Skeleton Market Data
struct SkeletonMarketData: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Predictive Markets")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    // Probability placeholder
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: 40, height: 12)
                        .overlay(ShimmerView())
                }
            }
            
            // Market name placeholder
            HStack {
                Spacer()
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: 120, height: 12)
                    .overlay(ShimmerView())
                Spacer()
            }
            
            HStack {
                Text("provided by")
                    .font(.caption2)
                    .foregroundColor(.gray)
                
                // Kalshi logo placeholder
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: 16, height: 16)
                    .overlay(ShimmerView())
                
                Spacer()
            }
        }
        .padding(8)
        .background(Color.black.opacity(0.2))
        .cornerRadius(8)
    }
}