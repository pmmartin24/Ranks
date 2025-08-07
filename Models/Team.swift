import Foundation

// MARK: - Team Model
struct Team: Codable {
    let name: String
    let abbreviation: String?
    let alias: String?
    let market: String?
    
    // Computed property to get the team abbreviation from either field
    var teamAbbreviation: String {
        return abbreviation ?? alias ?? "UNK"
    }
}

// MARK: - Kalshi Market Data Models
struct MarketData: Codable {
    let probability: Int
    let priceChange: Int
    let teamAbbreviation: String
    let opposingTeam: String?
    let opposingProbability: Int?
    let volume: Int?
    let eventTitle: String?
    
    var probabilityPercentage: String {
        return "\(probability)%"
    }
    
    var changeDisplay: String {
        return "\(abs(priceChange))"
    }
    
    var isPositiveChange: Bool {
        return priceChange >= 0
    }
    
    var marketSummary: String {
        if let opposing = opposingTeam, let oppProb = opposingProbability {
            return "\(teamAbbreviation): \(probability)%, \(opposing): \(oppProb)%"
        } else {
            return "\(teamAbbreviation): \(probability)%"
        }
    }
}

struct KalshiMarket: Codable {
    let ticker: String
    let yes_subtitle: String
    let yes_bid: Int?
    let yes_ask: Int?
    let last_price: Int
    let price_delta: Int?
}

struct KalshiEvent: Codable {
    let series_ticker: String
    let event_title: String
    let total_volume: Int
    let markets: [KalshiMarket]
}

struct KalshiResponse: Codable {
    let events: [KalshiEvent]
}

// MARK: - NFL Team Models
struct NFLTeamProfile: Codable {
    let logos: NFLTeamLogos
}

struct NFLTeamLogos: Codable {
    let light: String
    let dark: String
}