import Foundation
import SwiftUI

// MARK: - NFL View Model
class NFLViewModel: ObservableObject {
    
    // MARK: - Published Properties
    @Published var selectedSeason = AppConstants.NFL.defaultSeason
    @Published var selectedPosition = AppConstants.NFL.defaultPosition
    @Published var selectedMetric: Metric = Metric(
        category: "rushing",
        name: "touchdowns",
        key: "rushing.touchdowns",
        weight: 1.0,
        high_value_ind: "good",
        nlg_template: "Touchdowns",
        subjects: ["team", "player"],
        numeric_format: "XX"
    )
    @Published var selectedSplit: Split = Split(
        key: "location:home",
        type: "location",
        value: "home",
        label: "Home",
        weight: 0.95,
        requiresPosition: false
    )
    
    @Published var metrics: [Metric] = []
    @Published var splits: [Split] = []
    
    // MARK: - Constants
    let seasons = AppConstants.NFL.seasons
    let positions = AppConstants.NFL.positions
    let positionMapping = AppConstants.NFL.positionMapping
    
    // MARK: - Initialization
    init() {
        loadMetrics()
        loadSplits()
    }
    
    // MARK: - Data Loading
    func loadMetrics(completion: (() -> Void)? = nil) {
        DispatchQueue.main.async {
            switch self.selectedPosition {
            case "QB":
                self.metrics = self.getQBMetrics()
            case "RB":
                self.metrics = self.getRBMetrics()
            case "WR":
                self.metrics = self.getWRMetrics()
            case "TE":
                self.metrics = self.getTEMetrics()
            case "DL", "LB", "DB":
                self.metrics = self.getDefenseMetrics()
            case "ST":
                self.metrics = self.getSpecialTeamsMetrics()
            default:
                self.metrics = self.getRBMetrics()
            }
            
            // Set the first metric as selected
            self.selectedMetric = self.metrics.first ?? self.selectedMetric
            completion?()
        }
    }
    
    func loadSplits() {
        splits = [
            Split(key: "location:home", type: "location", value: "home", label: "Home", weight: 0.95, requiresPosition: false),
            Split(key: "location:away", type: "location", value: "away", label: "Away", weight: 0.95, requiresPosition: false),
            Split(key: "vs_division", type: "opponent", value: "division", label: "vs Division", weight: 0.9, requiresPosition: false),
            Split(key: "vs_conference", type: "opponent", value: "conference", label: "vs Conference", weight: 0.9, requiresPosition: false),
            Split(key: "prime_time", type: "situation", value: "prime_time", label: "Prime Time", weight: 0.85, requiresPosition: false)
        ]
        selectedSplit = splits.first ?? selectedSplit
    }
    
    // MARK: - Position-Specific Metrics
    private func getQBMetrics() -> [Metric] {
        return [
            Metric(category: "passing", name: "touchdowns", key: "passing.touchdowns", weight: 0.95, high_value_ind: "good", nlg_template: "Touchdowns", subjects: ["team", "player"], numeric_format: "XX"),
            Metric(category: "passing", name: "yards", key: "passing.yards", weight: 0.9, high_value_ind: "good", nlg_template: "Passing Yards", subjects: ["team", "player"], numeric_format: "XXXX"),
            Metric(category: "passing", name: "completions", key: "passing.completions", weight: 0.8, high_value_ind: "good", nlg_template: "Completions", subjects: ["team", "player"], numeric_format: "XXX"),
            Metric(category: "passing", name: "interceptions", key: "passing.interceptions", weight: 0.7, high_value_ind: "bad", nlg_template: "Interceptions", subjects: ["team", "player"], numeric_format: "XX"),
            Metric(category: "passing", name: "rating", key: "passing.rating", weight: 1.0, high_value_ind: "good", nlg_template: "QB Rating", subjects: ["team", "player"], numeric_format: "XXX.X")
        ]
    }
    
    private func getRBMetrics() -> [Metric] {
        return [
            Metric(category: "rushing", name: "touchdowns", key: "rushing.touchdowns", weight: 0.95, high_value_ind: "good", nlg_template: "Touchdowns", subjects: ["team", "player"], numeric_format: "XX"),
            Metric(category: "rushing", name: "yards", key: "rushing.yards", weight: 0.9, high_value_ind: "good", nlg_template: "Rushing Yards", subjects: ["team", "player"], numeric_format: "XXXX"),
            Metric(category: "rushing", name: "attempts", key: "rushing.attempts", weight: 0.8, high_value_ind: "good", nlg_template: "Rushing Attempts", subjects: ["team", "player"], numeric_format: "XXX"),
            Metric(category: "rushing", name: "yards_per_attempt", key: "rushing.yards_per_attempt", weight: 0.85, high_value_ind: "good", nlg_template: "Yards Per Carry", subjects: ["team", "player"], numeric_format: "XX.X")
        ]
    }
    
