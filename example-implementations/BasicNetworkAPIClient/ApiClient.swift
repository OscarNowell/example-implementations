//
//  ApiClient.swift
//  example-implementations
//
//  Created by Oscar Nowell on 16/10/2025.
//

import Foundation

// enum for laying out the expected basic error types
enum NetworkError: Error, Equatable {
    case urlError
    case decodingError
    case serverError(statusCode: Int)
}

// protocol for making it easy to mock the network client for testing
// custom response object returned instead of default tuple for readability
protocol NetworkClient {
    func fetch(from url: URL) async throws -> NetworkClientResponse
}

protocol DateProvider {
    func now() -> Date
}

// response object for passing back result from URLSession
struct NetworkClientResponse {
    let data: Data
    let urlResponse: URLResponse
}

// user struct for decoding returned JSON into
struct User: Equatable, Codable {
    let id: String
    let name: String
    let email: String
    
}

struct AppDateProvider: DateProvider {
    func now() -> Date { Date() }
}

struct CachedUser {
    let user: User
    
    var cachedTime: Date?
    
    func isCacheValid(invalidateAfter: Double, currentDate: Date) -> Bool {
        guard let validCachedTime = cachedTime else {
            return false
        }
        
        return validCachedTime > (currentDate - invalidateAfter)
    }
}

class ApiClient {
    
    private let networkClient: NetworkClient
    private let dateProvider: DateProvider
    
    private let invalidateCacheAfter: Double = 60
    private let baseUrl: String = "https://api.github.com/"
    private let acceptableStatusCodeRange: ClosedRange = 200...299
    
    // TODO: refactor this to be a dictionary to allow quick lookup and easy scalability
    private var cachedUsers: [CachedUser] = []
    
    init(networkClient: NetworkClient, dateProvider: DateProvider = AppDateProvider()) {
        self.networkClient = networkClient
        self.dateProvider = dateProvider
    }
    
    func forceRefresh() {
        cachedUsers.removeAll()
    }
    
    // handles fetch user call and returning either a User object or throwing an error
    func fetchUser(with userId: String) async throws -> User {
        
        // guard check to create a url from the base url and the passed in userId
        guard let url = URL(string: "\(baseUrl)user/\(userId)") else {
            throw NetworkError.urlError
        }
        
        // if we have a cached user matching the passed in id
        if let cachedUser = cachedUsers.first(where: { $0.user.id == userId }) {
            // if the cached users cachedTime is valid then return the cached user
            if cachedUser.isCacheValid(invalidateAfter: invalidateCacheAfter, currentDate: dateProvider.now()) {
                return cachedUser.user
            } else {
                // otherwise remove the cached user becacuse it's become invalid
                cachedUsers.removeAll(where: { $0.user.id == userId })
            }
        }

        let user = try await fetch(from: url) as User
        
        let newCachedUser = CachedUser(user: user, cachedTime: Date())
        
        cachedUsers.append(newCachedUser)
        
        return user
    }
    
    // a generic fetch function that returns type T
    private func fetch<T: Decodable>(from url: URL) async throws -> T {
        
        // await the result of the fetch call to the network client
        let networkClientResponse = try await networkClient.fetch(from: url)
        
        // guard against an invalid response from the network client
        guard let httpResponse = networkClientResponse.urlResponse as? HTTPURLResponse else {
            // if response isn't a valid HTTPURLResponse then we have no statusCode, so throw effort with default code of 0
            throw NetworkError.serverError(statusCode: 0)
        }
        
        // check the returned statusCode is within the acceptable range
        if !acceptableStatusCodeRange.contains(httpResponse.statusCode) {
            throw NetworkError.serverError(statusCode: httpResponse.statusCode)
        }
        
        // try to decode and return the fetched JSON in a User object, throwing the appropriate error if failed
        do {
            return try JSONDecoder().decode(T.self, from: networkClientResponse.data)
        } catch {
            throw NetworkError.decodingError
        }
    }
}
