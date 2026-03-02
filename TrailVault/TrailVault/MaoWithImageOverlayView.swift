//
//  MaoWithImageOverlayView.swift
//  TrailVault
//
//  Created by Blahut Szabolcs on 2026. 02. 16..
//
import SwiftUI
import MapKit
import UIKit

struct MapWithImageOverlayView: UIViewRepresentable {
    // A te hozzávetőleges bbox koordinátáid
    private let north: CLLocationDegrees = 48.0850
    private let south: CLLocationDegrees = 47.1850
    private let west:  CLLocationDegrees = 18.3500
    private let east:  CLLocationDegrees = 19.7800

    // PNG neve a bundle-ben (".png" nélkül)
    private let imageName: String = "budapest_turis"

    // Átlátszóság (0...1)
    var alpha: CGFloat = 1.0

    func makeUIView(context: Context) -> MKMapView {
        let mapView = MKMapView(frame: .zero)
        mapView.delegate = context.coordinator
        mapView.mapType = .standard

        // Régió beállítása a bbox alapján
        let center = CLLocationCoordinate2D(
            latitude: (north + south) / 2.0,
            longitude: (east + west) / 2.0
        )
        let span = MKCoordinateSpan(
            latitudeDelta: abs(north - south) * 1.10,
            longitudeDelta: abs(east - west) * 1.10
        )
        mapView.setRegion(MKCoordinateRegion(center: center, span: span), animated: false)

        // Overlay hozzáadása
        let bounds = mkMapRect(north: north, south: south, east: east, west: west)
        let overlay = ImageMapOverlay(mapRect: bounds, imageName: imageName, alpha: alpha)
        mapView.addOverlay(overlay)

        return mapView
    }

    func updateUIView(_ mapView: MKMapView, context: Context) {
        // egyszerű frissítés: töröljük és újra felvesszük overlay-t (pl. alpha változásnál)
        let old = mapView.overlays
        mapView.removeOverlays(old)

        let bounds = mkMapRect(north: north, south: south, east: east, west: west)
        let overlay = ImageMapOverlay(mapRect: bounds, imageName: imageName, alpha: alpha)
        mapView.addOverlay(overlay)
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    final class Coordinator: NSObject, MKMapViewDelegate {
        func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
            if let img = overlay as? ImageMapOverlay {
                return ImageOverlayRenderer(overlay: img)
            }
            return MKOverlayRenderer(overlay: overlay)
        }
    }
}

// MARK: - Overlay model
final class ImageMapOverlay: NSObject, MKOverlay {
    let boundingMapRect: MKMapRect
    let imageName: String
    let alpha: CGFloat

    var coordinate: CLLocationCoordinate2D {
        MKCoordinateRegion(boundingMapRect).center
    }

    init(mapRect: MKMapRect, imageName: String, alpha: CGFloat) {
        self.boundingMapRect = mapRect
        self.imageName = imageName
        self.alpha = alpha
        super.init()
    }
}

// MARK: - Overlay renderer
final class ImageOverlayRenderer: MKOverlayRenderer {
    override func draw(_ mapRect: MKMapRect, zoomScale: MKZoomScale, in context: CGContext) {
        guard let overlay = overlay as? ImageMapOverlay else { return }
        guard let cgImage = UIImage(named: overlay.imageName)?.cgImage else { return }

        let rect = self.rect(for: overlay.boundingMapRect)
        context.saveGState()
        context.setAlpha(overlay.alpha)
        context.interpolationQuality = .none   // éles turistautak vonalak
        context.draw(cgImage, in: rect)
        context.restoreGState()
    }
}

// MARK: - Helpers
private func mkMapRect(
    north: CLLocationDegrees,
    south: CLLocationDegrees,
    east: CLLocationDegrees,
    west: CLLocationDegrees
) -> MKMapRect {
    let topLeft = MKMapPoint(CLLocationCoordinate2D(latitude: north, longitude: west))
    let bottomRight = MKMapPoint(CLLocationCoordinate2D(latitude: south, longitude: east))

    let origin = MKMapPoint(x: min(topLeft.x, bottomRight.x), y: min(topLeft.y, bottomRight.y))
    let size = MKMapSize(width: abs(topLeft.x - bottomRight.x), height: abs(topLeft.y - bottomRight.y))
    return MKMapRect(origin: origin, size: size)
}
