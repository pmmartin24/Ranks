//
//  ContentView.swift
//  Rankings
//
//  Created by Phil Martin on 8/1/25.
//

import SwiftUI
import Foundation

// MARK: - Image Cache for Performance
class ImageCache: ObservableObject {
    static let shared = ImageCache()
    private let cache = NSCache<NSString, UIImage>()
    
    private init() {
        cache.countLimit = 100 // Limit to 100 images
        cache.totalCostLimit = 50 * 1024 * 1024 // 50MB limit
    }
    
    func get(for url: URL) -> UIImage? {
        return cache.object(forKey: url.absoluteString as NSString)
    }
    
    func set(_ image: UIImage, for url: URL) {
        let cost = image.jpegData(compressionQuality: 0.8)?.count ?? 0
        cache.setObject(image, forKey: url.absoluteString as NSString, cost: cost)
    }
}

// MARK: - Performance Optimized Request Manager
class RequestManager: ObservableObject {
    static let shared = RequestManager()
    
    private let maxConcurrentRequests = 3
    private let requestDelay: TimeInterval = 0.2
    private var requestQueue: DispatchQueue
    private var semaphore: DispatchSemaphore
    
    private init() {
        self.requestQueue = DispatchQueue(label: "api.request.queue", qos: .userInitiated)
        self.semaphore = DispatchSemaphore(value: maxConcurrentRequests)
    }
    
    func performRequest<T>(_ request: @escaping () async throws -> T, completion: @escaping (Result<T, Error>) -> Void) {
        requestQueue.async { [weak self] in
            guard let self = self else { return }
            
            self.semaphore.wait()
            
            Task {
                do {
                    let result = try await request()
                    DispatchQueue.main.async {
                        completion(.success(result))
                        self.semaphore.signal()
                    }
                } catch {
                    DispatchQueue.main.async {
                        completion(.failure(error))
                        self.semaphore.signal()
                    }
                }
                
                // Add delay between requests to prevent overwhelming APIs
                try? await Task.sleep(nanoseconds: UInt64(self.requestDelay * 1_000_000_000))
            }
        }
    }
}

// MARK: - Cached AsyncImage Component
struct CachedAsyncImage<Content: View, Placeholder: View>: View {
    let url: URL?
    let content: (Image) -> Content
    let placeholder: () -> Placeholder
    
    @State private var cachedImage: UIImage?
    @State private var isLoading = false
    
    private let imageCache = ImageCache.shared
    
    init(url: URL?, @ViewBuilder content: @escaping (Image) -> Content, @ViewBuilder placeholder: @escaping () -> Placeholder) {
        self.url = url
        self.content = content
        self.placeholder = placeholder
    }
    
    var body: some View {
        Group {
            if let cachedImage = cachedImage {
                content(Image(uiImage: cachedImage))
            } else if isLoading {
                placeholder()
            } else {
                placeholder()
                    .onAppear {
                        loadImage()
                    }
            }
        }
    }
    
    private func loadImage() {
        guard let url = url else { return }
        
        // Check cache first
        if let cachedImage = imageCache.get(for: url) {
            self.cachedImage = cachedImage
            return
        }
        
        // Load from network
        isLoading = true
        URLSession.shared.dataTask(with: url) { data, response, error in
            DispatchQueue.main.async {
                self.isLoading = false
                
                guard let data = data, let uiImage = UIImage(data: data) else {
                    return
                }
                
                // Cache the image
                self.imageCache.set(uiImage, for: url)
                self.cachedImage = uiImage
            }
        }.resume()
    }
}

// MARK: - Skeleton Loading Components
struct ShimmerView: View {
    @State private var phase: CGFloat = 0
    
    var body: some View {
        LinearGradient(
            gradient: Gradient(colors: [
                Color.white.opacity(0.1),
                Color.white.opacity(0.3),
                Color.white.opacity(0.1)
            ]),
            startPoint: .leading,
            endPoint: .trailing
        )
        .mask(
            Rectangle()
                .fill(
                    LinearGradient(
                        gradient: Gradient(stops: [
                            .init(color: .clear, location: 0),
                            .init(color: .black, location: 0.3),
                            .init(color: .black, location: 0.7),
                            .init(color: .clear, location: 1)
                        ]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .scaleEffect(x: 3)
                .offset(x: phase)
        )
        .onAppear {
            withAnimation(
                Animation.linear(duration: 1.5)
                    .repeatForever(autoreverses: false)
            ) {
                phase = 300
            }
        }
    }
}

struct SkeletonPlayerCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header section
            HStack(alignment: .center, spacing: 12) {
                // Rank placeholder
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.white.opacity(0.2))
                    .frame(width: 30, height: 20)
                    .overlay(ShimmerView())
                
                // Player info section
                HStack(alignment: .center, spacing: 8) {
                    // Headshot placeholder
                    Circle()
                        .fill(Color.white.opacity(0.2))
                        .frame(width: 30, height: 30)
                        .overlay(ShimmerView())
                    
                    VStack(alignment: .leading, spacing: 4) {
                        // Player name placeholder
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.white.opacity(0.2))
                            .frame(width: 120, height: 16)
                            .overlay(ShimmerView())
                        
                        // Team name placeholder
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.white.opacity(0.15))
                            .frame(width: 80, height: 12)
                            .overlay(ShimmerView())
                    }
                    
                    Spacer()
                    
                    // Stat value placeholder
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.white.opacity(0.2))
                        .frame(width: 40, height: 20)
                        .overlay(ShimmerView())
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 12)
            
            // AI Summary section placeholder
            SkeletonAISummary()
            
            // Market section placeholder
            SkeletonMarketData()
        }
        .background(
            LinearGradient(
                gradient: Gradient(colors: [
                    Color.gray.opacity(0.3),
                    Color.gray.opacity(0.2)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(12)
        .padding(.horizontal, 6)
    }
}

struct SkeletonAISummary: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image(systemName: "brain")
                    .foregroundColor(.white.opacity(0.4))
                    .font(.caption)
                
                Text("AI Breakdown")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.white.opacity(0.4))
                
                Spacer()
            }
            
            VStack(alignment: .leading, spacing: 4) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.white.opacity(0.15))
                    .frame(height: 12)
                    .overlay(ShimmerView())
                
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.white.opacity(0.15))
                    .frame(width: 200, height: 12)
                    .overlay(ShimmerView())
                
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.white.opacity(0.1))
                    .frame(width: 160, height: 12)
                    .overlay(ShimmerView())
            }
        }
        .padding(.horizontal, 8)
        .padding(.bottom, 6)
        .padding(.top, 6)
    }
}

struct SkeletonStatInsight: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image(systemName: "chart.bar.fill")
                    .foregroundColor(.white.opacity(0.4))
                    .font(.caption)
                
                Text("Stat Insight")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.white.opacity(0.4))
                
                Spacer()
            }
            
            RoundedRectangle(cornerRadius: 4)
                .fill(Color.white.opacity(0.15))
                .frame(width: 180, height: 12)
                .overlay(ShimmerView())
        }
        .padding(.horizontal, 8)
        .padding(.bottom, 6)
        .padding(.top, 6)
    }
}

struct SkeletonMarketData: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                AsyncImage(url: URL(string: "https://kalshi-public.s3.amazonaws.com/favicon.ico")) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                } placeholder: {
                    Circle()
                        .fill(Color.white.opacity(0.2))
                        .overlay(ShimmerView())
                }
                .frame(width: 12, height: 12)
                
                Text("Predictive Markets")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.white.opacity(0.4))
                
                Spacer()
            }
            
            VStack(alignment: .leading, spacing: 4) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.white.opacity(0.15))
                    .frame(width: 150, height: 12)
                    .overlay(ShimmerView())
                
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.white.opacity(0.1))
                    .frame(width: 120, height: 10)
                    .overlay(ShimmerView())
            }
        }
        .padding(.horizontal, 8)
        .padding(.bottom, 8)
    }
}

struct TeamGradient {
    let primary: Color
    let secondary: Color
}

let mlbTeamGradients: [String: TeamGradient] = [
    "ARI": TeamGradient(primary: Color(red: 140/255, green: 0/255, blue: 26/255),
                        secondary: Color(red: 30/255, green: 30/255, blue: 30/255)),
    "ATL": TeamGradient(primary: Color(red: 206/255, green: 17/255, blue: 38/255),
                        secondary: Color(red: 0/255, green: 45/255, blue: 98/255)),
    "BAL": TeamGradient(primary: Color(red: 255/255, green: 89/255, blue: 0/255),
                        secondary: Color(red: 25/255, green: 25/255, blue: 25/255)),
    "BOS": TeamGradient(primary: Color(red: 189/255, green: 48/255, blue: 57/255),
                        secondary: Color(red: 16/255, green: 34/255, blue: 66/255)),
    "CHC": TeamGradient(primary: Color(red: 14/255, green: 51/255, blue: 134/255),
                        secondary: Color(red: 204/255, green: 52/255, blue: 51/255)),
    "CWS": TeamGradient(primary: Color.white,
                        secondary: Color(red: 40/255, green: 40/255, blue: 40/255)),
    "CIN": TeamGradient(primary: Color(red: 198/255, green: 0/255, blue: 31/255),
                        secondary: Color(red: 50/255, green: 50/255, blue: 50/255)),
    "CLE": TeamGradient(primary: Color(red: 0/255, green: 43/255, blue: 92/255),
                        secondary: Color(red: 211/255, green: 0/255, blue: 48/255)),
    "COL": TeamGradient(primary: Color(red: 51/255, green: 0/255, blue: 111/255),
                        secondary: Color.gray),
    "DET": TeamGradient(primary: Color(red: 12/255, green: 35/255, blue: 64/255),
                        secondary: Color.orange),
    "HOU": TeamGradient(primary: Color(red: 0/255, green: 45/255, blue: 98/255),
                        secondary: Color(red: 235/255, green: 110/255, blue: 31/255)),
    "KC": TeamGradient(primary: Color(red: 0/255, green: 70/255, blue: 135/255),
                       secondary: Color(red: 189/255, green: 155/255, blue: 96/255)),
    "LAA": TeamGradient(primary: Color(red: 186/255, green: 0/255, blue: 33/255),
                        secondary: Color(red: 0/255, green: 50/255, blue: 105/255)),
    "LAD": TeamGradient(primary: Color(red: 0/255, green: 90/255, blue: 156/255),
                        secondary: Color(red: 255/255, green: 255/255, blue: 255/255)),
    "MIA": TeamGradient(primary: Color(red: 0/255, green: 180/255, blue: 220/255),
                        secondary: Color(red: 0/255, green: 0/255, blue: 0/255)),
    "MIL": TeamGradient(primary: Color(red: 19/255, green: 41/255, blue: 75/255),
                        secondary: Color(red: 255/255, green: 197/255, blue: 0/255)),
    "MIN": TeamGradient(primary: Color(red: 0/255, green: 43/255, blue: 92/255),
                        secondary: Color(red: 211/255, green: 0/255, blue: 48/255)),
    "NYM": TeamGradient(primary: Color(red: 0/255, green: 45/255, blue: 114/255),
                        secondary: Color(red: 255/255, green: 89/255, blue: 0/255)),
    "NYY": TeamGradient(primary: Color(red: 12/255, green: 35/255, blue: 64/255),
                        secondary: Color.white),
    "OAK": TeamGradient(primary: Color(red: 0/255, green: 56/255, blue: 49/255),
                        secondary: Color(red: 239/255, green: 178/255, blue: 30/255)),
    "PHI": TeamGradient(primary: Color(red: 232/255, green: 24/255, blue: 40/255),
                        secondary: Color(red: 0/255, green: 45/255, blue: 98/255)),
    "PIT": TeamGradient(primary: Color(red: 253/255, green: 184/255, blue: 39/255),
                        secondary: Color.black),
    "SD": TeamGradient(primary: Color(red: 39/255, green: 34/255, blue: 28/255),
                       secondary: Color(red: 255/255, green: 196/255, blue: 37/255)),
    "SF": TeamGradient(primary: Color(red: 253/255, green: 90/255, blue: 30/255),
                       secondary: Color.black),
    "SEA": TeamGradient(primary: Color(red: 0/255, green: 92/255, blue: 92/255),
                        secondary: Color(red: 0/255, green: 45/255, blue: 98/255)),
    "STL": TeamGradient(primary: Color(red: 196/255, green: 30/255, blue: 58/255),
                        secondary: Color(red: 0/255, green: 45/255, blue: 98/255)),
    "TB": TeamGradient(primary: Color(red: 9/255, green: 44/255, blue: 92/255),
                       secondary: Color(red: 143/255, green: 188/255, blue: 230/255)),
    "TEX": TeamGradient(primary: Color(red: 0/255, green: 50/255, blue: 120/255),
                        secondary: Color(red: 200/255, green: 16/255, blue: 46/255)),
    "TOR": TeamGradient(primary: Color(red: 19/255, green: 74/255, blue: 142/255),
                        secondary: Color(red: 255/255, green: 0/255, blue: 0/255)),
    "WSH": TeamGradient(primary: Color(red: 171/255, green: 0/255, blue: 42/255),
                        secondary: Color(red: 0/255, green: 43/255, blue: 92/255)),
    "DEFAULT": TeamGradient(primary: Color(red: 0.098, green: 0.098, blue: 0.098).opacity(0.8),
                           secondary: Color(red: 0.098, green: 0.098, blue: 0.098).opacity(0.6))
]

let nflTeamGradients: [String: TeamGradient] = [
    "ARI": TeamGradient(primary: Color(red: 155/255, green: 35/255, blue: 63/255),
                        secondary: Color.black),
    "ATL": TeamGradient(primary: Color(red: 167/255, green: 25/255, blue: 48/255),
                        secondary: Color.black),
    "BAL": TeamGradient(primary: Color(red: 26/255, green: 25/255, blue: 95/255),
                        secondary: Color(red: 160/255, green: 45/255, blue: 160/255)),
    "BUF": TeamGradient(primary: Color(red: 0/255, green: 51/255, blue: 141/255),
                        secondary: Color(red: 198/255, green: 12/255, blue: 48/255)),
    "CAR": TeamGradient(primary: Color(red: 0/255, green: 133/255, blue: 202/255),
                        secondary: Color.black),
    "CHI": TeamGradient(primary: Color(red: 11/255, green: 22/255, blue: 42/255),
                        secondary: Color(red: 200/255, green: 56/255, blue: 3/255)),
    "CIN": TeamGradient(primary: Color(red: 251/255, green: 79/255, blue: 20/255),
                        secondary: Color.black),
    "CLE": TeamGradient(primary: Color(red: 255/255, green: 60/255, blue: 0/255),
                        secondary: Color(red: 50/255, green: 31/255, blue: 20/255)),
    "DAL": TeamGradient(primary: Color(red: 0/255, green: 53/255, blue: 148/255),
                        secondary: Color(red: 134/255, green: 147/255, blue: 151/255)),
    "DEN": TeamGradient(primary: Color(red: 251/255, green: 79/255, blue: 20/255),
                        secondary: Color(red: 0/255, green: 34/255, blue: 68/255)),
    "DET": TeamGradient(primary: Color(red: 0/255, green: 118/255, blue: 182/255),
                        secondary: Color(red: 176/255, green: 183/255, blue: 188/255)),
    "GB":  TeamGradient(primary: Color(red: 24/255, green: 48/255, blue: 40/255),
                        secondary: Color(red: 255/255, green: 184/255, blue: 28/255)),
    "HOU": TeamGradient(primary: Color(red: 3/255, green: 32/255, blue: 47/255),
                        secondary: Color(red: 167/255, green: 25/255, blue: 48/255)),
    "IND": TeamGradient(primary: Color(red: 0/255, green: 44/255, blue: 95/255),
                        secondary: Color.white),
    "JAX": TeamGradient(primary: Color(red: 0/255, green: 103/255, blue: 120/255),
                        secondary: Color(red: 159/255, green: 121/255, blue: 44/255)),
    "KC":  TeamGradient(primary: Color(red: 227/255, green: 24/255, blue: 55/255),
                        secondary: Color(red: 255/255, green: 184/255, blue: 28/255)),
    "LV":  TeamGradient(primary: Color(red: 165/255, green: 172/255, blue: 175/255),
                        secondary: Color.black),
    "LAC": TeamGradient(primary: Color(red: 0/255, green: 156/255, blue: 222/255),
                        secondary: Color(red: 255/255, green: 194/255, blue: 14/255)),
    "LAR": TeamGradient(primary: Color(red: 0/255, green: 53/255, blue: 148/255),
                        secondary: Color(red: 255/255, green: 209/255, blue: 0/255)),
    "LA":  TeamGradient(primary: Color(red: 0/255, green: 53/255, blue: 148/255),
                        secondary: Color(red: 255/255, green: 209/255, blue: 0/255)), // Rams alias
    "MIA": TeamGradient(primary: Color(red: 0/255, green: 142/255, blue: 151/255),
                        secondary: Color(red: 252/255, green: 76/255, blue: 2/255)),
    "MIN": TeamGradient(primary: Color(red: 79/255, green: 38/255, blue: 131/255),
                        secondary: Color(red: 255/255, green: 198/255, blue: 47/255)),
    "NE":  TeamGradient(primary: Color(red: 0/255, green: 34/255, blue: 68/255),
                        secondary: Color(red: 198/255, green: 12/255, blue: 48/255)),
    "NO":  TeamGradient(primary: Color(red: 180/255, green: 151/255, blue: 90/255),
                        secondary: Color.black),
    "NYG": TeamGradient(primary: Color(red: 1/255, green: 35/255, blue: 82/255),
                        secondary: Color(red: 163/255, green: 13/255, blue: 45/255)),
    "NYJ": TeamGradient(primary: Color(red: 18/255, green: 87/255, blue: 64/255),
                        secondary: Color.white),
    "PHI": TeamGradient(primary: Color(red: 0/255, green: 76/255, blue: 84/255),
                        secondary: Color.white),
    "PIT": TeamGradient(primary: Color.black,
                        secondary: Color(red: 255/255, green: 182/255, blue: 18/255)),
    "SF":  TeamGradient(primary: Color(red: 170/255, green: 0/255, blue: 0/255),
                        secondary: Color(red: 173/255, green: 153/255, blue: 93/255)),
    "SEA": TeamGradient(primary: Color(red: 0/255, green: 34/255, blue: 68/255),
                        secondary: Color(red: 105/255, green: 190/255, blue: 40/255)),
    "TB":  TeamGradient(primary: Color(red: 213/255, green: 10/255, blue: 10/255),
                        secondary: Color.black),
    "TEN": TeamGradient(primary: Color(red: 12/255, green: 35/255, blue: 64/255),
                        secondary: Color(red: 75/255, green: 146/255, blue: 219/255)),
    "WAS": TeamGradient(primary: Color(red: 90/255, green: 20/255, blue: 20/255),
                        secondary: Color(red: 255/255, green: 184/255, blue: 28/255))
]

