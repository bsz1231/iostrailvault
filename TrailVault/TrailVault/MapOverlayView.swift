//
//  Untitled.swift
//  TrailVault
//
//  Created by Blahut Szabolcs on 2026. 02. 07..
//
import SwiftUI
import MapKit
import CoreLocation

struct MapOverlayView: UIViewRepresentable {
    let userLocation: CLLocation?
    let polyline: MKPolyline?

    func makeUIView(context: Context) -> MKMapView {
        let m = MKMapView(frame: .zero)
        m.showsUserLocation = true
        m.userTrackingMode = .follow
        m.delegate = context.coordinator
        return m
    }

    func updateUIView(_ uiView: MKMapView, context: Context) {
        if let loc = userLocation {
            let region = MKCoordinateRegion(center: loc.coordinate,
                                            span: MKCoordinateSpan(latitudeDelta: 0.02, longitudeDelta: 0.02))
            uiView.setRegion(region, animated: true)
        }

        uiView.removeOverlays(uiView.overlays)
        if let polyline {
            uiView.addOverlay(polyline)
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    final class Coordinator: NSObject, MKMapViewDelegate {
        func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
            if let pl = overlay as? MKPolyline {
                let r = MKPolylineRenderer(polyline: pl)
                r.lineWidth = 4
                return r
            }
            return MKOverlayRenderer(overlay: overlay)
        }
    }
}
