import SwiftUI

// MARK: - Player Card Component
struct PlayerCard: View {
    let player: Player
    let index: Int
    let isNFL: Bool
    
    @ObservedObject var viewModel: ContentViewModel
    
    var body: some View {
        VStack(spacing: 12) {
            // Player Header
            playerHeader
            
            // AI Summary Section
            if player.isLoadingSummary || !player.aiSummary.isEmpty {
                aiSummarySection
            }
            
            // AI Stat Insight Section
            if player.isLoadingStatInsight || player.aiStatInsight != nil {
                aiStatInsightSection
            }
            
            // Predictive Markets Section
            if let marketData = player.marketData {
                predictiveMarketsSection(marketData: marketData)
            }
        }
        .padding(12)
        .background(
            LinearGradient(
                gradient: Gradient(colors: [
                    TeamGradientHelper.getTeamGradient(for: player.teams.first?.teamAbbreviation ?? "").primary.opacity(0.7),
                    TeamGradientHelper.getTeamGradient(for: player.teams.first?.teamAbbreviation ?? "").secondary.opacity(0.5)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(AppConstants.UI.cardCornerRadius)
        .padding(.horizontal, 6)
        .onAppear {
            // Lazy loading: Only fetch data when card becomes visible
            viewModel.lazyLoadPlayerData(for: player, index: index)
        }
    }
    
    // MARK: - Player Header
    private var playerHeader: some View {
        HStack(spacing: 12) {
            HStack(spacing: 8) {
                Text("#\(player.rank)")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
                
                PlayerFlipView(
                    player: player,
                    teamAbbreviation: player.teams.first?.teamAbbreviation ?? "",
                    isNFL: isNFL
                )
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(player.name)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .lineLimit(1)
                    
                    if let team = player.teams.first {
                        Text("\(team.market ?? "") \(team.name)")
                            .font(.caption)
                            .foregroundColor(Color(red: 0.8, green: 0.8, blue: 0.8))
                            .lineLimit(1)
                    }
                }
            }
            
            Spacer(minLength: 0)
            
            VStack(alignment: .trailing, spacing: 2) {
                Text("\(player.value, specifier: "%.1f")")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
                
                Text(getMetricDisplayName())
                    .font(.caption)
                    .foregroundColor(Color(red: 0.8, green: 0.8, blue: 0.8))
                    .lineLimit(1)
            }
            .padding(.trailing, 8)
        }
    }
    
    // MARK: - AI Summary Section
    private var aiSummarySection: some View {
        VStack(alignment: .leading, spacing: 8) {
            if player.isLoadingSummary {
                SkeletonAISummary()
            } else if !player.aiSummary.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        AsyncImage(url: URL(string: "https://cdn.jsdelivr.net/gh/lobehub/lobe-icons@latest/packages/static-png/dark/perplexity.png")) { image in
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                        } placeholder: {
                            ZStack {
                                Circle()
                                    .fill(Color.gray.opacity(0.3))
                                Image(systemName: "brain.head.profile")
                                    .font(.system(size: 8, weight: .medium))
                                    .foregroundColor(.gray)
                            }
                        }
                        .frame(width: 16, height: 16)
                        
                        Text("powered by")
                            .font(.caption2)
                            .foregroundColor(.gray)
                        
                        Spacer()
                    }
                    
                    let isExpanded = viewModel.isAISummaryExpanded(for: player.id)
                    let displayText = isExpanded ? player.aiSummary : String(player.aiSummary.prefix(100)) + (player.aiSummary.count > 100 ? "..." : "")
                    
                    Text(displayText)
                        .font(.caption)
                        .foregroundColor(.white)
                        .fixedSize(horizontal: false, vertical: true)
                        .onTapGesture {
                            viewModel.toggleAISummary(for: player.id)
                        }
                }
                .padding(8)
                .background(Color.black.opacity(0.2))
                .cornerRadius(8)
            }
        }
    }
    
    // MARK: - AI Stat Insight Section
    private var aiStatInsightSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            if player.isLoadingStatInsight {
                SkeletonStatInsight()
            } else if let insight = player.aiStatInsight,
                      let bestInsight = insight.output.insights.max(by: { $0.relevancy_score < $1.relevancy_score }) {
                
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("AI Breakdown")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                        
                        Spacer(minLength: 0)
                        
                        AsyncImage(url: URL(string: "https://cdn.jsdelivr.net/gh/lobehub/lobe-icons@latest/packages/static-png/dark/perplexity.png")) { image in
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                        } placeholder: {
                            ZStack {
                                Circle()
                                    .fill(Color.gray.opacity(0.3))
                                Image(systemName: "brain.head.profile")
                                    .font(.system(size: 8, weight: .medium))
                                    .foregroundColor(.gray)
                            }
                        }
                        .frame(width: 16, height: 16)
                        .padding(.trailing, 8)
                    }
                    
                    let isExpanded = viewModel.isAIInsightExpanded(for: index)
                    let displayText = isExpanded ? bestInsight.insight : String(bestInsight.insight.prefix(100)) + (bestInsight.insight.count > 100 ? "..." : "")
                    
                    Text(displayText)
                        .font(.caption)
                        .foregroundColor(.white)
                        .fixedSize(horizontal: false, vertical: true)
                        .onTapGesture {
                            viewModel.toggleAIInsight(for: index)
                        }
                }
                .padding(8)
                .background(Color.black.opacity(0.2))
                .cornerRadius(8)
            }
        }
    }
    
    // MARK: - Predictive Markets Section
    private func predictiveMarketsSection(marketData: MarketData) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Predictive Markets")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                
                Spacer(minLength: 0)
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text(marketData.probabilityPercentage)
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    HStack(spacing: 2) {
                        Image(systemName: marketData.isPositiveChange ? "arrow.up" : "arrow.down")
                            .font(.system(size: 8, weight: .bold))
                            .foregroundColor(marketData.isPositiveChange ? .green : .red)
                        
                        Text(marketData.changeDisplay)
                            .font(.caption2)
                            .foregroundColor(marketData.isPositiveChange ? .green : .red)
                    }
                }
                .padding(.trailing, 8)
            }
            
            // Market name (center-aligned)
            if let eventTitle = marketData.eventTitle {
                HStack {
                    Spacer()
                    Text(eventTitle)
                        .font(.caption2)
                        .foregroundColor(.white.opacity(0.8))
                        .lineLimit(1)
                    Spacer()
                }
            }
            
            HStack {
                Text("provided by")
                    .font(.caption2)
                    .foregroundColor(.gray)
                
                AsyncImage(url: URL(string: "https://kalshi.com/favicon-32x32.png")) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                } placeholder: {
                    ZStack {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.gray.opacity(0.3))
                        Image(systemName: "k.circle")
                            .font(.system(size: 8, weight: .medium))
                            .foregroundColor(.gray)
                    }
                }
                .frame(width: 16, height: 16)
                
                Spacer()
            }
        }
        .padding(8)
        .background(Color.black.opacity(0.2))
        .cornerRadius(8)
    }
    
    // MARK: - Helper Methods
    private func getMetricDisplayName() -> String {
        if isNFL {
            return viewModel.nflViewModel.getMetricDisplayName()
        } else {
            return viewModel.mlbViewModel.getMetricDisplayName()
        }
    }
}