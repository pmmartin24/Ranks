import Foundation
import SwiftUI

// MARK: - Main Content View Model
class ContentViewModel: ObservableObject {
    
    // MARK: - Published Properties
    @Published var selectedLeague = "MLB"
    @Published var players: [Player] = []
    @Published var isLoadingPlayers = false
    @Published var expandedAISummaries: Set<UUID> = []
    @Published var expandedAIInsights: Set<Int> = []
    
    // MARK: - Child ViewModels
    @Published var mlbViewModel = MLBViewModel()
    @Published var nflViewModel = NFLViewModel()
    
    // MARK: - Services
    private let mlbService = MLBService.shared
    private let nflService = NFLService.shared
    private let perplexityService = PerplexityService.shared
    private let kalshiService = KalshiService.shared
    
    // MARK: - Scroll Management
    let scrollToTopID = "scrollToTop"
    
    init() {
        // Initialize default metrics and splits for both leagues
        mlbViewModel.loadMetrics()
        mlbViewModel.loadSplits()
        nflViewModel.loadMetrics()
        nflViewModel.loadSplits()
    }
    
    // MARK: - League Management
    func switchToLeague(_ league: String) {
        selectedLeague = league
        players.removeAll()
        expandedAISummaries.removeAll()
        expandedAIInsights.removeAll()
        
        // Fetch data for the selected league
        if league == "MLB" {
            fetchMLBData()
        } else {
            fetchNFLData()
        }
    }
    