// Team name to abbreviation mapping
let teamNameToAbbreviation: [String: String] = [
    "Diamondbacks": "ARI", "Arizona": "ARI",
    "Braves": "ATL", "Atlanta": "ATL",
    "Orioles": "BAL", "Baltimore": "BAL",
    "Red Sox": "BOS", "Boston": "BOS",
    "Cubs": "CHC", "Chicago Cubs": "CHC",
    "White Sox": "CWS", "Chicago White Sox": "CWS", "Chicago": "CWS",
    "Reds": "CIN", "Cincinnati": "CIN",
    "Guardians": "CLE", "Cleveland": "CLE",
    "Rockies": "COL", "Colorado": "COL",
    "Tigers": "DET", "Detroit": "DET",
    "Astros": "HOU", "Houston": "HOU",
    "Royals": "KC", "Kansas City": "KC",
    "Angels": "LAA", "Los Angeles Angels": "LAA",
    "Dodgers": "LAD", "Los Angeles Dodgers": "LAD", "Los Angeles": "LAD",
    "Marlins": "MIA", "Miami": "MIA",
    "Brewers": "MIL", "Milwaukee": "MIL",
    "Twins": "MIN", "Minnesota": "MIN",
    "Mets": "NYM", "New York Mets": "NYM",
    "Yankees": "NYY", "New York Yankees": "NYY", "New York": "NYY",
    "Athletics": "OAK", "Oakland": "OAK",
    "Phillies": "PHI", "Philadelphia": "PHI",
    "Pirates": "PIT", "Pittsburgh": "PIT",
    "Padres": "SD", "San Diego": "SD",
    "Giants": "SF", "San Francisco": "SF",
    "Mariners": "SEA", "Seattle": "SEA",
    "Cardinals": "STL", "St. Louis": "STL",
    "Rays": "TB", "Tampa Bay": "TB",
    "Rangers": "TEX", "Texas": "TEX",
    "Blue Jays": "TOR", "Toronto": "TOR",
    "Nationals": "WSH", "Washington": "WSH"
]

// MARK: - Team Logo Models
struct TeamLogo: Codable {
    let primary: String?
    let secondary: String?
}

struct TeamReferences: Codable {
    let sports_radar: String?
    // Add other IDs if needed, e.g., mlbam, sr360, fox_api
    enum CodingKeys: String, CodingKey {
        case sports_radar = "sports_radar"
    }
}

struct TeamInfo: Codable {
    let id: String
    let name: String
    let abbreviation: String
    let market: String?
    let images: TeamLogo
    let references: TeamReferences?
}

// MARK: - NFL Team Profile Models
struct NFLTeamProfile: Codable {
    let logos: NFLTeamLogos?
}

struct NFLTeamLogos: Codable {
    let primary: String?
    let secondary: String?
}

// MARK: - AI Stat Insight Models
struct AIStatInsight: Codable {
    let sentence: String
    let relevancyScore: Double
    let metric: AIStatMetric?
    let rank: AIStatRank?
    
    enum CodingKeys: String, CodingKey {
        case sentence
        case relevancyScore = "relevancy_score"
        case metric, rank
    }
}

struct AIStatMetric: Codable {
    let category: String?
    let name: String?
}

struct AIStatRank: Codable {
    let population: Int?
    let rank: Int?
    let order: String?
}

struct AIStatActor: Codable {
    let id: String
    let name: String
    let type: String
}

// Season can be either a string or a dictionary with year and season_type
struct SeasonInfo: Codable {
    let year: Int?
    let season_type: String?
    
    // Allow decoding from either string or dictionary
    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        
        if let stringValue = try? container.decode(String.self) {
            // Handle string format like "2024"
            self.year = Int(stringValue)
            self.season_type = nil
        } else {
            // Try to decode as dictionary using keyed container
            let keyedContainer = try decoder.container(keyedBy: CodingKeys.self)
            self.year = try? keyedContainer.decode(Int.self, forKey: .year)
            self.season_type = try? keyedContainer.decode(String.self, forKey: .season_type)
        }
    }
    
    enum CodingKeys: String, CodingKey {
        case year
        case season_type
    }
    
    func encode(to encoder: Encoder) throws {
        if let year = year, let seasonType = season_type {
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode(year, forKey: .year)
            try container.encode(seasonType, forKey: .season_type)
        } else if let year = year {
            var container = encoder.singleValueContainer()
            try container.encode(String(year))
        }
    }
}

struct AIStatInsightOutput: Codable {
    let season: SeasonInfo?
    let career: Bool?
    let actor: AIStatActor
    let insights: [AIStatInsight]
}

struct AIStatInsightResponse: Codable {
    let output: AIStatInsightOutput
}

// MARK: - Team Gradient Helper
struct TeamGradientHelper {
    static func getTeamGradient(for teamAbbreviation: String) -> TeamGradient {
        // First try NFL gradients, then MLB gradients, then default
        if let nflGradient = nflTeamGradients[teamAbbreviation] {
            return nflGradient
        } else if let mlbGradient = mlbTeamGradients[teamAbbreviation] {
            return mlbGradient
        } else {
            return TeamGradient(
                primary: Color.gray,
                secondary: Color.black
            )
        }
    }
    
    // Dynamic team mapping - populated from API
    static var teamIdMapping: [String: String] = [:]
    static var isTeamMappingLoaded = false
    
    // Team logo cache for both MLB and NFL
    static var teamLogoCache: [String: String] = [:]
    
    static func setTeamLogo(for abbreviation: String, logoURL: String?) {
        if let logoURL = logoURL {
            teamLogoCache[abbreviation] = logoURL
        }
    }
    
    static func getTeamLogoURL(for abbreviation: String) -> String? {
        return teamLogoCache[abbreviation]
    }
    
    static func loadTeamMapping(completion: @escaping () -> Void) {
        guard !isTeamMappingLoaded else {
            completion()
            return
        }
        
        let apiKey = "YvlBLhqSHg2oTxheeTdXP4M80Mc1H2pQ3pgFnuhs"
        let url = URL(string: "https://datahub.fox.ai/sports/baseball/mlb/teams")!
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("sr", forHTTPHeaderField: "x-accept-vendor")
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        
        print("🏟️ Loading dynamic team mapping from Fox Sports API...")
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("❌ Team mapping fetch error: \(error.localizedDescription)")
                completion()
                return
            }
            
            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200 else {
                print("❌ Team mapping API error: \(response.debugDescription)")
                completion()
                return
            }
            
            guard let data = data else {
                print("❌ No team mapping data received")
                completion()
                return
            }
            
            do {
                let teams = try JSONDecoder().decode([TeamInfo].self, from: data)
                
                Task { @MainActor in
                    // Clear existing mapping
                    TeamGradientHelper.teamIdMapping.removeAll()
                    
                    // Populate with API data, filtering out non-MLB teams
                    for team in teams {
                        // Skip non-standard teams (leagues, historical teams, etc.)
                        if team.abbreviation == "AL" || team.abbreviation == "NL" || team.abbreviation == "SPS" {
                            continue
                        }
                        
                        if let sportsRadarId = team.references?.sports_radar {
                            TeamGradientHelper.teamIdMapping[team.abbreviation] = sportsRadarId
                            
                            // Handle common abbreviation variations
                            if team.abbreviation == "ATH" {
                                TeamGradientHelper.teamIdMapping["OAK"] = sportsRadarId // Oakland Athletics alternate
                            }
                            if team.abbreviation == "AZ" {
                                TeamGradientHelper.teamIdMapping["ARI"] = sportsRadarId // Arizona Diamondbacks alternate
                            }
                        }
                    }
                    
                    TeamGradientHelper.isTeamMappingLoaded = true
                    print("✅ Dynamic team mapping loaded: \(TeamGradientHelper.teamIdMapping.count) teams")
                    completion()
                }
                
            } catch {
                print("❌ Team mapping decode error: \(error)")
                completion()
            }
        }.resume()
    }
    
    static func getTeamId(for abbreviation: String, completion: @escaping (String?) -> Void) {
        if isTeamMappingLoaded {
            completion(teamIdMapping[abbreviation])
        } else {
            loadTeamMapping {
                completion(teamIdMapping[abbreviation])
            }
        }
    }
}

// MARK: - Player Flip View Component
struct PlayerFlipView: View {
    let player: Player
    let teamAbbreviation: String
    @State private var hasFlipped = false
    @State private var teamLogoURL: String?
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Headshot (front)
                AsyncImage(url: player.headshotURL) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Circle()
                        .fill(Color.gray.opacity(0.3))
                        .overlay(
                            Image(systemName: "person.fill")
                                .foregroundColor(.gray)
                        )
                }
                .frame(width: 30, height: 30)
                .background(Circle().fill(Color.white))
                .clipShape(Circle())
                .opacity(hasFlipped ? 0 : 1)
                .rotation3DEffect(
                    Angle.degrees(hasFlipped ? 90 : 0),
                    axis: (x: 0, y: 1, z: 0),
                    perspective: 0.7
                )
                
                // Team Logo (back)
                Group {
                    if let logoURL = teamLogoURL, let url = URL(string: logoURL) {
                        AsyncImage(url: url) { image in
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                        } placeholder: {
                            // Fallback to SF Symbol while loading
                            Image(systemName: getTeamLogoSystemName(for: teamAbbreviation))
                                .font(.system(size: 15, weight: .bold))
                                .foregroundStyle(TeamGradientHelper.getTeamGradient(for: teamAbbreviation).primary)
                        }
                        .frame(width: 30, height: 30)
                        .background(Circle().fill(Color.white))
                        .clipShape(Circle())
                    } else {
                        // Fallback SF Symbol
                        Image(systemName: getTeamLogoSystemName(for: teamAbbreviation))
                            .font(.system(size: 15, weight: .bold))
                            .foregroundStyle(TeamGradientHelper.getTeamGradient(for: teamAbbreviation).primary)
                            .frame(width: 30, height: 30)
                            .background(Circle().fill(Color.white))
                            .clipShape(Circle())
                    }
                }
                .opacity(hasFlipped ? 1 : 0)
                .rotation3DEffect(
                    Angle.degrees(hasFlipped ? 0 : -90),
                    axis: (x: 0, y: 1, z: 0),
                    perspective: 0.7
                )
            }
            .onAppear {
                // Determine which league we're in and fetch appropriate team logo
                if teamAbbreviation.count > 0 {
                    // Check if this is an NFL team abbreviation
                    let nflTeamAbbreviations = ["ARI", "ATL", "BAL", "BUF", "CAR", "CHI", "CIN", "CLE", "DAL", "DEN", "DET", "GB", "HOU", "IND", "JAX", "KC", "LV", "LAC", "LAR", "MIA", "MIN", "NE", "NO", "NYG", "NYJ", "PHI", "PIT", "SF", "SEA", "TB", "TEN", "WAS"]
                    
                    if nflTeamAbbreviations.contains(teamAbbreviation) {
                        fetchNFLTeamLogo(for: teamAbbreviation)
                    } else {
                        fetchTeamLogo()
                    }
                }
                startContinuousAnimation()
            }
        }
        .frame(width: 30, height: 30)
        .drawingGroup() // Performance optimization for 3D rendering
    }
    
    private func startContinuousAnimation() {
        // Start the continuous cycle after a random initial delay to stagger animations
        let initialDelay = Double.random(in: 0.5...2.0)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + initialDelay) {
            self.animationCycle()
        }
    }
    
    private func animationCycle() {
        // Step 1: Flip to team logo
        withAnimation(.easeOut(duration: 0.6)) {
            hasFlipped = true
        }
        
        // Step 2: Hold team logo for 2 seconds, then flip back to headshot
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            withAnimation(.easeOut(duration: 0.6)) {
                hasFlipped = false
            }
            
            // Step 3: Hold headshot for 10 seconds, then repeat cycle
            DispatchQueue.main.asyncAfter(deadline: .now() + 10.0) {
                self.animationCycle() // Repeat the cycle
            }
        }
    }
    
    private func fetchTeamLogo() {
        TeamGradientHelper.getTeamId(for: teamAbbreviation) { teamId in
            guard let teamId = teamId else {
                print("⚠️ No team ID found for abbreviation: \(teamAbbreviation)")
                return
            }
            
            let apiKey = "YvlBLhqSHg2oTxheeTdXP4M80Mc1H2pQ3pgFnuhs"
            let url = URL(string: "https://datahub.fox.ai/sports/baseball/mlb/teams/\(teamId)")!
            
            var request = URLRequest(url: url)
            request.httpMethod = "GET"
            request.setValue("sr", forHTTPHeaderField: "x-accept-vendor")
            request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
            
            print("🎨 Fetching team logo for \(teamAbbreviation) (ID: \(teamId))")
            
            URLSession.shared.dataTask(with: request) { data, response, error in
                if let error = error {
                    print("❌ Team logo fetch error: \(error.localizedDescription)")
                    return
                }
                
                guard let httpResponse = response as? HTTPURLResponse,
                      httpResponse.statusCode == 200 else {
                    print("❌ Team logo API error: \(response.debugDescription)")
                    return
                }
                
                guard let data = data else {
                    print("❌ No team logo data received")
                    return
                }
                
                do {
                    let teamInfo = try JSONDecoder().decode(TeamInfo.self, from: data)
                    
                    DispatchQueue.main.async {
                        // Prefer primary logo, fallback to secondary
                        self.teamLogoURL = teamInfo.images.primary ?? teamInfo.images.secondary
                        
                        if let logoURL = self.teamLogoURL {
                            print("✅ Got team logo for \(teamAbbreviation): \(logoURL)")
                        } else {
                            print("⚠️ No logo URL available for \(teamAbbreviation)")
                        }
                    }
                    
                } catch {
                    print("❌ Team logo decode error: \(error)")
                }
            }.resume()
        }
    }
    
    // Team logo system names mapping
    private func getTeamLogoSystemName(for abbreviation: String) -> String {
        let logoMapping: [String: String] = [
            "ARI": "diamond.fill",
            "ATL": "a.circle.fill",
            "BAL": "b.circle.fill",
            "BOS": "b.circle.fill",
            "CHC": "c.circle.fill",
            "CWS": "s.circle.fill",
            "CIN": "c.circle.fill",
            "CLE": "g.circle.fill", // Guardians
            "COL": "c.circle.fill",
            "DET": "d.circle.fill",
            "HOU": "h.circle.fill",
            "KC": "k.circle.fill",
            "LAA": "a.circle.fill",
            "LAD": "l.circle.fill",
            "MIA": "m.circle.fill",
            "MIL": "m.circle.fill",
            "MIN": "m.circle.fill",
            "NYM": "m.circle.fill",
            "NYY": "y.circle.fill",
            "OAK": "a.circle.fill",
            "PHI": "p.circle.fill",
            "PIT": "p.circle.fill",
            "SD": "p.circle.fill", // Padres
            "SF": "g.circle.fill", // Giants
            "SEA": "s.circle.fill",
            "STL": "s.circle.fill",
            "TB": "r.circle.fill", // Rays
            "TEX": "t.circle.fill",
            "TOR": "t.circle.fill",
            "WSH": "w.circle.fill"
        ]
        
        return logoMapping[abbreviation] ?? "sportscourt.fill"
    }
    
    // Fetch NFL team logo using new team_profile endpoint
    private func fetchNFLTeamLogo(for abbreviation: String) {
        print("🔍 Attempting to fetch NFL team logo for abbreviation: \(abbreviation)")
        getNFLTeamId(for: abbreviation) { gsisId in
            guard let gsisId = gsisId else {
                print("⚠️ No NFL GSIS ID found for abbreviation: \(abbreviation)")
                return
            }
            print("✅ Found GSIS ID \(gsisId) for abbreviation: \(abbreviation)")

            let apiKey = "YvlBLhqSHg2oTxheeTdXP4M80Mc1H2pQ3pgFnuhs"
            let url = URL(string: "https://datahub.fox.ai/webapi/fox_api/football/nfl/team_profile/\(gsisId)?season_type=reg&season=2024&vendor=gsis")!

            var request = URLRequest(url: url)
            request.httpMethod = "GET"
            request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
            request.timeoutInterval = 10.0 // 10 second timeout

            print("🏈 Fetching NFL team logo for \(abbreviation) (GSIS ID: \(gsisId))")

            URLSession.shared.dataTask(with: request) { data, response, error in
                if let error = error {
                    print("❌ NFL team logo fetch error for \(abbreviation): \(error.localizedDescription)")
                    if (error as NSError).code == NSURLErrorTimedOut {
                        print("⏰ NFL team logo API timed out for \(abbreviation) - using fallback")
                    }
                    return
                }

                guard let httpResponse = response as? HTTPURLResponse else {
                    print("❌ NFL team logo API: No HTTP response for \(abbreviation)")
                    return
                }

                guard httpResponse.statusCode == 200 else {
                    print("❌ NFL team logo API error for \(abbreviation): HTTP \(httpResponse.statusCode)")
                    if let data = data, let responseString = String(data: data, encoding: .utf8) {
                        print("📄 Error response: \(String(responseString.prefix(200)))...")
                    }
                    return
                }

                guard let data = data else {
                    print("❌ No NFL team logo data received")
                    return
                }

                do {
                    let teamProfile = try JSONDecoder().decode(NFLTeamProfile.self, from: data)
                    DispatchQueue.main.async {
                        let logoURL = teamProfile.logos?.primary ?? teamProfile.logos?.secondary
                        TeamGradientHelper.setTeamLogo(for: abbreviation, logoURL: logoURL)
                        self.teamLogoURL = logoURL

                        if let logoURL = logoURL {
                            print("✅ Got NFL team logo for \(abbreviation): \(logoURL)")
                        } else {
                            print("⚠️ No NFL logo URL available for \(abbreviation)")
                        }
                    }
                } catch {
                    print("❌ NFL team logo decode error: \(error)")
                    if let responseString = String(data: data, encoding: .utf8) {
                        print("📄 Response data: \(String(responseString.prefix(200)))...")
                    }
                }
            }.resume()
        }
    }
    
    // Get NFL GSIS team ID for logo fetching using the new Fox Sports API endpoint
    private func getNFLTeamId(for abbreviation: String, completion: @escaping (String?) -> Void) {
        // NFL team GSIS ID mapping for the new Fox Sports API endpoint (sequential pattern)
        let nflGSISMapping: [String: String] = [
            "ARI": "5150", // Cardinals
            "ATL": "5151", // Falcons
            "BAL": "5152", // Ravens
            "BUF": "5153", // Bills
            "CAR": "5154", // Panthers
            "CHI": "5155", // Bears
            "CIN": "5156", // Bengals
            "CLE": "5157", // Browns
            "DAL": "5158", // Cowboys
            "DEN": "5159", // Broncos
            "DET": "5160", // Lions
            "GB": "5161", // Packers
            "HOU": "5162", // Texans
            "IND": "5163", // Colts
            "JAX": "5164", // Jaguars
            "KC": "5165", // Chiefs
            "LA": "5166", // Rams (legacy abbreviation)
            "LAR": "5166", // Rams (official abbreviation)
            "LAC": "5167", // Chargers
            "LV": "5168", // Raiders
            "MIA": "5169", // Dolphins
            "MIN": "5170", // Vikings
            "NE": "5171", // Patriots
            "NO": "5172", // Saints
            "NYG": "5173", // Giants
            "NYJ": "5174", // Jets
            "PHI": "5175", // Eagles
            "PIT": "5176", // Steelers
            "SF": "5177", // 49ers
            "SEA": "5178", // Seahawks
            "TB": "5179", // Buccaneers
            "TEN": "5180", // Titans
            "WAS": "5181"  // Commanders
        ]
        
        completion(nflGSISMapping[abbreviation])
    }
}

