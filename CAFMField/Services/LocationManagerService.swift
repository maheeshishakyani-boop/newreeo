////
////  LocationManagerService.swift
////  CAFMField
////
////  Location: Services/LocationManagerService.swift
////
//
//import Foundation
//import CoreLocation
//import Combine
//
//class LocationManagerService: NSObject, ObservableObject, CLLocationManagerDelegate {
//    static let shared = LocationManagerService()
//
//    private let manager = CLLocationManager()
//
//    @Published var currentLocation: CLLocationCoordinate2D?
//    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined
//    @Published var locationError: String?
//
//    private var locationCompletion: ((CLLocationCoordinate2D?) -> Void)?
//
//    private override init() {
//        super.init()
//        manager.delegate = self
//        manager.desiredAccuracy = kCLLocationAccuracyBest
//        manager.distanceFilter = 10
//        authorizationStatus = manager.authorizationStatus
//    }
//
//    // MARK: - Public API
//
//    func requestPermission() {
//        manager.requestWhenInUseAuthorization()
//    }
//
//    func startUpdating() {
//        requestPermissionIfNeeded()
//        manager.startUpdatingLocation()
//    }
//
//    func stopUpdating() {
//        manager.stopUpdatingLocation()
//    }
//
//    func requestCurrentLocation(completion: @escaping (CLLocationCoordinate2D?) -> Void) {
//        locationCompletion = completion
//        requestPermissionIfNeeded()
//        manager.requestLocation()
//    }
//
//    func getCurrentLocation() async -> CLLocationCoordinate2D? {
//        await withCheckedContinuation { continuation in
//            requestCurrentLocation { coord in
//                continuation.resume(returning: coord)
//            }
//        }
//    }
//
//    // MARK: - CLLocationManagerDelegate
//
//    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
//        guard let location = locations.last else { return }
//        DispatchQueue.main.async {
//            self.currentLocation = location.coordinate
//            self.locationError = nil
//        }
//        if let completion = locationCompletion {
//            completion(location.coordinate)
//            locationCompletion = nil
//        }
//    }
//
//    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
//        DispatchQueue.main.async {
//            self.locationError = error.localizedDescription
//        }
//        if let completion = locationCompletion {
//            completion(nil)
//            locationCompletion = nil
//        }
//    }
//
//    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
//        DispatchQueue.main.async {
//            self.authorizationStatus = manager.authorizationStatus
//        }
//        switch manager.authorizationStatus {
//        case .authorizedWhenInUse, .authorizedAlways:
//            manager.startUpdatingLocation()
//        case .denied, .restricted:
//            DispatchQueue.main.async {
//                self.locationError = "Location access denied. Enable it in Settings."
//            }
//        default:
//            break
//        }
//    }
//
//    // MARK: - Helpers
//
//    private func requestPermissionIfNeeded() {
//        if manager.authorizationStatus == .notDetermined {
//            manager.requestWhenInUseAuthorization()
//        }
//    }
//
//    static func distance(from: CLLocationCoordinate2D, to: CLLocationCoordinate2D) -> Double {
//        let loc1 = CLLocation(latitude: from.latitude, longitude: from.longitude)
//        let loc2 = CLLocation(latitude: to.latitude, longitude: to.longitude)
//        return loc1.distance(from: loc2)
//    }
//}
import Foundation
import CoreLocation
import Combine

// MARK: - LocationManagerService
// KEY FIX: We now cache the last known location in UserDefaults so that
// going back to the detail view and returning to the map doesn't lose the
// previously set location. This is critical for simulator testing where
// you manually set a custom location — the service retains it.
class LocationManagerService: NSObject, ObservableObject, CLLocationManagerDelegate {
    static let shared = LocationManagerService()

    private let manager = CLLocationManager()

    // UserDefaults keys for persisting last location
    private let kLastLat = "tech_last_lat"
    private let kLastLng = "tech_last_lng"
    private let kLastLocTime = "tech_last_loc_time"

    @Published var currentLocation: CLLocationCoordinate2D?
    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined
    @Published var locationError: String?

