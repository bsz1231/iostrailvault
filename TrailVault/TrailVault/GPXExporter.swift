//
//  Untitled.swift
//  TrailVault
//
//  Created by Blahut Szabolcs on 2026. 02. 07..
//
import Foundation
import CoreLocation

struct GPXExporter {
    static func export(trackName: String, points: [CLLocation]) -> Data {
        var xml = ""
        xml += #"<?xml version="1.0" encoding="UTF-8"?>"# + "\n"
        xml += #"<gpx version="1.1" creator="TrailVault" xmlns="http://www.topografix.com/GPX/1/1">"# + "\n"
        xml += "  <trk>\n"
        xml += "    <name>\(escape(trackName))</name>\n"
        xml += "    <trkseg>\n"

        let iso = ISO8601DateFormatter()
        iso.formatOptions = [.withInternetDateTime, .withFractionalSeconds]

        for p in points {
            let lat = p.coordinate.latitude
            let lon = p.coordinate.longitude
            let ele = p.altitude
            let time = iso.string(from: p.timestamp)

            xml += "      <trkpt lat=\"\(lat)\" lon=\"\(lon)\">\n"
            xml += "        <ele>\(ele)</ele>\n"
            xml += "        <time>\(time)</time>\n"
            xml += "      </trkpt>\n"
        }

        xml += "    </trkseg>\n"
        xml += "  </trk>\n"
        xml += "</gpx>\n"

        return Data(xml.utf8)
    }

    private static func escape(_ s: String) -> String {
        s.replacingOccurrences(of: "&", with: "&amp;")
         .replacingOccurrences(of: "<", with: "&lt;")
         .replacingOccurrences(of: ">", with: "&gt;")
         .replacingOccurrences(of: "\"", with: "&quot;")
         .replacingOccurrences(of: "'", with: "&apos;")
    }
}
