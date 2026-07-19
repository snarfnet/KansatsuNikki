import Foundation
import CoreLocation

/// 現在地の天気（WMOコード）と気温を Open-Meteo から取得。
/// 位置情報が使えない場合は静かに nil を返す（クラッシュさせない）。
@MainActor
final class WeatherService: NSObject, ObservableObject, CLLocationManagerDelegate {
    struct Result { let code: Int; let temperature: Double }

    private let manager = CLLocationManager()
    private var continuation: CheckedContinuation<CLLocation?, Never>?

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyKilometer
    }

    /// 天気を取得。失敗時は nil。
    func fetchCurrent() async -> Result? {
        guard let loc = await requestLocation() else { return nil }
        return await fetchWeather(lat: loc.coordinate.latitude, lon: loc.coordinate.longitude)
    }

    private func requestLocation() async -> CLLocation? {
        let status = manager.authorizationStatus
        if status == .denied || status == .restricted { return nil }
        if status == .notDetermined { manager.requestWhenInUseAuthorization() }
        return await withCheckedContinuation { (c: CheckedContinuation<CLLocation?, Never>) in
            self.continuation = c
            self.manager.requestLocation()
        }
    }

    private func fetchWeather(lat: Double, lon: Double) async -> Result? {
        let urlStr = "https://api.open-meteo.com/v1/forecast?latitude=\(lat)&longitude=\(lon)&current=temperature_2m,weather_code"
        guard let url = URL(string: urlStr) else { return nil }
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let decoded = try JSONDecoder().decode(OpenMeteoResponse.self, from: data)
            return Result(code: decoded.current.weather_code, temperature: decoded.current.temperature_2m)
        } catch {
            return nil
        }
    }

    // MARK: - CLLocationManagerDelegate
    nonisolated func locationManager(_ m: CLLocationManager, didUpdateLocations locs: [CLLocation]) {
        Task { @MainActor in
            self.continuation?.resume(returning: locs.first)
            self.continuation = nil
        }
    }
    nonisolated func locationManager(_ m: CLLocationManager, didFailWithError error: Error) {
        Task { @MainActor in
            self.continuation?.resume(returning: nil)
            self.continuation = nil
        }
    }
    nonisolated func locationManagerDidChangeAuthorization(_ m: CLLocationManager) {
        Task { @MainActor in
            let s = m.authorizationStatus
            if s == .authorizedWhenInUse || s == .authorizedAlways {
                m.requestLocation()
            } else if s == .denied || s == .restricted {
                self.continuation?.resume(returning: nil)
                self.continuation = nil
            }
        }
    }
}

private struct OpenMeteoResponse: Decodable {
    struct Current: Decodable { let temperature_2m: Double; let weather_code: Int }
    let current: Current
}
