//
//  LocationManager.swift
//  TrailVault
//
//  Created by Blahut Szabolcs on 2026. 02. 07..
//
import Foundation
import CoreLocation
import Combine

final class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    enum RecordingState { case idle, recording, paused }

    @Published private(set) var authorization: CLAuthorizationStatus = .notDetermined
    @Published private(set) var lastLocation: CLLocation?
    @Published private(set) var state: RecordingState = .idle

    private let manager = CLLocationManager()
    private var pointsBuffer: [CLLocation] = []

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        manager.activityType = .fitness
        manager.distanceFilter = 5 // méter
    }

    func requestPermission() {
        manager.requestWhenInUseAuthorization()
    }

    func start() {
        pointsBuffer.removeAll()
        state = .recording
        manager.startUpdatingLocation()
    }

    func pause() {
        state = .paused
        manager.stopUpdatingLocation()
    }

    func resume() {
        state = .recording
        manager.startUpdatingLocation()
    }

    func stop() -> [CLLocation] {
        state = .idle
        manager.stopUpdatingLocation()
        return pointsBuffer
    }

    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
        DispatchQueue.main.async {
            self.authorization = status
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let loc = locations.last else { return }
        DispatchQueue.main.async {
            self.lastLocation = loc
            if self.state == .recording {
                self.pointsBuffer.append(loc)
            }
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("Location error:", error.localizedDescription)
    }
}
