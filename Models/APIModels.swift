import Foundation

// MARK: - API Response Models
struct APIResponse: Codable {
    let output: OutputData
}

struct OutputData: Codable {
    let ranks: [RankedPlayer]
}

struct RankedPlayer: Codable {
    let rank: Int
    let value: Double
    let scopeId: String
    let bio: PlayerBio?
    
    enum CodingKeys: String, CodingKey {
        case rank, value, scopeId = "scope_id", bio
    }
}

// MARK: - Athlete Metadata Models (Fox AI Datahub)
struct Athlete: Codable {
    let id: Int
    let firstName: String
    let lastName: String
    let headshotVersion: Int?
    let alternateIds: AlternateIds
    let headshots: HeadshotLinks?
    
    struct AlternateIds: Codable {
        let sportRadarGlobalId: String
    }
    
    struct HeadshotLinks: Codable {
        let Medium: URL?
        let Small: URL?
        let Large: URL?
    }
    
    var fullName: String {
        return "\(firstName) \(lastName)"
    }
}

// Try multiple possible response structures for Fox AI datahub
struct AthleteResponse: Codable {
    let athletes: [Athlete]
}

// Alternative response structure in case it's different
struct AlternativeAthleteResponse: Codable {
    let data: [Athlete]
}

// Another possible structure
struct AnotherAthleteResponse: Codable {
    let results: [Athlete]
}

// MARK: - Fox Sports Player Details Models
struct FoxSportsPlayerDetails: Codable {
    let id: String?
    let images: FoxSportsPlayerImages?
}

struct FoxSportsPlayerImages: Codable {
    let small: String?
    let medium: String?
    let large: String?
}

// MARK: - NFL Player Lookup Models
struct NFLPlayerLookupResponse: Codable {
    let id: String
    let name: String
    let jersey: Int?
    let primaryPosition: String
    let lastName: String
    let firstName: String
    let images: NFLPlayerImages
    
    enum CodingKeys: String, CodingKey {
        case id, name, jersey
        case primaryPosition = "primary_position"
        case lastName = "last_name"
        case firstName = "first_name"
        case images
    }
}

struct NFLPlayerImages: Codable {
    let headshots: NFLPlayerHeadshots
}

struct NFLPlayerHeadshots: Codable {
    let small: String?
    let medium: String?
    let large: String?
}

// MARK: - Ranked Player View Model
struct RankedPlayerViewModel {
    let rank: Int
    let name: String
    let value: Double
    let headshotURL: URL?
}