    private func getWRMetrics() -> [Metric] {
        return [
            Metric(category: "receiving", name: "touchdowns", key: "receiving.touchdowns", weight: 0.95, high_value_ind: "good", nlg_template: "Touchdowns", subjects: ["team", "player"], numeric_format: "XX"),
            Metric(category: "receiving", name: "yards", key: "receiving.yards", weight: 0.9, high_value_ind: "good", nlg_template: "Receiving Yards", subjects: ["team", "player"], numeric_format: "XXXX"),
            Metric(category: "receiving", name: "receptions", key: "receiving.receptions", weight: 0.85, high_value_ind: "good", nlg_template: "Receptions", subjects: ["team", "player"], numeric_format: "XXX"),
            Metric(category: "receiving", name: "yards_per_reception", key: "receiving.yards_per_reception", weight: 0.8, high_value_ind: "good", nlg_template: "Yards Per Reception", subjects: ["team", "player"], numeric_format: "XX.X")
        ]
    }
    
    private func getTEMetrics() -> [Metric] {
        return [
            Metric(category: "receiving", name: "touchdowns", key: "receiving.touchdowns", weight: 0.95, high_value_ind: "good", nlg_template: "Touchdowns", subjects: ["team", "player"], numeric_format: "XX"),
            Metric(category: "receiving", name: "yards", key: "receiving.yards", weight: 0.9, high_value_ind: "good", nlg_template: "Receiving Yards", subjects: ["team", "player"], numeric_format: "XXXX"),
            Metric(category: "receiving", name: "receptions", key: "receiving.receptions", weight: 0.85, high_value_ind: "good", nlg_template: "Receptions", subjects: ["team", "player"], numeric_format: "XXX")
        ]
    }
    
    private func getDefenseMetrics() -> [Metric] {
        return [
            Metric(category: "defense", name: "sacks", key: "defense.sacks", weight: 0.95, high_value_ind: "good", nlg_template: "Sack Leaders", subjects: ["team", "player"], numeric_format: "XX.X"),
            Metric(category: "defense", name: "tackles", key: "defense.tackles", weight: 0.9, high_value_ind: "good", nlg_template: "Tackles", subjects: ["team", "player"], numeric_format: "XXX"),
            Metric(category: "defense", name: "interceptions", key: "defense.interceptions", weight: 0.9, high_value_ind: "good", nlg_template: "Interceptions", subjects: ["team", "player"], numeric_format: "XX")
        ]
    }
    
    private func getSpecialTeamsMetrics() -> [Metric] {
        return [
            Metric(category: "kicking", name: "field_goals_made", key: "kicking.field_goals_made", weight: 0.9, high_value_ind: "good", nlg_template: "Field Goals Made", subjects: ["team", "player"], numeric_format: "XX"),
            Metric(category: "kicking", name: "extra_points_made", key: "kicking.extra_points_made", weight: 0.8, high_value_ind: "good", nlg_template: "Extra Points Made", subjects: ["team", "player"], numeric_format: "XX"),
            Metric(category: "punting", name: "average", key: "punting.average", weight: 0.85, high_value_ind: "good", nlg_template: "Punt Average", subjects: ["team", "player"], numeric_format: "XX.X")
        ]
    }
    
    // MARK: - Selection Handlers
    func selectSeason(_ season: String) {
        selectedSeason = season
    }
    
    func selectPosition(_ position: String) {
        selectedPosition = position
        // Automatically load metrics for the new position
        loadMetrics()
    }
    
    func selectMetric(_ metric: Metric) {
        selectedMetric = metric
    }
    
    func selectSplit(_ split: Split) {
        selectedSplit = split
    }
    
    // MARK: - UI Helper Methods
    func getMetricDisplayName() -> String {
        return selectedMetric.displayName
    }
    
    func selectedSeasonBackground(_ season: String) -> some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(selectedSeason == season ? Color.white.opacity(0.2) : Color.clear)
    }
    
    func selectedPositionBackground(_ position: String) -> some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(selectedPosition == position ? Color.white.opacity(0.2) : Color.clear)
    }
    
    func selectedSeasonTextColor(_ season: String) -> Color {
        return selectedSeason == season ? .white : Color.white.opacity(0.7)
    }
    
    func selectedPositionTextColor(_ position: String) -> Color {
        return selectedPosition == position ? .white : Color.white.opacity(0.7)
    }
}