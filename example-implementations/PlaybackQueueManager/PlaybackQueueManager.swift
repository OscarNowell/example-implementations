//
//  PlaybackQueueManager.swift
//  example-implementations
//
//  Created by Oscar Nowell on 17/10/2025.
//

import Foundation

class PlaybackQueueManager {
    
    private var tracks: [Track] = []
    
    var currentTrackIndex: Int = 0
    
    init(tracks: [Track]) {
        self.tracks = tracks
    }
    
    func getCurrentTrack() -> Track? {
        
        if (!tracks.indices.contains(currentTrackIndex)) {
            return nil
        }
        
        return tracks[currentTrackIndex]
    }
    
    func next() -> Track? {
        currentTrackIndex += 1
        return getCurrentTrack()
    }
    
    func previous() -> Track? {
        currentTrackIndex -= 1
        return getCurrentTrack()
    }
}

struct Track: Equatable {
    let id: String
    let playbackPosition: Double
}
