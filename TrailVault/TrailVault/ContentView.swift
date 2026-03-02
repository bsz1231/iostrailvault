import SwiftUI
import MapKit
import UIKit

final class MapImageOverlay: NSObject, MKOverlay {
    var coordinate: CLLocationCoordinate2D {
        let centerMapPoint = MKMapPoint(x: mapRect.midX, y: mapRect.midY)
        return centerMapPoint.coordinate
    }

    var boundingMapRect: MKMapRect { mapRect }
    let mapRect: MKMapRect

    // 1771255610.png
    var imageName: String = ""

    init(mapRect: MKMapRect) {
        self.mapRect = mapRect
        super.init()
    }
}

final class MapImageOverlayRenderer: MKOverlayRenderer {
    override func draw(_ mapRect: MKMapRect, zoomScale: MKZoomScale, in context: CGContext) {
        guard let overlay = overlay as? MapImageOverlay else { return }
        guard let image = UIImage(named: overlay.imageName)?.cgImage else { return }

        let rect = self.rect(for: overlay.boundingMapRect)
        context.saveGState()
        context.interpolationQuality = .none  // éles vonalakhoz
        context.draw(image, in: rect)
        context.restoreGState()
    }
}

struct ContentView: View {
    @State private var alpha: CGFloat = 1.0

    var body: some View {
        ZStack(alignment: .bottom) {
            MapWithImageOverlayView(alpha: alpha)
                .ignoresSafeArea()

            HStack {
                Text("Overlay")
                Slider(value: Binding(
                    get: { Double(alpha) },
                    set: { alpha = CGFloat($0) }
                ), in: 0...1)
            }
            .padding()
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .padding()
        }
    }
}
#Preview {
    ContentView()
}

