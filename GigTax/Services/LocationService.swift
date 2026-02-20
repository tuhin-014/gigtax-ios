import Foundation
import CoreLocation
import SwiftUI

@Observable
final class LocationService: NSObject, CLLocationManagerDelegate {
    private let locationManager = CLLocationManager()
    var isTracking = false
    var currentDistance: Double = 0
    var startTime: Date?
    var elapsedTime: TimeInterval = 0
    var routeLatitudes: [Double] = []
    var routeLongitudes: [Double] = []
    var currentLocation: CLLocation?
    var authorizationStatus: CLAuthorizationStatus = .notDetermined

    private var lastLocation: CLLocation?
    private var timer: Timer?

    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.allowsBackgroundLocationUpdates = true
        locationManager.pausesLocationUpdatesAutomatically = false
        locationManager.distanceFilter = 10
        authorizationStatus = locationManager.authorizationStatus
    }

    func requestPermission() {
        locationManager.requestAlwaysAuthorization()
    }

    func startTracking() {
        currentDistance = 0
        routeLatitudes = []
        routeLongitudes = []
        lastLocation = nil
        startTime = Date()
        elapsedTime = 0
        isTracking = true
        locationManager.startUpdatingLocation()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            guard let self, let start = self.startTime else { return }
            self.elapsedTime = Date().timeIntervalSince(start)
        }
    }

    func stopTracking() -> (distance: Double, latitudes: [Double], longitudes: [Double], startLat: Double, startLon: Double, endLat: Double, endLon: Double) {
        isTracking = false
        locationManager.stopUpdatingLocation()
        timer?.invalidate()
        timer = nil

        let startLat = routeLatitudes.first ?? 0
        let startLon = routeLongitudes.first ?? 0
        let endLat = routeLatitudes.last ?? 0
        let endLon = routeLongitudes.last ?? 0

        return (distance: currentDistance, latitudes: routeLatitudes, longitudes: routeLongitudes, startLat: startLat, startLon: startLon, endLat: endLat, endLon: endLon)
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard isTracking, let location = locations.last else { return }
        currentLocation = location

        if let last = lastLocation {
            let delta = location.distance(from: last)
            if delta > 5 {
                currentDistance += delta / 1609.344
                routeLatitudes.append(location.coordinate.latitude)
                routeLongitudes.append(location.coordinate.longitude)
            }
        } else {
            routeLatitudes.append(location.coordinate.latitude)
            routeLongitudes.append(location.coordinate.longitude)
        }
        lastLocation = location
    }

    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
        authorizationStatus = status
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        // Handle gracefully
    }

    var formattedElapsedTime: String {
        let hours = Int(elapsedTime) / 3600
        let minutes = (Int(elapsedTime) % 3600) / 60
        let seconds = Int(elapsedTime) % 60
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        }
        return String(format: "%d:%02d", minutes, seconds)
    }
}
