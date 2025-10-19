//
//  PlaybackQueueManagerTests.swift
//  example-implementationsTests
//
//  Created by Oscar Nowell on 17/10/2025.
//

import XCTest

@testable import example_implementations

@MainActor
final class PlaybackQueueManagerTests: XCTestCase {
    
    var sut: PlaybackQueueManager!

    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.
     //   sut = PlaybackQueueManager(tracks: [])
    }

    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
    }
    
    func test_playbackQueueManager_currentTrack_returnsCorrectTrack() throws {
        // if we ask for the current track in a list of 3 with index 0 we get the correct track
        let mockTrackList = [Track(id: "1", playbackPosition: 1), Track(id: "2", playbackPosition: 1), Track(id: "3", playbackPosition: 1)]
        
        sut = PlaybackQueueManager(tracks: mockTrackList)
        
        // assert track at position 0 is correct track
        XCTAssertEqual(mockTrackList[0], sut.getCurrentTrack())
    }
    
    func test_playbackQueueManager_withEmptyList_getCurrentListReturnsNil() throws {
        XCTAssertNil(sut.getCurrentTrack())
    }
    
    func test_playbackQueueManager_next_ReturnsNextTrack() throws {
        // if we ask for the next track it returns the correct one
        let mockTrackList = [Track(id: "1", playbackPosition: 1), Track(id: "2", playbackPosition: 1), Track(id: "3", playbackPosition: 1)]
        
        sut = PlaybackQueueManager(tracks: mockTrackList)
        
        // assert track at position 0 is correct track
        XCTAssertEqual(mockTrackList[1], sut.next())
    }
    
    func test_playbackQueueManager_next_returnsNilIfEndOfTracks() throws {
        // if we ask for the next track and at end of tracks it returns nil
        let mockTrackList = [Track(id: "1", playbackPosition: 1)]
        
        sut = PlaybackQueueManager(tracks: mockTrackList)
        
        // assert track at position 0 is correct track
        XCTAssertNil(sut.next())
    }
    
    func test_playbackQueueManager_previous_returnsNilifAtStartOfTracks() throws {
        // if we ask for the previous track at the start it returns nil
        let mockTrackList = [Track(id: "1", playbackPosition: 1)]
        
        sut = PlaybackQueueManager(tracks: mockTrackList)
        
        // assert track at position 0 is correct track
        XCTAssertNil(sut.previous())
    }
    
    func test_playbackQueueManager_previous_returnsPreviousTrack() throws {
        // if we ask for the previous track it returns the correct one
        let mockTrackList = [Track(id: "1", playbackPosition: 1), Track(id: "2", playbackPosition: 1), Track(id: "3", playbackPosition: 1)]
        
        sut = PlaybackQueueManager(tracks: mockTrackList)
        
        sut.currentTrackIndex = 1
        
        // assert track at position 0 is correct track
        XCTAssertEqual(mockTrackList[0], sut.previous())
    }
}
