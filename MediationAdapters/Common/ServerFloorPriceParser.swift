//
//  ServerFloorPriceParser.swift
//  MediationAdapters
//

import Foundation

/// Floor price extracted from a server-side JSON parameters string (a GAM dashboard credentials
/// field, an Equativ console "Placement Info" payload, etc).
///
/// Shared across mediation adapters that need to read a server-side `pbf` value alongside the
/// publisher value coming from `TeadsAdapterSettings`.
enum ServerFloorPriceParser {
    // Decoded as Double so integer (`150`) and floating-point (`150.0`, `0.01`) JSON values are
    // both accepted. The value is passed through as-is: no rounding or truncation.
    private struct Payload: Decodable {
        let pbf: Double?
    }

    /// Parses the `pbf` floor price from a GAM dashboard JSON credentials string.
    /// Returns `nil` for missing input, malformed JSON, or a missing/non-numeric `pbf`.
    /// Fractional values are preserved (e.g. `0.01` → `0.01`).
    static func floorPrice(fromJSON json: String?) -> Double? {
        guard let data = json?.data(using: .utf8) else { return nil }
        return (try? JSONDecoder().decode(Payload.self, from: data))?.pbf
    }
}
