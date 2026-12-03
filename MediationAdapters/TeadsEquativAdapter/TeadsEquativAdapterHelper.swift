//
//  TeadsEquativAdapterHelper.swift
//  TeadsEquativAdapter
//

import Foundation
@_spi(Adapters) import TeadsSDK

/// Values Equativ reads off every adapter for reporting, plus error routing shared by the
/// per-format entry classes.
enum TeadsEquativAdapterHelper {
    /// Equativ's contract asks for the *mediated* SDK, which is Teads — not the host Equativ SDK.
    static let sdkName = "Teads"
    static let sdkVersion = Teads.sdkVersion
    static let adapterVersion = Teads.sdkVersion

    /// Wraps the `reason` carried by a placement `.failed` event, since Equativ's delegate only
    /// accepts an `NSError`.
    static func failureError(from data: [String: Any]?) -> Error {
        guard let reason = data?[TeadsAdPlacementEventPayloadKey.reason] as? String else {
            return TeadsAdapterErrorCode.loadError
        }
        return NSError(
            domain: TeadsAdapterErrorCode.errorDomain,
            code: TeadsAdapterErrorCode.loadError.errorCode,
            userInfo: [NSLocalizedDescriptionKey: reason, NSLocalizedFailureReasonErrorKey: reason]
        )
    }

    /// Whether a placement `.failed` event is a genuine no-fill.
    ///
    /// Equativ defines the flag narrowly — "YES if the ad could not be loaded because of
    /// 'no ad / no fill', NO for any other loading error" — so a fill timeout or a network error
    /// reports `false`, matching what the v7 adapter derives from `AdFailReason`.
    static func isNoFill(_ data: [String: Any]?) -> Bool {
        (data?[TeadsAdPlacementEventPayloadKey.errorCode] as? AdErrorCode) == .errorNotFilled
    }

    /// Runs `block` on the main thread. Equativ calls the mediation adapters from its own
    /// background/worker context, but the Combined SDK placements build a `WKWebView` and are
    /// `@MainActor`-isolated.
    ///
    /// Runs inline when already on the main thread, so a caller already on it (every unit test
    /// included) keeps its synchronous ordering — `DispatchQueue.main.async` would otherwise defer
    /// even a same-thread call to the next run loop turn.
    static func runOnMainThread(_ block: @escaping () -> Void) {
        if Thread.isMainThread {
            block()
        } else {
            DispatchQueue.main.async(execute: block)
        }
    }
}
