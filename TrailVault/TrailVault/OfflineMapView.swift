//
//  OfflineMapView.swift
//  TrailVault
//
//  Created by Blahut Szabolcs on 2026. 02. 16..
//
import SwiftUI
import CoreLocation

#if canImport(Mapbox) || canImport(MapLibre)

#if canImport(Mapbox)
import Mapbox // MapLibre distribution still uses Mapbox-style names (MGL*)
#elseif canImport(MapLibre)
import MapLibre
#endif

struct OfflineMapView: UIViewRepresentable {
    let mbtilesURL: URL
    let gpxURL: URL?

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> MGLMapView {
        let mapView = MGLMapView(frame: .zero)
        mapView.delegate = context.coordinator
        mapView.logoView.isHidden = true
        mapView.attributionButton.isHidden = false

        // A MapLibre-nek kell egy style, de mi felülírjuk a tartalmát onStyleLoaded-ben
        mapView.styleURL = URL(string: "about:blank")

        // Start tile server
        do {
            try context.coordinator.startServerIfNeeded(mbtilesURL: mbtilesURL)
        } catch {
            print("MBTiles server error:", error)
        }

        return mapView
    }

    func updateUIView(_ mapView: MGLMapView, context: Context) {
        context.coordinator.latestGPXURL = gpxURL
        // Ha a style már betöltött, frissítjük a GPX overlay-t
        if mapView.style != nil {
            context.coordinator.applyGPXOverlayIfPossible(on: mapView)
        }
    }

    // MARK: - Coordinator

    final class Coordinator: NSObject, MGLMapViewDelegate {
        private let server = MBTilesServer()
        fileprivate var latestGPXURL: URL?

        private var didSetupStyle = false

        func startServerIfNeeded(mbtilesURL: URL) throws {
            if !server.isRunning {
                try server.start(mbtilesURL: mbtilesURL)
            }
        }

        func mapView(_ mapView: MGLMapView, didFinishLoading style: MGLStyle) {
            guard !didSetupStyle else { return }
            didSetupStyle = true

            // 1) Raster source from localhost tiles
            let tilesTemplate = "http://127.0.0.1:\(server.port)/tiles/{z}/{x}/{y}.png"
            let rasterSource = MGLRasterTileSource(
                identifier: "offline-raster",
                tileURLTemplates: [tilesTemplate],
                options: [
                    .tileSize: 256
                ]
            )
            style.addSource(rasterSource)

            let rasterLayer = MGLRasterStyleLayer(identifier: "offline-raster-layer", source: rasterSource)
            style.addLayer(rasterLayer)

            // 2) Default camera (Budapest-ish)
            mapView.setCenter(CLLocationCoordinate2D(latitude: 47.4979, longitude: 19.0402),
                              zoomLevel: 11,
                              animated: false)

            // 3) GPX overlay (if any)
            applyGPXOverlayIfPossible(on: mapView)
        }

        func applyGPXOverlayIfPossible(on mapView: MGLMapView) {
            guard let style = mapView.style else { return }
            guard let gpxURL = latestGPXURL else { return }

            // Remove old layers/sources (simple approach)
            if let layer = style.layer(withIdentifier: "gpx-line-layer") {
                style.removeLayer(layer)
            }
            if let source = style.source(withIdentifier: "gpx-line-source") {
                style.removeSource(source)
            }

            do {
                let coords = try GPXParser().parse(url: gpxURL)
                guard coords.count > 1 else { return }

                var mutable = coords
                let polyline = MGLPolylineFeature(coordinates: &mutable, count: UInt(mutable.count))

                let shapeSource = MGLShapeSource(identifier: "gpx-line-source", features: [polyline], options: nil)
                style.addSource(shapeSource)

                let lineLayer = MGLLineStyleLayer(identifier: "gpx-line-layer", source: shapeSource)
                lineLayer.lineWidth = NSExpression(forConstantValue: 3)
                // Színt nem fixálok, ha akarod később állítjuk (vizsgán oké)
                style.addLayer(lineLayer)

                // Zoom to route
                let bounds = MGLCoordinateBounds(sw: coords.minLatLon, ne: coords.maxLatLon)
                mapView.setVisibleCoordinateBounds(bounds, edgePadding: UIEdgeInsets(top: 40, left: 40, bottom: 40, right: 40), animated: true)

            } catch {
                print("GPX parse error:", error)
            }
        }
    }
}

// Helpers
private extension Array where Element == CLLocationCoordinate2D {
    var minLatLon: CLLocationCoordinate2D {
        CLLocationCoordinate2D(
            latitude: self.map{$0.latitude}.min() ?? 0,
            longitude: self.map{$0.longitude}.min() ?? 0
        )
    }
    var maxLatLon: CLLocationCoordinate2D {
        CLLocationCoordinate2D(
            latitude: self.map{$0.latitude}.max() ?? 0,
            longitude: self.map{$0.longitude}.max() ?? 0
        )
    }
}

#else
// Fallback stub so the project compiles without MapLibre/Mapbox present.
struct OfflineMapView: View {
    let mbtilesURL: URL
    let gpxURL: URL?

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "map")
                .font(.largeTitle)
            Text("Offline map unavailable")
                .font(.headline)
            Text("Add MapLibre via Swift Package Manager to enable maps.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
    }
}
#endif


