//
//  ServerParameterParser.swift
//  MediationAdapters
//

import Foundation

/// Decodes any `Decodable` parameters type from a raw server-side JSON string — a GAM dashboard
/// credentials field, an Equativ console "Placement Info" payload, etc.
enum ServerParameterParser {
    /// Returns `nil` for malformed JSON or a payload missing a field the target type requires.
    static func parse<T: Decodable>(fromJSON rawParameter: String) -> T? {
        guard let data = rawParameter.data(using: .utf8) else { return nil }
        return try? JSONDecoder().decode(T.self, from: data)
    }
}

/// Interstitial placement parameters shared by every adapter that reads them from a raw
/// credentials JSON string: `articleUrl`, `widgetId`, and `installationKey` describe the same
/// placement identically across mediation partners.
struct InterstitialParameters: Decodable {
    let articleUrl: URL
    let widgetId: String
    let installationKey: String
}
