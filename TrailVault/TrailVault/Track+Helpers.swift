//
//  Untitled.swift
//  TrailVault
//
//  Created by Blahut Szabolcs on 2026. 02. 17..
//
import CoreData

extension Track {
    /// Safe helper: returns points as a Swift array sorted by timestamp (ascending).
    var pointsArray: [TrackPoint] {
        // Disambiguate with `self.points` and bridge from NSSet/NSOrderedSet to Swift types
        if let set = self.points as? Set<TrackPoint> {
            return set.sorted { ($0.timestamp ?? .distantPast) < ($1.timestamp ?? .distantPast) }
        } else if let ordered = self.points as? NSOrderedSet {
            let array = ordered.compactMap { $0 as? TrackPoint }
            return array.sorted { ($0.timestamp ?? .distantPast) < ($1.timestamp ?? .distantPast) }
        } else {
            return []
        }
    }
}
