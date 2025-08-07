import Foundation

// MARK: - MLB Service
class MLBService {
    static let shared = MLBService()
    private let apiService = APIService.shared
    
    private init() {}
    
    // MARK: - Fetch MLB Player Rankings
    func fetchPlayerRankings(
        period: String,
        position: String,
        metric: String,
        split: String,
        completion: @escaping (Result<APIResponse, APIError>) -> Void
    ) {
        guard let url = URL(string: "\(APIService.BaseURLs.foxSports)/sports/baseball/mlb/rankings") else {
            completion(.failure(.invalidURL))
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue(APIService.Headers.foxSportsAPIKey, forHTTPHeaderField: "x-api-key")
        
        let requestBody: [String: Any] = [
            "period": period,
            "position": position,
            "metric": metric,
            "split": split,
            "limit": 50,
            "include_metadata": true
        ]
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        } catch {
            completion(.failure(.decodingError(error)))
            return
        }
        
        print("⚾ Fetching MLB rankings - Period: \(period), Position: \(position), Metric: \(metric), Split: \(split)")
        
        apiService.performRequest(
            url: url,
            method: .POST,
            headers: [
                "Content-Type": "application/json",
                "Accept": "application/json",
                "x-api-key": APIService.Headers.foxSportsAPIKey
            ],
            body: request.httpBody,
            responseType: APIResponse.self,
            completion: completion
        )
    }
    
    // MARK: - Fetch MLB AI Stat Insight
    func fetchAIStatInsight(
        for playerId: String,
        selectedMetric: String,
        completion: @escaping (Result<AIStatInsight, APIError>) -> Void
    ) {
        guard let url = URL(string: "\(APIService.BaseURLs.foxSports)/insights/baseball/mlb/rpc/generate_insights") else {
            completion(.failure(.invalidURL))
            return
        }
        
        // Map selected metric to API metric format
        let apiMetric = mapMetricToAPI(selectedMetric)
        
        let requestBody: [String: Any] = [
            "career": true,
            "actor_type": "player",
            "actor_id": playerId,
            "number_of_insights": 50,
            "metrics": [apiMetric],
            "minimum_relevancy": 85,
            "minimum_rank": 10,
            "performance": "strong"
        ]
        
        do {
            let body = try JSONSerialization.data(withJSONObject: requestBody)
            
            print("🧠 Fetching MLB AI stat insight for player \(playerId) with metric: \(apiMetric)")
            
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
    
    // MARK: - Fetch Player Details
    func fetchPlayerDetails(
        for scopeId: String,
        completion: @escaping (Result<FoxSportsPlayerDetails, APIError>) -> Void
    ) {
        guard let url = URL(string: "\(APIService.BaseURLs.foxSports)/sports/baseball/mlb/players/\(scopeId)") else {
            completion(.failure(.invalidURL))
            return
        }
        
        print("👤 Fetching MLB player details for scopeId: \(scopeId)")
        
        apiService.performRequest(
            url: url,
            method: .GET,
            headers: ["x-api-key": APIService.Headers.foxSportsAPIKey],
            responseType: FoxSportsPlayerDetails.self,
            completion: completion
        )
    }
    
    // MARK: - Fetch Player Headshot
    func fetchPlayerHeadshot(
        for mlbamId: String,
        completion: @escaping (Result<FoxSportsPlayerDetails, APIError>) -> Void
    ) {
        guard let url = URL(string: "\(APIService.BaseURLs.foxSports)/webapi/fox_api/baseball/mlb/player/\(mlbamId)") else {
            completion(.failure(.invalidURL))
            return
        }
        
        print("📸 Fetching MLB player headshot for mlbamId: \(mlbamId)")
        
        apiService.performRequest(
            url: url,
            method: .GET,
            headers: ["x-api-key": APIService.Headers.foxSportsAPIKey],
            responseType: FoxSportsPlayerDetails.self,
            completion: completion
        )
    }
    
    // MARK: - Helper Methods
    private func mapMetricToAPI(_ metricName: String) -> String {
        let metricMappings: [String: String] = [
            "Home Run Leaders": "batting.home_runs",
            "RBI Leaders": "batting.runs_batted_in",
            "Batting Average Leaders": "batting.batting_average",
            "OPS Leaders": "batting.on_base_plus_slugging",
            "Stolen Base Leaders": "batting.stolen_bases",
            "Runs Leaders": "batting.runs",
            "Hits Leaders": "batting.hits",
            "Doubles Leaders": "batting.doubles",
            "Triples Leaders": "batting.triples",
            "Walks Leaders": "batting.walks",
            "Strikeouts": "batting.strikeouts"
        ]
        
        return metricMappings[metricName] ?? "batting.home_runs"
    }
}