//
//  TeadsRecommendationsView.swift
//  TeadsSwiftUISampleApp
//
//  Copyright © 2026 Teads. All rights reserved.
//

import Combine
import SafariServices
import SwiftUI
import TeadsSDK
import WebKit

/// SwiftUI view for Recommendations placements, which return raw recommendation items
/// rather than a ready-made view. Handles the async load lifecycle and renders each
/// recommendation through a custom item builder.
struct TeadsRecommendationsView<ItemContent: View>: View {
    private let config: any TeadsAdPlacementRecommendationsConfig
    private let delegate: TeadsAdPlacementEventsDelegate?
    private let itemBuilder: (OBRecommendation, @escaping () -> Void) -> ItemContent

    @State private var placement: TeadsAdPlacementRecommendations?
    @State private var recommendations: [OBRecommendation] = []
    @State private var isLoading = true
    @State private var hasError = false
    @State private var errorMessage: String?
    @State private var destination: ClickDestination?

    init(
        config: any TeadsAdPlacementRecommendationsConfig,
        delegate: TeadsAdPlacementEventsDelegate? = nil,
        @ViewBuilder itemContent: @escaping (OBRecommendation, @escaping () -> Void) -> ItemContent
    ) {
        self.config = config
        self.delegate = delegate
        itemBuilder = itemContent
    }

    var body: some View {
        Group {
            if hasError {
                statusView(systemImage: "exclamationmark.triangle", title: "Failed to load recommendations", detail: errorMessage)
            } else if isLoading {
                VStack(spacing: 8) {
                    ProgressView()
                    Text("Loading recommendations…")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding()
                .frame(maxWidth: .infinity)
                .onAppear { loadRecommendations() }
            } else if recommendations.isEmpty {
                statusView(systemImage: "doc.text", title: "No recommendations available", detail: nil)
            } else {
                VStack(spacing: 12) {
                    ForEach(recommendations, id: \.url) { recommendation in
                        itemBuilder(recommendation) {
                            handleClick(recommendation)
                        }
                        .background(RecommendationViewabilityTracker(recommendation: recommendation))
                    }
                }
            }
        }
        .sheet(item: $destination) { destination in
            switch destination {
            case let .paid(url):
                SafariView(url: url).ignoresSafeArea()
            case let .organic(url):
                ArticleWebView(url: url)
            }
        }
    }

    private func statusView(systemImage: String, title: String, detail: String?) -> some View {
        VStack(spacing: 8) {
            Image(systemName: systemImage)
                .foregroundStyle(.secondary)
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            if let detail {
                Text(detail)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }

    private func loadRecommendations() {
        let placement = TeadsAdPlacementRecommendations(config, delegate: delegate)
        self.placement = placement
        placement.loadAd { response in
            DispatchQueue.main.async {
                isLoading = false
                if let error = response.error {
                    hasError = true
                    errorMessage = error.localizedDescription
                } else {
                    recommendations = response.recommendations
                }
            }
        }
    }

    private func handleClick(_ recommendation: OBRecommendation) {
        guard let placement else { return }
        // For organic links getUrl reports the click, so only call it after the tap
        guard let url = TeadsAdPlacementRecommendations.getUrl(recommendation) else { return }
        delegate?.adPlacement(placement, didEmitEvent: .clicked, data: ["url": url.absoluteString])

        // Paid: open in SFSafariViewController. Organic: open in the app.
        destination = recommendation.isPaidLink ? .paid(url) : .organic(url)
    }
}

private enum ClickDestination: Identifiable {
    case paid(URL)
    case organic(URL)

    var id: String {
        switch self {
        case let .paid(url): "paid-\(url.absoluteString)"
        case let .organic(url): "organic-\(url.absoluteString)"
        }
    }
}

private struct SafariView: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context _: Context) -> SFSafariViewController {
        SFSafariViewController(url: url)
    }

    func updateUIViewController(_: SFSafariViewController, context _: Context) {}
}

/// Minimal in-app screen for organic recommendations. Replace it with your own article screen.
private struct ArticleWebView: UIViewRepresentable {
    let url: URL

