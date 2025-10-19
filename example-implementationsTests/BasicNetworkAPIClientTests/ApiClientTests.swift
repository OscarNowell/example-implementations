//
//  ApiClientTests.swift
//  example-implementationsTests
//
//  Created by Oscar Nowell on 16/10/2025.
//

import XCTest

@testable import example_implementations

@MainActor
final class ApiClientTests: XCTestCase {
    
    private var apiClient: ApiClient!

    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.
        let mockNetworkClient = MockNetworkClient()
        apiClient = ApiClient(networkClient: mockNetworkClient)
    }

    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
    }
    
    // test fetchUser returns valid success response with user
    func test_apiClient_fetchUser_response200ReturnsUser() async throws {
        
        let mockNetworkClient = MockNetworkClient()
        apiClient = ApiClient(networkClient: mockNetworkClient)
        
        let expectedUser = User(id: "1", name: "John Smith", email: "john.smith@email.com")
        let jsonData = try JSONEncoder().encode(expectedUser)
        let response200 = HTTPURLResponse(
            url: URL(string: "example_url")!,
            statusCode: 200,
            httpVersion: nil,
            headerFields: nil
        )!
        
        let expectedURL = URL(string: "https://api.github.com/user/1")
        
        mockNetworkClient.result = NetworkClientResponse(data: jsonData, urlResponse: response200)
        
        let actualUser = try await apiClient.fetchUser(with: "1")
        
        XCTAssertEqual(actualUser, expectedUser)
        XCTAssertEqual(mockNetworkClient.receivedURL, expectedURL)
        XCTAssertEqual(mockNetworkClient.fetchCallCount, 1)
    }
    
    // test fetchUser fails successfully with 404 error
    func test_apiClient_fetchUser_response404ThrowsError() async {
        
        let mockNetworkClient = MockNetworkClient()
        apiClient = ApiClient(networkClient: mockNetworkClient)

        let response404 = HTTPURLResponse(
            url: URL(string: "example_url")!,
            statusCode: 404,
            httpVersion: nil,
            headerFields: nil
        )!
        
        mockNetworkClient.result = NetworkClientResponse(data: Data(), urlResponse: response404)

        do {
            _ = try await apiClient.fetchUser(with: "1")
            XCTFail("Expected fetch user to throw an error, but it succeeded")
        } catch let error as NetworkError {
            XCTAssertEqual(error, .serverError(statusCode: 404))
            XCTAssertEqual(mockNetworkClient.fetchCallCount, 1)
        } catch {
            XCTFail("An unexpected error type was thrown: \(error)")
        }
    }
        
    func test_apiClient_fetchUser_returnsCachedUserOnSecondCall() async throws {
        let mockNetworkClient = MockNetworkClient()
        apiClient = ApiClient(networkClient: mockNetworkClient)
        
        let expectedUser = User(id: "1", name: "John Smith", email: "john.smith@email.com")
        
        let jsonData = try JSONEncoder().encode(expectedUser)
        let response200 = HTTPURLResponse(
            url: URL(string: "example_url")!,
            statusCode: 200,
            httpVersion: nil,
            headerFields: nil
        )!
                
        mockNetworkClient.result = NetworkClientResponse(data: jsonData, urlResponse: response200)
        
        _ = try await apiClient.fetchUser(with: "1")
        
        XCTAssertEqual(mockNetworkClient.fetchCallCount, 1, "Network should be called on the first fetch")
        
        let actualUser = try await apiClient.fetchUser(with: "1")
        
        XCTAssertEqual(actualUser, expectedUser)
        XCTAssertEqual(mockNetworkClient.fetchCallCount, 1, "Network shout NOT be called on the second fetch")
    }
    
    func test_apiClient_forceRefresh_clearsCachedUsers() async throws {
        let mockNetworkClient = MockNetworkClient()
        apiClient = ApiClient(networkClient: mockNetworkClient)
        
        let user1 = User(id: "1", name: "John Smith", email: "john.smith@email.com")
        
        let jsonData = try JSONEncoder().encode(user1)
        let response200 = HTTPURLResponse(
            url: URL(string: "example_url")!,
            statusCode: 200,
            httpVersion: nil,
            headerFields: nil
        )!
                
        mockNetworkClient.result = NetworkClientResponse(data: jsonData, urlResponse: response200)
        
        _ = try await apiClient.fetchUser(with: "1")
        XCTAssertEqual(mockNetworkClient.fetchCallCount, 1)

        _ = try await apiClient.fetchUser(with: "1")
        XCTAssertEqual(mockNetworkClient.fetchCallCount, 1, "Should have used cache")

        apiClient.forceRefresh()
        _ = try await apiClient.fetchUser(with: "1")
        
        XCTAssertEqual(mockNetworkClient.fetchCallCount, 2, "Should have hit network again after refresh")
    }
    
    // TODO: add test for checking cache in the case where a fetch call throws an error
}
