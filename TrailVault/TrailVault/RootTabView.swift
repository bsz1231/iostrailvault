//
//  Untitled 2.swift
//  TrailVault
//
//  Created by Blahut Szabolcs on 2026. 02. 07..
//
import SwiftUI

struct RootTabView: View {
    var body: some View {
        TabView {
            MapScreen()
                .tabItem { Label("Térkép", systemImage: "map") }

            TracksListScreen()
                .tabItem { Label("Trackek", systemImage: "list.bullet") }

            WeatherScreen()
                .tabItem { Label("Időjárás", systemImage: "cloud.sun") }

            SettingsScreen()
                .tabItem { Label("Beáll.", systemImage: "gear") }
        }
    }
}
