//
//  TeadsNativeAdHost.swift
//  TeadsSwiftUISampleApp
//
//  Copyright © 2026 Teads. All rights reserved.
//

import SwiftUI
import TeadsSDK

/// Hosts a `TeadsNativeAdView` driven by `TeadsAdPlacementMediaNative`.
struct TeadsNativeAdHost: UIViewRepresentable {
    let pid: Int

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> UIView {
        let adView = makeAdView()

        let config = TeadsAdPlacementMediaConfig(
            pid: pid,
            articleUrl: SamplePID.articleURL
        )
        let placement: TeadsAdPlacementMediaNative? = Teads.createPlacement(with: config, delegate: context.coordinator)
        context.coordinator.placement = placement

        if let bindClosure = try? placement?.loadAd() {
            bindClosure(adView)
        }
        return adView
    }

    func updateUIView(_: UIView, context _: Context) {}

    /// The SDK fills only the subviews assigned to the outlets of `TeadsNativeAdView`,
    /// so build your layout and assign each element you want to show.
    private func makeAdView() -> TeadsNativeAdView {
        let adView = TeadsNativeAdView()

        let mediaView = TeadsMediaView(frame: .zero)

        let iconImageView = UIImageView()
        iconImageView.contentMode = .scaleAspectFit

        let titleLabel = UILabel()
        titleLabel.font = .systemFont(ofSize: 14, weight: .semibold)

        let contentLabel = UILabel()
        contentLabel.font = .systemFont(ofSize: 12)
        contentLabel.numberOfLines = 2

        let callToActionButton = UIButton(type: .system)
        callToActionButton.titleLabel?.font = .systemFont(ofSize: 14, weight: .semibold)
        callToActionButton.setContentHuggingPriority(.required, for: .horizontal)
        callToActionButton.setContentCompressionResistancePriority(.required, for: .horizontal)

        let labels = UIStackView(arrangedSubviews: [titleLabel, contentLabel])
        labels.axis = .vertical
        labels.spacing = 4

        let details = UIStackView(arrangedSubviews: [iconImageView, labels, callToActionButton])
        details.alignment = .center
        details.spacing = 8

        let stack = UIStackView(arrangedSubviews: [mediaView, details])
        stack.axis = .vertical
        stack.spacing = 8
        stack.translatesAutoresizingMaskIntoConstraints = false
        adView.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: adView.topAnchor),
            stack.leadingAnchor.constraint(equalTo: adView.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: adView.trailingAnchor),
            stack.bottomAnchor.constraint(equalTo: adView.bottomAnchor),
            details.heightAnchor.constraint(equalToConstant: 60),
            iconImageView.widthAnchor.constraint(equalToConstant: 48),
            iconImageView.heightAnchor.constraint(equalToConstant: 48),
        ])

        adView.mediaView = mediaView
        adView.iconImageView = iconImageView
        adView.titleLabel = titleLabel
        adView.contentLabel = contentLabel
        adView.callToActionButton = callToActionButton
        return adView
    }

    final class Coordinator: NSObject, TeadsAdPlacementEventsDelegate {
        var placement: TeadsAdPlacementMediaNative?

        func adPlacement(
            _: (any TeadsAdPlacementIdentifiable)?,
            didEmitEvent event: TeadsAdPlacementEventName,
            data _: [String: Any]?
        ) {
            switch event {
                case .ready: print("Teads Native ad ready")
                case .viewed: print("Teads Native ad viewed")
                case .clicked: print("Teads Native ad clicked")
                case .failed: print("Teads Native ad failed")
                default: break
            }
        }
    }
}
