import Foundation

// MARK: - Kalshi Service
class KalshiService {
    static let shared = KalshiService()
    private let apiService = APIService.shared
    
    private init() {}
    
    // MARK: - Fetch Market Data
    func fetchMarketData(
        for teamAbbreviation: String,
        isNFL: Bool = false,
        completion: @escaping (Result<MarketData, APIError>) -> Void
    ) {
        // Get full team name based on league
        let fullTeamName = getFullTeamName(from: teamAbbreviation, isNFL: isNFL)
        
        // Construct search query
        let searchQuery = fullTeamName.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        
        guard let url = URL(string: "\(APIService.BaseURLs.kalshi)/events?series_ticker=&search=\(searchQuery)&limit=5") else {
            completion(.failure(.invalidURL))
            return
        }
        
        print("💰 Fetching Kalshi market data for \(fullTeamName) (\(teamAbbreviation))")
        
        apiService.performRequest(
            url: url,
            method: .GET,
            headers: [:],
            responseType: KalshiResponse.self
        ) { result in
            switch result {
            case .success(let response):
                // Process the response to extract market data
                if let marketData = self.processKalshiResponse(response, for: teamAbbreviation) {
                    completion(.success(marketData))
                } else {
                    completion(.failure(.noData))
                }
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
    // MARK: - Process Kalshi Response
    private func processKalshiResponse(_ response: KalshiResponse, for teamAbbreviation: String) -> MarketData? {
        // Find the most relevant event and market
        guard let event = response.events.first,
              let market = event.markets.first else {
            return nil
        }
        
        let probability = market.last_price
        let priceChange = market.price_delta ?? 0
        let eventTitle = event.event_title
        
        return MarketData(
            probability: probability,
            priceChange: priceChange,
            teamAbbreviation: teamAbbreviation,
            opposingTeam: nil, // Could be extracted from event title if needed
            opposingProbability: nil,
            volume: event.total_volume,
            eventTitle: eventTitle
        )
    }
    
    // MARK: - Get Full Team Name
    private func getFullTeamName(from abbreviation: String, isNFL: Bool) -> String {
        if isNFL {
            return getNFLFullTeamName(from: abbreviation)
        } else {
            return getMLBFullTeamName(from: abbreviation)
        }
    }
    
    // MARK: - MLB Team Name Mapping
    private func getMLBFullTeamName(from abbreviation: String) -> String {
        let mlbTeamNames: [String: String] = [
            "ARI": "Arizona Diamondbacks",
            "ATL": "Atlanta Braves",
            "BAL": "Baltimore Orioles",
            "BOS": "Boston Red Sox",
            "CHC": "Chicago Cubs",
            "CWS": "Chicago White Sox",
            "CIN": "Cincinnati Reds",
            "CLE": "Cleveland Guardians",
            "COL": "Colorado Rockies",
            "DET": "Detroit Tigers",
            "HOU": "Houston Astros",
            "KC": "Kansas City Royals",
            "LAA": "Los Angeles Angels",
            "LAD": "Los Angeles Dodgers",
            "MIA": "Miami Marlins",
            "MIL": "Milwaukee Brewers",
            "MIN": "Minnesota Twins",
            "NYM": "New York Mets",
            "NYY": "New York Yankees",
            "OAK": "Oakland Athletics",
            "PHI": "Philadelphia Phillies",
            "PIT": "Pittsburgh Pirates",
            "SD": "San Diego Padres",
            "SF": "San Francisco Giants",
            "SEA": "Seattle Mariners",
            "STL": "St. Louis Cardinals",
            "TB": "Tampa Bay Rays",
            "TEX": "Texas Rangers",
            "TOR": "Toronto Blue Jays",
            "WSH": "Washington Nationals"
        ]
        
        return mlbTeamNames[abbreviation] ?? abbreviation
    }
    
    // MARK: - NFL Team Name Mapping
    private func getNFLFullTeamName(from abbreviation: String) -> String {
        let nflTeamNames: [String: String] = [
            "ARI": "Arizona Cardinals",
            "ATL": "Atlanta Falcons",
            "BAL": "Baltimore Ravens",
            "BUF": "Buffalo Bills",
            "CAR": "Carolina Panthers",
            "CHI": "Chicago Bears",
            "CIN": "Cincinnati Bengals",
            "CLE": "Cleveland Browns",
            "DAL": "Dallas Cowboys",
            "DEN": "Denver Broncos",
            "DET": "Detroit Lions",
            "GB": "Green Bay Packers",
            "HOU": "Houston Texans",
            "IND": "Indianapolis Colts",
            "JAX": "Jacksonville Jaguars",
            "KC": "Kansas City Chiefs",
            "LV": "Las Vegas Raiders",
            "LAC": "Los Angeles Chargers",
            "LAR": "Los Angeles Rams",
            "LA": "Los Angeles Rams",
            "MIA": "Miami Dolphins",
            "MIN": "Minnesota Vikings",
            "NE": "New England Patriots",
            "NO": "New Orleans Saints",
            "NYG": "New York Giants",
            "NYJ": "New York Jets",
            "PHI": "Philadelphia Eagles",
            "PIT": "Pittsburgh Steelers",
            "SF": "San Francisco 49ers",
            "SEA": "Seattle Seahawks",
            "TB": "Tampa Bay Buccaneers",
            "TEN": "Tennessee Titans",
            "WAS": "Washington Commanders"
        ]
        
        return nflTeamNames[abbreviation] ?? abbreviation
    }
    
    // MARK: - Async/Await Version
    func fetchMarketData(
        for teamAbbreviation: String,
        isNFL: Bool = false
    ) async throws -> MarketData {
        return try await withCheckedThrowingContinuation { continuation in
            fetchMarketData(for: teamAbbreviation, isNFL: isNFL) { result in
                continuation.resume(with: result)
            }
        }
    }
}