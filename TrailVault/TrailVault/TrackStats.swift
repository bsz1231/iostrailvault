//
//  TrckStats.swift
//  TrailVault
//
//  Created by Blahut Szabolcs on 2026. 02. 07..
//
import CoreLocation

struct TrackStats {
    let distanceMeters: Double
    let durationSeconds: Double

    var distanceKm: Double { distanceMeters / 1000.0 }

    static func compute(from points: [CLLocation]) -> TrackStats {
        guard points.count >= 2 else { return .init(distanceMeters: 0, durationSeconds: 0) }

        var dist: Double = 0
        for i in 1..<points.count {
            dist += points[i].distance(from: points[i-1])
        }

        let duration = points.last!.timestamp.timeIntervalSince(points.first!.timestamp)
        return .init(distanceMeters: dist, durationSeconds: max(0, duration))
    }
}
