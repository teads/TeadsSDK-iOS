//
//  TeadsEquativInterstitialAdapter.swift
//  TeadsEquativAdapter
//

import SASDisplayKit
@_spi(Adapters) import TeadsSDK
import UIKit

/// Equativ Display SDK 8 mediation adapter serving Teads interstitials.
///
/// The Equativ SDK instantiates this class reflectively from the "Adapter Class" field of an
/// "In-App Mediation Custom Adapter" insertion, so the `@objc` name is part of the console
/// contract and the class needs a no-argument initializer.
///
/// Backed by the Combined SDK placement, matching the AdMob interstitial adapter rather than the
/// Classic InRead path the v7 ``TeadsSASBannerAdapter`` uses.
@objc(TeadsEquativInterstitialAdapter)
public final class TeadsEquativInterstitialAdapter: NSObject, SASMediationInterstitialAdapter {
    @objc public weak var delegate: SASMediationInterstitialAdapterDelegate?

    @objc public let sdkName = TeadsEquativAdapterHelper.sdkName
    @objc public let sdkVersion = TeadsEquativAdapterHelper.sdkVersion
    @objc public let adapterVersion = TeadsEquativAdapterHelper.adapterVersion

    var placement: TeadsAdPlacementInterstitial?

    /// Overridden by tests to capture the `TeadsAdPlacementInterstitialConfig` a load actually
    /// constructs, rather than only observing pass/fail through the delegate.
    var placementFactory: (TeadsAdPlacementInterstitialConfig, TeadsAdPlacementEventsDelegate?) -> TeadsAdPlacementInterstitial =
        TeadsAdPlacementInterstitial.init

    enum InterstitialState {
        case loading
        case loaded
        /// Failed after loading (e.g. ad TTL expired before show). Equativ ignores pre-show failures,
        /// so this is held and reported when Equativ calls `show`.
        case failedToShow(Error)
        case shown
        /// Reached once Equativ has been told the ad closed. A `.failed` arriving after this
        /// (e.g. the placement's own teardown) is stale and must not be reported as a show failure.
        case dismissed
    }

    private var state: InterstitialState = .loading

    @objc public func loadAd(withServerSideParameters serverSideParameters: String, clientSideParameters _: [String: Any]?) {
        // Equativ may call this from a background thread, but invalidating/constructing a
        // placement builds a `WKWebView` and needs the main thread it's isolated to. Everything
        // that touches `state`/`placement` runs in a single hop so a `show()` racing in on the
        // main thread can't observe them mid-transition between the old and new load.
        TeadsEquativAdapterHelper.runOnMainThread { [weak self] in
            guard let self else { return }

            placement?.invalidate()
            placement = nil

            guard let parameters: InterstitialParameters = ServerParameterParser.parse(fromJSON: serverSideParameters) else {
                // A misconfigured insertion is not a Teads no-fill: reporting it as one would
                // blame Teads for a console mistake. noFill: false lets Equativ continue its
                // waterfall.
                delegate?.mediationInterstitialAdapter(self, didFailToLoadWithError: TeadsAdapterErrorCode.serverParameterError, noFill: false)
                return
            }

            let config = TeadsAdPlacementInterstitialConfig(
                articleUrl: parameters.articleUrl,
                widgetId: parameters.widgetId,
                installationKey: parameters.installationKey,
                floorPrice: ServerFloorPriceParser.floorPrice(fromJSON: serverSideParameters)
            )

            state = .loading
            placement = placementFactory(config, self)
            placement?.loadAd()
        }
    }

    @objc public func show(withModalParentViewController modalParentViewController: UIViewController) {
        TeadsEquativAdapterHelper.runOnMainThread { [weak self] in
            guard let self else { return }

            if case let .failedToShow(error) = state {
                state = .shown
                delegate?.mediationInterstitialAdapter(self, didFailToShowWithError: error)
                return
            }

            state = .shown
            guard let placement, placement.isReady else {
                delegate?.mediationInterstitialAdapter(self, didFailToShowWithError: TeadsAdapterErrorCode.loadError)
                return
            }
            placement.show(from: modalParentViewController)
        }
    }
}

// MARK: - TeadsFullScreenEventsDelegate

extension TeadsEquativInterstitialAdapter: TeadsFullScreenEventsDelegate {
    public func adPlacement(
        _ emittingPlacement: TeadsAdPlacementIdentifiable?,
        didEmitEvent event: TeadsAdPlacementEventName,
        data: [String: Any]?
    ) {
        // `loadAd` invalidates and replaces `placement` before the old one is guaranteed to have
        // stopped emitting; ignore anything still arriving from a placement we've moved past.
        guard (emittingPlacement as? TeadsAdPlacementInterstitial) === placement else { return }

        switch event {
            // Resolve on `.loaded` (real fill), not `.ready` (widget alive only) — once we report a
            // load, Equativ has no way back to a load failure.
            case .loaded:
                guard case .loading = state else { return }
                state = .loaded
                delegate?.mediationInterstitialAdapterDidLoadAd(self)

            case .failed:
                let error = TeadsEquativAdapterHelper.failureError(from: data)
                switch state {
                    case .shown:
                        delegate?.mediationInterstitialAdapter(self, didFailToShowWithError: error)
                    case .loaded:
                        state = .failedToShow(error)
                    case .loading:
                        delegate?.mediationInterstitialAdapter(
                            self,
                            didFailToLoadWithError: error,
                            noFill: TeadsEquativAdapterHelper.isNoFill(data)
                        )
                    case .failedToShow, .dismissed:
                        break
                }

            case .clicked:
                delegate?.mediationInterstitialAdapterDidReceiveAdClickEvent(self)

            default:
                break
        }
    }

    public func fullScreenPlacement(
        _ emittingPlacement: TeadsAdPlacementIdentifiable?,
        didEmitEvent event: TeadsFullScreenEventName,
        data _: [String: Any]?
    ) {
        guard (emittingPlacement as? TeadsAdPlacementInterstitial) === placement else { return }

        switch event {
            // Equativ counts the impression off this callback — it must fire on presentation.
            case .presented:
                delegate?.mediationInterstitialAdapterDidShow(self)

            case .dismissed:
                state = .dismissed
                placement = nil
                delegate?.mediationInterstitialAdapterDidClose(self)

            case .willPresent, .willDismiss:
                break

            @unknown default:
                break
        }
    }
}

// MARK: - AdapterIntegrationProviding

@_spi(Adapters)
extension TeadsEquativInterstitialAdapter: AdapterIntegrationProviding {
    public var adapterIntegrationType: TeadsAdapterIntegrationType {
        .equativ
    }
}
