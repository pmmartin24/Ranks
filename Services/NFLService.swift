import Foundation

// MARK: - NFL Service
class NFLService {
    static let shared = NFLService()
    private let apiService = APIService.shared
    
    private init() {}
    
    // MARK: - Fetch NFL Player Rankings
    func fetchPlayerRankings(
        season: String,
        position: String,
        metric: String,
        split: String,
        completion: @escaping (Result<APIResponse, APIError>) -> Void
    ) {
        guard let url = URL(string: "\(APIService.BaseURLs.foxSports)/sports/football/nfl/rankings") else {
            completion(.failure(.invalidURL))
            return
        }
        
        let requestBody: [String: Any] = [
            "season": season,
            "position": position,
            "metric": metric,
            "split": split,
            "limit": 50,
            "include_metadata": true
        ]
        
        do {
            let body = try JSONSerialization.data(withJSONObject: requestBody)
            
            print("🏈 Fetching NFL rankings - Season: \(season), Position: \(position), Metric: \(metric), Split: \(split)")
            
            apiService.performRequest(
                url: url,
                method: .POST,
                headers: [
                    "Content-Type": "application/json",
                    "Accept": "application/json",
                    "x-api-key": APIService.Headers.foxSportsAPIKey
                ],
                body: body,
                responseType: APIResponse.self,
                completion: completion
            )
        } catch {
            completion(.failure(.decodingError(error)))
        }
    }
    
    // MARK: - Fetch NFL AI Stat Insight
    func fetchAIStatInsight(
        for playerId: String,
        selectedMetric: String,
        completion: @escaping (Result<AIStatInsight, APIError>) -> Void
    ) {
        guard let url = URL(string: "\(APIService.BaseURLs.foxSports)/insights/football/nfl/rpc/generate_insights") else {
            completion(.failure(.invalidURL))
            return
        }
        
        let requestBody: [String: Any] = [
            "career": false,
            "actor_type": "player",
            "actor_id": playerId,
            "number_of_insights": 50,
            "metrics": [selectedMetric],
            "minimum_relevancy": 85,
            "minimum_rank": 10,
            "performance": "strong"
        ]
        
        do {
            let body = try JSONSerialization.data(withJSONObject: requestBody)
            
            print("🧠 Fetching NFL AI stat insight for player \(playerId) with metric: \(selectedMetric)")
            
            apiService.performRequest(
                url: url,
                method: .POST,
                headers: [
                    "Content-Type": "application/json",
                    "Accept": "application/json",
                    "x-api-key": APIService.Headers.foxSportsAPIKey
                ],
                body: body,
                responseType: AIStatInsight.self,
                completion: completion
            )
        } catch {
            completion(.failure(.decodingError(error)))
        }
    }
    
    // MARK: - Fetch NFL Player Headshot
    func fetchPlayerHeadshot(
        for playerId: String,
        completion: @escaping (Result<NFLPlayerLookupResponse, APIError>) -> Void
    ) {
        guard let url = URL(string: "\(APIService.BaseURLs.foxSports)/webapi/fox_api/football/nfl/player_lookup/\(playerId)") else {
            completion(.failure(.invalidURL))
            return
        }
        
        print("📸 Fetching NFL player headshot for playerId: \(playerId)")
        
        apiService.performRequest(
            url: url,
            method: .GET,
            headers: ["x-api-key": APIService.Headers.foxSportsAPIKey],
            responseType: NFLPlayerLookupResponse.self,
            completion: completion
        )
    }
    
    // MARK: - Fetch NFL Team Logo
    func fetchTeamLogo(
        for abbreviation: String,
        completion: @escaping (Result<NFLTeamProfile, APIError>) -> Void
    ) {
        guard let gsisId = AppConstants.NFL.gsisMapping[abbreviation] else {
            print("❌ No GSIS ID found for team abbreviation: \(abbreviation)")
            completion(.failure(.invalidURL))
            return
        }
        
        guard let url = URL(string: "\(APIService.BaseURLs.foxSports)/webapi/fox_api/football/nfl/team_profile/\(gsisId)?season_type=reg&season=2024&vendor=gsis") else {
            completion(.failure(.invalidURL))
            return
        }
        
        print("🏈 Fetching NFL team logo for \(abbreviation) (GSIS ID: \(gsisId))")
        
        apiService.performRequest(
            url: url,
            method: .GET,
            headers: ["x-api-key": APIService.Headers.foxSportsAPIKey],
            responseType: NFLTeamProfile.self,
            completion: completion
        )
    }
}