struct ContentView: View {
    // MLB Data
    let periods = ["2025", "2024", "Career"]
    let positions = ["C", "1B", "2B", "3B", "SS", "LF", "CF", "RF"]
    
    // Position mapping for split_key values
    let positionMapping: [String: String] = [
        "C": "by_player_position:catcher",
        "1B": "by_player_position:first_base",
        "2B": "by_player_position:second_base",
        "3B": "by_player_position:third_base",
        "SS": "by_player_position:shortstop",
        "LF": "by_player_position:left_field",
        "CF": "by_player_position:center_field",
        "RF": "by_player_position:right_field"
    ]
    
    // NFL Data
    let nflSeasons = ["2024", "2023", "2022", "2021"]
    let nflPositions = ["QB", "RB", "WR", "TE", "DL", "LB", "DB", "ST"]
    
    // NFL Position mapping for split_key values
    let nflPositionMapping: [String: String] = [
        "QB": "by_player_position:quarterback",
        "RB": "by_player_position:running_back", 
        "WR": "by_player_position:wide_receiver",
        "TE": "by_player_position:tight_end",
        "DL": "by_player_position:defensive_line",
        "LB": "by_player_position:linebacker",
        "DB": "by_player_position:defensive_back",
        "ST": "by_player_position:special_teams"
    ]
    
    @State private var selectedLeague = "MLB"
    @State private var selectedPeriod = "2025"
    @State private var selectedPosition = "3B"
    @State private var players = [Player]()
    
    // Performance optimization
    private let requestManager = RequestManager.shared
    
    // NFL-specific state
    @State private var selectedNFLSeason = "2024"
    @State private var selectedNFLPosition = "RB"
    @State private var metrics: [Metric] = []
    @State private var nflMetrics: [Metric] = []
    @State private var selectedMetric: Metric = Metric(
        category: "batting",
        name: "home_runs",
        key: "batting.home_runs",
        weight: 0.9,
        high_value_ind: "good",
        nlg_template: "home runs",
        subjects: ["team", "player"],
        numeric_format: "XX"
    )
    @State private var selectedNFLMetric: Metric = Metric(
        category: "rushing",
        name: "touchdowns",
        key: "rushing.touchdowns",
        weight: 1.0,
        high_value_ind: "good",
        nlg_template: "Touchdowns",
        subjects: ["team", "player"],
        numeric_format: "XX"
    )
    @State private var nflSplits: [Split] = []
    @State private var selectedNFLSplit: Split = Split(
        key: "location:home",
        type: "location",
        value: "home",
        label: "Home",
        weight: 0.95,
        requiresPosition: false
    )
    @State private var splits: [Split] = []
    @State private var selectedSplit: Split = Split(
        key: "by_player_position",
        type: "position",
        value: "position",
        label: "By Position",
        weight: 0.95,
        requiresPosition: true
    )
    @State private var expandedAIInsights: Set<Int> = []
    @State private var expandedAISummaries: Set<UUID> = []
    @State private var athletes: [Athlete] = []
    @State private var athleteMap: [String: Athlete] = [:]
    @State private var refreshTrigger = UUID() // Force UI updates
    @State private var isLoadingPlayers = false
    
    // Scroll management
    private let scrollToTopID = "scrollToTop"
    
    // Helper function to scroll to top
    private func scrollToTop(with proxy: ScrollViewProxy) {
        withAnimation(.easeInOut(duration: 0.5)) {
            proxy.scrollTo(scrollToTopID, anchor: UnitPoint.top)
        }
    }
    
