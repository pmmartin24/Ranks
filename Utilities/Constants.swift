import Foundation

// MARK: - App Constants
struct AppConstants {
    
    // MARK: - MLB Constants
    struct MLB {
        static let periods = ["2025", "2024", "Career"]
        static let positions = ["C", "1B", "2B", "3B", "SS", "LF", "CF", "RF"]
        
        // Position mapping for split_key values
        static let positionMapping: [String: String] = [
            "C": "by_player_position:catcher",
            "1B": "by_player_position:first_base",
            "2B": "by_player_position:second_base",
            "3B": "by_player_position:third_base",
            "SS": "by_player_position:shortstop",
            "LF": "by_player_position:left_field",
            "CF": "by_player_position:center_field",
            "RF": "by_player_position:right_field"
        ]
        
        static let defaultPosition = "3B"
        static let defaultPeriod = "2025"
    }
    
    // MARK: - NFL Constants
    struct NFL {
        static let seasons = ["2024", "2023", "2022", "2021"]
        static let positions = ["QB", "RB", "WR", "TE", "DL", "LB", "DB", "ST"]
        
        // NFL Position mapping for split_key values
        static let positionMapping: [String: String] = [
            "QB": "by_player_position:quarterback",
            "RB": "by_player_position:running_back", 
            "WR": "by_player_position:wide_receiver",
            "TE": "by_player_position:tight_end",
            "DL": "by_player_position:defensive_line",
            "LB": "by_player_position:linebacker",
            "DB": "by_player_position:defensive_back",
            "ST": "by_player_position:special_teams"
        ]
        
        static let defaultPosition = "RB"
        static let defaultSeason = "2024"
        
        // NFL team abbreviations for logo fetching
        static let teamAbbreviations = ["ARI", "ATL", "BAL", "BUF", "CAR", "CHI", "CIN", "CLE", "DAL", "DEN", "DET", "GB", "HOU", "IND", "JAX", "KC", "LV", "LAC", "LAR", "LA", "MIA", "MIN", "NE", "NO", "NYG", "NYJ", "PHI", "PIT", "SF", "SEA", "TB", "TEN", "WAS"]
        
        // NFL GSIS ID mapping for team logos
        static let gsisMapping: [String: String] = [
            "ARI": "5169", "ATL": "5170", "BAL": "5171", "BUF": "5172",
            "CAR": "5173", "CHI": "5174", "CIN": "5175", "CLE": "5176",
            "DAL": "5177", "DEN": "5178", "DET": "5179", "GB": "5180",
            "HOU": "5181", "IND": "5182", "JAX": "5183", "KC": "5184",
            "LV": "5185", "LAC": "5186", "LAR": "5187", "LA": "5187",
            "MIA": "5188", "MIN": "5189", "NE": "5190", "NO": "5191",
            "NYG": "5192", "NYJ": "5193", "PHI": "5194", "PIT": "5195",
            "SF": "5196", "SEA": "5197", "TB": "5198", "TEN": "5199", "WAS": "5200"
        ]
    }
    
    // MARK: - API Endpoints
    struct API {
        static let foxSportsBase = "https://datahub.fox.ai"
        static let perplexityBase = "https://api.perplexity.ai"
        static let kalshiBase = "https://trading-api.kalshi.com/trade-api/v2"
        
        struct Headers {
            static let foxSportsAPIKey = "YvlBLhqSHg2oTxheeTdXP4M80Mc1H2pQ3pgFnuhs"
            static let perplexityAPIKey = "pplx-33d1b6a0e6f5c1b4e2c2d6b7d3f8e9a0b1c2d3e4f5"
        }
    }
    
    // MARK: - UI Constants
    struct UI {
        static let scrollToTopID = "scrollToTop"
        static let cardCornerRadius: CGFloat = 12
        static let componentBackgroundColor = (red: 0.098, green: 0.098, blue: 0.098) // #191919
        static let navigationCornerRadius: CGFloat = 24
    }
}