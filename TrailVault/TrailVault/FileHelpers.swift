//
//  Untitled.swift
//  TrailVault
//
//  Created by Blahut Szabolcs on 2026. 02. 07..
//
import Foundation

enum FileHelpers {
    static func documentsURL() -> URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
    }

    static func writeTempFile(data: Data, fileName: String) throws -> URL {
        let url = documentsURL().appendingPathComponent(fileName)
        try data.write(to: url, options: [.atomic])
        return url
    }
}
