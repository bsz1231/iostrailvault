//
//  Untitled.swift
//  TrailVault
//
//  Created by Blahut Szabolcs on 2026. 02. 07..
//
import UIKit
import MapKit

// Model typealiases. Adjust if your models are in a different module.
typealias AppTrack = Track
typealias AppTrackPoint = TrackPoint

final class TrackDetailViewController: UIViewController {
    private let track: AppTrack
    private let onExport: (URL) -> Void

    private let mapView = MKMapView()
    private let titleLabel = UILabel()
    private let statsLabel = UILabel()
    private let exportButton = UIButton(type: .system)

    init(track: AppTrack, onExport: @escaping (URL) -> Void) {
        self.track = track
        self.onExport = onExport
        super.init(nibName: nil, bundle: nil)
    }
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupUIAutoLayout()
        render()
    }

    private func setupUIAutoLayout() {
        mapView.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        statsLabel.translatesAutoresizingMaskIntoConstraints = false
        exportButton.translatesAutoresizingMaskIntoConstraints = false

        titleLabel.font = .preferredFont(forTextStyle: .headline)
        statsLabel.font = .preferredFont(forTextStyle: .subheadline)
        statsLabel.textColor = .secondaryLabel
        statsLabel.numberOfLines = 0

        exportButton.setTitle("GPX export (Share)", for: .normal)
        exportButton.addTarget(self, action: #selector(exportTapped), for: .touchUpInside)

        view.addSubview(titleLabel)
        view.addSubview(statsLabel)
        view.addSubview(mapView)
        view.addSubview(exportButton)

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),

            statsLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            statsLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            statsLabel.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),

            mapView.topAnchor.constraint(equalTo: statsLabel.bottomAnchor, constant: 12),
            mapView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            mapView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            mapView.heightAnchor.constraint(equalToConstant: 260),

            exportButton.topAnchor.constraint(equalTo: mapView.bottomAnchor, constant: 12),
            exportButton.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }

    private func render() {
        titleLabel.text = track.name

        let pts = track.pointsArray
        let distance = computeDistance(points: pts)
        let duration = (pts.last?.timestamp?.timeIntervalSince(pts.first?.timestamp ?? Date())) ?? 0

        statsLabel.text = String(format: "Pontok: %d\nTáv: %.2f km\nIdő: %.0f perc",
                                 pts.count, distance/1000.0, duration/60.0)

        drawPolyline(points: pts)
    }

    private func computeDistance(points: [AppTrackPoint]) -> Double {
        guard points.count >= 2 else { return 0 }
        var total: Double = 0
        for i in 1..<points.count {
            let a = CLLocation(latitude: points[i-1].lat, longitude: points[i-1].lon)
            let b = CLLocation(latitude: points[i].lat, longitude: points[i].lon)
            total += b.distance(from: a)
        }
        return total
    }

    private func drawPolyline(points: [AppTrackPoint]) {
        mapView.removeOverlays(mapView.overlays)
        guard points.count >= 2 else { return }
        let coords = points.map { CLLocationCoordinate2D(latitude: $0.lat, longitude: $0.lon) }
        let line = MKPolyline(coordinates: coords, count: coords.count)
        mapView.addOverlay(line)
        mapView.delegate = self
        mapView.setVisibleMapRect(line.boundingMapRect, edgePadding: UIEdgeInsets(top: 20, left: 20, bottom: 20, right: 20), animated: false)
    }

    @objc private func exportTapped() {
        let pts = track.pointsArray.map {
            CLLocation(coordinate: .init(latitude: $0.lat, longitude: $0.lon),
                       altitude: $0.altitude,
                       horizontalAccuracy: 10,
                       verticalAccuracy: 10,
                       timestamp: $0.timestamp ?? Date())
        }
        let data = GPXExporter.export(trackName: track.name ?? "Track", points: pts)

        do {
            let safeName = track.name?.replacingOccurrences(of: "/", with: "-")
            let url = try FileHelpers.writeTempFile(data: data, fileName: "\(safeName ?? "Track").gpx")
            onExport(url)
        } catch {
            let alert = UIAlertController(title: "Export hiba", message: error.localizedDescription, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
        }
    }
}

extension TrackDetailViewController: MKMapViewDelegate {
    func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
        if let pl = overlay as? MKPolyline {
            let r = MKPolylineRenderer(polyline: pl)
            r.lineWidth = 4
            return r
        }
        return MKOverlayRenderer(overlay: overlay)
    }
}

