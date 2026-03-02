//
//  Untitled.swift
//  TrailVault
//
//  Created by Blahut Szabolcs on 2026. 02. 07..
//
import CoreLocation
import SwiftUI
import CoreData
import UniformTypeIdentifiers
import _LocationEssentials

struct TracksListScreen: View {
    @Environment(\.managedObjectContext) private var ctx
    @FetchRequest(sortDescriptors: [NSSortDescriptor(key: "startDate", ascending: false)])
    private var tracks: FetchedResults<Track>

    @State private var showImporter = false
    @State private var importError: String?

    var body: some View {
        NavigationStack {
            List {
                ForEach(tracks, id: \.id) { track in
                    NavigationLink {
                        TrackDetailScreen(track: track)
                    } label: {
                        VStack(alignment: .leading) {
                            Text(track.name ?? "Névtelen track").font(.headline)
                            Text("\(track.activityType ?? "Túra") • \(track.startDate?.formatted(date: .abbreviated, time: .shortened) ?? "—")")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)                                .font(.footnote).foregroundStyle(.secondary)
                        }
                    }
                }
                .onDelete(perform: delete)
            }
            .navigationTitle("Trackek")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showImporter = true
                    } label: {
                        Image(systemName: "square.and.arrow.down")
                    }
                    .accessibilityLabel("GPX import")
                }
            }
            .fileImporter(isPresented: $showImporter,
                          allowedContentTypes: [UTType.xml, UTType(filenameExtension: "gpx")!],
                          allowsMultipleSelection: false) { result in
                switch result {
                case .success(let urls):
                    guard let url = urls.first else { return }
                    importGPX(url: url)
                case .failure(let err):
                    importError = err.localizedDescription
                }
            }
            .alert("Import hiba", isPresented: Binding(get: { importError != nil }, set: { _ in importError = nil })) {
                Button("OK", role: .cancel) {}
            } message: { Text(importError ?? "") }
        }
    }

    private func delete(at offsets: IndexSet) {
        for i in offsets { ctx.delete(tracks[i]) }
        try? ctx.save()
    }

    private func importGPX(url: URL) {
        do {
            let data = try Data(contentsOf: url)
            let parsed = try GPXParser().parse(data: data)

            let t = Track(context: ctx)
            t.id = UUID()
            t.name = parsed.name
            t.activityType = "Imported"
            t.startDate = parsed.points.first?.timestamp ?? Date()
            t.endDate = parsed.points.last?.timestamp

            for p in parsed.points {
                let tp = TrackPoint(context: ctx)
                tp.id = UUID()
                tp.lat = p.coordinate.latitude
                tp.lon = p.coordinate.longitude
                tp.altitude = p.altitude
                tp.timestamp = p.timestamp
                tp.speed = p.speed
                // Establish relationship to track. If your Core Data model generates `addToPoints`, you can use it; otherwise set the inverse directly.
                // t.addToPoints(tp)
                t.mutableSetValue(forKey: "points").add(tp)
            }

            try ctx.save()
        } catch {
            importError = error.localizedDescription
        }
    }
}

struct TrackDetailScreen: View {
    let track: Track
    var body: some View {
        List {
            Section("Általános") {
                LabeledContent("Név", value: track.name ?? "Névtelen track")
                LabeledContent("Aktivitás", value: track.activityType ?? "Túra")
                LabeledContent("Kezdés", value: track.startDate?.formatted(date: .abbreviated, time: .shortened) ?? "—")
                LabeledContent("Befejezés", value: track.endDate?.formatted(date: .abbreviated, time: .shortened) ?? "—")
            }
            Section("Pontok") {
                // If Core Data relationship exists as `points` and is to-many, show a count
                let count = (track.value(forKey: "points") as? NSSet)?.count ?? 0
                LabeledContent("Pontok száma", value: String(count))
            }
        }
        .navigationTitle(track.name ?? "Track")
    }
}

