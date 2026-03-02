//
//  Untitled.swift
//  TrailVault
//
//  Created by Blahut Szabolcs on 2026. 02. 07..
//
import Foundation
import CoreLocation

struct GPXTrack {
    var name: String = "Imported Track"
    var points: [CLLocation] = []
}

final class GPXParser: NSObject, XMLParserDelegate {
    private var currentElement = ""
    private var currentLat: Double?
    private var currentLon: Double?
    private var currentEle: Double = 0
    private var currentTime: Date?

    private var dateFormatter: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return f
    }()

    private var track = GPXTrack()
    private var foundCharacters = ""

    func parse(data: Data) throws -> GPXTrack {
        track = GPXTrack()
        let parser = XMLParser(data: data)
        parser.delegate = self
        if !parser.parse() {
            throw parser.parserError ?? NSError(domain: "GPXParser", code: -1)
        }
        return track
    }

    func parse(url: URL) throws -> GPXTrack {
        let data = try Data(contentsOf: url)
        return try parse(data: data)
    }

    func parser(_ parser: XMLParser, didStartElement elementName: String,
                namespaceURI: String?, qualifiedName qName: String?,
                attributes attributeDict: [String : String]) {
        currentElement = elementName
        foundCharacters = ""

        if elementName == "trkpt" {
            currentLat = Double(attributeDict["lat"] ?? "")
            currentLon = Double(attributeDict["lon"] ?? "")
            currentEle = 0
            currentTime = nil
        }
    }

    func parser(_ parser: XMLParser, foundCharacters string: String) {
        foundCharacters += string
    }

    func parser(_ parser: XMLParser, didEndElement elementName: String,
                namespaceURI: String?, qualifiedName qName: String?) {
        let text = foundCharacters.trimmingCharacters(in: .whitespacesAndNewlines)

        if elementName == "name", track.name == "Imported Track", !text.isEmpty {
            track.name = text
        }

        if elementName == "ele" {
            currentEle = Double(text) ?? 0
        }

        if elementName == "time" {
            // próbál fractional, ha nem megy, sima
            if let d = dateFormatter.date(from: text) {
                currentTime = d
            } else {
                let f2 = ISO8601DateFormatter()
                currentTime = f2.date(from: text)
            }
        }

        if elementName == "trkpt" {
            if let lat = currentLat, let lon = currentLon {
                let time = currentTime ?? Date()
                let loc = CLLocation(coordinate: .init(latitude: lat, longitude: lon),
                                     altitude: currentEle,
                                     horizontalAccuracy: 10,
                                     verticalAccuracy: 10,
                                     timestamp: time)
                track.points.append(loc)
            }
        }
    }
}

