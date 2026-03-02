//
//  Untitled.swift
//  TrailVault
//
//  Created by Blahut Szabolcs on 2026. 02. 07..
//
import Foundation

final class WeatherService {
    enum WError: Error { case badURL, badResponse }

    private let apiKey: String = "YOUR_OPENWEATHER_API_KEY" // TODO: Replace with your OpenWeather API key or load securely from configuration

    func fetchCurrent(lat: Double, lon: Double) async throws -> OWCurrentResponse {
        var comps = URLComponents(string: "https://api.openweathermap.org/data/2.5/weather")
        comps?.queryItems = [
            .init(name: "lat", value: "\(lat)"),
            .init(name: "lon", value: "\(lon)"),
            .init(name: "appid", value: apiKey),
            .init(name: "units", value: "metric"),
            .init(name: "lang", value: "hu")
        ]
        guard let url = comps?.url else { throw WError.badURL }
        let (data, resp) = try await URLSession.shared.data(from: url)
        guard (resp as? HTTPURLResponse)?.statusCode == 200 else { throw WError.badResponse }
        return try JSONDecoder().decode(OWCurrentResponse.self, from: data)
    }

    func fetchForecast(lat: Double, lon: Double) async throws -> OWForecastResponse {
        var comps = URLComponents(string: "https://api.openweathermap.org/data/2.5/forecast")
        comps?.queryItems = [
            .init(name: "lat", value: "\(lat)"),
            .init(name: "lon", value: "\(lon)"),
            .init(name: "appid", value: apiKey),
            .init(name: "units", value: "metric"),
            .init(name: "lang", value: "hu")
        ]
        guard let url = comps?.url else { throw WError.badURL }
        let (data, resp) = try await URLSession.shared.data(from: url)
        guard (resp as? HTTPURLResponse)?.statusCode == 200 else { throw WError.badResponse }
        return try JSONDecoder().decode(OWForecastResponse.self, from: data)
    }
}
