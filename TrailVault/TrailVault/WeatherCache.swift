//
//  Untitled.swift
//  TrailVault
//
//  Created by Blahut Szabolcs on 2026. 02. 07..
//
import Foundation
import CoreData

final class WeatherCache {
    private let ctx: NSManagedObjectContext
    init(context: NSManagedObjectContext) { self.ctx = context }

    func loadIfFresh(lat: Double, lon: Double, maxAgeSeconds: TimeInterval = 1800) -> (OWCurrentResponse, OWForecastResponse)? {
        let req = WeatherSnapshot.fetchRequest()
        req.fetchLimit = 1
        req.sortDescriptors = [NSSortDescriptor(key: "fetchedAt", ascending: false)]
        req.predicate = NSPredicate(format: "ABS(lat - %lf) < 0.01 AND ABS(lon - %lf) < 0.01", lat, lon)

        guard let snap = try? ctx.fetch(req).first,
              let fetchedAt = snap.fetchedAt,
              let data = snap.json
        else { return nil }
        guard Date().timeIntervalSince(fetchedAt) <= maxAgeSeconds else { return nil }

        do {
            let payload = try JSONDecoder().decode(CachePayload.self, from: data)
            let current = try JSONDecoder().decode(OWCurrentResponse.self, from: payload.currentData)
            let forecast = try JSONDecoder().decode(OWForecastResponse.self, from: payload.forecastData)
            return (current, forecast)
        } catch {
            return nil
        }
    }

    func save(lat: Double, lon: Double, current: OWCurrentResponse, forecast: OWForecastResponse) {
        let snap = WeatherSnapshot(context: ctx)
        snap.id = UUID()
        snap.lat = lat
        snap.lon = lon
        snap.fetchedAt = Date()
        guard let currentData = try? JSONEncoder().encode(current),
              let forecastData = try? JSONEncoder().encode(forecast) else {
            return
        }
        let payload = CachePayload(currentData: currentData, forecastData: forecastData)
        snap.json = try? JSONEncoder().encode(payload)
        try? ctx.save()
    }

    private struct CachePayload: Codable {
        let currentData: Data
        let forecastData: Data
    }
}

