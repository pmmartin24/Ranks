import Foundation

// MARK: - Base API Service
class APIService {
    static let shared = APIService()
    
    // MARK: - Configuration
    private let session = URLSession.shared
    private let requestManager = RequestManager.shared
    
    // MARK: - Headers
    struct Headers {
        static let foxSportsAPIKey = "YvlBLhqSHg2oTxheeTdXP4M80Mc1H2pQ3pgFnuhs"
        static let perplexityAPIKey = "pplx-33d1b6a0e6f5c1b4e2c2d6b7d3f8e9a0b1c2d3e4f5"
    }
    
    // MARK: - Base URLs
    struct BaseURLs {
        static let foxSports = "https://datahub.fox.ai"
        static let perplexity = "https://api.perplexity.ai"
        static let kalshi = "https://trading-api.kalshi.com/trade-api/v2"
    }
    
    private init() {}
    
    // MARK: - Generic Request Method
    func performRequest<T: Codable>(
        url: URL,
        method: HTTPMethod = .GET,
        headers: [String: String] = [:],
        body: Data? = nil,
        responseType: T.Type,
        completion: @escaping (Result<T, APIError>) -> Void
    ) {
        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        request.timeoutInterval = 30
        
        // Set headers
        for (key, value) in headers {
            request.setValue(value, forHTTPHeaderField: key)
        }
        
        // Set body if provided
        if let body = body {
            request.httpBody = body
        }
        
        print("🌐 API Request: \(method.rawValue) \(url.absoluteString)")
        
        session.dataTask(with: request) { data, response, error in
            // Handle network errors
            if let error = error {
                print("❌ Network Error: \(error.localizedDescription)")
                DispatchQueue.main.async {
                    completion(.failure(.networkError(error)))
                }
                return
            }
            
            // Check HTTP response
            guard let httpResponse = response as? HTTPURLResponse else {
                print("❌ Invalid Response")
                DispatchQueue.main.async {
                    completion(.failure(.invalidResponse))
                }
                return
            }
            
            print("📡 HTTP Status: \(httpResponse.statusCode)")
            
            // Handle HTTP errors
            guard 200...299 ~= httpResponse.statusCode else {
                print("❌ HTTP Error: \(httpResponse.statusCode)")
                DispatchQueue.main.async {
                    completion(.failure(.httpError(httpResponse.statusCode)))
                }
                return
            }
            
            // Check for data
            guard let data = data else {
                print("❌ No data received")
                DispatchQueue.main.async {
                    completion(.failure(.noData))
                }
                return
            }
            
            // Debug: Print raw response (first 500 chars)
            if let responseString = String(data: data, encoding: .utf8) {
                print("📥 Raw Response: \(String(responseString.prefix(500)))...")
            }
            
            // Decode response
            do {
                let decoder = JSONDecoder()
                let result = try decoder.decode(responseType, from: data)
                print("✅ Successfully decoded \(responseType)")
                DispatchQueue.main.async {
                    completion(.success(result))
                }
            } catch {
                print("❌ Decoding Error: \(error)")
                DispatchQueue.main.async {
                    completion(.failure(.decodingError(error)))
                }
            }
        }.resume()
    }
    
    // MARK: - Async/Await Version
    func performRequest<T: Codable>(
        url: URL,
        method: HTTPMethod = .GET,
        headers: [String: String] = [:],
        body: Data? = nil,
        responseType: T.Type
    ) async throws -> T {
        return try await withCheckedThrowingContinuation { continuation in
            performRequest(
                url: url,
                method: method,
                headers: headers,
                body: body,
                responseType: responseType
            ) { result in
                continuation.resume(with: result)
            }
        }
    }
}

// MARK: - HTTP Method
enum HTTPMethod: String {
    case GET = "GET"
    case POST = "POST"
    case PUT = "PUT"
    case DELETE = "DELETE"
}

// MARK: - API Errors
enum APIError: Error, LocalizedError {
    case networkError(Error)
    case httpError(Int)
    case invalidResponse
    case noData
    case decodingError(Error)
    case invalidURL
    case missingAPIKey
    
    var errorDescription: String? {
        switch self {
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .httpError(let code):
            return "HTTP error: \(code)"
        case .invalidResponse:
            return "Invalid response"
        case .noData:
            return "No data received"
        case .decodingError(let error):
            return "Decoding error: \(error.localizedDescription)"
        case .invalidURL:
            return "Invalid URL"
        case .missingAPIKey:
            return "Missing API key"
        }
    }
}