    // MARK: - Data Fetching
    func fetchMLBData() {
        isLoadingPlayers = true
        
        mlbService.fetchPlayerRankings(
            period: mlbViewModel.selectedPeriod,
            position: mlbViewModel.positionMapping[mlbViewModel.selectedPosition] ?? "",
            metric: mlbViewModel.selectedMetric.key,
            split: mlbViewModel.selectedSplit.key
        ) { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success(let response):
                    self?.players = self?.enrichPlayersWithMetadata(response.output.ranks) ?? []
                    self?.isLoadingPlayers = false
                    print("⚾ MLB Players loaded: \(self?.players.map { $0.name } ?? [])")
                case .failure(let error):
                    print("❌ Failed to fetch MLB players: \(error)")
                    self?.isLoadingPlayers = false
                }
            }
        }
    }
    
    func fetchNFLData() {
        isLoadingPlayers = true
        
        nflService.fetchPlayerRankings(
            season: nflViewModel.selectedSeason,
            position: nflViewModel.positionMapping[nflViewModel.selectedPosition] ?? "",
            metric: nflViewModel.selectedMetric.key,
            split: nflViewModel.selectedSplit.key
        ) { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success(let response):
                    self?.players = self?.enrichPlayersWithMetadata(response.output.ranks) ?? []
                    self?.isLoadingPlayers = false
                    print("🏈 NFL Players loaded: \(self?.players.map { $0.name } ?? [])")
                case .failure(let error):
                    print("❌ Failed to fetch NFL players: \(error)")
                    self?.isLoadingPlayers = false
                }
            }
        }
    }
    
    // MARK: - Player Data Enrichment
    private func enrichPlayersWithMetadata(_ rankedPlayers: [RankedPlayer]) -> [Player] {
        return rankedPlayers.map { rankedPlayer in
            let player = Player(
                rank: rankedPlayer.rank,
                name: rankedPlayer.bio?.fullName ?? "Unknown Player",
                value: rankedPlayer.value,
                scopeId: rankedPlayer.scopeId,
                headshotURL: nil, // Will be loaded lazily
                bio: rankedPlayer.bio
            )
            return player
        }
    }
    
    // MARK: - Lazy Loading
    func lazyLoadPlayerData(for player: Player, index: Int) {
        guard player.aiSummary.isEmpty && !player.isLoadingSummary else { return }
        
        let isNFL = selectedLeague == "NFL"
        
        // Set loading states
        player.updateData(isLoadingSummary: true, isLoadingStatInsight: true)
        
        // Fetch AI summary
        fetchPlayerSummary(for: player, index: index, isNFL: isNFL)
        
        // Small delay before next requests
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            // Fetch stat insight
            self.fetchStatInsight(for: player, index: index, isNFL: isNFL)
            
            // Fetch market data
            if let team = player.teams.first {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                    self.fetchMarketData(for: player, index: index, teamAbbreviation: team.teamAbbreviation, isNFL: isNFL)
                }
            }
        }
    }
    
    // MARK: - Individual Data Fetching
    private func fetchPlayerSummary(for player: Player, index: Int, isNFL: Bool) {
        perplexityService.fetchPlayerSummary(for: player.name, isNFL: isNFL) { result in
            DispatchQueue.main.async {
                guard index < self.players.count else { return }
                
                switch result {
                case .success(let summary):
                    self.players[index].updateData(aiSummary: summary, isLoadingSummary: false)
                case .failure(let error):
                    print("❌ Failed to fetch AI summary for \(player.name): \(error)")
                    self.players[index].updateData(isLoadingSummary: false)
                }
            }
        }
    }
    
    private func fetchStatInsight(for player: Player, index: Int, isNFL: Bool) {
        if isNFL {
            nflService.fetchAIStatInsight(
                for: player.scopeId,
                selectedMetric: nflViewModel.selectedMetric.key
            ) { result in
                DispatchQueue.main.async {
                    guard index < self.players.count else { return }
                    
                    switch result {
                    case .success(let insight):
                        // Find the highest relevancy score insight
                        let bestInsight = insight.output.insights.max { $0.relevancy_score < $1.relevancy_score }
                        let aiStatInsight = AIStatInsight(output: insight.output)
                        self.players[index].updateData(aiStatInsight: aiStatInsight, isLoadingStatInsight: false)
                    case .failure(let error):
                        print("❌ Failed to fetch NFL stat insight for \(player.name): \(error)")
                        self.players[index].updateData(isLoadingStatInsight: false)
                    }
                }
            }
        } else {
            mlbService.fetchAIStatInsight(
                for: player.scopeId,
                selectedMetric: mlbViewModel.selectedMetric.displayName
            ) { result in
                DispatchQueue.main.async {
                    guard index < self.players.count else { return }
                    
                    switch result {
                    case .success(let insight):
                        self.players[index].updateData(aiStatInsight: insight, isLoadingStatInsight: false)
                    case .failure(let error):
                        print("❌ Failed to fetch MLB stat insight for \(player.name): \(error)")
                        self.players[index].updateData(isLoadingStatInsight: false)
                    }
                }
            }
        }
    }
    
    private func fetchMarketData(for player: Player, index: Int, teamAbbreviation: String, isNFL: Bool) {
        kalshiService.fetchMarketData(for: teamAbbreviation, isNFL: isNFL) { result in
            DispatchQueue.main.async {
                guard index < self.players.count else { return }
                
                switch result {
                case .success(let marketData):
                    self.players[index].updateData(marketData: marketData)
                case .failure(let error):
                    print("❌ Failed to fetch market data for \(teamAbbreviation): \(error)")
                }
            }
        }
    }
    
    // MARK: - UI Helper Methods
    func scrollToTop(with proxy: ScrollViewProxy) {
        withAnimation(.easeInOut(duration: 0.5)) {
            proxy.scrollTo(scrollToTopID, anchor: UnitPoint.top)
        }
    }
    
    func toggleAISummary(for playerId: UUID) {
        if expandedAISummaries.contains(playerId) {
            expandedAISummaries.remove(playerId)
        } else {
            expandedAISummaries.insert(playerId)
        }
    }
    
    func toggleAIInsight(for index: Int) {
        if expandedAIInsights.contains(index) {
            expandedAIInsights.remove(index)
        } else {
            expandedAIInsights.insert(index)
        }
    }
    
    func isAISummaryExpanded(for playerId: UUID) -> Bool {
        return expandedAISummaries.contains(playerId)
    }
    
    func isAIInsightExpanded(for index: Int) -> Bool {
        return expandedAIInsights.contains(index)
    }
}