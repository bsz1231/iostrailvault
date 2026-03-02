import SwiftUI
import MapKit

struct MapWithImageOverlayView: UIViewRepresentable {
    // TODO: írd át a saját exported koordinátáidra
    let north: CLLocationDegrees = 48.90
    let south: CLLocationDegrees = 47.80
    let east: CLLocationDegrees  = 20.10
    let west: CLLocationDegrees  = 18.60

    let imageName: String = "budapest_turis" // .png nélkül

    func makeUIView(context: Context) -> MKMapView {
        let mapView = MKMapView(frame: .zero)
        mapView.delegate = context.coordinator
        // Alaptérkép (opcionális)
        mapView.mapType = .standard

        // Régió beállítása a bbox közepére
        let center = CLLocationCoordinate2D(
            latitude: (north + south) / 2.0,
            longitude: (east + west) / 2.0
        )
        let span = MKCoordinateSpan(
            latitudeDelta: abs(north - south) * 1.2,
            longitudeDelta: abs(east - west) * 1.2
        )
        mapView.setRegion(MKCoordinateRegion(center: center, span: span), animated: false)

        // Overlay hozzáadása
        let bounds = MKMapRectForCoordinateBounds(north: north, south: south, east: east, west: west)
        let overlay = ImageMapOverlay(mapRect: bounds)
        overlay.imageName = imageName
        mapView.addOverlay(overlay)

        return mapView
    }

    func updateUIView(_ uiView: MKMapView, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator() }

    final class Coordinator: NSObject, MKMapViewDelegate {
        func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
            if let imgOverlay = overlay as? ImageMapOverlay {
                return ImageOverlayRenderer(overlay: imgOverlay)
            }
            return MKOverlayRenderer(overlay: overlay)
        }
    }
}
