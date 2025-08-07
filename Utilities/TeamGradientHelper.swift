import SwiftUI

// MARK: - Team Gradient Helper
struct TeamGradientHelper {
    
    struct TeamColors {
        let primary: Color
        let secondary: Color
    }
    
    // MARK: - Get Team Gradient
    static func getTeamGradient(for abbreviation: String) -> TeamColors {
        switch abbreviation.uppercased() {
        // MLB Teams
        case "ARI":
            return TeamColors(primary: Color(red: 0.647, green: 0.165, blue: 0.165), secondary: Color(red: 1.0, green: 0.843, blue: 0.0))
        case "ATL":
            return TeamColors(primary: Color(red: 0.808, green: 0.027, blue: 0.333), secondary: Color(red: 0.0, green: 0.318, blue: 0.729))
        case "BAL":
            return TeamColors(primary: Color(red: 1.0, green: 0.341, blue: 0.133), secondary: Color(red: 0.0, green: 0.0, blue: 0.0))
        case "BOS":
            return TeamColors(primary: Color(red: 0.741, green: 0.027, blue: 0.227), secondary: Color(red: 0.0, green: 0.318, blue: 0.729))
        case "CHC":
            return TeamColors(primary: Color(red: 0.0, green: 0.318, blue: 0.729), secondary: Color(red: 0.8, green: 0.0, blue: 0.0))
        case "CWS":
            return TeamColors(primary: Color(red: 0.0, green: 0.0, blue: 0.0), secondary: Color(red: 0.753, green: 0.753, blue: 0.753))
        case "CIN":
            return TeamColors(primary: Color(red: 0.8, green: 0.0, blue: 0.0), secondary: Color(red: 0.0, green: 0.0, blue: 0.0))
        case "CLE":
            return TeamColors(primary: Color(red: 0.8, green: 0.0, blue: 0.0), secondary: Color(red: 0.0, green: 0.318, blue: 0.729))
        case "COL":
            return TeamColors(primary: Color(red: 0.196, green: 0.0, blue: 0.329), secondary: Color(red: 0.753, green: 0.753, blue: 0.753))
        case "DET":
            return TeamColors(primary: Color(red: 0.0, green: 0.318, blue: 0.729), secondary: Color(red: 1.0, green: 0.341, blue: 0.133))
        case "HOU":
            return TeamColors(primary: Color(red: 1.0, green: 0.341, blue: 0.133), secondary: Color(red: 0.0, green: 0.318, blue: 0.729))
        case "KC":
            return TeamColors(primary: Color(red: 0.0, green: 0.318, blue: 0.729), secondary: Color(red: 1.0, green: 0.843, blue: 0.0))
        case "LAA":
            return TeamColors(primary: Color(red: 0.8, green: 0.0, blue: 0.0), secondary: Color(red: 0.753, green: 0.753, blue: 0.753))
        case "LAD":
            return TeamColors(primary: Color(red: 0.0, green: 0.318, blue: 0.729), secondary: Color(red: 1.0, green: 1.0, blue: 1.0))
        case "MIA":
            return TeamColors(primary: Color(red: 0.0, green: 0.6, blue: 0.898), secondary: Color(red: 1.0, green: 0.341, blue: 0.133))
        case "MIL":
            return TeamColors(primary: Color(red: 0.0, green: 0.318, blue: 0.729), secondary: Color(red: 1.0, green: 0.843, blue: 0.0))
        case "MIN":
            return TeamColors(primary: Color(red: 0.0, green: 0.318, blue: 0.729), secondary: Color(red: 0.8, green: 0.0, blue: 0.0))
        case "NYM":
            return TeamColors(primary: Color(red: 0.0, green: 0.318, blue: 0.729), secondary: Color(red: 1.0, green: 0.341, blue: 0.133))
        case "NYY":
            return TeamColors(primary: Color(red: 0.0, green: 0.318, blue: 0.729), secondary: Color(red: 0.753, green: 0.753, blue: 0.753))
        case "OAK":
            return TeamColors(primary: Color(red: 0.0, green: 0.4, blue: 0.0), secondary: Color(red: 1.0, green: 0.843, blue: 0.0))
        case "PHI":
            return TeamColors(primary: Color(red: 0.8, green: 0.0, blue: 0.0), secondary: Color(red: 0.0, green: 0.318, blue: 0.729))
        case "PIT":
            return TeamColors(primary: Color(red: 0.0, green: 0.0, blue: 0.0), secondary: Color(red: 1.0, green: 0.843, blue: 0.0))
        case "SD":
            return TeamColors(primary: Color(red: 0.4, green: 0.2, blue: 0.0), secondary: Color(red: 1.0, green: 0.843, blue: 0.0))
        case "SF":
            return TeamColors(primary: Color(red: 1.0, green: 0.341, blue: 0.133), secondary: Color(red: 0.0, green: 0.0, blue: 0.0))
        case "SEA":
            return TeamColors(primary: Color(red: 0.0, green: 0.4, blue: 0.4), secondary: Color(red: 0.753, green: 0.753, blue: 0.753))
        case "STL":
            return TeamColors(primary: Color(red: 0.8, green: 0.0, blue: 0.0), secondary: Color(red: 1.0, green: 0.843, blue: 0.0))
        case "TB":
            return TeamColors(primary: Color(red: 0.0, green: 0.318, blue: 0.729), secondary: Color(red: 1.0, green: 0.843, blue: 0.0))
        case "TEX":
            return TeamColors(primary: Color(red: 0.8, green: 0.0, blue: 0.0), secondary: Color(red: 0.0, green: 0.318, blue: 0.729))
        case "TOR":
            return TeamColors(primary: Color(red: 0.0, green: 0.318, blue: 0.729), secondary: Color(red: 0.753, green: 0.753, blue: 0.753))
        case "WSH":
            return TeamColors(primary: Color(red: 0.8, green: 0.0, blue: 0.0), secondary: Color(red: 0.0, green: 0.318, blue: 0.729))
            
        // NFL Teams
        case "BUF":
            return TeamColors(primary: Color(red: 0.0, green: 0.318, blue: 0.729), secondary: Color(red: 0.8, green: 0.0, blue: 0.0))
        case "CAR":
            return TeamColors(primary: Color(red: 0.0, green: 0.6, blue: 0.898), secondary: Color(red: 0.0, green: 0.0, blue: 0.0))
        case "CHI":
            return TeamColors(primary: Color(red: 0.0, green: 0.318, blue: 0.729), secondary: Color(red: 1.0, green: 0.341, blue: 0.133))
        case "DAL":
            return TeamColors(primary: Color(red: 0.0, green: 0.318, blue: 0.729), secondary: Color(red: 0.753, green: 0.753, blue: 0.753))
        case "DEN":
            return TeamColors(primary: Color(red: 1.0, green: 0.341, blue: 0.133), secondary: Color(red: 0.0, green: 0.318, blue: 0.729))
        case "GB":
            return TeamColors(primary: Color(red: 0.0, green: 0.4, blue: 0.0), secondary: Color(red: 1.0, green: 0.843, blue: 0.0))
        case "IND":
            return TeamColors(primary: Color(red: 0.0, green: 0.318, blue: 0.729), secondary: Color(red: 1.0, green: 1.0, blue: 1.0))
        case "JAX":
            return TeamColors(primary: Color(red: 0.0, green: 0.4, blue: 0.4), secondary: Color(red: 1.0, green: 0.843, blue: 0.0))
        case "LV":
            return TeamColors(primary: Color(red: 0.0, green: 0.0, blue: 0.0), secondary: Color(red: 0.753, green: 0.753, blue: 0.753))
        case "LAC":
            return TeamColors(primary: Color(red: 0.0, green: 0.6, blue: 0.898), secondary: Color(red: 1.0, green: 0.843, blue: 0.0))
        case "LAR", "LA":
            return TeamColors(primary: Color(red: 0.0, green: 0.318, blue: 0.729), secondary: Color(red: 1.0, green: 0.843, blue: 0.0))
        case "NE":
            return TeamColors(primary: Color(red: 0.0, green: 0.318, blue: 0.729), secondary: Color(red: 0.8, green: 0.0, blue: 0.0))
        case "NO":
            return TeamColors(primary: Color(red: 0.0, green: 0.0, blue: 0.0), secondary: Color(red: 1.0, green: 0.843, blue: 0.0))
        case "NYG":
            return TeamColors(primary: Color(red: 0.0, green: 0.318, blue: 0.729), secondary: Color(red: 0.8, green: 0.0, blue: 0.0))
        case "NYJ":
            return TeamColors(primary: Color(red: 0.0, green: 0.4, blue: 0.0), secondary: Color(red: 1.0, green: 1.0, blue: 1.0))
        case "TEN":
            return TeamColors(primary: Color(red: 0.0, green: 0.318, blue: 0.729), secondary: Color(red: 0.8, green: 0.0, blue: 0.0))
        case "WAS":
            return TeamColors(primary: Color(red: 0.8, green: 0.0, blue: 0.0), secondary: Color(red: 1.0, green: 0.843, blue: 0.0))
            
        default:
            // Default gradient for unknown teams
            return TeamColors(primary: Color.blue, secondary: Color.gray)
        }
    }
    
