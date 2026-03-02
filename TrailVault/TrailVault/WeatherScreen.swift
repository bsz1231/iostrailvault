//
//  Untitled.swift
//  TrailVault
//
//  Created by Blahut Szabolcs on 2026. 02. 07..
//
import SwiftUI
import CoreLocation

struct WeatherScreen: View {
    @Environment(\.managedObjectContext) private var ctx
    @StateObject private var loc = LocationManager()

    @State private var current: OWCurrentResponse?
    @State private var forecast: OWForecastResponse?
    @State private var errorText: String?
    @State private var loading = false

    private let service = WeatherService()

    var body: some View {
        NavigationStack {
            List {
                if loading { ProgressView("Lekérés...") }

                if let current {
                    Section("Aktuális") {
                        Text("\(current.name)")
                        Text("Hőmérséklet: \(Int(current.main.temp))°C")
                        Text("Páratartalom: \(current.main.humidity)%")
                        if let w = current.weather.first {
                            Text("\(w.main) – \(w.description)")
                        }
                        Text("Időbélyeg (dt): \(Date(timeIntervalSince1970: current.dt).formatted(date: .abbreviated, time: .shortened))")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                }

                if let forecast {
                    Section("Előrejelzés (következő pontok)") {
                        ForEach(Array(forecast.list.prefix(10).enumerated()), id: \.offset) { _, item in
                            VStack(alignment: .leading) {
                                Text(Date(timeIntervalSince1970: item.dt).formatted(date: .abbreviated, time: .shortened))
                                Text("Temp: \(Int(item.main.temp))°C")
                                if let w = item.weather.first {
                                    Text("\(w.main) – \(w.description)")
                                        .font(.footnote).foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }

                if let errorText {
                    Section("Hiba") { Text(errorText).foregroundStyle(.red) }
                }
            }
            .navigationTitle("Időjárás")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Frissít") { Task { await load() } }
                }
                ToolbarItem(placement: .topBarLeading) {
                    Button("Engedély") { loc.requestPermission() }
                }
            }
            .onAppear { if loc.authorization == .notDetermined { loc.requestPermission() } }
            .onChange(of: loc.lastLocation) { _, _ in
                // csak egyszer töltsön be, ha még nincs adat
                if current == nil && !loading {
                    Task { await load() }
                }
            }
        }
    }

    @MainActor
    private func load() async {
        guard let l = loc.lastLocation else { return }
        loading = true
        errorText = nil

        let cache = WeatherCache(context: ctx)
        if let cached = cache.loadIfFresh(lat: l.coordinate.latitude, lon: l.coordinate.longitude) {
            current = cached.0
            forecast = cached.1
            loading = false
            return
        }

        do {
            let c = try await service.fetchCurrent(lat: l.coordinate.latitude, lon: l.coordinate.longitude)
            let f = try await service.fetchForecast(lat: l.coordinate.latitude, lon: l.coordinate.longitude)
            current = c
            forecast = f
            cache.save(lat: l.coordinate.latitude, lon: l.coordinate.longitude, current: c, forecast: f)
        } catch {
            errorText = error.localizedDescription
        }

        loading = false
    }
}
