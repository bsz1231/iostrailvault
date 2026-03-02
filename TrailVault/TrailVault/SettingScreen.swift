//
//  Untitled.swift
//  TrailVault
//
//  Created by Blahut Szabolcs on 2026. 02. 07..
//
import SwiftUI

struct SettingsScreen: View {
    @AppStorage("units_km") private var useKm = true

    var body: some View {
        NavigationStack {
            Form {
                Toggle("Kilométer használata", isOn: $useKm)
                Text("Tipp: OpenWeather API kulcsot a WeatherService.swift fájlban add meg.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
            .navigationTitle("Beállítások")
        }
    }
}
