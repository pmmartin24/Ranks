import SwiftUI

// MARK: - New Modular Content View
struct NewContentView: View {
    @StateObject private var viewModel = ContentViewModel()
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Background
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color.black,
                        Color(red: 0.1, green: 0.1, blue: 0.15)
                    ]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Main Content
                    if viewModel.selectedLeague == "MLB" {
                        MLBView(viewModel: viewModel)
                    } else {
                        NFLView(viewModel: viewModel)
                    }
                    
                    Spacer()
                }
                
                // Floating Navigation Bar
                VStack {
                    Spacer()
                    NavigationBar(selectedLeague: $viewModel.selectedLeague) { league in
                        viewModel.switchToLeague(league)
                    }
                }
            }
        }
        .onAppear {
            // Load initial data
            viewModel.switchToLeague("MLB")
        }
    }
}

// MARK: - Preview
struct NewContentView_Previews: PreviewProvider {
    static var previews: some View {
        NewContentView()
    }
}