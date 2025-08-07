import SwiftUI

// MARK: - NFL Tab View
struct NFLView: View {
    @ObservedObject var viewModel: ContentViewModel
    
    var body: some View {
        VStack(spacing: 0) {
            // NFL Header
            nflHeader
            
            // NFL Controls
            nflControlsSection
            
            // Player Rankings
            playerRankingsSection
        }
    }
    
    // MARK: - NFL Header
    private var nflHeader: some View {
        HStack {
            // NFL Logo
            AsyncImage(url: URL(string: "https://upload.wikimedia.org/wikipedia/en/thumb/a/a2/National_Football_League_logo.svg/1200px-National_Football_League_logo.svg.png")) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fit)
            } placeholder: {
                Image(systemName: "football.fill")
                    .font(.system(size: 24, weight: .medium))
                    .foregroundColor(.white)
            }
            .frame(width: 32, height: 32)
            
            Text("NFL Player Rankings")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
            
            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
    }
    
    // MARK: - NFL Controls Section
    private var nflControlsSection: some View {
        VStack(spacing: 16) {
            // Season and Split Row
            HStack(spacing: 12) {
                // Season Selection
                VStack(alignment: .leading, spacing: 8) {
                    Text("Season")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                    
                    HStack(spacing: 8) {
                        ForEach(viewModel.nflViewModel.seasons, id: \.self) { season in
                            Button(action: {
                                viewModel.nflViewModel.selectSeason(season)
                                viewModel.fetchNFLData()
                            }) {
                                Text(season)
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundColor(viewModel.nflViewModel.selectedSeasonTextColor(season))
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(viewModel.nflViewModel.selectedSeasonBackground(season))
                                    .cornerRadius(6)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                }
                
                Spacer()
                
                // Split Selection
                VStack(alignment: .trailing, spacing: 8) {
                    Text("Split")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                    
                    Menu {
                        ForEach(viewModel.nflViewModel.splits, id: \.key) { split in
                            Button(action: {
                                viewModel.nflViewModel.selectSplit(split)
                                viewModel.fetchNFLData()
                            }) {
                                HStack {
                                    Text(split.label)
                                    if viewModel.nflViewModel.selectedSplit.key == split.key {
                                        Image(systemName: "checkmark")
                                    }
                                }
                            }
                        }
                    } label: {
                        HStack(spacing: 4) {
                            Text(viewModel.nflViewModel.selectedSplit.label)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.white)
                            
                            Image(systemName: "chevron.down")
                                .font(.system(size: 10, weight: .medium))
                                .foregroundColor(.white)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.white.opacity(0.2))
                        .cornerRadius(6)
                    }
                }
            }
            
            // Position Selection
            VStack(alignment: .leading, spacing: 8) {
                Text("Position")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                
                HStack(spacing: 8) {
                    ForEach(viewModel.nflViewModel.positions, id: \.self) { position in
                        Button(action: {
                            // Clear existing data when switching positions
                            viewModel.players.removeAll()
                            viewModel.expandedAISummaries.removeAll()
                            viewModel.expandedAIInsights.removeAll()
                            viewModel.isLoadingPlayers = true
                            
                            // Load new metrics and fetch data
                            viewModel.nflViewModel.selectPosition(position)
                            viewModel.nflViewModel.loadMetrics {
                                viewModel.fetchNFLData()
                            }
                        }) {
                            Text(position)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(viewModel.nflViewModel.selectedPositionTextColor(position))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(viewModel.nflViewModel.selectedPositionBackground(position))
                                .cornerRadius(6)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                    
                    Spacer()
                }
            }
            
            // Metric Selection
            VStack(alignment: .leading, spacing: 8) {
                Text("Metric")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                
                Menu {
                    ForEach(viewModel.nflViewModel.metrics, id: \.key) { metric in
                        Button(action: {
                            viewModel.nflViewModel.selectMetric(metric)
                            viewModel.fetchNFLData()
                        }) {
                            HStack {
                                Text(metric.displayName)
                                if viewModel.nflViewModel.selectedMetric.key == metric.key {
                                    Image(systemName: "checkmark")
                                }
                            }
                        }
                    }
                } label: {
                    HStack {
                        Text(viewModel.nflViewModel.selectedMetric.displayName)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white)
                        
                        Spacer()
                        
                        Image(systemName: "chevron.down")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.white)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(Color.white.opacity(0.2))
                    .cornerRadius(8)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(Color(red: AppConstants.UI.componentBackgroundColor.red, 
                         green: AppConstants.UI.componentBackgroundColor.green, 
                         blue: AppConstants.UI.componentBackgroundColor.blue))
        .cornerRadius(12)
        .padding(.horizontal, 6)
    }
    
    // MARK: - Player Rankings Section
    private var playerRankingsSection: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 8) {
                    // Invisible anchor for scrolling to top
                    Color.clear
                        .frame(height: 1)
                        .id(viewModel.scrollToTopID)
                    
                    if viewModel.isLoadingPlayers {
                        // Show skeleton cards while loading
                        ForEach(0..<10, id: \.self) { _ in
                            SkeletonPlayerCard()
                        }
                    } else {
                        // Show actual player cards
                        ForEach(Array(viewModel.players.enumerated()), id: \.element.id) { index, player in
                            PlayerCard(
                                player: player,
                                index: index,
                                isNFL: true,
                                viewModel: viewModel
                            )
                        }
                    }
                }
                .padding(.top, 8)
            }
            .onChange(of: viewModel.nflViewModel.selectedPosition) { _ in
                viewModel.scrollToTop(with: proxy)
            }
            .onChange(of: viewModel.nflViewModel.selectedSeason) { _ in
                viewModel.scrollToTop(with: proxy)
            }
            .onChange(of: viewModel.nflViewModel.selectedMetric.key) { _ in
                viewModel.scrollToTop(with: proxy)
            }
            .onChange(of: viewModel.nflViewModel.selectedSplit.key) { _ in
                viewModel.scrollToTop(with: proxy)
            }
        }
    }
}