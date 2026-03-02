#if canImport(GCDWebServer)
import Foundation
import GCDWebServer
import SQLite3
import UIKit

final class MBTilesServer {
    private let webServer = GCDWebServer()
    private var db: OpaquePointer?

    let port: UInt = 8080
    private(set) var isRunning = false

    deinit {
        stop()
        if db != nil { sqlite3_close(db) }
    }

    func start(mbtilesURL: URL) throws {
        guard !isRunning else { return }

        // Open SQLite
        if sqlite3_open(mbtilesURL.path, &db) != SQLITE_OK {
            throw NSError(domain: "MBTilesServer", code: 1, userInfo: [NSLocalizedDescriptionKey: "Could not open MBTiles DB"])
        }

        // Route: /tiles/{z}/{x}/{y}.png
        webServer.addHandler(
            forMethod: "GET",
            pathRegex: "^/tiles/(\\d+)/(\\d+)/(\\d+)\\.png$",
            request: GCDWebServerRequest.self
        ) { [weak self] request in
            guard let self, let db = self.db else {
                return GCDWebServerResponse(statusCode: 500)
            }

            guard
                let match = request.path.range(of: #"^/tiles/(\d+)/(\d+)/(\d+)\.png$"#, options: .regularExpression)
            else {
                return GCDWebServerResponse(statusCode: 404)
            }

            // Extract z/x/y from path
            let parts = request.path[match].split(separator: "/")
            // parts example: ["tiles","12","2203","1345.png"] -> last contains .png
            if parts.count < 4 { return GCDWebServerResponse(statusCode: 400) }

            let z = Int(parts[1]) ?? 0
            let x = Int(parts[2]) ?? 0
            let yStr = parts[3].replacingOccurrences(of: ".png", with: "")
            let y = Int(yStr) ?? 0

            // MBTiles uses TMS scheme (y flipped)
            let tmsY = (1 << z) - 1 - y

            if let data = self.readTilePNG(db: db, z: z, x: x, y: tmsY) {
                return GCDWebServerDataResponse(data: data, contentType: "image/png")
            } else {
                return GCDWebServerResponse(statusCode: 204) // no tile
            }
        }

        try webServer.start(options: [
            GCDWebServerOption_Port: port,
            GCDWebServerOption_BindToLocalhost: true,
            GCDWebServerOption_AutomaticallySuspendInBackground: false
        ])

        isRunning = true
    }

    func stop() {
        guard isRunning else { return }
        webServer.stop()
        isRunning = false
    }

    private func readTilePNG(db: OpaquePointer, z: Int, x: Int, y: Int) -> Data? {
        // Typical MBTiles schema: tiles(zoom_level, tile_column, tile_row, tile_data)
        let sql = """
        SELECT tile_data
        FROM tiles
        WHERE zoom_level = ? AND tile_column = ? AND tile_row = ?
        LIMIT 1;
        """
        var stmt: OpaquePointer?
        guard sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK else {
            return nil
        }
        defer { sqlite3_finalize(stmt) }

        sqlite3_bind_int(stmt, 1, Int32(z))
        sqlite3_bind_int(stmt, 2, Int32(x))
        sqlite3_bind_int(stmt, 3, Int32(y))

        guard sqlite3_step(stmt) == SQLITE_ROW else { return nil }

        guard let bytes = sqlite3_column_blob(stmt, 0) else { return nil }
        let length = Int(sqlite3_column_bytes(stmt, 0))
        return Data(bytes: bytes, count: length)
    }
}
#else
import Foundation
import SQLite3
import UIKit

final class MBTilesServer {
    private var db: OpaquePointer?
    let port: UInt = 8080
    private(set) var isRunning = false

    deinit {
        stop()
        if db != nil { sqlite3_close(db) }
    }

    enum ServerError: Error, LocalizedError {
        case webServerUnavailable
        var errorDescription: String? {
            "GCDWebServer is not available in this build. Add the GCDWebServer package or enable the target that includes it."
        }
    }

    func start(mbtilesURL: URL) throws {
        // Open SQLite just to validate the file, then immediately close.
        // We throw because the embedded web server dependency is missing.
        if sqlite3_open(mbtilesURL.path, &db) == SQLITE_OK {
            sqlite3_close(db)
            db = nil
        }
        throw ServerError.webServerUnavailable
    }

    func stop() {
        isRunning = false
    }
}
#endif