    func makeUIView(context _: Context) -> WKWebView {
        let webView = WKWebView()
        // Open the url as is, without any escaping or decoding
        webView.load(URLRequest(url: url))
        return webView
    }

    func updateUIView(_: WKWebView, context _: Context) {}
}

/// Clear view placed behind each item so the SDK can track when the item is on screen.
/// Required for accurate impression reporting.
private struct RecommendationViewabilityTracker: UIViewRepresentable {
    let recommendation: OBRecommendation

    func makeUIView(context _: Context) -> TrackingView {
        TrackingView(recommendation: recommendation)
    }

    func updateUIView(_: TrackingView, context _: Context) {}

    final class TrackingView: UIView {
        private let recommendation: OBRecommendation
        private var isViewabilityConfigured = false

        init(recommendation: OBRecommendation) {
            self.recommendation = recommendation
            super.init(frame: .zero)
            isUserInteractionEnabled = false
        }

        @available(*, unavailable)
        required init?(coder _: NSCoder) { fatalError("init(coder:) is not supported") }

        override func didMoveToWindow() {
            super.didMoveToWindow()
            configureViewability()
        }

        override func layoutSubviews() {
            super.layoutSubviews()
            configureViewability()
        }

        /// Call the SDK once the view is on screen with its final size.
        private func configureViewability() {
            guard !isViewabilityConfigured, window != nil, !bounds.isEmpty else { return }
            isViewabilityConfigured = true
            TeadsAdPlacementRecommendations.configureViewabilityPerListing(for: self, withRec: recommendation)
        }
    }
}

extension TeadsRecommendationsView where ItemContent == DefaultRecommendationItemContent {
    init(
        config: any TeadsAdPlacementRecommendationsConfig,
        delegate: TeadsAdPlacementEventsDelegate? = nil
    ) {
        self.init(config: config, delegate: delegate) { recommendation, onClick in
            DefaultRecommendationItemContent(recommendation: recommendation, onClick: onClick)
        }
    }
}

/// Default recommendation card. Publishers can supply their own item builder instead.
struct DefaultRecommendationItemContent: View {
    let recommendation: OBRecommendation
    let onClick: () -> Void

    @Environment(\.openURL) private var openURL

    private let cardPadding: CGFloat = 12
    private let thumbnailSize = CGSize(width: 80, height: 60)
    private let disclosureSize: CGFloat = 30

    var body: some View {
        Button {
            onClick()
        } label: {
            HStack(spacing: 12) {
                AsyncImage(url: recommendation.image?.url) { image in
                    image.resizable().scaledToFill()
                } placeholder: {
                    Color(.systemGray4)
                        .overlay(Image(systemName: "photo").foregroundStyle(.secondary))
                }
                .frame(width: thumbnailSize.width, height: thumbnailSize.height)
                .clipShape(RoundedRectangle(cornerRadius: 8))

                VStack(alignment: .leading, spacing: 4) {
                    if let content = recommendation.content {
                        Text(content)
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .lineLimit(2)
                            .foregroundStyle(.primary)
                    }
                    if let source = recommendation.source {
                        Text(source)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer()
            }
            .padding(cardPadding)
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color(.systemGray5), lineWidth: 1))
        }
        .buttonStyle(.plain)
        .overlay(alignment: .topLeading) {
            if recommendation.shouldDisplayDisclosureIcon() {
                disclosureButton
                    .padding(.top, cardPadding)
                    .padding(.leading, cardPadding + thumbnailSize.width - disclosureSize)
            }
        }
    }

    /// Paid recommendations must show a clickable disclosure icon over the thumbnail.
    private var disclosureButton: some View {
        Button {
            if let url = recommendation.disclosure?.clickUrl.flatMap(URL.init(string:)) {
                openURL(url)
            }
        } label: {
            AsyncImage(url: recommendation.disclosure?.imageUrl.flatMap(URL.init(string:))) { image in
                image.resizable().scaledToFit()
            } placeholder: {
                Color.clear
            }
            .frame(width: disclosureSize, height: disclosureSize)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Ad information")
    }
}
