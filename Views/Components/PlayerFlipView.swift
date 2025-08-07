import SwiftUI

// MARK: - Player Flip View Component
struct PlayerFlipView: View {
    let player: Player
    let teamAbbreviation: String
    let isNFL: Bool
    
    @State private var hasFlipped = false
    @State private var teamLogoURL: String?
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Headshot (front)
                CachedAsyncImage(url: player.headshotURL) { image in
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
                    if let logoURLString = teamLogoURL, let url = URL(string: logoURLString) {
                        CachedAsyncImage(url: url) { image in
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                        } placeholder: {
                            // Fallback to SF Symbol while loading
                            Image(systemName: TeamGradientHelper.getTeamLogoSystemName(for: teamAbbreviation))
                                .font(.system(size: 15, weight: .bold))
                                .foregroundStyle(TeamGradientHelper.getTeamGradient(for: teamAbbreviation).primary)
                        }
                        .frame(width: 30, height: 30)
                        .background(Circle().fill(Color.white))
                        .clipShape(Circle())
                    } else {
                        // Fallback SF Symbol
                        Image(systemName: TeamGradientHelper.getTeamLogoSystemName(for: teamAbbreviation))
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
                // Fetch appropriate team logo based on league
                if teamAbbreviation.count > 0 {
                    if isNFL {
                        fetchNFLTeamLogo()
                    } else {
                        fetchMLBTeamLogo()
                    }
                }
                startContinuousAnimation()
            }
        }
        .frame(width: 30, height: 30)
        .drawingGroup() // Performance optimization for 3D rendering
    }
    
    // MARK: - Animation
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
    
    // MARK: - MLB Team Logo Fetching
    private func fetchMLBTeamLogo() {
        // Use the team mapping to get the team ID
        TeamMappingHelper.getTeamId(for: teamAbbreviation) { teamId in
            guard let teamId = teamId else {
                print("❌ No team ID found for abbreviation: \(teamAbbreviation)")
                return
            }
            
            let logoURL = "https://www.mlbstatic.com/team-logos/\(teamId).svg"
            
            DispatchQueue.main.async {
                self.teamLogoURL = logoURL
            }
        }
    }
    
    // MARK: - NFL Team Logo Fetching
    private func fetchNFLTeamLogo() {
        NFLService.shared.fetchTeamLogo(for: teamAbbreviation) { result in
            switch result {
            case .success(let teamProfile):
                DispatchQueue.main.async {
                    // Use the light logo for better visibility
                    self.teamLogoURL = teamProfile.logos.light
                }
            case .failure(let error):
                print("❌ Failed to fetch NFL team logo for \(teamAbbreviation): \(error)")
                // Keep teamLogoURL as nil to use SF Symbol fallback
            }
        }
    }
}

// MARK: - Team Mapping Helper
struct TeamMappingHelper {
    private static var teamIdMapping: [String: String] = [:]
    private static var isTeamMappingLoaded = false
    
    static func getTeamId(for abbreviation: String, completion: @escaping (String?) -> Void) {
        if isTeamMappingLoaded {
            completion(teamIdMapping[abbreviation])
        } else {
            loadTeamMapping {
                completion(teamIdMapping[abbreviation])
            }
        }
    }
    
    private static func loadTeamMapping(completion: @escaping () -> Void) {
        // MLB team ID mapping
        teamIdMapping = [
            "ARI": "109", "ATL": "144", "BAL": "110", "BOS": "111",
            "CHC": "112", "CWS": "145", "CIN": "113", "CLE": "114",
            "COL": "115", "DET": "116", "HOU": "117", "KC": "118",
            "LAA": "108", "LAD": "119", "MIA": "146", "MIL": "158",
            "MIN": "142", "NYM": "121", "NYY": "147", "OAK": "133",
            "PHI": "143", "PIT": "134", "SD": "135", "SF": "137",
            "SEA": "136", "STL": "138", "TB": "139", "TEX": "140",
            "TOR": "141", "WSH": "120"
        ]
        
        isTeamMappingLoaded = true
        completion()
    }
}