    // Helper computed properties for styling
    private func selectedPeriodBackground(_ period: String) -> some View {
        Group {
            if selectedPeriod == period {
                LinearGradient(
                    gradient: Gradient(colors: [Color.cyan.opacity(0.8), Color.blue.opacity(0.6)]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            } else {
                Color(red: 0.098, green: 0.098, blue: 0.098).opacity(0.8)
            }
        }
    }
    
    private func selectedPositionBackground(_ position: String) -> some View {
        Group {
            if selectedPosition == position {
                LinearGradient(
                    gradient: Gradient(colors: [Color.pink.opacity(0.8), Color.purple.opacity(0.6)]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            } else {
                Color(red: 0.098, green: 0.098, blue: 0.098).opacity(0.8)
            }
        }
    }
    
    private func selectedNFLPositionBackground(_ position: String) -> some View {
        Group {
            if selectedNFLPosition == position {
                LinearGradient(
                    gradient: Gradient(colors: [Color.pink.opacity(0.8), Color.purple.opacity(0.6)]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            } else {
                Color(red: 0.098, green: 0.098, blue: 0.098).opacity(0.8)
            }
        }
    }
    
    private var rankBadgeGradient: some View {
        LinearGradient(
            gradient: Gradient(colors: [Color.yellow.opacity(0.8), Color.orange.opacity(0.6)]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    // Helper function to get team gradient
    private func getTeamGradient(for player: Player) -> some View {
        let teamName = "\(player.teams.first?.market ?? "") \(player.teams.first?.name ?? "")".trimmingCharacters(in: .whitespaces)
        let teamAbbreviation = getTeamAbbreviation(from: teamName)
        
        // Debug: Print team mapping for troubleshooting
        if teamAbbreviation == "DEFAULT" {
            print("⚠️ No team mapping found for: '\(teamName)' - using default gradient")
        } else {
            print("✅ Team mapped: '\(teamName)' -> \(teamAbbreviation)")
        }
        
        let gradient = mlbTeamGradients[teamAbbreviation] ?? mlbTeamGradients["DEFAULT"]!
        
        return AnyView(
            LinearGradient(
                gradient: Gradient(colors: [gradient.primary.opacity(0.8), gradient.secondary.opacity(0.6)]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
    }
    
    // Helper function to map team names to abbreviations
    private func getTeamAbbreviation(from teamName: String) -> String {
        // Try full team name first
        if let abbreviation = teamNameToAbbreviation[teamName] {
            return abbreviation
        }
        
        // Try individual words (market and name separately)
        let words = teamName.split(separator: " ")
        for word in words {
            if let abbreviation = teamNameToAbbreviation[String(word)] {
                return abbreviation
            }
        }
        
        // Default fallback
        return "DEFAULT"
    }
    
    // Helper function to format values based on metric type
    private func formatValue(_ value: Double, for metric: Metric) -> String {
        switch metric.name {
        case "batting_average", "on_base_percentage", "slugging_percentage":
            return String(format: "%.3f", value)
        case "earned_run_average":
            return String(format: "%.2f", value)
        default:
            return String(Int(value))
        }
    }
    
    // Clean up AI response by removing citations and markdown
    private func cleanAIResponse(_ text: String) -> String {
        var cleanedText = text
        
        // Remove numbered citations like [1], [2], [3], etc.
        cleanedText = cleanedText.replacingOccurrences(of: "\\[\\d+\\]", with: "", options: .regularExpression)
        
        // Remove citation ranges like [1-3], [4-6], etc.
        cleanedText = cleanedText.replacingOccurrences(of: "\\[\\d+-\\d+\\]", with: "", options: .regularExpression)
        
        // Remove URLs (http/https links)
        cleanedText = cleanedText.replacingOccurrences(of: "https?://[^\\s]+", with: "", options: .regularExpression)
        
        // Remove markdown bold/italic formatting
        cleanedText = cleanedText.replacingOccurrences(of: "\\*\\*([^*]+)\\*\\*", with: "$1", options: .regularExpression)
        cleanedText = cleanedText.replacingOccurrences(of: "\\*([^*]+)\\*", with: "$1", options: .regularExpression)
        
        // Remove any remaining citation patterns like (Source: ...) or [Source: ...]
        cleanedText = cleanedText.replacingOccurrences(of: "\\(Source:.*?\\)", with: "", options: .regularExpression)
        cleanedText = cleanedText.replacingOccurrences(of: "\\[Source:.*?\\]", with: "", options: .regularExpression)
        
        // Clean up extra spaces and line breaks
        cleanedText = cleanedText.replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
        cleanedText = cleanedText.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Remove trailing periods that may be left from citations
        cleanedText = cleanedText.replacingOccurrences(of: "\\.\\s*$", with: ".", options: .regularExpression)
        
        // Ensure it ends with proper punctuation
        if !cleanedText.isEmpty {
            let lastChar = String(cleanedText.last!)
            if ![".", "!", "?"].contains(lastChar) {
                cleanedText += "."
            }
        }
        
        return cleanedText
    }
    
            // Truncate text for AI breakdown with "see more" functionality
    private func truncateText(_ text: String, limit: Int = 148) -> String {
        if text.count <= limit {
            return text
        }
        
        let truncated = String(text.prefix(limit))
        
        // Find the last complete word to avoid cutting words in half
        if let lastSpaceIndex = truncated.lastIndex(of: " ") {
            return String(truncated[..<lastSpaceIndex])
        }
        
        return truncated
    }
    
    // Format volume for display (e.g., 1500 -> "1.5K", 1000000 -> "1M")
    private func formatVolume(_ volume: Int) -> String {
        if volume >= 1_000_000 {
            return String(format: "%.1fM", Double(volume) / 1_000_000)
        } else if volume >= 1_000 {
            return String(format: "%.1fK", Double(volume) / 1_000)
        } else {
            return "\(volume)"
        }
    }
    
    // Fetch market data for team-specific markets from Kalshi API
    private func fetchMarketData(for teamAbbreviation: String, playerIndex: Int) {
        // Convert team abbreviation to Kalshi search term
        let searchTerm = getKalshiSearchTerm(for: teamAbbreviation)
        
        // Create URL for Kalshi API search - search by team name
        guard let url = URL(string: "https://api.elections.kalshi.com/v1/search/series?query=\(searchTerm)&order_by=querymatch&page_size=25&fuzzy_threshold=4&with_milestones=true") else {
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "accept")
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("❌ Kalshi API Error: \(error.localizedDescription)")
                return
            }
            
            guard let data = data else {
                return
            }
            
            do {
                let kalshiResponse = try JSONDecoder().decode(KalshiResponse.self, from: data)
                
                // Find the most relevant market for the team
                if let marketData = self.parseMarketData(from: kalshiResponse, for: teamAbbreviation) {
                    DispatchQueue.main.async {
                        if playerIndex < self.players.count {
                            self.players[playerIndex].marketData = marketData
                        }
                    }
                }
            } catch {
                print("❌ Kalshi JSON Decode Error: \(error)")
                // Print raw response for debugging
                if let responseString = String(data: data, encoding: .utf8) {
                    print("📄 Raw Kalshi Response: \(String(responseString.prefix(1000)))...")
                }
            }
        }.resume()
    }
    
    // Parse Kalshi response to find the highest volume market for the team
    private func parseMarketData(from response: KalshiResponse, for teamAbbreviation: String) -> MarketData? {
        // Find events that match our team and sort by total_volume (highest first)
        let teamEvents = response.current_page.filter { event in
            let hasMatchingMarket = event.markets.contains { market in
                let exactMatch = market.yes_subtitle.contains(teamAbbreviation)
                let mappedMatch = self.isTeamMatch(market.yes_subtitle, teamAbbreviation: teamAbbreviation)
                return exactMatch || mappedMatch
            }
            return hasMatchingMarket
        }.sorted { $0.total_volume > $1.total_volume }
        
        // Get the highest volume event for this team
        guard let topEvent = teamEvents.first else {
            return nil
        }
        
        // Find the market within this event that matches our team
        for market in topEvent.markets {
            if market.yes_subtitle.contains(teamAbbreviation) ||
               self.isTeamMatch(market.yes_subtitle, teamAbbreviation: teamAbbreviation) {
                
                // Find opposing team in the same event
                var opposingTeam: String? = nil
                var opposingProbability: Int? = nil
                
                for otherMarket in topEvent.markets {
                    if otherMarket.ticker != market.ticker {
                        // This is the opposing team
                        opposingTeam = self.getTeamAbbreviationFromMarketName(otherMarket.yes_subtitle)
                        opposingProbability = otherMarket.last_price
                        break
                    }
                }
                
                return MarketData(
                    probability: market.last_price,
                    priceChange: market.price_delta ?? 0,
                    teamAbbreviation: teamAbbreviation,
                    opposingTeam: opposingTeam,
                    opposingProbability: opposingProbability,
                    volume: topEvent.total_volume,
                    eventTitle: topEvent.event_title
                )
            }
        }
        return nil
    }
    
    // Helper function to match team names in Kalshi response to abbreviations
    private func isTeamMatch(_ marketTeamName: String, teamAbbreviation: String) -> Bool {
        let kalshiToAbbreviation: [String: String] = [
            "Arizona": "ARI", "Atlanta": "ATL", "Baltimore": "BAL", "Boston": "BOS",
            "Chicago C": "CHC", "Chicago WS": "CWS", "Cincinnati": "CIN", "Cleveland": "CLE",
            "Colorado": "COL", "Detroit": "DET", "Houston": "HOU", "Kansas City": "KC",
            "Los Angeles A": "LAA", "Los Angeles D": "LAD", "Miami": "MIA", "Milwaukee": "MIL",
            "Minnesota": "MIN", "New York M": "NYM", "New York Y": "NYY", "A's": "OAK",
            "Philadelphia": "PHI", "Pittsburgh": "PIT", "San Diego": "SD", "San Francisco": "SF",
            "Seattle": "SEA", "St. Louis": "STL", "Tampa Bay": "TB", "Texas": "TEX",
            "Toronto": "TOR", "Washington": "WSH"
        ]
        
        return kalshiToAbbreviation[marketTeamName] == teamAbbreviation
    }
    
    // Helper function to get team abbreviation from Kalshi market name
    private func getTeamAbbreviationFromMarketName(_ marketName: String) -> String {
        let kalshiToAbbreviation: [String: String] = [
            "Arizona": "ARI", "Atlanta": "ATL", "Baltimore": "BAL", "Boston": "BOS",
            "Chicago C": "CHC", "Chicago WS": "CWS", "Cincinnati": "CIN", "Cleveland": "CLE",
            "Colorado": "COL", "Detroit": "DET", "Houston": "HOU", "Kansas City": "KC",
            "Los Angeles A": "LAA", "Los Angeles D": "LAD", "Miami": "MIA", "Milwaukee": "MIL",
            "Minnesota": "MIN", "New York M": "NYM", "New York Y": "NYY", "A's": "OAK",
            "Philadelphia": "PHI", "Pittsburgh": "PIT", "San Diego": "SD", "San Francisco": "SF",
            "Seattle": "SEA", "St. Louis": "STL", "Tampa Bay": "TB", "Texas": "TEX",
            "Toronto": "TOR", "Washington": "WSH"
        ]
        
        return kalshiToAbbreviation[marketName] ?? marketName
    }
    
    // Convert team abbreviation to Kalshi search term
    private func getKalshiSearchTerm(for teamAbbreviation: String) -> String {
        // Convert abbreviation to full team name for Kalshi search - use league context
        let fullTeamName = getFullTeamNameFromAbbreviation(teamAbbreviation, league: selectedLeague)
        let searchTerm = fullTeamName.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? fullTeamName
        print("🎯 Fetching Kalshi market for team '\(teamAbbreviation)' using full team name: '\(fullTeamName)' (League: \(selectedLeague))")
        return searchTerm
    }
    
    // Get full team name from abbreviation for Kalshi search - league aware
    private func getFullTeamNameFromAbbreviation(_ abbreviation: String, league: String) -> String {
        if league == "NFL" {
            // NFL Teams
            let nflTeams: [String: String] = [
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
                "LA": "Los Angeles Rams",
                "LAC": "Los Angeles Chargers",
                "LV": "Las Vegas Raiders",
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
            return nflTeams[abbreviation] ?? abbreviation
        } else {
            // MLB Teams
            let mlbTeams: [String: String] = [
                "ARI": "Arizona Diamondbacks", "AZ": "Arizona Diamondbacks",
                "ATL": "Atlanta Braves", "BAL": "Baltimore Orioles", 
                "BOS": "Boston Red Sox", "CHC": "Chicago Cubs", "CWS": "Chicago White Sox", 
                "CIN": "Cincinnati Reds", "CLE": "Cleveland Guardians", "COL": "Colorado Rockies", 
                "DET": "Detroit Tigers", "HOU": "Houston Astros", "KC": "Kansas City Royals",
                "LAA": "Los Angeles Angels", "LAD": "Los Angeles Dodgers", "MIA": "Miami Marlins", 
                "MIL": "Milwaukee Brewers", "MIN": "Minnesota Twins", "NYM": "New York Mets", 
                "NYY": "New York Yankees", "OAK": "Oakland Athletics", "ATH": "Oakland Athletics",
                "PHI": "Philadelphia Phillies", "PIT": "Pittsburgh Pirates", "SD": "San Diego Padres", 
                "SF": "San Francisco Giants", "SEA": "Seattle Mariners", "STL": "St. Louis Cardinals", 
                "TB": "Tampa Bay Rays", "TEX": "Texas Rangers", "TOR": "Toronto Blue Jays", 
                "WSH": "Washington Nationals"
            ]
            return mlbTeams[abbreviation] ?? abbreviation
        }
    }
    

    
    // Fetch AI summary for a player using Perplexity Sonar API
    private func fetchPlayerSummary(for playerName: String, playerIndex: Int) {
        // Set loading state
        DispatchQueue.main.async {
            if playerIndex < self.players.count {
                self.players[playerIndex].isLoadingSummary = true
                self.players[playerIndex].aiSummary = "" // Clear any previous summary
                print("🔄 UI Update: Started loading aiSummary for player \(playerIndex) (\(playerName))")
            }
        }
        
        // Perplexity Sonar API configuration
        let apiKey = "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"
        
        let url = URL(string: "https://api.perplexity.ai/chat/completions")!
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "accept")
        request.setValue("application/json", forHTTPHeaderField: "content-type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        
        // Create the prompt for player analysis - dynamic based on selected league
        let league = selectedLeague == "NFL" ? "NFL" : "MLB"
        let prompt = "Provide a brief 2-3 sentence summary about \(league) player \(playerName), including their current team, playing style, recent performance, and any notable achievements or characteristics. Keep it concise and informative."
        
        // Dynamic system message based on selected league
        let systemMessage = selectedLeague == "NFL" ? 
            "You are a knowledgeable NFL analyst. Provide concise, factual summaries about NFL players including their current team, playing style, recent performance, and notable achievements. Keep responses informative and neutral." :
            "You are a knowledgeable baseball analyst. Provide concise, factual summaries about MLB players including their current team, playing style, recent performance, and notable achievements. Keep responses informative and neutral."
        
        let requestBody: [String: Any] = [
            "model": "sonar-pro",
            "messages": [
                [
                    "role": "system",
                    "content": systemMessage
                ],
                [
                    "role": "user",
                    "content": prompt
                ]
            ],
            "return_related_questions": false,
            "web_search_options": [
                "search_context_size": "high"
            ],
            "stream": false
        ]
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: requestBody, options: [])
        } catch {
            print("❌ Error creating Perplexity request: \(error)")
            DispatchQueue.main.async {
                if playerIndex < self.players.count {
                    self.players[playerIndex].isLoadingSummary = false
                    self.players[playerIndex].aiSummary = "Unable to load player summary."
                }
            }
            return
        }
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                if playerIndex < self.players.count {
                    self.players[playerIndex].isLoadingSummary = false
                }
            }
            
            if let error = error {
                print("❌ Perplexity API Error: \(error.localizedDescription)")
                DispatchQueue.main.async {
                    if playerIndex < self.players.count {
                        self.players[playerIndex].aiSummary = "Unable to load player summary."
                    }
                }
                return
            }
            
            guard let data = data else {
                print("❌ No data received from Perplexity API")
                DispatchQueue.main.async {
                    if playerIndex < self.players.count {
                        self.players[playerIndex].aiSummary = "Unable to load player summary."
                    }
                }
                return
            }
            
            do {
                // First, let's see what the actual Perplexity response looks like
                if let responseString = String(data: data, encoding: .utf8) {
                    print("📄 Raw Perplexity response preview: \(String(responseString.prefix(500)))...")
                }
                
                let response = try JSONDecoder().decode(PerplexityResponse.self, from: data)
                let rawSummary = response.choices.first?.message.content ?? "No summary available."
                let cleanedSummary = self.cleanAIResponse(rawSummary)
                
                DispatchQueue.main.async {
                    if playerIndex < self.players.count {
                        self.players[playerIndex].aiSummary = cleanedSummary
                        self.players[playerIndex].isLoadingSummary = false
                        // Force UI refresh
                        self.refreshTrigger = UUID()
                        print("🔄 UI Update: Set aiSummary for player \(playerIndex) (\(playerName)): \(cleanedSummary.prefix(50))...")
                        print("🔍 Debug: Player \(playerIndex) aiSummary.isEmpty = \(self.players[playerIndex].aiSummary.isEmpty), isLoadingSummary = \(self.players[playerIndex].isLoadingSummary)")
                        print("🔄 UI Refresh: Triggered manual refresh")
                    }
                }
                
                print("✅ AI Summary for \(playerName): \(cleanedSummary)")
            } catch {
                print("❌ Error decoding Perplexity response: \(error)")
                
                // Show raw response to understand the structure
                if let responseString = String(data: data, encoding: .utf8) {
                    print("📄 Raw Perplexity response (first 1000 chars): \(String(responseString.prefix(1000)))...")
                }
                
                DispatchQueue.main.async {
                    if playerIndex < self.players.count {
                        self.players[playerIndex].aiSummary = "AI summary temporarily unavailable"
                        self.players[playerIndex].isLoadingSummary = false
                        print("🔄 UI Update: Set fallback aiSummary for player \(playerIndex) (\(playerName))")
                    }
                }
            }
        }.resume()
    }
    
    // Fetch AI stat insight for a player using Fox Sports insights API
    private func fetchAIStatInsight(for playerId: String, playerIndex: Int, selectedMetric: String) {
        // Set loading state
        DispatchQueue.main.async {
            if playerIndex < self.players.count {
                self.players[playerIndex].isLoadingStatInsight = true
                self.players[playerIndex].aiStatInsight = nil
            }
        }
        
        let url = URL(string: "https://datahub.fox.ai/insights/baseball/mlb/rpc/generate_insights")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("YvlBLhqSHg2oTxheeTdXP4M80Mc1H2pQ3pgFnuhs", forHTTPHeaderField: "x-api-key")
        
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
            request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        } catch {
            print("❌ Failed to serialize AI stat insight request: \(error)")
            DispatchQueue.main.async {
                if playerIndex < self.players.count {
                    self.players[playerIndex].isLoadingStatInsight = false
                }
            }
            return
        }
        
        print("🧠 Fetching AI stat insight for player \(playerIndex) with metric: \(apiMetric)")
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("❌ AI stat insight fetch error: \(error.localizedDescription)")
                DispatchQueue.main.async {
                    if playerIndex < self.players.count {
                        self.players[playerIndex].isLoadingStatInsight = false
                    }
                }
                return
            }
            
            guard let httpResponse = response as? HTTPURLResponse else {
                print("❌ Invalid AI stat insight response")
                DispatchQueue.main.async {
                    if playerIndex < self.players.count {
                        self.players[playerIndex].isLoadingStatInsight = false
                    }
                }
                return
            }
            
            print("📡 AI stat insight API Status: \(httpResponse.statusCode)")
            
            guard let data = data else {
                print("❌ No AI stat insight data received")
                DispatchQueue.main.async {
                    if playerIndex < self.players.count {
                        self.players[playerIndex].isLoadingStatInsight = false
                    }
                }
                return
            }
            
            // Show raw response for debugging
            if let responseString = String(data: data, encoding: .utf8) {
                print("📄 Raw AI stat insight response preview: \(String(responseString.prefix(500)))...")
            }
            
            do {
                let insightResponse = try JSONDecoder().decode(AIStatInsightResponse.self, from: data)
                
                // Find the highest relevancy score insight from the output
                let topInsight = insightResponse.output.insights.max(by: { $0.relevancyScore < $1.relevancyScore })
                
                DispatchQueue.main.async {
                    if playerIndex < self.players.count {
                        self.players[playerIndex].aiStatInsight = topInsight
                        self.players[playerIndex].isLoadingStatInsight = false
                        
                        if let insight = topInsight {
                            print("✅ AI stat insight for player \(playerIndex): \(insight.sentence) (relevancy: \(insight.relevancyScore))")
                        } else {
                            print("⚠️ No AI stat insights found for player \(playerIndex) - insights array was empty")
                        }
                    }
                }
                
            } catch {
                print("❌ AI stat insight decode error: \(error)")
                if let responseString = String(data: data, encoding: .utf8) {
                    print("📄 Full response for debugging: \(responseString)")
                }
                DispatchQueue.main.async {
                    if playerIndex < self.players.count {
                        self.players[playerIndex].isLoadingStatInsight = false
                    }
                }
            }
        }.resume()
    }
    
    // Map selected metric to API format
    private func mapMetricToAPI(_ metric: String) -> String {
        let metricMapping: [String: String] = [
            "Home Runs": "batting.home_runs",
            "RBI Leaders": "batting.runs_batted_in", 
            "Batting Average": "batting.batting_average",
            "Hits": "batting.hits",
            "Runs": "running.runs",
            "Stolen Bases": "running.stolen_bases",
            "Strikeouts": "batting.strikeouts",
            "Walks": "batting.walks"
        ]
        return metricMapping[metric] ?? "batting.home_runs"
    }
    
    // Map NFL selected metric to API format - use current selectedNFLMetric's key
    private func mapNFLMetricToAPI(_ metricName: String) -> String {
        // Use the current selectedNFLMetric's key directly, which includes the correct category
        return selectedNFLMetric.key
    }
    
    // Load metrics from embedded JSON (temporary until we get the full dataset)
    private func loadMetrics() {
        // For now, create some popular metrics manually
        // TODO: Replace with actual JSON parsing once complete data is provided
        let popularMetrics = [
            Metric(category: "batting", name: "home_runs", key: "batting.home_runs", weight: 0.9, high_value_ind: "good", nlg_template: "home runs", subjects: ["team", "player"], numeric_format: "XX"),
            Metric(category: "batting", name: "runs_batted_in", key: "batting.runs_batted_in", weight: 0.85, high_value_ind: "good", nlg_template: "RBI", subjects: ["team", "player"], numeric_format: "XX"),
            Metric(category: "batting", name: "batting_average", key: "batting.batting_average", weight: 0.8, high_value_ind: "good", nlg_template: "batting average", subjects: ["team", "player"], numeric_format: "0.XXX"),
            Metric(category: "batting", name: "hits", key: "batting.hits", weight: 0.75, high_value_ind: "good", nlg_template: "hits", subjects: ["team", "player"], numeric_format: "XX"),
            Metric(category: "batting", name: "runs", key: "batting.runs", weight: 0.8, high_value_ind: "good", nlg_template: "runs scored", subjects: ["team", "player"], numeric_format: "XX"),
            Metric(category: "batting", name: "doubles", key: "batting.doubles", weight: 0.7, high_value_ind: "good", nlg_template: "doubles", subjects: ["team", "player"], numeric_format: "XX"),
            Metric(category: "batting", name: "stolen_bases", key: "batting.stolen_bases", weight: 0.65, high_value_ind: "good", nlg_template: "stolen bases", subjects: ["team", "player"], numeric_format: "XX"),
            Metric(category: "batting", name: "at_bats", key: "batting.at_bats", weight: 0.8, high_value_ind: "neutral", nlg_template: "at bats", subjects: ["team", "player"], numeric_format: "XX")
        ]
        
        DispatchQueue.main.async {
            self.metrics = popularMetrics
        }
    }
    
    // Load NFL metrics based on selected position
    private func loadNFLMetrics(completion: (() -> Void)? = nil) {
        DispatchQueue.main.async {
            switch self.selectedNFLPosition {
            case "QB":
                self.nflMetrics = self.getQBMetrics()
                self.selectedNFLMetric = self.nflMetrics.first ?? self.selectedNFLMetric
            case "RB":
                self.nflMetrics = self.getRBMetrics()
                self.selectedNFLMetric = self.nflMetrics.first ?? self.selectedNFLMetric
            case "WR":
                self.nflMetrics = self.getWRMetrics()
                self.selectedNFLMetric = self.nflMetrics.first ?? self.selectedNFLMetric
            case "TE":
                self.nflMetrics = self.getWRMetrics() // TE uses same as WR
                self.selectedNFLMetric = self.nflMetrics.first ?? self.selectedNFLMetric
            case "DL", "LB", "DB":
                self.nflMetrics = self.getDefenseMetrics()
                self.selectedNFLMetric = self.nflMetrics.first ?? self.selectedNFLMetric
            case "ST":
                self.nflMetrics = self.getSTMetrics()
                self.selectedNFLMetric = self.nflMetrics.first ?? self.selectedNFLMetric
            default:
                self.nflMetrics = self.getQBMetrics()
                self.selectedNFLMetric = self.nflMetrics.first ?? self.selectedNFLMetric
            }
            
            // Call completion handler after metrics are loaded
            completion?()
        }
    }
    
    private func getQBMetrics() -> [Metric] {
        return [
            Metric(category: "passing", name: "touchdowns", key: "passing.touchdowns", weight: 1.0, high_value_ind: "good", nlg_template: "Touchdowns", subjects: ["team", "player"], numeric_format: "XX"),
            Metric(category: "passing", name: "completions", key: "passing.completions", weight: 0.9, high_value_ind: "good", nlg_template: "Completions", subjects: ["team", "player"], numeric_format: "XX"),
            Metric(category: "passing", name: "attempts", key: "passing.attempts", weight: 0.85, high_value_ind: "good", nlg_template: "Attempts", subjects: ["team", "player"], numeric_format: "XX"),
            Metric(category: "passing", name: "completion_pct", key: "passing.completion_pct", weight: 0.9, high_value_ind: "good", nlg_template: "Completion %", subjects: ["team", "player"], numeric_format: "XX.X%"),
            Metric(category: "passing", name: "yards", key: "passing.yards", weight: 0.95, high_value_ind: "good", nlg_template: "Passing Yards", subjects: ["team", "player"], numeric_format: "XXXX"),
            Metric(category: "passing", name: "interceptions", key: "passing.interceptions", weight: 0.8, high_value_ind: "bad", nlg_template: "Interceptions", subjects: ["team", "player"], numeric_format: "XX")
        ]
    }
    
    private func getRBMetrics() -> [Metric] {
        return [
            Metric(category: "rushing", name: "attempts", key: "rushing.attempts", weight: 0.8, high_value_ind: "good", nlg_template: "Rushing Attempts", subjects: ["team", "player"], numeric_format: "XXX"),
            Metric(category: "rushing", name: "yards", key: "rushing.yards", weight: 0.95, high_value_ind: "good", nlg_template: "Rushing Yards", subjects: ["team", "player"], numeric_format: "XXXX"),
            Metric(category: "rushing", name: "touchdowns", key: "rushing.touchdowns", weight: 0.9, high_value_ind: "good", nlg_template: "Rushing Touchdowns", subjects: ["team", "player"], numeric_format: "XX")
        ]
    }
    
    private func getWRMetrics() -> [Metric] {
        return [
            Metric(category: "receiving", name: "receptions", key: "receiving.receptions", weight: 0.9, high_value_ind: "good", nlg_template: "Receptions", subjects: ["team", "player"], numeric_format: "XXX"),
            Metric(category: "receiving", name: "yards", key: "receiving.yards", weight: 0.95, high_value_ind: "good", nlg_template: "Receiving Yards", subjects: ["team", "player"], numeric_format: "XXXX"),
            Metric(category: "receiving", name: "touchdowns", key: "receiving.touchdowns", weight: 0.9, high_value_ind: "good", nlg_template: "Receiving Touchdowns", subjects: ["team", "player"], numeric_format: "XX")
        ]
    }
    
    private func getDefenseMetrics() -> [Metric] {
        return [
            Metric(category: "defense", name: "sacks", key: "defense.sacks", weight: 0.95, high_value_ind: "good", nlg_template: "Sack Leaders", subjects: ["team", "player"], numeric_format: "XX.X"),
            Metric(category: "defense", name: "tackles", key: "defense.tackles", weight: 0.9, high_value_ind: "good", nlg_template: "Tackles", subjects: ["team", "player"], numeric_format: "XXX"),
            Metric(category: "defense", name: "interceptions", key: "defense.interceptions", weight: 0.9, high_value_ind: "good", nlg_template: "Interceptions", subjects: ["team", "player"], numeric_format: "XX")
        ]
    }
    
    private func getSTMetrics() -> [Metric] {
        return [
            Metric(category: "kicking", name: "field_goals_made", key: "kicking.field_goals_made", weight: 0.9, high_value_ind: "good", nlg_template: "Field Goals Made", subjects: ["team", "player"], numeric_format: "XX"),
            Metric(category: "kicking", name: "field_goal_pct", key: "kicking.field_goal_pct", weight: 0.95, high_value_ind: "good", nlg_template: "Field Goal %", subjects: ["team", "player"], numeric_format: "XX.X%")
        ]
    }
    
    // Load NFL splits
    private func loadNFLSplits() {
        DispatchQueue.main.async {
            self.nflSplits = self.getNFLSplitsData()
            self.selectedNFLSplit = self.nflSplits.first ?? self.selectedNFLSplit
        }
    }
    
    private func getNFLSplitsData() -> [Split] {
        return [
            Split(key: "location:home", type: "location", value: "home", label: "Home", weight: 0.92, requiresPosition: false),
            Split(key: "location:away", type: "location", value: "away", label: "Away", weight: 0.92, requiresPosition: false),
            Split(key: "quarter:1", type: "quarter", value: "1", label: "1Q", weight: 0.85, requiresPosition: false),
            Split(key: "quarter:2", type: "quarter", value: "2", label: "2Q", weight: 0.85, requiresPosition: false),
            Split(key: "quarter:3", type: "quarter", value: "3", label: "3Q", weight: 0.85, requiresPosition: false),
            Split(key: "quarter:4", type: "quarter", value: "4", label: "4Q", weight: 0.85, requiresPosition: false),
            Split(key: "half:first", type: "half", value: "first", label: "First Half", weight: 0.88, requiresPosition: false),
            Split(key: "half:second", type: "half", value: "second", label: "Second Half", weight: 0.88, requiresPosition: false),
            Split(key: "situation:leading", type: "situation", value: "leading", label: "Leading", weight: 0.9, requiresPosition: false),
            Split(key: "situation:trailing", type: "situation", value: "trailing", label: "Trailing", weight: 0.9, requiresPosition: false)
        ]
    }
    
    // Hardcoded mapping of known scope_id to mlbam ID for testing
    private func getMlbamIdForScopeId(_ scopeId: String) -> String? {
        // This would ideally be a comprehensive mapping or API lookup
        // For now, let's try some common players to test the approach
        let scopeIdToMlbamMapping: [String: String] = [
            // Known scope_id -> mlbam_id mappings from console data
            "0f3d5c78-cd86-5986-8c53-0ad0020203f4": "553993", // Eugenio Suárez
            "b0db8fc9-858c-5e07-b7bf-48be58c9941f": "691406", // Junior Caminero
            "da29e5f6-38ec-5f6e-9c5c-6ddc711b3d55": "670623", // Isaac Paredes
            "23e7eae0-616d-5969-8ce9-f3dd800c57c9": "608070", // José Ramírez
            "9619b597-4b6e-5f0a-903a-50c2d6f4ca35": "592518", // Manny Machado
            "31d7ab20-37d4-5974-9db4-a479dc3477fb": "663586", // Austin Riley
            "c9f60a14-ae60-5656-8d8d-712bc54622d9": "641857", // Ryan McMahon
            "8184813c-ae27-5509-9acf-1f01158722ab": "656305", // Matt Chapman
            "7c9d59c2-b892-593d-95df-d5c5148e9f68": "571970", // Max Muncy
            "38a3ee18-51d9-5f9f-93aa-b60d437eca64": "608324"  // Alex Bregman
        ]
        
        return scopeIdToMlbamMapping[scopeId]
    }
    
    // Note: Removed failed search functions - using direct scope_id to mlbam_id mapping instead
    
    // Test with a known working player ID first to verify API structure
    private func testFoxSportsAPI() {
        let apiKey = "YvlBLhqSHg2oTxheeTdXP4M80Mc1H2pQ3pgFnuhs"
        let testPlayerId = "682227" // From your working example
        let url = URL(string: "https://datahub.fox.ai/sports/baseball/mlb/players/\(testPlayerId)")!
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("mlbam", forHTTPHeaderField: "x-accept-vendor")
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        
        print("🧪 Testing Fox Sports API with known working ID: \(testPlayerId)")
        print("🔗 Test URL: \(url)")
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("❌ Test API Error: \(error.localizedDescription)")
                return
            }
            
            guard let httpResponse = response as? HTTPURLResponse else {
                print("❌ Invalid test response")
                return
            }
            
            print("📡 Test API Status: \(httpResponse.statusCode)")
            
            guard let data = data else {
                print("❌ No test data received")
                return
            }
            
            // Log raw response to understand structure
            if let responseString = String(data: data, encoding: .utf8) {
                print("📄 Test API Response: \(responseString)")
            }
            
            do {
                let playerDetails = try JSONDecoder().decode(FoxSportsPlayerDetails.self, from: data)
                print("✅ Test decode successful!")
                print("📸 Test images available: \(playerDetails.images != nil)")
                if let images = playerDetails.images {
                    print("📸 Small image: \(images.small ?? "none")")
                    print("📸 Medium image: \(images.medium ?? "none")")
                    print("📸 Large image: \(images.large ?? "none")")
                }
            } catch {
                print("❌ Test decode error: \(error)")
            }
        }.resume()
    }
    
    // Fetch individual player details from Fox Sports API for headshots
    private func fetchPlayerDetails(for player: Player, playerIndex: Int, scopeId: String) {
        print("🔍 Looking up mlbam ID for \(player.name) using scope_id: \(scopeId)")
        
        // Use direct mapping to find the mlbam ID
        guard let mlbamId = getMlbamIdForScopeId(scopeId) else {
            print("⚠️ No mlbam ID mapping found for \(player.name)")
            print("🔍 scope_id: \(scopeId)")
            return
        }
        
        print("✅ Found mlbam ID via mapping for \(player.name): \(mlbamId)")
        
        // Now fetch the player details with the correct mlbam ID
        fetchPlayerHeadshot(for: player, playerIndex: playerIndex, mlbamId: mlbamId)
    }
    
    // Fetch headshot using confirmed mlbam ID
    private func fetchPlayerHeadshot(for player: Player, playerIndex: Int, mlbamId: String) {
        let apiKey = "YvlBLhqSHg2oTxheeTdXP4M80Mc1H2pQ3pgFnuhs"
        let url = URL(string: "https://datahub.fox.ai/sports/baseball/mlb/players/\(mlbamId)")!
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("mlbam", forHTTPHeaderField: "x-accept-vendor")
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        
        print("🔗 Fox Sports Player Details API URL: \(url)")
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("❌ Fox Sports Player API Error for player \(playerIndex): \(error.localizedDescription)")
                return
            }
            
            guard let httpResponse = response as? HTTPURLResponse else {
                print("❌ Invalid response from Fox Sports Player API for player \(playerIndex)")
                return
            }
            
            print("📡 Fox Sports Player API Status for player \(playerIndex): \(httpResponse.statusCode)")
            
            guard let data = data else {
                print("❌ No data received from Fox Sports Player API for player \(playerIndex)")
                return
            }
            
            // Log raw response for debugging
            if let responseString = String(data: data, encoding: .utf8) {
                print("📄 Raw Fox Sports Player response for \(player.name): \(String(responseString.prefix(300)))...")
            }
            
            do {
                let playerDetails = try JSONDecoder().decode(FoxSportsPlayerDetails.self, from: data)
                
                DispatchQueue.main.async {
                    if playerIndex < self.players.count {
                        // Extract small headshot image
                        if let smallImageURL = playerDetails.images?.small,
                           let url = URL(string: smallImageURL) {
                            self.players[playerIndex].headshotURL = url
                            self.refreshTrigger = UUID()
                            print("✅ Set headshot for player \(playerIndex) (\(player.name)): \(smallImageURL)")
                        } else {
                            print("⚠️ No small image found for player \(playerIndex) (\(player.name))")
                        }
                    }
                }
            } catch {
                print("❌ Error decoding Fox Sports Player response for \(player.name): \(error)")
                
                // Try to understand the response structure
                do {
                    if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] {
                        print("📄 Fox Sports Player JSON keys for \(player.name): \(json.keys.sorted())")
                        if let images = json["images"] as? [String: Any] {
                            print("📄 Available image keys: \(images.keys.sorted())")
                        }
                    }
                } catch {
                    print("❌ Could not parse Fox Sports response as JSON: \(error)")
                }
            }
        }.resume()
    }
    
    // NFL Player lookup data models
    struct NFLPlayerLookupResponse: Codable {
        let id: String
        let name: String
        let jersey: Int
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
        let small: String?
        let medium: String?
        let large: String?
        let full: String?
    }
    
    // Fetch NFL player headshot using player lookup endpoint
    private func fetchNFLPlayerHeadshot(for player: Player, playerIndex: Int) {
        guard let lastName = player.name.components(separatedBy: " ").last else {
            print("⚠️ Could not extract last name from \(player.name)")
            return
        }
        
        let apiKey = "YvlBLhqSHg2oTxheeTdXP4M80Mc1H2pQ3pgFnuhs"
        let url = URL(string: "https://datahub.fox.ai/sports/football/nfl/players_lookup?last_name=\(lastName)")!
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        
        print("🔗 NFL Player Lookup URL: \(url)")
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("❌ NFL Player Lookup Error for \(player.name): \(error.localizedDescription)")
                return
            }
            
            guard let httpResponse = response as? HTTPURLResponse else {
                print("❌ Invalid response from NFL Player Lookup for \(player.name)")
                return
            }
            
            print("📡 NFL Player Lookup Status for \(player.name): \(httpResponse.statusCode)")
            
            guard let data = data else {
                print("❌ No data received from NFL Player Lookup for \(player.name)")
                return
            }
            
            // Log raw response for debugging
            if let responseString = String(data: data, encoding: .utf8) {
                print("📄 NFL Player Lookup response for \(player.name): \(String(responseString.prefix(300)))...")
            }
            
            do {
                let playerLookupResults = try JSONDecoder().decode([NFLPlayerLookupResponse].self, from: data)
                
                // Find the exact player match by name
                if let matchedPlayer = playerLookupResults.first(where: { lookupPlayer in
                    lookupPlayer.name.lowercased() == player.name.lowercased()
                }) {
                    DispatchQueue.main.async {
                        if playerIndex < self.players.count {
                            // Use small headshot image
                            if let smallImageURL = matchedPlayer.images.small,
                               let url = URL(string: smallImageURL) {
                                self.players[playerIndex].headshotURL = url
                                self.refreshTrigger = UUID()
                                print("✅ Set NFL headshot for player \(playerIndex) (\(player.name)): \(smallImageURL)")
                            } else {
                                print("⚠️ No small image found for NFL player \(playerIndex) (\(player.name))")
                            }
                        }
                    }
                } else {
                    print("⚠️ No exact match found for NFL player \(player.name) in lookup results")
                    if !playerLookupResults.isEmpty {
                        print("📄 Available players: \(playerLookupResults.map { $0.name })")
                    }
                }
            } catch {
                print("❌ Error decoding NFL Player Lookup response for \(player.name): \(error)")
            }
        }.resume()
    }
    
    // Legacy function - now unused but kept for reference
    private func fetchAthleteMetadata() {
        print("⚠️ Legacy fetchAthleteMetadata - now using individual Fox Sports player API calls")
        
        // Set empty athlete data 
        DispatchQueue.main.async {
            self.athletes = []
            self.athleteMap = [:]
        }
        return
        
        // Original Fox AI Datahub code (commented out due to Forbidden errors)
        /*
        let urlString = "https://datahub.fox.ai/insights/baseball/mlb/athletes?limit=2000"
        guard let url = URL(string: urlString) else {
            print("❌ Invalid athlete metadata URL")
            return
        }
        
        var request = URLRequest(url: url)
        request.setValue("ZlaJpiHGhBeO5gs832CkYqovJv6b1SyX", forHTTPHeaderField: "x-api-key")
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("❌ Athlete metadata fetch error: \(error)")
                return
            }
            
            guard let data = data else {
                print("❌ No athlete metadata data received")
                return
            }
            
            do {
                // First, let's see what the actual response structure looks like
                if let responseString = String(data: data, encoding: .utf8) {
                    print("📄 Raw athlete metadata response preview: \(String(responseString.prefix(500)))...")
                }
                
                var athletes: [Athlete] = []
                
                // Try different response structures
                if let athleteResponse = try? JSONDecoder().decode(AthleteResponse.self, from: data) {
                    athletes = athleteResponse.athletes
                    print("✅ Decoded using AthleteResponse structure")
                } else if let altResponse = try? JSONDecoder().decode(AlternativeAthleteResponse.self, from: data) {
                    athletes = altResponse.data
                    print("✅ Decoded using AlternativeAthleteResponse structure")
                } else if let anotherResponse = try? JSONDecoder().decode(AnotherAthleteResponse.self, from: data) {
                    athletes = anotherResponse.results
                    print("✅ Decoded using AnotherAthleteResponse structure")
                } else if let directArray = try? JSONDecoder().decode([Athlete].self, from: data) {
                    athletes = directArray
                    print("✅ Decoded as direct array of athletes")
                } else {
                    throw NSError(domain: "AthleteDecoding", code: 1, userInfo: [NSLocalizedDescriptionKey: "Unable to decode athlete response with any known structure"])
                }
                
                DispatchQueue.main.async {
                    self.athletes = athletes
                    // Use the user's suggested mapping approach
                    self.athleteMap = athletes.reduce(into: [:]) { dict, athlete in
                        dict[athlete.alternateIds.sportRadarGlobalId] = athlete
                    }
                    print("✅ Loaded \(self.athletes.count) athletes, created lookup map with \(self.athleteMap.count) entries")
                }
            } catch {
                print("❌ Athlete metadata decode error: \(error)")
                // Show raw response to understand the structure
                if let responseString = String(data: data, encoding: .utf8) {
                    print("📄 Raw athlete response (first 1000 chars): \(String(responseString.prefix(1000)))...")
                }
            }
        }.resume()
        */
    }
    
    // Enrich ranked players with athlete metadata (including headshots from Fox Sports API)
    private func enrichPlayersWithMetadata(_ rankings: [RankedPlayer]) -> [Player] {
        // Create Player objects with basic data first
        let players = rankings.map { rankedPlayer in
            return Player(
                rank: rankedPlayer.rank,
                name: rankedPlayer.bio?.fullName ?? "Unknown Player",
                value: rankedPlayer.value,
                scopeId: rankedPlayer.scopeId,
                headshotURL: nil, // Will be populated by Fox Sports API
                bio: rankedPlayer.bio
            )
        }
        
        // Test Fox Sports API with known working ID first
        testFoxSportsAPI()
        
        // Fetch headshots asynchronously - use different methods for MLB vs NFL
        for (index, rankedPlayer) in rankings.enumerated() {
            let scopeId = rankedPlayer.scopeId
            print("🔍 Fetching headshot for player \(index) (\(rankedPlayer.bio?.fullName ?? "Unknown")) using scope_id: \(scopeId)")
            
            if index < players.count {
                // Use different headshot fetching methods for MLB vs NFL
                if selectedLeague == "NFL" {
                    print("🏈 Using NFL player lookup for headshot")
                    fetchNFLPlayerHeadshot(for: players[index], playerIndex: index)
                } else {
                    print("⚾ Using MLB player details for headshot")
                    fetchPlayerDetails(for: players[index], playerIndex: index, scopeId: scopeId)
                }
            }
        }
        
        return players
    }

    // Load splits from provided JSON data
    private func loadSplits() {
        let splitsJsonString = """
        {
            "splits": [
                {
                    "key": "mlb:mlb",
                    "dynamic": false,
                    "type": "mlb",
                    "value": "mlb",
                    "label": "Major League",
                    "weight": 1.0
                },
                {
                    "key": "location:home",
                    "dynamic": false,
                    "type": "location",
                    "value": "home",
                    "label": "Home",
                    "weight": 0.92
                },
                {
                    "key": "location:away",
                    "dynamic": false,
                    "type": "location",
                    "value": "away",
                    "label": "Away",
                    "weight": 0.92
                },
                {
                    "key": "day:sun",
                    "dynamic": false,
                    "type": "day",
                    "value": "sun",
                    "label": "Sunday",
                    "weight": 0.1
                },
                {
                    "key": "day:mon",
                    "dynamic": false,
                    "type": "day",
                    "value": "mon",
                    "label": "Monday",
                    "weight": 0.1
                },
                {
                    "key": "day:thu",
                    "dynamic": false,
                    "type": "day",
                    "value": "thu",
                    "label": "Thursday",
                    "weight": 0.1
                },
                {
                    "key": "day:sat",
                    "dynamic": false,
                    "type": "day",
                    "value": "sat",
                    "label": "Saturday",
                    "weight": 0.1
                },
                {
                    "key": "day:fri",
                    "dynamic": false,
                    "type": "day",
                    "value": "fri",
                    "label": "Friday",
                    "weight": 0.1
                },
                {
                    "key": "day:tue",
                    "dynamic": false,
                    "type": "day",
                    "value": "tue",
                    "label": "Tuesday",
                    "weight": 0.1
                },
                {
                    "key": "day:wed",
                    "dynamic": false,
                    "type": "day",
                    "value": "wed",
                    "label": "Wednesday",
                    "weight": 0.1
                },
                {
                    "key": "month:mar_apr",
                    "dynamic": false,
                    "type": "month",
                    "value": "mar_apr",
                    "label": "March/April",
                    "weight": 0.98
                },
                {
                    "key": "month:may",
                    "dynamic": false,
                    "type": "month",
                    "value": "may",
                    "label": "May",
                    "weight": 0.98
                },
                {
                    "key": "month:jun",
                    "dynamic": false,
                    "type": "month",
                    "value": "jun",
                    "label": "June",
                    "weight": 0.98
                },
                {
                    "key": "month:jul",
                    "dynamic": false,
                    "type": "month",
                    "value": "jul",
                    "label": "July",
                    "weight": 0.98
                },
                {
                    "key": "month:aug",
                    "dynamic": false,
                    "type": "month",
                    "value": "aug",
                    "label": "August",
                    "weight": 0.98
                },
                {
                    "key": "month:sep_oct",
                    "dynamic": false,
                    "type": "month",
                    "value": "sep_oct",
                    "label": "September/October",
                    "weight": 0.98
                },
                {
                    "key": "month:nov",
                    "dynamic": false,
                    "type": "month",
                    "value": "nov",
                    "label": "November",
                    "weight": 0.98
                },
                {
                    "key": "innings:innings_1",
                    "dynamic": false,
                    "type": "innings",
                    "value": "innings_1",
                    "label": "1st Inning",
                    "weight": 0.8
                },
                {
                    "key": "innings:innings_2",
                    "dynamic": false,
                    "type": "innings",
                    "value": "innings_2",
                    "label": "2nd Inning",
                    "weight": 0.7
                },
                {
                    "key": "innings:innings_3",
                    "dynamic": false,
                    "type": "innings",
                    "value": "innings_3",
                    "label": "3rd Inning",
                    "weight": 0.7
                },
                {
                    "key": "innings:innings_4",
                    "dynamic": false,
                    "type": "innings",
                    "value": "innings_4",
                    "label": "4th Inning",
                    "weight": 0.7
                },
                {
                    "key": "innings:innings_5",
                    "dynamic": false,
                    "type": "innings",
                    "value": "innings_5",
                    "label": "5th Inning",
                    "weight": 0.7
                },
                {
                    "key": "innings:innings_6",
                    "dynamic": false,
                    "type": "innings",
                    "value": "innings_6",
                    "label": "6th Inning",
                    "weight": 0.7
                },
                {
                    "key": "innings:innings_7",
                    "dynamic": false,
                    "type": "innings",
                    "value": "innings_7",
                    "label": "7th Inning",
                    "weight": 0.7
                },
                {
                    "key": "innings:innings_8",
                    "dynamic": false,
                    "type": "innings",
                    "value": "innings_8",
                    "label": "8th Inning",
                    "weight": 0.7
                },
                {
                    "key": "innings:innings_9",
                    "dynamic": false,
                    "type": "innings",
                    "value": "innings_9",
                    "label": "9th Inning",
                    "weight": 0.8
                },
                {
                    "key": "innings:innings_extra",
                    "dynamic": false,
                    "type": "innings",
                    "value": "innings_extra",
                    "label": "Extra Innings",
                    "weight": 0.8
                },
                {
                    "key": "inning_third:inning_third_1_3",
                    "dynamic": false,
                    "type": "inning_third",
                    "value": "inning_third_1_3",
                    "label": "Innings 1-3",
                    "weight": 0.82
                },
                {
                    "key": "inning_third:inning_third_4_6",
                    "dynamic": false,
                    "type": "inning_third",
                    "value": "inning_third_4_6",
                    "label": "Innings 4-6",
                    "weight": 0.75
                },
                {
                    "key": "inning_third:inning_third_7_9",
                    "dynamic": false,
                    "type": "inning_third",
                    "value": "inning_third_7_9",
                    "label": "Innings 7-9",
                    "weight": 0.82
                },
                {
                    "key": "inning_third:inning_third_10_plus",
                    "dynamic": false,
                    "type": "inning_third",
                    "value": "inning_third_10_plus",
                    "label": "Innings 10+",
                    "weight": 0.82
                }
            ]
        }
        """
        
        // Add position-based splits that are essential for current functionality
        let positionSplits = [
            Split(key: "by_player_position", type: "position", value: "position", label: "By Position", weight: 0.95, requiresPosition: true)
        ]
        
        do {
            let jsonData = splitsJsonString.data(using: .utf8)!
            let splitResponse = try JSONDecoder().decode(SplitResponse.self, from: jsonData)
            
            DispatchQueue.main.async {
                // Combine JSON splits with position splits
                self.splits = positionSplits + splitResponse.splits
            }
        } catch {
            print("❌ Error loading splits: \(error)")
            
            // Fallback to position splits only
            DispatchQueue.main.async {
                self.splits = positionSplits
            }
        }
    }

    var body: some View {
        ZStack {
            // Professional dark background
            Color(red: 0.078, green: 0.078, blue: 0.078)
                .ignoresSafeArea()
            
            // Floating League Navigation - Bottom positioned
            VStack {
                Spacer()
                
                // Full-width Floating League Selector with Liquid Glass Effect
                HStack(spacing: 0) {
                    ForEach(["MLB", "NFL"], id: \.self) { league in
                                                    Button(action: {
                                withAnimation(.easeInOut(duration: 0.3)) {
                                    selectedLeague = league
                                    // Fetch appropriate data based on selected league
                                    if league == "MLB" {
                                        fetchPlayerRankings()
                                    } else if league == "NFL" {
                                        fetchNFLPlayerRankings()
                                    }
                                }
                            }) {
                            Text(league)
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(selectedLeague == league ? .black : .white.opacity(0.8))
                                .frame(maxWidth: .infinity, maxHeight: 44)
                                .background(
                                    ZStack {
                                        if selectedLeague == league {
                                            // Active state - solid white background
                                            RoundedRectangle(cornerRadius: 100)
                                                .fill(Color.white)
                                                .shadow(color: .white.opacity(0.3), radius: 8, x: 0, y: 4)
                                        }
                                    }
                                )
                        }
                    }
                }
                .background(
                    // Liquid glass background
                    RoundedRectangle(cornerRadius: 100)
                        .fill(.ultraThinMaterial)
                        .background(
                            RoundedRectangle(cornerRadius: 100)
                                .fill(Color.white.opacity(0.1))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 100)
                                .stroke(Color.white.opacity(0.2), lineWidth: 1)
                        )
                )
                .frame(height: 44)
                .padding(.horizontal, 12) // 12px from screen edges  
                .padding(.bottom, 10) // 10px from bottom (moved down from 20px)
            }
            .zIndex(1000) // Ensure it's above other content
            
            // Main Content based on selected league - extends full screen
            if selectedLeague == "MLB" {
                ScrollView {
                    VStack(spacing: 12) {
                // Header with MLB logo and title
                HStack(spacing: 16) {
                    // MLB Logo
                    AsyncImage(url: URL(string: "https://upload.wikimedia.org/wikipedia/commons/thumb/a/a6/Major_League_Baseball_logo.svg/1200px-Major_League_Baseball_logo.svg.png")) { image in
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                    } placeholder: {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color(red: 0.098, green: 0.098, blue: 0.098).opacity(0.8))
                            .overlay(
                                Image(systemName: "baseball")
                                    .foregroundColor(.white.opacity(0.5))
                                    .font(.title2)
                            )
                    }
                    .frame(width: 40, height: 40)
                    
                    // Title
                    Text("MLB PLAYER RANKINGS")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    Spacer()
                }
                .padding(.horizontal, 6)
                .padding(.top)
                
                // Season and Split selection row
                HStack(spacing: 16) {
                    // Season dropdown
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Season")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(Color(red: 0.8, green: 0.8, blue: 0.8))
                        
                        Menu {
                            ForEach(periods, id: \.self) { period in
                                Button(action: {
                                    selectedPeriod = period
                                    fetchPlayerRankings()
                                }) {
                                    HStack {
                                        Text(period)
                                        if selectedPeriod == period {
                                            Spacer()
                                            Image(systemName: "checkmark")
                                                .foregroundColor(.cyan)
                                        }
                                    }
                                }
                            }
                        } label: {
                            HStack {
                                Text(selectedPeriod)
                                    .foregroundColor(.white)
                                    .fontWeight(.semibold)
                                Spacer()
                                Image(systemName: "chevron.down")
                                    .foregroundColor(.white.opacity(0.7))
                                    .font(.caption)
                            }
                            .padding(.horizontal, 6)
                            .padding(.vertical, 6)
                            .background(.ultraThinMaterial.opacity(0.8))
                .background(Color(red: 0.098, green: 0.098, blue: 0.098))
                            .cornerRadius(5)
                            .overlay(
                                RoundedRectangle(cornerRadius: 5)
                                    .stroke(Color.cyan.opacity(0.4), lineWidth: 1)
                            )
                        }
                    }
                    .frame(width: 100)
                    
                    // Split dropdown
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Split")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(Color(red: 0.8, green: 0.8, blue: 0.8))
                        
                        Menu {
                            ForEach(splits) { split in
                                Button(action: {
                                    selectedSplit = split
                                    fetchPlayerRankings()
                                }) {
                                    HStack {
                                        Text(split.label)
                                        if selectedSplit.key == split.key {
                                            Spacer()
                                            Image(systemName: "checkmark")
                                                .foregroundColor(.cyan)
                                        }
                                    }
                                }
                            }
                        } label: {
                            HStack {
                                Text(selectedSplit.label)
                                    .foregroundColor(.white)
                                    .fontWeight(.semibold)
                                Spacer()
                                Image(systemName: "chevron.down")
                                    .foregroundColor(.white.opacity(0.7))
                                    .font(.caption)
                            }
                            .padding(.horizontal, 6)
                            .padding(.vertical, 6)
                            .background(.ultraThinMaterial.opacity(0.8))
                .background(Color(red: 0.098, green: 0.098, blue: 0.098))
                            .cornerRadius(5)
                            .overlay(
                                RoundedRectangle(cornerRadius: 5)
                                    .stroke(Color.purple.opacity(0.4), lineWidth: 1)
                            )
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 6)
                .background(.ultraThinMaterial.opacity(0.8))
                .background(Color(red: 0.098, green: 0.098, blue: 0.098))
                .cornerRadius(5)

                // Position selection (only shown when split requires position)
                if selectedSplit.requiresPosition {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Position")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(Color(red: 0.8, green: 0.8, blue: 0.8))
                            .padding(.leading, 10)
                        
                        HStack(spacing: 4) {
                            ForEach(positions, id: \.self) { position in
                                Button(action: {
                                    selectedPosition = position
                                    fetchPlayerRankings()
                                }) {
                                    Text(position)
                                        .font(.subheadline)
                                        .fontWeight(.semibold)
                                        .frame(maxWidth: .infinity)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 6)
                                        .background(selectedPositionBackground(position))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 5)
                                                .stroke(
                                                    selectedPosition == position ?
                                                    Color.pink.opacity(0.6) :
                                                    Color(red: 0.098, green: 0.098, blue: 0.098).opacity(0.8),
                                                    lineWidth: 1
                                                )
                                        )
                                        .cornerRadius(5)
                                        .shadow(
                                            color: selectedPosition == position ?
                                            Color.pink.opacity(0.3) :
                                            Color.clear,
                                            radius: selectedPosition == position ? 4 : 0
                                        )
                                        .foregroundColor(selectedPosition == position ? .white : Color(red: 0.8, green: 0.8, blue: 0.8))
                                }
                            }
                        }
                        .padding(.horizontal, 6)
                    }
                    .padding(.vertical, 6)
                    .background(.ultraThinMaterial.opacity(0.8))
                .background(Color(red: 0.098, green: 0.098, blue: 0.098))
                    .cornerRadius(5)
                }

                // Player rankings list with glassmorphism
                VStack(alignment: .leading, spacing: 8) {
                    // Metrics dropdown - matching player card width
                    Menu {
                        ForEach(metrics.filter { $0.subjects.contains("player") }) { metric in
                            Button(action: {
                                selectedMetric = metric
                                fetchPlayerRankings()
                            }) {
                                HStack {
                                    Text(metric.displayName)
                                    if selectedMetric.name == metric.name {
                                        Spacer()
                                        Image(systemName: "checkmark")
                                            .foregroundColor(.cyan)
                                    }
                                }
                            }
                        }
                    } label: {
                        HStack {
                            Text(selectedMetric.displayName)
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .foregroundColor(Color(red: 0.8, green: 0.8, blue: 0.8))
                            Spacer()
                            Image(systemName: "chevron.down")
                                .foregroundColor(.white.opacity(0.5))
                                .font(.caption)
                        }
                        .padding(.horizontal, 6)
                        .padding(.vertical, 6)
                        .background(.ultraThinMaterial.opacity(0.8))
                .background(Color(red: 0.098, green: 0.098, blue: 0.098))
                        .cornerRadius(5)
                        .overlay(
                            RoundedRectangle(cornerRadius: 5)
                                .stroke(Color(red: 0.098, green: 0.098, blue: 0.098).opacity(0.8), lineWidth: 1)
                        )
                    }
                    .padding(.horizontal, 6)
                    
                    ScrollView {
                        ScrollViewReader { proxy in
                            LazyVStack(spacing: 10) {
                                // Invisible anchor for scroll-to-top
                                Color.clear
                                    .frame(height: 0)
                                    .id(scrollToTopID)
                                
                                if isLoadingPlayers {
                                    // Show skeleton loading cards
                                    ForEach(0..<10, id: \.self) { _ in
                                        SkeletonPlayerCard()
                                    }
                                } else {
                                    ForEach(players.indices, id: \.self) { index in
                                let player = players[index]
                                VStack(spacing: 0) {
                                    // Main player info section
                                    HStack(alignment: .center, spacing: 12) {
                                        // Rank number (far left, middle aligned)
                                        Text("#\(player.rank)")
                                            .font(.subheadline)
                                            .fontWeight(.semibold)
                                            .foregroundColor(.white)
                                        
                                        // Logo and player info
                                        HStack(alignment: .center, spacing: 8) {
                                            // Team logo (left side, matching text height)
                                            PlayerFlipView(
                                                player: player,
                                                teamAbbreviation: player.teams.first?.teamAbbreviation ?? "MLB"
                                            )
                                            
                                            // Player and team names (stacked)
                                            VStack(alignment: .leading, spacing: 2) {
                                                Text(player.name)
                                                    .font(.subheadline)
                                                    .fontWeight(.semibold)
                                                    .foregroundColor(.white)
                                                
                                                Text("\(player.teams.first?.market ?? "") \(player.teams.first?.name ?? "")".trimmingCharacters(in: .whitespaces))
                                                    .font(.caption)
                                                    .fontWeight(.regular)
                                                    .foregroundColor(Color(red: 0.8, green: 0.8, blue: 0.8))
                                            }
                                        }
                                        
                                        Spacer()
                                        
                                        // Dynamic metric value with neon highlight
                                        VStack(alignment: .center, spacing: 2) {
                                            Text(formatValue(player.value, for: selectedMetric))
                                                .font(.title2)
                                                .fontWeight(.bold)
                                                .foregroundColor(.white)
                                            Text(selectedMetric.displayUnit)
                                                .font(.caption)
                                                .fontWeight(.medium)
                                                .foregroundColor(Color(red: 0.8, green: 0.8, blue: 0.8))
                                        }
                                    }
                                    .padding(.horizontal, 8)
                                    .padding(.top, 8)
                                    .padding(.bottom, player.aiSummary.isEmpty && !player.isLoadingSummary ? 8 : 6)
                                    
                                    // AI Stat Insight section
                                    if let statInsight = player.aiStatInsight {
                                        // Horizontal divider
                                        Rectangle()
                                            .fill(Color(red: 0.098, green: 0.098, blue: 0.098).opacity(0.6))
                                            .frame(height: 1)
                                            .padding(.horizontal, 6)
                                        
                                        // AI Stat Insight content
                                        HStack {
                                            VStack(alignment: .leading, spacing: 4) {
                                                HStack {
                                                    Image(systemName: "chart.bar.xaxis")
                                                        .font(.system(size: 11))
                                                        .foregroundColor(.white)
                                                    Text("AI Stat Insight")
                                                        .font(.system(size: 13))
                                                        .fontWeight(.semibold)
                                                        .foregroundColor(.white)
                                                    
                                                    Spacer()
                                                    
                                                    HStack(spacing: 2) {
                                                        Image(systemName: "bolt.fill")
                                                            .font(.caption2)
                                                            .foregroundColor(.white)
                                                        Text("power index: \(Int(statInsight.relevancyScore))")
                                                            .font(.caption2)
                                                            .foregroundColor(.white.opacity(0.7))
                                                    }
                                                }
                                                
                                                Text(statInsight.sentence)
                                                    .font(.caption)
                                                    .foregroundColor(.white.opacity(0.9))
                                                    .multilineTextAlignment(.leading)
                                                    .fixedSize(horizontal: false, vertical: true)
                                            }
                                            Spacer()
                                        }
                                        .padding(.horizontal, 8)
                                        .padding(.bottom, 6)
                                        .padding(.top, 6)
                                    }
                                    
                                    // AI Summary section (always show with loading states)
                                    // Always show this section - data is loading successfully according to console
                                        // Horizontal divider
                                        Rectangle()
                                            .fill(Color(red: 0.098, green: 0.098, blue: 0.098).opacity(0.6))
                                            .frame(height: 1)
                                            .padding(.horizontal, 6)
                                        
                                        // AI Summary content
                                        HStack {
                                            VStack(alignment: .leading, spacing: 4) {
                                                HStack {
                                                    Image(systemName: "sparkles")
                                                        .font(.system(size: 11))
                                                        .foregroundColor(.white)
                                                    Text("AI Breakdown")
                                                        .font(.system(size: 13))
                                                        .fontWeight(.semibold)
                                                        .foregroundColor(.white)
                                                    
                                                    Spacer()
                                                    
                                                    Text("powered by")
                                                        .font(.caption)
                                                        .foregroundColor(.white)
                                                    
                                                    AsyncImage(url: URL(string: "https://cdn.jsdelivr.net/gh/lobehub/lobe-icons@latest/packages/static-png/dark/perplexity.png")) { image in
                                                        image
                                                            .resizable()
                                                            .aspectRatio(contentMode: .fit)
                                                    } placeholder: {
                                                        // Use a simple geometric shape representing Perplexity's logo style
                                                        ZStack {
                                                            RoundedRectangle(cornerRadius: 2)
                                                                .fill(Color.blue.opacity(0.8))
                                                            RoundedRectangle(cornerRadius: 1)
                                                                .fill(Color.white)
                                                                .frame(width: 6, height: 6)
                                                        }
                                                    }
                                                    .frame(width: 12, height: 12)
                                                }
                                                
                                                if player.isLoadingSummary {
                                                    HStack {
                                                        ProgressView()
                                                            .scaleEffect(0.7)
                                                            .tint(.white.opacity(0.6))
                                                        Text("Generating insights...")
                                                            .font(.caption)
                                                            .foregroundColor(.white.opacity(0.7))
                                                            .italic()
                                                    }
                                                } else if !player.aiSummary.isEmpty {
                                                    let isExpanded = expandedAIInsights.contains(index)
                                                    let shouldTruncate = player.aiSummary.count > 148
                                                    let displayText = (shouldTruncate && !isExpanded) ? truncateText(player.aiSummary) : player.aiSummary
                                                    
                                                    VStack(alignment: .leading, spacing: 4) {
                                                        if shouldTruncate && !isExpanded {
                                                            (Text(displayText + "... ") +
                                                             Text("see more")
                                                                .fontWeight(.bold)
                                                                .foregroundColor(.white))
                                                                .font(.caption)
                                                                .foregroundColor(.white.opacity(0.9))
                                                                .multilineTextAlignment(.leading)
                                                                .fixedSize(horizontal: false, vertical: true)
                                                                .onAppear {
                                                                    print("🎭 UI Debug: Showing AI summary (truncated) for player \(index): \(displayText.prefix(30))...")
                                                                }
                                                                .onTapGesture {
                                                                    expandedAIInsights.insert(index)
                                                                }
                                                        } else {
                                                            VStack(alignment: .leading, spacing: 4) {
                                                                Text(displayText)
                                                                    .font(.caption)
                                                                    .foregroundColor(.white.opacity(0.9))
                                                                    .multilineTextAlignment(.leading)
                                                                    .fixedSize(horizontal: false, vertical: true)
                                                                
                                                                if shouldTruncate && isExpanded {
                                                                    Button(action: {
                                                                        expandedAIInsights.remove(index)
                                                                    }) {
                                                                        Text("see less")
                                                                            .font(.caption)
                                                                            .fontWeight(.bold)
                                                                            .foregroundColor(.white)
                                                                    }
                                                                    .buttonStyle(PlainButtonStyle())
                                                                }
                                                            }
                                                        }
                                                    }
                                                } else {
                                                    // Show fallback message when aiSummary is empty
                                                    Text("AI breakdown loading...")
                                                        .font(.caption)
                                                        .foregroundColor(.white.opacity(0.6))
                                                        .italic()
                                                        .onAppear {
                                                            print("🎭 UI Debug: Showing AI loading state for player \(index)")
                                                            print("🔍 UI Debug: Player \(index) - aiSummary.isEmpty = \(player.aiSummary.isEmpty), isLoadingSummary = \(player.isLoadingSummary), aiSummary = '\(player.aiSummary.prefix(30))...'")
                                                        }
                                                }
                                            }
                                            Spacer()
                                        }
                                        .padding(.horizontal, 8)
                                        .padding(.bottom, 6)
                                        .padding(.top, 6)
                                    
                                    // Kalshi Market Data section (always show with loading states)
                                    // Always show this section - market data should be loading
                                    if let marketData = player.marketData {
                                        // Horizontal divider
                                        Rectangle()
                                            .fill(Color(red: 0.098, green: 0.098, blue: 0.098).opacity(0.6))
                                            .frame(height: 1)
                                            .padding(.horizontal, 6)
                                        
                                        // Kalshi Market content
                                        HStack {
                                            VStack(alignment: .leading, spacing: 4) {
                                                HStack {
                                                    Image(systemName: "chart.line.uptrend.xyaxis")
                                                        .font(.system(size: 11))
                                                        .fontWeight(.semibold)
                                                        .foregroundColor(.white)
                                                    
                                                    Text("Predictive Markets")
                                                        .font(.system(size: 13))
                                                        .fontWeight(.semibold)
                                                        .foregroundColor(.white)
                                                    
                                                    Spacer()
                                                    
                                                    Text("provided by")
                                                        .font(.caption)
                                                        .foregroundColor(.white)
                                                    
                                                    AsyncImage(url: URL(string: "https://kalshi.com/favicon-32x32.png")) { image in
                                                        image
                                                            .resizable()
                                                            .aspectRatio(contentMode: .fit)
                                                    } placeholder: {
                                                        // Use Kalshi's brand colors - simple K logo
                                                        ZStack {
                                                            RoundedRectangle(cornerRadius: 2)
                                                                .fill(Color.green.opacity(0.8))
                                                            Text("K")
                                                                .font(.system(size: 8, weight: .bold))
                                                                .foregroundColor(.white)
                                                        }
                                                    }
                                                    .frame(width: 16, height: 12)
                                                }
                                                
                                                // Full row market display
                                                VStack(spacing: 4) {
                                                    // Teams row with probabilities
                                                    HStack {
                                                        // Primary team (player's team)
                                                        HStack(spacing: 4) {
                                                            Text(marketData.teamAbbreviation)
                                                                .font(.caption)
                                                                .fontWeight(.semibold)
                                                                .foregroundColor(.white)
                                                            
                                                            Text("\(marketData.probability)%")
                                                                .font(.caption)
                                                                .fontWeight(.bold)
                                                                .foregroundColor(.white)
                                                            
                                                            // Direction indicator for primary team
                                                            if marketData.priceChange != 0 {
                                                                Image(systemName: marketData.isPositiveChange ? "triangle.fill" : "triangle.fill")
                                                                    .font(.caption2)
                                                                    .foregroundColor(marketData.isPositiveChange ? .green : .red)
                                                                    .rotationEffect(.degrees(marketData.isPositiveChange ? 0 : 180))
                                                            }
                                                        }
                                                        
                                                        Spacer()
                                                        
                                                        // VS indicator with volume
                                                        VStack(spacing: 1) {
                                                            Text("VS")
                                                                .font(.caption2)
                                                                .fontWeight(.medium)
                                                                .foregroundColor(.white.opacity(0.6))
                                                            
                                                            if let volume = marketData.volume, volume > 0 {
                                                                Text("Vol: \(formatVolume(volume))")
                                                                    .font(.caption2)
                                                                    .foregroundColor(.white.opacity(0.5))
                                                            }
                                                        }
                                                        
                                                        Spacer()
                                                        
                                                        // Opposing team
                                                        if let opposing = marketData.opposingTeam, let oppProb = marketData.opposingProbability {
                                                            HStack(spacing: 4) {
                                                                Text(opposing)
                                                                    .font(.caption)
                                                                    .fontWeight(.semibold)
                                                                    .foregroundColor(.white)
                                                                
                                                                Text("\(oppProb)%")
                                                                    .font(.caption)
                                                                    .fontWeight(.bold)
                                                                    .foregroundColor(.white)
                                                            }
                                                        }
                                                    }
                                                    
                                                                                        // Event title (if available)
                                    if let eventTitle = marketData.eventTitle {
                                        HStack {
                                            Spacer()
                                            Text(eventTitle)
                                                .font(.caption2)
                                                .foregroundColor(.white.opacity(0.7))
                                                .multilineTextAlignment(.center)
                                                .lineLimit(2)
                                            Spacer()
                                        }
                                    }
                                                }
                                            }
                                            Spacer()
                                        }
                                        .padding(.horizontal, 8)
                                        .padding(.bottom, 6)
                                        .padding(.top, 6)
                                    }
                                }
                                .background(getTeamGradient(for: player))
                                .cornerRadius(5)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 5)
                                        .stroke(Color(red: 0.098, green: 0.098, blue: 0.098).opacity(0.8), lineWidth: 1)
                                )
                                .id("\(index)-\(refreshTrigger)") // Force refresh when data changes
                                    }
                                }
                            }
                            .padding(.horizontal, 6)
                            .onChange(of: selectedPosition) { _ in
                                scrollToTop(with: proxy)
                            }
                            .onChange(of: selectedSplit) { _ in
                                scrollToTop(with: proxy)
                            }
                            .onChange(of: selectedMetric) { _ in
                                scrollToTop(with: proxy)
                            }
                            .onChange(of: selectedPeriod) { _ in
                                scrollToTop(with: proxy)
                            }
                        }
                    }
                }
                .padding(.vertical, 6)
                .background(.ultraThinMaterial.opacity(0.8))
                .background(Color(red: 0.098, green: 0.098, blue: 0.098))
                .cornerRadius(5)
                
                    }
                    .padding(.horizontal, 6)
                    .padding(.bottom, 74) // Account for floating nav (44px height + 10px bottom + 20px extra space)
                }
                .ignoresSafeArea(.container, edges: .bottom)
            } else if selectedLeague == "NFL" {
                ScrollView {
                    VStack(spacing: 12) {
                        // Header with NFL logo and title
                        HStack(spacing: 16) {
                            // NFL Logo
                            AsyncImage(url: URL(string: "https://upload.wikimedia.org/wikipedia/en/thumb/a/a2/National_Football_League_logo.svg/1200px-National_Football_League_logo.svg.png")) { image in
                                image
                                    .resizable()
                                    .aspectRatio(contentMode: .fit)
                            } placeholder: {
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color(red: 0.098, green: 0.098, blue: 0.098).opacity(0.8))
                                    .overlay(
                                        Image(systemName: "football")
                                            .foregroundColor(.white.opacity(0.5))
                                            .font(.title2)
                                    )
                            }
                            .frame(width: 40, height: 40)
                            
                            // Title
                            Text("NFL PLAYER RANKINGS")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                            
                            Spacer()
                        }
                        .padding(.horizontal, 6)
                        .padding(.top)
                        
                        // NFL Controls
                        nflControlsSection()
                        
                        // NFL Player rankings list with glassmorphism
                        VStack(alignment: .leading, spacing: 8) {
                            // Metrics dropdown - matching player card width
                            Menu {
                                ForEach(nflMetrics, id: \.self) { metric in
                                    Button(action: {
                                        selectedNFLMetric = metric
                                        fetchNFLPlayerRankings()
                                    }) {
                                        HStack {
                                            Text(metric.displayName)
                                            if selectedNFLMetric.name == metric.name {
                                                Spacer()
                                                Image(systemName: "checkmark")
                                                    .foregroundColor(.cyan)
                                            }
                                        }
                                    }
                                }
                            } label: {
                                HStack {
                                    Text(selectedNFLMetric.displayName)
                                        .font(.subheadline)
                                        .fontWeight(.medium)
                                        .foregroundColor(Color(red: 0.8, green: 0.8, blue: 0.8))
                                    Spacer()
                                    Image(systemName: "chevron.down")
                                        .foregroundColor(.white.opacity(0.5))
                                        .font(.caption)
                                }
                                .padding(.horizontal, 6)
                                .padding(.vertical, 6)
                                .background(.ultraThinMaterial.opacity(0.8))
                                .background(Color(red: 0.098, green: 0.098, blue: 0.098))
                                .cornerRadius(5)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 5)
                                        .stroke(Color(red: 0.098, green: 0.098, blue: 0.098).opacity(0.8), lineWidth: 1)
                                )
                            }
                            .padding(.horizontal, 6)
                            
                            ScrollView {
                                ScrollViewReader { proxy in
                                    LazyVStack(spacing: 10) {
                                        // Invisible anchor for scroll-to-top
                                        Color.clear
                                            .frame(height: 0)
                                            .id(scrollToTopID)
                                        
                                        if isLoadingPlayers {
                                            // Show skeleton loading cards
                                            ForEach(0..<10, id: \.self) { _ in
                                                SkeletonPlayerCard()
                                            }
                                        } else {
                                            ForEach(Array(players.enumerated()), id: \.element.id) { index, player in
                                                playerCard(player: player, index: index, isNFL: true)
                                            }
                                        }
                                    }
                                    .id(refreshTrigger)
                                    .onChange(of: selectedNFLPosition) { _ in
                                        scrollToTop(with: proxy)
                                    }
                                    .onChange(of: selectedNFLSplit) { _ in
                                        scrollToTop(with: proxy)
                                    }
                                    .onChange(of: selectedNFLMetric) { _ in
                                        scrollToTop(with: proxy)
                                    }
                                    .onChange(of: selectedNFLSeason) { _ in
                                        scrollToTop(with: proxy)
                                    }
                                }
                            }
                        }
                        .padding(.vertical, 6)
                        .background(.ultraThinMaterial.opacity(0.8))
                        .background(Color(red: 0.098, green: 0.098, blue: 0.098))
                        .cornerRadius(5)
                        
                    }
                    .padding(.horizontal, 6)
                    .padding(.bottom, 74) // Account for floating nav
                }
                .ignoresSafeArea(.container, edges: .bottom)
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            loadMetrics()
            loadSplits()
            loadNFLMetrics()
            loadNFLSplits()
            fetchAthleteMetadata()
            if selectedLeague == "MLB" {
                fetchPlayerRankings()
            } else if selectedLeague == "NFL" {
                fetchNFLPlayerRankings()
            }
        }
    }
    
    private func fetchPlayerRankings() {
        // Immediately clear players to avoid showing stale NFL data
        DispatchQueue.main.async {
            self.players.removeAll()
            self.isLoadingPlayers = true
            print("🔄 Clearing players for MLB data loading...")
        }
        
        // Build split key based on selected split and position (if needed)
        var splitKey = ""
        if selectedSplit.requiresPosition {
            guard let positionKey = positionMapping[selectedPosition] else {
                print("Invalid position: \(selectedPosition)")
                return
            }
            splitKey = positionKey
        } else {
            splitKey = selectedSplit.key
        }
        
        // Use exact same URL path as Postman: /insights/baseball/mlb/ranks
        let encodedSplitKey = splitKey.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? splitKey
        let url = URL(string: "https://datahub.fox.ai/insights/baseball/mlb/ranks?metric_category=\(selectedMetric.category)&metric_name=\(selectedMetric.name)&season=\(selectedPeriod)&season_type=reg&rank_order=high_to_low&split_key=\(encodedSplitKey)&scope_type=player&min_rank=1&max_rank=10")!
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        // Use exact same authentication as Postman: lowercase x-api-key header
        print("🔑 Using exact Postman format: x-api-key header...")
        request.setValue("YvlBLhqSHg2oTxheeTdXP4M80Mc1H2pQ3pgFnuhs", forHTTPHeaderField: "x-api-key")
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            // Debug: Print the full URL being called
            print("🔗 API URL: \(request.url?.absoluteString ?? "No URL")")
            
            // Debug: Check for network errors
            if let error = error {
                print("❌ Network Error: \(error.localizedDescription)")
                return
            }
            
            // Debug: Print HTTP response status
            if let httpResponse = response as? HTTPURLResponse {
                print("📡 HTTP Status: \(httpResponse.statusCode)")
                
                // Handle authentication errors
                if httpResponse.statusCode == 403 {
                    print("🔐 Authentication Error: API key may be invalid or expired")
                    return
                } else if httpResponse.statusCode == 401 {
                    print("🔐 Unauthorized: Check API key format")
                    return
                }
            }
            
            // Debug: Check if we got data
            guard let data = data else {
                print("❌ No data received")
                return
            }
            
            // Debug: Print raw response
            if let responseString = String(data: data, encoding: .utf8) {
                print("📥 Raw Response: \(responseString)")
            }
            
            do {
                let decoder = JSONDecoder()
                let apiResponse = try decoder.decode(APIResponse.self, from: data)
                print("✅ Successfully decoded \(apiResponse.output.ranks.count) ranked players")
                
                DispatchQueue.main.async {
                    // Clear all existing data when switching to MLB
                    self.players.removeAll()
                    self.expandedAIInsights.removeAll()
                    self.expandedAISummaries.removeAll()
                    
                    // Create basic players from rankings
                    self.players = self.enrichPlayersWithMetadata(apiResponse.output.ranks)
                    self.isLoadingPlayers = false
                    
                    print("⚾ MLB Players loaded: \(self.players.map { $0.name })")
                    
                    // Data will be lazily loaded when player cards become visible
                    
                    print("✅ Created \(self.players.count) players, fetching AI summaries and market data...")
                }
            } catch {
                print("❌ Decoding Error: \(error)")
                print("❌ Error Details: \(error.localizedDescription)")
            }
        }.resume()
    }
    
    private func fetchNFLPlayerRankings() {
        // Immediately clear players to avoid showing stale MLB data
        DispatchQueue.main.async {
            self.players.removeAll()
            self.isLoadingPlayers = true
            print("🔄 Clearing players for NFL data loading...")
        }
        
        // Use NFL position mapping
        guard nflPositionMapping[selectedNFLPosition] != nil else {
            print("Invalid NFL position: \(selectedNFLPosition)")
            return
        }
        
        // NFL API endpoint using production Fox Sports API (same as MLB)
        // Use high_to_low for most NFL metrics and add split_key for league:nfl
        let rankOrder = selectedNFLMetric.high_value_ind == "bad" ? "low_to_high" : "high_to_low"
        let url = URL(string: "https://datahub.fox.ai/insights/football/nfl/ranks?metric_category=\(selectedNFLMetric.category)&metric_name=\(selectedNFLMetric.name)&season=\(selectedNFLSeason)&season_type=REG&rank_order=\(rankOrder)&split_key=league:nfl&scope_type=player&min_rank=1&max_rank=10")!
        var request = URLRequest(url: url)
        request.setValue("YvlBLhqSHg2oTxheeTdXP4M80Mc1H2pQ3pgFnuhs", forHTTPHeaderField: "x-api-key")
        
        print("🔑 Using NFL API key...")
        print("🔗 NFL API URL: \(url)")
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("❌ Network Error: \(error.localizedDescription)")
                return
            }
            
            guard let httpResponse = response as? HTTPURLResponse else {
                print("❌ Invalid Response")
                return
            }
            
            print("📡 NFL HTTP Status: \(httpResponse.statusCode)")
            
            guard let data = data else {
                print("❌ No Data Received")
                return
            }
            
            // Show raw response for debugging
            if let responseString = String(data: data, encoding: .utf8) {
                print("📥 NFL Raw Response: \(String(responseString.prefix(500)))...")
            }
            
            do {
                let apiResponse = try JSONDecoder().decode(APIResponse.self, from: data)
                print("✅ Successfully decoded \(apiResponse.output.ranks.count) NFL ranked players")
                
                DispatchQueue.main.async {
                    // Clear all existing data when switching to NFL
                    self.players.removeAll()
                    self.expandedAISummaries.removeAll()
                    
                    // Convert API response to Player objects
                    self.players = self.enrichPlayersWithMetadata(apiResponse.output.ranks)
                    self.isLoadingPlayers = false
                    
                    print("🏈 NFL Players loaded: \(self.players.map { $0.name })")
                    
                    // Data will be lazily loaded when player cards become visible
                    
                    print("✅ Created \(self.players.count) NFL players, fetching AI summaries and market data...")
                }
            } catch {
                print("❌ NFL Decoding Error: \(error)")
                print("❌ NFL Error Details: \(error.localizedDescription)")
                
                // If NFL API fails, clear players to avoid showing stale MLB data
                DispatchQueue.main.async {
                    self.players.removeAll()
                    self.isLoadingPlayers = false
                    print("🚫 Cleared players due to NFL API failure")
                }
            }
        }.resume()
    }
    
    // Helper function for text truncation
    private func truncateText(_ text: String, maxLength: Int) -> (text: String, wasTruncated: Bool) {
        if text.count <= maxLength {
            return (text, false)
        } else {
            let truncated = String(text.prefix(maxLength)) + "..."
            return (truncated, true)
        }
    }
    
    // Helper function to create player card with lazy loading
    private func playerCard(player: Player, index: Int, isNFL: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            playerHeader(player: player, isNFL: isNFL)
            
            if player.isLoadingStatInsight || player.aiStatInsight == nil {
                // Show skeleton loading for stat insight
                VStack(spacing: 0) {
                    Rectangle()
                        .fill(Color(red: 0.098, green: 0.098, blue: 0.098).opacity(0.6))
                        .frame(height: 1)
                        .padding(.horizontal, 6)
                    
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Image(systemName: "chart.bar.fill")
                                    .font(.system(size: 11))
                                    .foregroundColor(.white.opacity(0.4))
                                Text("Stat Insight")
                                    .font(.system(size: 13))
                                    .fontWeight(.semibold)
                                    .foregroundColor(.white.opacity(0.4))
                                
                                Spacer()
                            }
                            
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color.white.opacity(0.15))
                                .frame(width: 180, height: 12)
                                .overlay(ShimmerView())
                        }
                        Spacer()
                    }
                    .padding(.horizontal, 8)
                    .padding(.bottom, 6)
                    .padding(.top, 6)
                }
            } else if let statInsight = player.aiStatInsight {
                aiStatInsightSection(insight: statInsight)
            }
            
            aiSummarySection(player: player)
            
            if let marketData = player.marketData {
                kalshiMarketSection(marketData: marketData)
            } else {
                // Show skeleton loading for market data
                VStack(spacing: 0) {
                    Rectangle()
                        .fill(Color(red: 0.098, green: 0.098, blue: 0.098).opacity(0.6))
                        .frame(height: 1)
                        .padding(.horizontal, 6)
                    
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Image(systemName: "chart.line.uptrend.xyaxis")
                                    .font(.system(size: 11))
                                    .foregroundColor(.white.opacity(0.4))
                                Text("Predictive Markets")
                                    .font(.system(size: 13))
                                    .fontWeight(.semibold)
                                    .foregroundColor(.white.opacity(0.4))
                                
                                Spacer()
                                
                                Text("provided by")
                                    .font(.caption)
                                    .foregroundColor(.white.opacity(0.3))
                                
                                AsyncImage(url: URL(string: "https://kalshi.com/favicon-32x32.png")) { image in
                                    image
                                        .resizable()
                                        .aspectRatio(contentMode: .fit)
                                } placeholder: {
                                    // Use Kalshi's brand colors - simple K logo
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 2)
                                            .fill(Color.green.opacity(0.4))
                                        Text("K")
                                            .font(.system(size: 8, weight: .bold))
                                            .foregroundColor(.white.opacity(0.4))
                                    }
                                }
                                .frame(width: 16, height: 12)
                            }
                            
                            VStack(alignment: .leading, spacing: 4) {
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(Color.white.opacity(0.15))
                                    .frame(width: 150, height: 12)
                                    .overlay(ShimmerView())
                                
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(Color.white.opacity(0.1))
                                    .frame(width: 120, height: 10)
                                    .overlay(ShimmerView())
                            }
                        }
                        Spacer()
                    }
                    .padding(.horizontal, 8)
                    .padding(.bottom, 6)
                    .padding(.top, 6)
                }
            }
        }
        .background(
            LinearGradient(
                gradient: Gradient(colors: [
                    TeamGradientHelper.getTeamGradient(for: player.teams.first?.teamAbbreviation ?? "").primary.opacity(0.7),
                    TeamGradientHelper.getTeamGradient(for: player.teams.first?.teamAbbreviation ?? "").secondary.opacity(0.5)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(12)
        .padding(.horizontal, 6)
        .onAppear {
            // Lazy loading: Only fetch data when card becomes visible
            lazyLoadPlayerData(for: player, index: index, isNFL: isNFL)
        }
    }
    
    private func playerHeader(player: Player, isNFL: Bool) -> some View {
        HStack(spacing: 12) {
            HStack(spacing: 8) {
                Text("#\(player.rank)")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
                
                PlayerFlipView(
                    player: player,
                    teamAbbreviation: player.teams.first?.teamAbbreviation ?? ""
                )
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(player.name)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .lineLimit(1)
                    
                    if let team = player.teams.first {
                        Text("\(team.market ?? "") \(team.name)")
                            .font(.caption)
                            .foregroundColor(Color(red: 0.8, green: 0.8, blue: 0.8))
                            .lineLimit(1)
                    }
                }
            }
            
            Spacer(minLength: 0)
            
            VStack(alignment: .trailing, spacing: 2) {
                Text("\(player.value, specifier: "%.1f")")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                
                Text(getMetricDisplayName(isNFL: isNFL))
                    .font(.caption2)
                    .foregroundColor(Color(red: 0.8, green: 0.8, blue: 0.8))
            }
            .padding(.trailing, 8) // Consistent trailing padding
        }
        .padding(.horizontal, 8)
        .padding(.top, 8)
        .padding(.bottom, player.aiSummary.isEmpty && !player.isLoadingSummary ? 8 : 6)
    }
    
    private func getMetricDisplayName(isNFL: Bool) -> String {
        if isNFL {
            return selectedNFLMetric.name.replacingOccurrences(of: "_", with: " ").capitalized
        } else {
            return selectedMetric.displayName
        }
    }
    
    private func aiStatInsightSection(insight: AIStatInsight) -> some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(Color(red: 0.098, green: 0.098, blue: 0.098).opacity(0.6))
                .frame(height: 1)
                .padding(.horizontal, 6)
            
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Image(systemName: "chart.bar.xaxis")
                            .font(.system(size: 11))
                            .foregroundColor(.white)
                        Text("AI Stat Insight")
                            .font(.system(size: 13))
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                        
                        Spacer(minLength: 0)
                        
                        HStack(spacing: 2) {
                            Image(systemName: "bolt.fill")
                                .font(.caption2)
                                .foregroundColor(.white)
                            Text("power index: \(Int(insight.relevancyScore))")
                                .font(.caption2)
                                .foregroundColor(.white.opacity(0.7))
                        }
                        .padding(.trailing, 8) // Consistent trailing padding
                    }
                    
                    Text(insight.sentence)
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.9))
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                
                Spacer()
            }
            .padding(.horizontal, 8)
            .padding(.bottom, 6)
            .padding(.top, 6)
        }
    }
    
    private func aiSummarySection(player: Player) -> some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(Color(red: 0.098, green: 0.098, blue: 0.098).opacity(0.6))
                .frame(height: 1)
                .padding(.horizontal, 6)
            
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Image(systemName: "sparkles")
                            .font(.system(size: 11))
                            .foregroundColor(.white)
                        Text("AI Breakdown")
                            .font(.system(size: 13))
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                        
                        Spacer(minLength: 0)
                        
                        Text("powered by")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.5))
                        
                        AsyncImage(url: URL(string: "https://cdn.jsdelivr.net/gh/lobehub/lobe-icons@latest/packages/static-png/dark/perplexity.png")) { image in
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                        } placeholder: {
                            // Use a simple geometric shape representing Perplexity's logo style
                            ZStack {
                                RoundedRectangle(cornerRadius: 2)
                                    .fill(Color.blue.opacity(0.8))
                                RoundedRectangle(cornerRadius: 1)
                                    .fill(Color.white)
                                    .frame(width: 6, height: 6)
                            }
                        }
                        .frame(width: 12, height: 12)
                        .padding(.trailing, 8) // Consistent trailing padding
                    }
                    
                    if player.isLoadingSummary || player.aiSummary.isEmpty {
                        // Show skeleton loading for AI summary
                        VStack(alignment: .leading, spacing: 4) {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color.white.opacity(0.15))
                                .frame(height: 12)
                                .overlay(ShimmerView())
                            
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color.white.opacity(0.15))
                                .frame(width: 200, height: 12)
                                .overlay(ShimmerView())
                            
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color.white.opacity(0.1))
                                .frame(width: 160, height: 12)
                                .overlay(ShimmerView())
                        }
                    } else {
                        let truncated = truncateText(player.aiSummary, maxLength: 150)
                        let isExpanded = expandedAISummaries.contains(player.id)
                        
                        Text(isExpanded ? player.aiSummary : truncated.text)
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.9))
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                        
                        if truncated.wasTruncated {
                            Button(action: {
                                if isExpanded {
                                    expandedAISummaries.remove(player.id)
                                } else {
                                    expandedAISummaries.insert(player.id)
                                }
                            }) {
                                Text(isExpanded ? "see less" : "see more")
                                    .font(.caption2)
                                    .foregroundColor(.white)
                                    .underline()
                            }
                            .padding(.top, 2)
                        }
                    }
                }
                Spacer()
            }
            .padding(.horizontal, 8)
            .padding(.bottom, 6)
            .padding(.top, 6)
        }
    }
    
    private func nflControlsSection() -> some View {
        VStack(spacing: 12) {
            // Season and Split selection row (mirroring MLB structure)
            HStack(spacing: 16) {
                nflSeasonPicker()
                nflSplitPicker()
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
            .background(.ultraThinMaterial.opacity(0.8))
            .background(Color(red: 0.098, green: 0.098, blue: 0.098))
            .cornerRadius(5)
            
            // Position selection (horizontal buttons like MLB)
            VStack(alignment: .leading, spacing: 4) {
                Text("Position")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(Color(red: 0.8, green: 0.8, blue: 0.8))
                    .padding(.leading, 10)
                
                HStack(spacing: 4) {
                    ForEach(nflPositions, id: \.self) { position in
                        Button(action: {
                            selectedNFLPosition = position
                            
                            // Clear previous data to prevent residue
                            players.removeAll()
                            expandedAISummaries.removeAll()
                            expandedAIInsights.removeAll()
                            isLoadingPlayers = true
                            
                            // Load metrics for new position, then fetch data
                            loadNFLMetrics {
                                // This completion handler runs after metrics are loaded
                                fetchNFLPlayerRankings()
                            }
                        }) {
                            Text(position)
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .frame(maxWidth: .infinity)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 6)
                                .background(selectedNFLPositionBackground(position))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 5)
                                        .stroke(
                                            selectedNFLPosition == position ?
                                            Color.pink.opacity(0.6) :
                                            Color(red: 0.098, green: 0.098, blue: 0.098).opacity(0.8),
                                            lineWidth: 1
                                        )
                                )
                                .cornerRadius(5)
                                .shadow(
                                    color: selectedNFLPosition == position ?
                                    Color.pink.opacity(0.3) :
                                    Color.clear,
                                    radius: selectedNFLPosition == position ? 4 : 0
                                )
                                .foregroundColor(selectedNFLPosition == position ? .white : Color(red: 0.8, green: 0.8, blue: 0.8))
                        }
                    }
                }
                .padding(.horizontal, 6)
            }
            .padding(.vertical, 6)
            .background(.ultraThinMaterial.opacity(0.8))
            .background(Color(red: 0.098, green: 0.098, blue: 0.098))
            .cornerRadius(5)
        }
    }
    
    private func nflSeasonPicker() -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Season")
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(Color(red: 0.8, green: 0.8, blue: 0.8))
            
            Menu {
                ForEach(nflSeasons, id: \.self) { season in
                    Button(action: {
                        selectedNFLSeason = season
                        fetchNFLPlayerRankings()
                    }) {
                        HStack {
                            Text(season)
                            if selectedNFLSeason == season {
                                Spacer()
                                Image(systemName: "checkmark")
                                    .foregroundColor(.cyan)
                            }
                        }
                    }
                }
            } label: {
                HStack {
                    Text(selectedNFLSeason)
                        .foregroundColor(.white)
                        .fontWeight(.semibold)
                    Spacer()
                    Image(systemName: "chevron.down")
                        .foregroundColor(.white.opacity(0.7))
                        .font(.caption)
                }
                .padding(.horizontal, 6)
                .padding(.vertical, 6)
                .background(.ultraThinMaterial.opacity(0.8))
                .background(Color(red: 0.098, green: 0.098, blue: 0.098))
                .cornerRadius(5)
                .overlay(
                    RoundedRectangle(cornerRadius: 5)
                        .stroke(Color.cyan.opacity(0.4), lineWidth: 1)
                )
            }
        }
        .frame(width: 100)
    }


    
    private func nflSplitPicker() -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Split")
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(Color(red: 0.8, green: 0.8, blue: 0.8))
            
            Menu {
                ForEach(nflSplits, id: \.self) { split in
                    Button(action: {
                        selectedNFLSplit = split
                        fetchNFLPlayerRankings()
                    }) {
                        HStack {
                            Text(split.label)
                            if selectedNFLSplit.key == split.key {
                                Spacer()
                                Image(systemName: "checkmark")
                                    .foregroundColor(.cyan)
                            }
                        }
                    }
                }
            } label: {
                HStack {
                    Text(selectedNFLSplit.label)
                        .foregroundColor(.white)
                        .fontWeight(.semibold)
                    Spacer()
                    Image(systemName: "chevron.down")
                        .foregroundColor(.white.opacity(0.7))
                        .font(.caption)
                }
                .padding(.horizontal, 6)
                .padding(.vertical, 6)
                .background(.ultraThinMaterial.opacity(0.8))
                .background(Color(red: 0.098, green: 0.098, blue: 0.098))
                .cornerRadius(5)
                .overlay(
                    RoundedRectangle(cornerRadius: 5)
                        .stroke(Color.purple.opacity(0.4), lineWidth: 1)
                )
            }
        }
        .frame(maxWidth: .infinity)
    }
    
    private func kalshiMarketSection(marketData: MarketData) -> some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(Color(red: 0.098, green: 0.098, blue: 0.098).opacity(0.6))
                .frame(height: 1)
                .padding(.horizontal, 6)
            
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Image(systemName: "chart.line.uptrend.xyaxis")
                            .font(.system(size: 11))
                            .foregroundColor(.white)
                        Text("Predictive Markets")
                            .font(.system(size: 13))
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                        
                        Spacer(minLength: 0)
                        
                        Text("provided by")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.5))
                        
                        AsyncImage(url: URL(string: "https://kalshi.com/favicon-32x32.png")) { image in
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                        } placeholder: {
                            // Use Kalshi's brand colors - simple K logo
                            ZStack {
                                RoundedRectangle(cornerRadius: 2)
                                    .fill(Color.green.opacity(0.8))
                                Text("K")
                                    .font(.system(size: 8, weight: .bold))
                                    .foregroundColor(.white)
                            }
                        }
                        .frame(width: 16, height: 12)
                        .padding(.trailing, 8) // Consistent trailing padding
                    }
                    
                    HStack {
                        HStack(spacing: 4) {
                            Text(marketData.teamAbbreviation)
                                .font(.caption)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                            
                            Text("\(marketData.probability)%")
                                .font(.caption)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                            
                            if marketData.priceChange != 0 {
                                Image(systemName: marketData.isPositiveChange ? "triangle.fill" : "triangle.fill")
                                    .font(.caption2)
                                    .foregroundColor(marketData.isPositiveChange ? .green : .red)
                                    .rotationEffect(.degrees(marketData.isPositiveChange ? 0 : 180))
                            }
                        }
                        
                        Spacer()
                        
                        VStack(spacing: 1) {
                            Text("VS")
                                .font(.caption2)
                                .fontWeight(.medium)
                                .foregroundColor(.white.opacity(0.6))
                            
                            Text("$\(marketData.volume ?? 0, specifier: "%.0f")")
                                .font(.caption2)
                                .foregroundColor(.white.opacity(0.5))
                        }
                        
                        Spacer()
                        
                        HStack(spacing: 4) {
                            if marketData.priceChange != 0 {
                                Image(systemName: marketData.isPositiveChange ? "triangle.fill" : "triangle.fill")
                                    .font(.caption2)
                                    .foregroundColor(marketData.isPositiveChange ? .green : .red)
                                    .rotationEffect(.degrees(marketData.isPositiveChange ? 0 : 180))
                            }
                            
                            Text("\(marketData.opposingProbability ?? 0)%")
                                .font(.caption)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                            
                            Text(marketData.opposingTeam ?? "TBD")
                                .font(.caption)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                        }
                    }
                    
                    // Market name display
                    if let eventTitle = marketData.eventTitle {
                        HStack {
                            Spacer()
                            Text(eventTitle)
                                .font(.caption2)
                                .foregroundColor(.white.opacity(0.7))
                                .multilineTextAlignment(.center)
                                .padding(.top, 2)
                            Spacer()
                        }
                    }
                }
                Spacer()
            }
            .padding(.horizontal, 8)
            .padding(.bottom, 6)
            .padding(.top, 6)
        }
    }
    
    private func fetchNFLStatInsight(for playerId: String, playerIndex: Int, selectedMetric: String) {
        // Set loading state
        DispatchQueue.main.async {
            if playerIndex < self.players.count {
                self.players[playerIndex].isLoadingStatInsight = true
                self.players[playerIndex].aiStatInsight = nil
            }
        }
        
        let url = URL(string: "https://datahub.fox.ai/insights/football/nfl/rpc/generate_insights")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("YvlBLhqSHg2oTxheeTdXP4M80Mc1H2pQ3pgFnuhs", forHTTPHeaderField: "x-api-key")
        
        // Map selected metric to API metric format for NFL
        let apiMetric = mapNFLMetricToAPI(selectedMetric)
        
        let requestBody: [String: Any] = [
            "career": false,
            "season": Int(selectedNFLSeason) ?? 2024,
            "season_type": "REG",
            "actor_type": "player",
            "actor_id": playerId,
            "number_of_insights": 50,
            "metrics": [apiMetric],
            "minimum_relevancy": 85,
            "minimum_rank": 10,
            "performance": "strong"
        ]
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        } catch {
            print("❌ Failed to serialize NFL stat insight request: \(error)")
            DispatchQueue.main.async {
                if playerIndex < self.players.count {
                    self.players[playerIndex].isLoadingStatInsight = false
                }
            }
            return
        }
        
        print("🏈 Fetching NFL stat insight for player \(playerIndex) with metric: \(selectedMetric)")
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("❌ NFL stat insight fetch error: \(error.localizedDescription)")
                DispatchQueue.main.async {
                    if playerIndex < self.players.count {
                        self.players[playerIndex].isLoadingStatInsight = false
                    }
                }
                return
            }
            
            guard let httpResponse = response as? HTTPURLResponse else {
                print("❌ Invalid NFL stat insight response")
                DispatchQueue.main.async {
                    if playerIndex < self.players.count {
                        self.players[playerIndex].isLoadingStatInsight = false
                    }
                }
                return
            }
            
            print("📡 NFL stat insight API Status: \(httpResponse.statusCode)")
            
            guard let data = data else {
                print("❌ No NFL stat insight data received")
                DispatchQueue.main.async {
                    if playerIndex < self.players.count {
                        self.players[playerIndex].isLoadingStatInsight = false
                    }
                }
                return
            }
            
            // Show raw response for debugging
            if let responseString = String(data: data, encoding: .utf8) {
                print("📄 Raw NFL stat insight response preview: \(String(responseString.prefix(500)))...")
            }
            
            do {
                let insightResponse = try JSONDecoder().decode(AIStatInsightResponse.self, from: data)
                
                // Find the highest relevancy score insight from the output
                let topInsight = insightResponse.output.insights.max(by: { $0.relevancyScore < $1.relevancyScore })
                
                DispatchQueue.main.async {
                    if playerIndex < self.players.count {
                        self.players[playerIndex].aiStatInsight = topInsight
                        self.players[playerIndex].isLoadingStatInsight = false
                        
                        if let insight = topInsight {
                            print("✅ NFL stat insight for player \(playerIndex): \(insight.sentence) (relevancy: \(insight.relevancyScore))")
                        } else {
                            print("⚠️ No NFL stat insights found for player \(playerIndex) - insights array was empty")
                        }
                    }
                }
                
            } catch {
                print("❌ NFL stat insight decode error: \(error)")
                if let responseString = String(data: data, encoding: .utf8) {
                    print("📄 Full NFL response for debugging: \(responseString)")
                }
                DispatchQueue.main.async {
                    if playerIndex < self.players.count {
                        self.players[playerIndex].isLoadingStatInsight = false
                    }
                }
            }
        }.resume()
    }
    
    // MARK: - Performance Optimized Batched Data Fetching
    private func fetchPlayerDataBatched(isNFL: Bool) {
        let batchSize = 3 // Process 3 players at a time
        let players = self.players
        
        for batchStart in stride(from: 0, to: players.count, by: batchSize) {
            let batchEnd = min(batchStart + batchSize, players.count)
            let batch = Array(players[batchStart..<batchEnd])
            
            // Add delay between batches to prevent API overwhelming
            let delay = Double(batchStart / batchSize) * 0.5
            
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                for (localIndex, player) in batch.enumerated() {
                    let playerIndex = batchStart + localIndex
                    
                    // Use RequestManager to throttle individual requests within batch
                    self.requestManager.performRequest({
                        // This would be converted to async/await in a real implementation
                        return "summary_request"
                    }) { result in
                        // Fetch AI summary
                        self.fetchPlayerSummary(for: player.name, playerIndex: playerIndex)
                    }
                    
                    // Small delay between requests in same batch
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1 * Double(localIndex)) {
                        // Fetch stat insight
                        if isNFL {
                            self.fetchNFLStatInsight(for: player.scopeId, playerIndex: playerIndex, selectedMetric: self.selectedNFLMetric.key)
                        } else {
                            self.fetchAIStatInsight(for: player.scopeId, playerIndex: playerIndex, selectedMetric: self.selectedMetric.displayName)
                        }
                        
                        // Fetch market data
                        if let team = player.teams.first {
                            let teamAbbreviation = team.teamAbbreviation
                            self.fetchMarketData(for: teamAbbreviation, playerIndex: playerIndex)
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Lazy Loading for Player Data
    private func lazyLoadPlayerData(for player: Player, index: Int, isNFL: Bool) {
        // Only load if data hasn't been loaded yet
        guard player.aiSummary.isEmpty && !player.isLoadingSummary else { return }
        
        // Set loading states
        player.updateData(isLoadingSummary: true, isLoadingStatInsight: true)
        
        // Fetch AI summary immediately
        fetchPlayerSummary(for: player.name, playerIndex: index)
        
        // Small delay before next request
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            // Fetch stat insight
            if isNFL {
                self.fetchNFLStatInsight(for: player.scopeId, playerIndex: index, selectedMetric: self.selectedNFLMetric.key)
            } else {
                self.fetchAIStatInsight(for: player.scopeId, playerIndex: index, selectedMetric: self.selectedMetric.displayName)
            }
            
            // Fetch market data
            if let team = player.teams.first {
                let teamAbbreviation = team.teamAbbreviation
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                    self.fetchMarketData(for: teamAbbreviation, playerIndex: index)
                }
            }
        }
    }
}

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

struct PlayerBio: Codable {
    let full_name: String?
    let primary_position: String?
    let jersey: Int?
    let teams: [Team]?
    
    var fullName: String? {
        return full_name
    }
}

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

// MARK: - Ranked Player View Model
struct RankedPlayerViewModel {
    let rank: Int
    let name: String
    let value: Double
    let headshotURL: URL?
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
    // Remove custom_strike since it's causing decode errors
}

struct KalshiEvent: Codable {
    let series_ticker: String
    let event_title: String
    let total_volume: Int
    let markets: [KalshiMarket]
}

struct KalshiResponse: Codable {
    let current_page: [KalshiEvent]
}

// MARK: - Metrics Data Models
struct Metric: Identifiable, Codable, Hashable {
    let id = UUID()
    let category: String
    let name: String
    let key: String
    let weight: Double
    let high_value_ind: String
    let nlg_template: String?
    let subjects: [String]
    let numeric_format: String
    
    enum CodingKeys: String, CodingKey {
        case category, name, key, weight, high_value_ind, nlg_template, subjects, numeric_format
    }
    
    // Display name for the metric
    var displayName: String {
        if let template = nlg_template, !template.isEmpty {
            return properlyCapitalized(template) + " Leaders"
        } else {
            return properlyCapitalized(name.replacingOccurrences(of: "_", with: " ")) + " Leaders"
        }
    }
    
    // Helper function to properly capitalize while preserving acronyms
    private func properlyCapitalized(_ text: String) -> String {
        let acronyms = ["RBIs", "RBI", "ERA", "OBP", "SLG", "AVG", "HR", "SO", "BB", "AB", "SB", "MLB", "OPS"]
        
        // Check for exact acronym matches first
        for acronym in acronyms {
            if text.lowercased() == acronym.lowercased() {
                return acronym
            }
        }
        
        // For multi-word phrases, capitalize each word but preserve acronyms
        let words = text.split(separator: " ")
        let capitalizedWords = words.map { word in
            let wordString = String(word)
            for acronym in acronyms {
                if wordString.lowercased() == acronym.lowercased() {
                    return acronym
                }
            }
            return wordString.capitalized
        }
        
        return capitalizedWords.joined(separator: " ")
    }
    
    // Short unit for display (e.g., "HR", "AVG", "RBI")
    var displayUnit: String {
        switch name {
        case "home_runs": return "HR"
        case "runs_batted_in": return "RBI"
        case "batting_average": return "AVG"
        case "on_base_percentage": return "OBP"
        case "slugging_percentage": return "SLG"
        case "hits": return "H"
        case "runs": return "R"
        case "stolen_bases": return "SB"
        case "at_bats": return "AB"
        case "doubles": return "2B"
        case "triples": return "3B"
        case "walks": return "BB"
        case "strikeouts": return "SO"
        default: return name.prefix(3).uppercased()
        }
    }
    
    // Hashable implementation - hash based on content, not UUID
    func hash(into hasher: inout Hasher) {
        hasher.combine(category)
        hasher.combine(name)
        hasher.combine(key)
    }
    
    // Equatable implementation - compare based on content, not UUID
    static func == (lhs: Metric, rhs: Metric) -> Bool {
        return lhs.category == rhs.category && lhs.name == rhs.name && lhs.key == rhs.key
    }
}

struct MetricsResponse: Codable {
    let metrics: [Metric]
}

// MARK: - Split Data Models
struct Split: Identifiable, Codable, Hashable {
    let id = UUID()
    let key: String
    let dynamic: Bool
    let type: String
    let value: String
    let label: String
    let weight: Double
    let requiresPosition: Bool // Whether this split needs position selection (computed)
    
    enum CodingKeys: String, CodingKey {
        case key, dynamic, type, value, label, weight
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        key = try container.decode(String.self, forKey: .key)
        dynamic = try container.decode(Bool.self, forKey: .dynamic)
        type = try container.decode(String.self, forKey: .type)
        value = try container.decode(String.self, forKey: .value)
        label = try container.decode(String.self, forKey: .label)
        weight = try container.decode(Double.self, forKey: .weight)
        
        // Position-based splits require position selection
        requiresPosition = type == "position"
    }
    
    // Manual initializer for custom splits
    init(key: String, dynamic: Bool = false, type: String, value: String, label: String, weight: Double, requiresPosition: Bool = false) {
        self.key = key
        self.dynamic = dynamic
        self.type = type
        self.value = value
        self.label = label
        self.weight = weight
        self.requiresPosition = requiresPosition
    }
    
    // Hashable implementation - hash based on content, not UUID
    func hash(into hasher: inout Hasher) {
        hasher.combine(key)
        hasher.combine(type)
        hasher.combine(value)
    }
    
    // Equatable implementation - compare based on content, not UUID
    static func == (lhs: Split, rhs: Split) -> Bool {
        return lhs.key == rhs.key && lhs.type == rhs.type && lhs.value == rhs.value
    }
}

struct SplitResponse: Codable {
    let splits: [Split]
}

// MARK: - Perplexity API Response Models
struct PerplexityResponse: Codable {
    let choices: [PerplexityChoice]
}

struct PerplexityChoice: Codable {
    let message: PerplexityMessage
}

struct PerplexityMessage: Codable {
    let content: String
}

#Preview {
    ContentView()
}