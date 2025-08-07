import Foundation

// MARK: - AI Stat Insight Models
struct AIStatInsight: Codable {
    let output: AIStatInsightOutput
}

struct AIStatInsightOutput: Codable {
    let insights: [StatInsight]
    let season: SeasonInfo
    let query: String
    let metric: String
}

struct StatInsight: Codable {
    let insight: String
    let relevancy_score: Double
}

// MARK: - Season Info (Flexible Decoding)
struct SeasonInfo: Codable {
    let year: Int
    let seasonType: String?
    
    enum CodingKeys: String, CodingKey {
        case year, seasonType = "season_type"
    }
    
    init(from decoder: Decoder) throws {
        // Try to decode as a single value (string) first
        if let singleValueContainer = try? decoder.singleValueContainer() {
            if let stringValue = try? singleValueContainer.decode(String.self) {
                // Parse year from string like "2024"
                self.year = Int(stringValue) ?? 2024
                self.seasonType = nil
                return
            }
        }
        
        // Try to decode as a keyed container (dictionary)
        let keyedContainer = try decoder.container(keyedBy: CodingKeys.self)
        self.year = try keyedContainer.decode(Int.self, forKey: .year)
        self.seasonType = try keyedContainer.decodeIfPresent(String.self, forKey: .seasonType)
    }
    
    func encode(to encoder: Encoder) throws {
        var keyedContainer = encoder.container(keyedBy: CodingKeys.self)
        try keyedContainer.encode(year, forKey: .year)
        if let seasonType = seasonType {
            try keyedContainer.encode(seasonType, forKey: .seasonType)
        }
    }
}

// MARK: - Perplexity API Models
struct PerplexityRequest: Codable {
    let model: String
    let messages: [PerplexityMessage]
}

struct PerplexityMessage: Codable {
    let role: String
    let content: String
}

struct PerplexityResponse: Codable {
    let choices: [PerplexityChoice]
}

struct PerplexityChoice: Codable {
    let message: PerplexityMessage
}