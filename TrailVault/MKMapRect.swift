//
//  Untitled.swift
//  TrailVault
//
//  Created by Blahut Szabolcs on 2026. 02. 16..
//
import MapKit

func MKMapRectForCoordinateBounds(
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
