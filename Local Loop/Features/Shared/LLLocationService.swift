import CoreLocation
import Foundation

@MainActor
protocol LLLocationService {
    var authorizationStatus: CLAuthorizationStatus { get }
    func requestAuthorizationIfNeeded() async
    func requestCurrentLocation() async -> CLLocation?
}

@MainActor
final class LLCoreLocationService: NSObject, LLLocationService {
    private let manager = CLLocationManager()

    private var authorizationContinuation: CheckedContinuation<Void, Never>?
    private var locationContinuation: CheckedContinuation<CLLocation?, Never>?

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyKilometer
    }

    var authorizationStatus: CLAuthorizationStatus {
        manager.authorizationStatus
    }

    func requestAuthorizationIfNeeded() async {
        switch manager.authorizationStatus {
        case .notDetermined:
#if os(iOS)
            guard Bundle.main.object(forInfoDictionaryKey: "NSLocationWhenInUseUsageDescription") != nil else {
                return
            }
            await withCheckedContinuation { continuation in
                authorizationContinuation = continuation
                manager.requestWhenInUseAuthorization()
            }
#endif
        default:
            return
        }
    }

    func requestCurrentLocation() async -> CLLocation? {
        let status = manager.authorizationStatus
        guard isAuthorized(status) else {
            return nil
        }

        return await withCheckedContinuation { continuation in
            locationContinuation = continuation
            manager.requestLocation()
        }
    }

    private func isAuthorized(_ status: CLAuthorizationStatus) -> Bool {
        switch status {
        case .authorizedAlways:
            return true
#if os(iOS)
        case .authorizedWhenInUse:
            return true
#endif
        default:
            return false
        }
    }
}

extension LLCoreLocationService: CLLocationManagerDelegate {
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorizationContinuation?.resume()
        authorizationContinuation = nil
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        locationContinuation?.resume(returning: locations.last)
        locationContinuation = nil
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        locationContinuation?.resume(returning: nil)
        locationContinuation = nil
    }
}
