//
//  Untitled.swift
//  TrailVault
//
//  Created by Blahut Szabolcs on 2026. 02. 07..
//
import SwiftUI

struct TrackDetailUIKitScreen: View {
    let track: Track
    @State private var shareURL: URL?
    @State private var showShare = false

    var body: some View {
        TrackDetailViewControllerRepresentable(track: track) { url in
            shareURL = url
            showShare = true
        }
        .navigationTitle("Részletek")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showShare) {
            if let shareURL {
                ShareSheet(items: [shareURL])
            }
        }
    }
}

struct TrackDetailViewControllerRepresentable: UIViewControllerRepresentable {
    let track: Track
    let onExport: (URL) -> Void

    func makeUIViewController(context: Context) -> TrackDetailViewController {
        TrackDetailViewController(track: track, onExport: onExport)
    }

    func updateUIViewController(_ uiViewController: TrackDetailViewController, context: Context) {}
}
