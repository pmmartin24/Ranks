import SwiftUI

// MARK: - MLB Tab View
struct MLBView: View {
    @ObservedObject var viewModel: ContentViewModel
    
    var body: some View {
        VStack(spacing: 0) {
            // MLB Header
            mlbHeader
            
            // MLB Controls
            mlbControlsSection
            
            // Player Rankings
            playerRankingsSection
        }
    }
    
    // MARK: - MLB Header
    private var mlbHeader: some View {
        HStack {
            // MLB Logo
            AsyncImage(url: URL(string: "https://logos-world.net/wp-content/uploads/2020/06/Major-League-Baseball-MLB-Logo.png")) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fit)
            } placeholder: {
                Image(systemName: "baseball.fill")
                    .font(.system(size: 24, weight: .medium))
                    .foregroundColor(.white)
            }
            .frame(width: 32, height: 32)
            
            Text("MLB Player Rankings")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
            
            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
    }
    
    // MARK: - MLB Controls Section
    private var mlbControlsSection: some View {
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
                        ForEach(viewModel.mlbViewModel.periods, id: \.self) { period in
                            Button(action: {
                                viewModel.mlbViewModel.selectPeriod(period)
                                viewModel.fetchMLBData()
                            }) {
                                Text(period)
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundColor(viewModel.mlbViewModel.selectedPeriodTextColor(period))
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(viewModel.mlbViewModel.selectedPeriodBackground(period))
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
                        ForEach(viewModel.mlbViewModel.splits, id: \.key) { split in
                            Button(action: {
                                viewModel.mlbViewModel.selectSplit(split)
                                viewModel.fetchMLBData()
                            }) {
                                HStack {
                                    Text(split.label)
                                    if viewModel.mlbViewModel.selectedSplit.key == split.key {
                                        Image(systemName: "checkmark")
                                    }
                                }
                            }
                        }
                    } label: {
                        HStack(spacing: 4) {
                            Text(viewModel.mlbViewModel.selectedSplit.label)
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
                    ForEach(viewModel.mlbViewModel.positions, id: \.self) { position in
                        Button(action: {
                            viewModel.mlbViewModel.selectPosition(position)
                            viewModel.fetchMLBData()
                        }) {
                            Text(position)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(viewModel.mlbViewModel.selectedPositionTextColor(position))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(viewModel.mlbViewModel.selectedPositionBackground(position))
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
                    ForEach(viewModel.mlbViewModel.metrics, id: \.key) { metric in
                        Button(action: {
                            viewModel.mlbViewModel.selectMetric(metric)
                            viewModel.fetchMLBData()
                        }) {
                            HStack {
                                Text(metric.displayName)
                                if viewModel.mlbViewModel.selectedMetric.key == metric.key {
                                    Image(systemName: "checkmark")
                                }
                            }
                        }
                    }
                } label: {
                    HStack {
                        Text(viewModel.mlbViewModel.selectedMetric.displayName)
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
                                isNFL: false,
                                viewModel: viewModel
                            )
                        }
                    }
                }
                .padding(.top, 8)
            }
            .onChange(of: viewModel.mlbViewModel.selectedPosition) { _ in
                viewModel.scrollToTop(with: proxy)
            }
            .onChange(of: viewModel.mlbViewModel.selectedPeriod) { _ in
                viewModel.scrollToTop(with: proxy)
            }
            .onChange(of: viewModel.mlbViewModel.selectedMetric.key) { _ in
                viewModel.scrollToTop(with: proxy)
            }
            .onChange(of: viewModel.mlbViewModel.selectedSplit.key) { _ in
                viewModel.scrollToTop(with: proxy)
            }
        }
    }
}