//
//  Untitled.swift
//  TrailVault
//
//  Created by Blahut Szabolcs on 2026. 02. 07..
//
import SwiftUI
import CoreLocation
import MapKit
import CoreData

struct MapScreen: View {
    @Environment(\.managedObjectContext) private var ctx
    @StateObject private var loc = LocationManager()

    @State private var livePoints: [CLLocation] = []
    @State private var showSaveSheet = false
    @State private var trackName = "Új track"

    private var livePolyline: MKPolyline? {
        guard livePoints.count >= 2 else { return nil }
        let coords = livePoints.map { $0.coordinate }
        return MKPolyline(coordinates: coords, count: coords.count)
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                MapOverlayView(userLocation: loc.lastLocation,
                               polyline: livePolyline)
                    .ignoresSafeArea()

                controls
                    .padding()
            }
            .navigationTitle("TrailVault")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Engedély") { loc.requestPermission() }
                }
            }
            .onChange(of: loc.lastLocation) { _, newLoc in
                guard let newLoc, loc.state == .recording else { return }
                livePoints.append(newLoc)
            }
            .sheet(isPresented: $showSaveSheet) {
                saveSheet
            }
        }
    }

    private var controls: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                Button {
                    if loc.authorization == .notDetermined { loc.requestPermission() }
                    livePoints.removeAll()
                    loc.start()
                } label: {
                    Label("Start", systemImage: "record.circle")
                }
                .buttonStyle(.borderedProminent)
                .disabled(loc.state == .recording)

                Button {
                    loc.state == .paused ? loc.resume() : loc.pause()
                } label: {
                    Label(loc.state == .paused ? "Folytat" : "Szünet", systemImage: "pause.circle")
                }
                .buttonStyle(.bordered)
                .disabled(loc.state == .idle)

                Button {
                    let points = loc.stop()
                    livePoints = points
                    showSaveSheet = true
                } label: {
                    Label("Stop", systemImage: "stop.circle")
                }
                .buttonStyle(.bordered)
                .disabled(loc.state == .idle)
            }

            if livePoints.count >= 2 {
                let stats = TrackStats.compute(from: livePoints)
                Text(String(format: "%.2f km • %.0f perc", stats.distanceKm, stats.durationSeconds/60))
                    .font(.footnote)
                    .padding(.horizontal, 10).padding(.vertical, 6)
                    .background(.thinMaterial)
                    .clipShape(Capsule())
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var saveSheet: some View {
        NavigationStack {
            Form {
                TextField("Track neve", text: $trackName)
                Picker("Típus", selection: .constant("Hike")) {
                    Text("Hike").tag("Hike")
                    Text("Bike").tag("Bike")
                    Text("4x4").tag("4x4")
                }
                Button("Mentés Core Data-ba") {
                    saveTrack(name: trackName, activity: "Hike", points: livePoints)
                    showSaveSheet = false
                }
            }
            .navigationTitle("Mentés")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Mégse") { showSaveSheet = false }
                }
            }
        }
        .presentationDetents([.medium])
    }

    private func saveTrack(name: String, activity: String, points: [CLLocation]) {
        guard !points.isEmpty else { return }
        let t = Track(context: ctx)
        t.id = UUID()
        t.name = name.isEmpty ? "Track \(Date().formatted())" : name
        t.activityType = activity
        t.startDate = points.first!.timestamp
        t.endDate = points.last!.timestamp

        for p in points {
            let tp = TrackPoint(context: ctx)
            tp.id = UUID()
            tp.lat = p.coordinate.latitude
            tp.lon = p.coordinate.longitude
            tp.altitude = p.altitude
            tp.timestamp = p.timestamp
            tp.speed = p.speed
        }
        try? ctx.save()
    }
}

