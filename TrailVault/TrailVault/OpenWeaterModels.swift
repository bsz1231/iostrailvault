//
//  Untitled.swift
//  TrailVault
//
//  Created by Blahut Szabolcs on 2026. 02. 07..
//
import Foundation

struct OWCurrentResponse: Codable {
    struct Main: Codable { let temp: Double; let humidity: Int }
    struct Weather: Codable { let main: String; let description: String; let icon: String }
    let dt: TimeInterval
    let name: String
    let main: Main
    let weather: [Weather]
}

struct OWForecastResponse: Codable {
    struct Item: Codable {
        let dt: TimeInterval
        let main: OWCurrentResponse.Main
        let weather: [OWCurrentResponse.Weather]
    }
    let list: [Item]
}
