//
//  UserTests.swift
//  example-implementationsTests
//
//  Created by Oscar Nowell on 17/10/2025.
//

import XCTest

@testable import example_implementations

final class UserTests: XCTestCase {
    
    let dateNow = Date()

    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.
    }

    func test_user_isCachedInvalid_returnsFalseIfInvalid() throws {
        let cachedTime = dateNow - 60
        let cachedUserToTest = CachedUser(user: User(id: "1", name: "Test", email: "testemail"), cachedTime: cachedTime)
        
        XCTAssertFalse(cachedUserToTest.isCacheValid(invalidateAfter: 40, currentDate: dateNow))
    }
    
    func test_user_isCacheInvalid_returnsTrueIfValid() throws {
        let cachedTime = dateNow - 60
        let cachedUserToTest = CachedUser(user: User(id: "1", name: "Test", email: "testemail"), cachedTime: cachedTime)

        XCTAssertTrue(cachedUserToTest.isCacheValid(invalidateAfter: 61, currentDate: dateNow))
    }
    
    func test_user_isCachedInvalid_returnsFalseIfNoCachedTimeSet() throws {
        let cachedUserToTest = CachedUser(user: User(id: "1", name: "Test", email: "testemail"))
        
        XCTAssertFalse(cachedUserToTest.isCacheValid(invalidateAfter: 0, currentDate: dateNow))
    }
    
    // TODO: Optimise - add test for EXACT bounds (i.e. in invalidate after is 60 and the cachedTime is Date() - 60
}
