//
//  TeadsSASAdapterHelper.swift
//  TeadsSASAdapter
//
//  Created by Jérémy Grosjean on 06/11/2020.
//

import TeadsSDK
import UIKit

// The class itself is deliberately not marked `@available(*, deprecated)`: its internal members
// are used across this module, so the attribute would only produce warnings in our own build. The
// two publisher-facing methods below carry it, which is what reaches integrators.

/// Helpers for passing Teads settings to Smart Display SDK 7 through SAS keywords.
///
/// - warning: Deprecated along with the rest of `TeadsSASAdapter`. Equativ has moved to Display SDK
/// 8; this adapter targets the previous generation, Smart Display SDK 7. It receives no further
/// updates — critical fixes only, at the team's discretion. Migrate to the `TeadsEquativAdapter`
/// pod, which targets Equativ Display SDK 8. The two pods cannot be installed in the same target:
/// both Equativ SDK generations vendor a framework named `SASDisplayKit`.
@objc public final class TeadsSASAdapterHelper: NSObject {
    @available(*, deprecated, message: "Migrate to the TeadsEquativAdapter pod (Equativ Display SDK 8). Equativ v8 passes placement configuration through the console insertion, so no keyword plumbing is needed.")
    @objc public static func teadsAdSettingsToString(adSettings: TeadsAdapterSettings) -> String? {
        guard let adSettingsEscapedString = adSettings.escapedString else {
            return nil
        }
        return "teadsAdSettingsKey=\(adSettingsEscapedString)"
    }

    @available(*, deprecated, message: "Migrate to the TeadsEquativAdapter pod (Equativ Display SDK 8). Equativ v8 passes placement configuration through the console insertion, so no keyword plumbing is needed.")
    @objc public static func concatAdSettingsToKeywords(keywordsStrings: String, adSettings: TeadsAdapterSettings) -> String {
        if let adSettingsStrings = teadsAdSettingsToString(adSettings: adSettings) {
            return "\(keywordsStrings);\(adSettingsStrings)"
        }
        return keywordsStrings
    }

    static func stringToAdSettings(adSettingsString: String?) -> TeadsAdapterSettings? {
        if let adSettingsString = adSettingsString?.removingPercentEncoding?.data(using: .utf8) {
            return try? JSONDecoder().decode(TeadsAdapterSettings.self, from: adSettingsString)
        }
        return nil
    }
}

extension TeadsAdapterSettings {
    var escapedString: String? {
        if let data = try? JSONEncoder().encode(self), let adSettingsString = String(data: data, encoding: .utf8) {
            return adSettingsString.addingPercentEncoding(withAllowedCharacters: .urlUserAllowed)
        }
        return nil
    }
}

struct ServerParameter: Codable {
    var placementId: Int?
    var teadsAdSettingsKey: String?

    static func instance(from serverParameterString: String) -> Self? {
        guard let data = serverParameterString.data(using: .utf8) else {
            return nil
        }
        return try? JSONDecoder().decode(Self.self, from: data)
    }

    var adSettings: TeadsAdapterSettings {
        TeadsSASAdapterHelper.stringToAdSettings(adSettingsString: teadsAdSettingsKey) ?? TeadsAdapterSettings()
    }
}