    /// How long (seconds) a cached location remains valid. 300 = 5 minutes.
    /// This means if the GPS doesn't update for 5 min we still use the last known value.
    private let cacheValiditySeconds: TimeInterval = 300

    private var locationCompletion: ((CLLocationCoordinate2D?) -> Void)?

    private override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        manager.distanceFilter = 5  // update every 5m (was 10m — more responsive)
        authorizationStatus = manager.authorizationStatus

        // Restore the last cached location immediately so callers have something
        // useful before the GPS warms up (or when using simulator custom locations)
        restoreCachedLocation()
    }

    // MARK: - Public API

    func requestPermission() {
        manager.requestWhenInUseAuthorization()
    }

    func startUpdating() {
        requestPermissionIfNeeded()
        manager.startUpdatingLocation()
    }

    func stopUpdating() {
        manager.stopUpdatingLocation()
    }

    func requestCurrentLocation(completion: @escaping (CLLocationCoordinate2D?) -> Void) {
        // If we already have a very recent location, return it immediately
        if let loc = currentLocation, hasFreshCachedLocation() {
            completion(loc)
            return
        }
        locationCompletion = completion
        requestPermissionIfNeeded()
        manager.requestLocation()
    }

    func getCurrentLocation() async -> CLLocationCoordinate2D? {
        await withCheckedContinuation { continuation in
            requestCurrentLocation { coord in
                continuation.resume(returning: coord)
            }
        }
    }

    // MARK: - CLLocationManagerDelegate

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }

        let coord = location.coordinate
        DispatchQueue.main.async {
            self.currentLocation = coord
            self.locationError = nil
        }

        // Persist to UserDefaults
        cacheLocation(coord)

        if let completion = locationCompletion {
            completion(coord)
            locationCompletion = nil
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        DispatchQueue.main.async {
            self.locationError = error.localizedDescription
        }
        // Don't nil out currentLocation on failure — keep the last known value
        if let completion = locationCompletion {
            // Return cached location if available, nil otherwise
            completion(currentLocation)
            locationCompletion = nil
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        DispatchQueue.main.async {
            self.authorizationStatus = manager.authorizationStatus
        }
        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            manager.startUpdatingLocation()
        case .denied, .restricted:
            DispatchQueue.main.async {
                self.locationError = "Location access denied. Enable it in Settings."
            }
        default:
            break
        }
    }

    // MARK: - Cache Helpers

    private func cacheLocation(_ coord: CLLocationCoordinate2D) {
        UserDefaults.standard.set(coord.latitude, forKey: kLastLat)
        UserDefaults.standard.set(coord.longitude, forKey: kLastLng)
        UserDefaults.standard.set(Date().timeIntervalSinceReferenceDate, forKey: kLastLocTime)
    }

    private func restoreCachedLocation() {
        let lat = UserDefaults.standard.double(forKey: kLastLat)
        let lng = UserDefaults.standard.double(forKey: kLastLng)

        // lat/lng default to 0.0 if not set — ignore (0,0) which is in the ocean
        guard lat != 0 || lng != 0 else { return }
        guard hasFreshCachedLocation() else { return }

        currentLocation = CLLocationCoordinate2D(latitude: lat, longitude: lng)
    }

    private func hasFreshCachedLocation() -> Bool {
        let savedTime = UserDefaults.standard.double(forKey: kLastLocTime)
        guard savedTime > 0 else { return false }
        let age = Date().timeIntervalSinceReferenceDate - savedTime
        return age < cacheValiditySeconds
    }

    // MARK: - Helpers

    private func requestPermissionIfNeeded() {
        if manager.authorizationStatus == .notDetermined {
            manager.requestWhenInUseAuthorization()
        }
    }

    static func distance(from: CLLocationCoordinate2D, to: CLLocationCoordinate2D) -> Double {
        let loc1 = CLLocation(latitude: from.latitude, longitude: from.longitude)
        let loc2 = CLLocation(latitude: to.latitude, longitude: to.longitude)
        return loc1.distance(from: loc2)
    }
}
