import Foundation

// MARK: - Perplexity Service
class PerplexityService {
    static let shared = PerplexityService()
    private let apiService = APIService.shared
    
    private init() {}
    
    // MARK: - Fetch Player Summary
    func fetchPlayerSummary(
        for playerName: String,
        isNFL: Bool = false,
        completion: @escaping (Result<String, APIError>) -> Void
    ) {
        guard let url = URL(string: "\(APIService.BaseURLs.perplexity)/chat/completions") else {
            completion(.failure(.invalidURL))
            return
        }
        
        // Dynamic system message based on league
        let systemMessage = isNFL ? 
            "You are a knowledgeable NFL analyst. Provide concise, factual summaries about NFL players including their current team, playing style, recent performance, and notable achievements. Keep responses informative and neutral." :
            "You are a knowledgeable baseball expert. Provide concise, factual summaries about MLB players including their current team, playing style, recent performance, and notable achievements. Keep responses informative and neutral."
        
        let userPrompt = "Provide a brief summary of \(playerName)"
        
        let requestBody = PerplexityRequest(
            model: "llama-3.1-sonar-small-128k-online",
            messages: [
                PerplexityMessage(role: "system", content: systemMessage),
                PerplexityMessage(role: "user", content: userPrompt)
            ]
        )
        
        do {
            let body = try JSONEncoder().encode(requestBody)
            
            print("🤖 Fetching AI summary for \(isNFL ? "NFL" : "MLB") player: \(playerName)")
            
            apiService.performRequest(
                url: url,
                method: .POST,
                headers: [
                    "Content-Type": "application/json",
                    "Authorization": "Bearer \(APIService.Headers.perplexityAPIKey)"
                ],
                body: body,
                responseType: PerplexityResponse.self
            ) { result in
                switch result {
                case .success(let response):
                    if let firstChoice = response.choices.first {
                        completion(.success(firstChoice.message.content))
                    } else {
                        completion(.failure(.noData))
                    }
                case .failure(let error):
                    completion(.failure(error))
                }
            }
        } catch {
            completion(.failure(.decodingError(error)))
        }
    }
    
    // MARK: - Async/Await Version
    func fetchPlayerSummary(
        for playerName: String,
        isNFL: Bool = false
    ) async throws -> String {
        return try await withCheckedThrowingContinuation { continuation in
            fetchPlayerSummary(for: playerName, isNFL: isNFL) { result in
                continuation.resume(with: result)
            }
        }
    }
}