    // MARK: - Get Team Logo System Name
    static func getTeamLogoSystemName(for abbreviation: String) -> String {
        // Map team abbreviations to appropriate SF Symbols
        switch abbreviation.uppercased() {
        case "ARI": return "diamond.fill"
        case "ATL": return "a.circle.fill"
        case "BAL": return "bird.fill"
        case "BOS": return "b.circle.fill"
        case "CHC": return "c.circle.fill"
        case "CWS": return "s.circle.fill"
        case "CIN": return "c.circle.fill"
        case "CLE": return "c.circle.fill"
        case "COL": return "mountain.2.fill"
        case "DET": return "d.circle.fill"
        case "HOU": return "h.circle.fill"
        case "KC": return "crown.fill"
        case "LAA": return "a.circle.fill"
        case "LAD": return "d.circle.fill"
        case "MIA": return "m.circle.fill"
        case "MIL": return "m.circle.fill"
        case "MIN": return "m.circle.fill"
        case "NYM": return "m.circle.fill"
        case "NYY": return "y.circle.fill"
        case "OAK": return "o.circle.fill"
        case "PHI": return "p.circle.fill"
        case "PIT": return "p.circle.fill"
        case "SD": return "s.circle.fill"
        case "SF": return "s.circle.fill"
        case "SEA": return "s.circle.fill"
        case "STL": return "s.circle.fill"
        case "TB": return "t.circle.fill"
        case "TEX": return "t.circle.fill"
        case "TOR": return "t.circle.fill"
        case "WSH": return "w.circle.fill"
            
        // NFL Teams
        case "BUF": return "b.circle.fill"
        case "CAR": return "c.circle.fill"
        case "CHI": return "c.circle.fill"
        case "DAL": return "star.fill"
        case "DEN": return "d.circle.fill"
        case "GB": return "g.circle.fill"
        case "IND": return "i.circle.fill"
        case "JAX": return "j.circle.fill"
        case "LV": return "l.circle.fill"
        case "LAC": return "bolt.fill"
        case "LAR", "LA": return "r.circle.fill"
        case "NE": return "n.circle.fill"
        case "NO": return "fleur.de.lis.fill"
        case "NYG": return "g.circle.fill"
        case "NYJ": return "j.circle.fill"
        case "TEN": return "t.circle.fill"
        case "WAS": return "w.circle.fill"
            
        default:
            return "sportscourt.fill"
        }
    }
}