import SwiftUI

// MARK: - Navigation Bar Component
struct NavigationBar: View {
    @Binding var selectedLeague: String
    let onLeagueChange: (String) -> Void
    
    var body: some View {
        HStack(spacing: 0) {
            // MLB Button
            Button(action: {
                if selectedLeague != "MLB" {
                    selectedLeague = "MLB"
                    onLeagueChange("MLB")
                }
            }) {
                HStack(spacing: 8) {
                    AsyncImage(url: URL(string: "https://logos-world.net/wp-content/uploads/2020/06/Major-League-Baseball-MLB-Logo.png")) { image in
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                    } placeholder: {
                        Image(systemName: "baseball.fill")
                            .font(.system(size: 16, weight: .medium))
                    }
                    .frame(width: 20, height: 20)
                    
                    Text("MLB")
                        .font(.system(size: 14, weight: .semibold))
                }
                .foregroundColor(selectedLeague == "MLB" ? .white : .white.opacity(0.6))
                .padding(.vertical, 12)
                .padding(.horizontal, 20)
                .background(
                    selectedLeague == "MLB" ? 
                    Color.white.opacity(0.2) : Color.clear
                )
                .cornerRadius(AppConstants.UI.navigationCornerRadius)
            }
            .buttonStyle(PlainButtonStyle())
            
            Spacer()
            
            // NFL Button
            Button(action: {
                if selectedLeague != "NFL" {
                    selectedLeague = "NFL"
                    onLeagueChange("NFL")
                }
            }) {
                HStack(spacing: 8) {
                    AsyncImage(url: URL(string: "https://upload.wikimedia.org/wikipedia/en/thumb/a/a2/National_Football_League_logo.svg/1200px-National_Football_League_logo.svg.png")) { image in
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                    } placeholder: {
                        Image(systemName: "football.fill")
                            .font(.system(size: 16, weight: .medium))
                    }
                    .frame(width: 20, height: 20)
                    
                    Text("NFL")
                        .font(.system(size: 14, weight: .semibold))
                }
                .foregroundColor(selectedLeague == "NFL" ? .white : .white.opacity(0.6))
                .padding(.vertical, 12)
                .padding(.horizontal, 20)
                .background(
                    selectedLeague == "NFL" ? 
                    Color.white.opacity(0.2) : Color.clear
                )
                .cornerRadius(AppConstants.UI.navigationCornerRadius)
            }
            .buttonStyle(PlainButtonStyle())
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 8)
        .background(.ultraThinMaterial)
        .background(Color.white.opacity(0.20))
        .cornerRadius(AppConstants.UI.navigationCornerRadius)
        .padding(.horizontal, 20)
        .padding(.bottom, 34) // Account for safe area
    }
}