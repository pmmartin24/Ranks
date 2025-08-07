import Foundation
import SwiftUI

// MARK: - Request Manager for API Throttling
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
                
                // Add delay between requests
                try? await Task.sleep(nanoseconds: UInt64(self.requestDelay * 1_000_000_000))
            }
        }
    }
}