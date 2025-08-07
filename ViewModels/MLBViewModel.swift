import Foundation
import SwiftUI

// MARK: - MLB View Model
class MLBViewModel: ObservableObject {
    
    // MARK: - Published Properties
    @Published var selectedPeriod = AppConstants.MLB.defaultPeriod
    @Published var selectedPosition = AppConstants.MLB.defaultPosition
    @Published var selectedMetric: Metric = Metric(
        category: "batting",
        name: "home_runs",
        key: "batting.home_runs",
        weight: 0.9,
        high_value_ind: "good",
        nlg_template: "Home Run Leaders",
        subjects: ["team", "player"],
        numeric_format: "XX"
    )
    @Published var selectedSplit: Split = Split(
        key: "by_player_position",
        type: "position",
        value: "position",
        label: "By Position",
        weight: 0.95,
        requiresPosition: true
    )
    
    @Published var metrics: [Metric] = []
    @Published var splits: [Split] = []
    
    // MARK: - Constants
    let periods = AppConstants.MLB.periods
    let positions = AppConstants.MLB.positions
    let positionMapping = AppConstants.MLB.positionMapping
    
    // MARK: - Initialization
    init() {
        loadMetrics()
        loadSplits()
    }
    
    // MARK: - Data Loading
    func loadMetrics() {
        metrics = getBattingMetrics()
        selectedMetric = metrics.first ?? selectedMetric
    }
    
    func loadSplits() {
        splits = [
            Split(key: "by_player_position", type: "position", value: "position", label: "By Position", weight: 0.95, requiresPosition: true),
            Split(key: "vs_left", type: "handedness", value: "left", label: "vs Left", weight: 0.9, requiresPosition: false),
            Split(key: "vs_right", type: "handedness", value: "right", label: "vs Right", weight: 0.9, requiresPosition: false),
            Split(key: "location:home", type: "location", value: "home", label: "Home", weight: 0.95, requiresPosition: false),
            Split(key: "location:away", type: "location", value: "away", label: "Away", weight: 0.95, requiresPosition: false),
            Split(key: "clutch", type: "situation", value: "clutch", label: "Clutch", weight: 0.85, requiresPosition: false)
        ]
        selectedSplit = splits.first ?? selectedSplit
    }
    
    // MARK: - Metric Definitions
    private func getBattingMetrics() -> [Metric] {
        return [
            Metric(category: "batting", name: "home_runs", key: "batting.home_runs", weight: 0.9, high_value_ind: "good", nlg_template: "Home Run Leaders", subjects: ["team", "player"], numeric_format: "XX"),
            Metric(category: "batting", name: "runs_batted_in", key: "batting.runs_batted_in", weight: 0.85, high_value_ind: "good", nlg_template: "RBI Leaders", subjects: ["team", "player"], numeric_format: "XXX"),
            Metric(category: "batting", name: "batting_average", key: "batting.batting_average", weight: 0.8, high_value_ind: "good", nlg_template: "Batting Average Leaders", subjects: ["team", "player"], numeric_format: "X.XXX"),
            Metric(category: "batting", name: "on_base_plus_slugging", key: "batting.on_base_plus_slugging", weight: 0.95, high_value_ind: "good", nlg_template: "OPS Leaders", subjects: ["team", "player"], numeric_format: "X.XXX"),
            Metric(category: "batting", name: "stolen_bases", key: "batting.stolen_bases", weight: 0.7, high_value_ind: "good", nlg_template: "Stolen Base Leaders", subjects: ["team", "player"], numeric_format: "XX"),
            Metric(category: "batting", name: "runs", key: "batting.runs", weight: 0.8, high_value_ind: "good", nlg_template: "Runs Leaders", subjects: ["team", "player"], numeric_format: "XXX"),
            Metric(category: "batting", name: "hits", key: "batting.hits", weight: 0.75, high_value_ind: "good", nlg_template: "Hits Leaders", subjects: ["team", "player"], numeric_format: "XXX"),
            Metric(category: "batting", name: "doubles", key: "batting.doubles", weight: 0.7, high_value_ind: "good", nlg_template: "Doubles Leaders", subjects: ["team", "player"], numeric_format: "XX"),
            Metric(category: "batting", name: "triples", key: "batting.triples", weight: 0.6, high_value_ind: "good", nlg_template: "Triples Leaders", subjects: ["team", "player"], numeric_format: "XX"),
            Metric(category: "batting", name: "walks", key: "batting.walks", weight: 0.7, high_value_ind: "good", nlg_template: "Walks Leaders", subjects: ["team", "player"], numeric_format: "XXX"),
            Metric(category: "batting", name: "strikeouts", key: "batting.strikeouts", weight: 0.6, high_value_ind: "bad", nlg_template: "Strikeouts", subjects: ["team", "player"], numeric_format: "XXX")
        ]
    }
    
    // MARK: - Selection Handlers
    func selectPeriod(_ period: String) {
        selectedPeriod = period
    }
    
    func selectPosition(_ position: String) {
        selectedPosition = position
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
    
    func selectedPeriodBackground(_ period: String) -> some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(selectedPeriod == period ? Color.white.opacity(0.2) : Color.clear)
    }
    
    func selectedPositionBackground(_ position: String) -> some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(selectedPosition == position ? Color.white.opacity(0.2) : Color.clear)
    }
    
    func selectedPeriodTextColor(_ period: String) -> Color {
        return selectedPeriod == period ? .white : Color.white.opacity(0.7)
    }
    
    func selectedPositionTextColor(_ position: String) -> Color {
        return selectedPosition == position ? .white : Color.white.opacity(0.7)
    }
}