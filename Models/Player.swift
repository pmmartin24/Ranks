import Foundation
import SwiftUI

// MARK: - Player Data State (Consolidated for Performance)
struct PlayerDataState {
    var headshotURL: URL?
    var aiSummary: String = ""
    var isLoadingSummary: Bool = false
    var aiStatInsight: AIStatInsight?
    var isLoadingStatInsight: Bool = false
    var marketData: MarketData?
}

// MARK: - Optimized Player View Model
class Player: Identifiable, ObservableObject {
    let id = UUID()
    let rank: Int
    var name: String
    let value: Double
    let scopeId: String
    let bio: PlayerBio?
    
    // Consolidated state to reduce @Published properties
    @Published var dataState = PlayerDataState()
    
    init(rank: Int, name: String, value: Double, scopeId: String, headshotURL: URL?, bio: PlayerBio?) {
        self.rank = rank
        self.name = name
        self.value = value
        self.scopeId = scopeId
        self.bio = bio
        self.dataState.headshotURL = headshotURL
    }
    
    // Convenience properties for backward compatibility
    var headshotURL: URL? {
        get { dataState.headshotURL }
        set { dataState.headshotURL = newValue }
    }
    
    var aiSummary: String {
        get { dataState.aiSummary }
        set { dataState.aiSummary = newValue }
    }
    
    var isLoadingSummary: Bool {
        get { dataState.isLoadingSummary }
        set { dataState.isLoadingSummary = newValue }
    }
    
    var aiStatInsight: AIStatInsight? {
        get { dataState.aiStatInsight }
        set { dataState.aiStatInsight = newValue }
    }
    
    var isLoadingStatInsight: Bool {
        get { dataState.isLoadingStatInsight }
        set { dataState.isLoadingStatInsight = newValue }
    }
    
    var marketData: MarketData? {
        get { dataState.marketData }
        set { dataState.marketData = newValue }
    }
    
    // Batch update method to minimize UI updates
    func updateData(headshotURL: URL? = nil, 
                   aiSummary: String? = nil, 
                   isLoadingSummary: Bool? = nil,
                   aiStatInsight: AIStatInsight? = nil,
                   isLoadingStatInsight: Bool? = nil,
                   marketData: MarketData? = nil) {
        
        var newState = dataState
        
        if let headshotURL = headshotURL { newState.headshotURL = headshotURL }
        if let aiSummary = aiSummary { newState.aiSummary = aiSummary }
        if let isLoadingSummary = isLoadingSummary { newState.isLoadingSummary = isLoadingSummary }
        if let aiStatInsight = aiStatInsight { newState.aiStatInsight = aiStatInsight }
        if let isLoadingStatInsight = isLoadingStatInsight { newState.isLoadingStatInsight = isLoadingStatInsight }
        if let marketData = marketData { newState.marketData = marketData }
        
        // Single state update triggers only one UI refresh
        self.dataState = newState
    }
    
    // Computed properties for compatibility with existing UI
    var teams: [Team] {
        return bio?.teams ?? []
    }
    
    var primaryPosition: String {
        return bio?.primary_position ?? ""
    }
    
    var jersey: Int {
        return bio?.jersey ?? 0
    }
}

// MARK: - Player Bio Models
struct PlayerBio: Codable {
    let full_name: String?
    let primary_position: String?
    let jersey: Int?
    let teams: [Team]?
    
    var fullName: String? {
        return full_name
    }
}