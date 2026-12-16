import SwiftUI

struct LiveView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @AppStorage(SettingsKeys.openLinksBehavior) private var openLinksBehaviorRaw = LinkOpenBehavior.inAppBrowser.rawValue

    @State private var viewModel: LiveViewModel
    @State private var inAppStreamURL: LiveStreamDestination?
    @State private var didTrackScreenView = false

    private var currentMarketID: String {
        appState.market.currentMarket.id
    }

    @MainActor
    init() {
        _viewModel = State(initialValue: LiveViewModel())
    }

    init(viewModel: LiveViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if let activeAlert = appState.weatherAlerts.activeAlert {
                    weatherAlertBanner(alert: activeAlert)
                }

                liveNowLabel

                if viewModel.isLoading && viewModel.stations.isEmpty {
                    ProgressView("Loading live streams…")
                        .localLoopTextStyle(.body, color: LLColor.textSecondary)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.top, 24)
                } else if let errorMessage = viewModel.errorMessage, viewModel.stations.isEmpty {
                    errorState(message: errorMessage)
                } else {
                    ForEach(viewModel.stations) { station in
                        LiveStationCard(station: station) {
                            openStationStream(station)
                        }
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 20)
        }
        .background(LLColor.surfaceBase.ignoresSafeArea())
        .safeAreaInset(edge: .top, spacing: 0) {
            ScreenHeader(title: "Live") {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(LLColor.textTertiary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Close live coverage")
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .sheet(item: $inAppStreamURL) { streamURL in
            InAppBrowserView(url: streamURL.url)
                .ignoresSafeArea()
        }
        .task {
            await viewModel.loadIfNeeded(marketID: currentMarketID)

            if !didTrackScreenView {
                didTrackScreenView = true
                viewModel.trackLiveScreenViewed(marketID: currentMarketID)
            }
        }
        .refreshable {
            await viewModel.refresh(marketID: currentMarketID)
            viewModel.trackLiveScreenViewed(marketID: currentMarketID)
        }
        .hotReloadable()
    }

    private var linkBehavior: LinkOpenBehavior {
        LinkOpenBehavior(rawValue: openLinksBehaviorRaw) ?? .inAppBrowser
    }

    private var liveNowLabel: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(LLColor.accentError)
                .frame(width: 8, height: 8)

            Text("LIVE NOW")
                .localLoopTextStyle(.metaLabel, color: LLColor.accentError)
                .tracking(2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func weatherAlertBanner(alert: LLWeatherAlertDTO) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 18))
                .foregroundStyle(LLColor.surfaceBase)

            VStack(alignment: .leading, spacing: 2) {
                Text(alert.event.uppercased())
                    .localLoopTextStyle(.metaLabel, color: LLColor.surfaceBase)
                    .tracking(1.8)

                Text(alert.headline)
                    .localLoopTextStyle(.footnote, color: LLColor.surfaceBase.opacity(0.9))
                    .lineLimit(2)
            }

            Spacer(minLength: 8)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(LLColor.accentError)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private func openStationStream(_ station: LiveStation) {
        let openMode: String

        switch linkBehavior {
        case .inAppBrowser:
            openMode = "in_app"
            inAppStreamURL = LiveStreamDestination(url: station.streamURL)
        case .externalBrowser:
            openMode = "external"
            openURL(station.streamURL)
        }

        viewModel.trackLiveStreamTap(stationID: station.id, marketID: currentMarketID, openMode: openMode)
    }

    private func errorState(message: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: "wifi.exclamationmark")
                .font(.system(size: 24))
                .foregroundStyle(LLColor.textTertiary)

            Text("Couldn’t load live streams")
                .localLoopTextStyle(.headline, color: LLColor.textPrimary)

            Text(message)
                .localLoopTextStyle(.footnote, color: LLColor.textTertiary)
                .multilineTextAlignment(.center)

            Button("Try Again") {
                Task {
                    await viewModel.refresh(marketID: currentMarketID)
                }
            }
            .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity, alignment: .center)
        .padding(.top, 32)
    }
}

private struct LiveStationCard: View {
    let station: LiveStation
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 0) {
                thumbnail
                stationInfo
            }
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(LLColor.borderSubtle, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .hotReloadable()
    }

    private var thumbnail: some View {
        ZStack {
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [LLColor.surfaceElevated, LLColor.surfaceSecondary],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay {
                    Image(systemName: station.logoSystemImage)
                        .font(.system(size: 44))
                        .foregroundStyle(LLColor.textQuaternary.opacity(0.35))
                }

            Circle()
                .fill(LLColor.surfaceBase.opacity(0.88))
                .frame(width: 48, height: 48)
                .overlay {
                    Image(systemName: "play.fill")
                        .font(.system(size: 18))
                        .foregroundStyle(.black)
                        .offset(x: 2)
                }

            VStack {
                HStack {
                    if station.isLive {
                        liveBadge
                    } else {
                        upcomingBadge
                    }
                    Spacer()
                }
                Spacer()
            }
            .padding(12)
        }
        .frame(height: 170)
    }

    private var liveBadge: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(LLColor.surfaceBase)
                .frame(width: 5, height: 5)

            Text("LIVE")
                .localLoopTextStyle(.metaLabel, color: LLColor.surfaceBase)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 3)
        .background(LLColor.accentError)
        .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
    }

    private var upcomingBadge: some View {
        HStack(spacing: 4) {
            Image(systemName: "clock")
                .font(.system(size: 8))
            Text("UPCOMING")
                .localLoopTextStyle(.metaLabel, color: LLColor.surfaceBase)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 3)
        .background(LLColor.textSecondary)
        .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
    }

    private var stationInfo: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("\(station.callSign) \(station.name)")
                .localLoopTextStyle(.articleHeadline, color: LLColor.textPrimary)

            Text(station.summary)
                .localLoopTextStyle(.footnote, color: LLColor.textSecondary)
                .lineLimit(2)

            HStack(spacing: 4) {
                Image(systemName: station.isLive ? "dot.radiowaves.left.and.right" : "timer")
                    .font(.system(size: 12))

                Text(station.isLive ? "Live weather coverage" : "Coverage starts soon")
                    .localLoopTextStyle(.metaValue, color: LLColor.textQuaternary)
            }
            .foregroundStyle(LLColor.textQuaternary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(LLColor.surfaceElevated)
    }
}

private struct LiveStreamDestination: Identifiable {
    let url: URL

    var id: String { url.absoluteString }
}

#Preview("Active Alert") {
    NavigationStack {
        LiveView(viewModel: makeLivePreviewViewModel())
    }
    .withPreviewAppState(makeLivePreviewAppState(showAlert: true))
}

#Preview("No Alert") {
    NavigationStack {
        LiveView(viewModel: makeLivePreviewViewModel())
    }
    .withPreviewAppState(makeLivePreviewAppState(showAlert: false))
}

@MainActor
private func makeLivePreviewViewModel() -> LiveViewModel {
    LiveViewModel(
        backendService: LLMockBackendService(),
        analytics: NoopAnalyticsClient()
    )
}

@MainActor
private func makeLivePreviewAppState(showAlert: Bool) -> AppState {
    let appState = AppState.preview()

    if showAlert {
        appState.weatherAlerts.hasActiveSevereAlert = true
        appState.weatherAlerts.activeAlert = LLWeatherAlertDTO(
            id: "preview-weather-alert",
            event: "Tornado Warning",
            headline: "Tornado Warning in effect for Douglas County until 6:30 PM.",
            severity: "severe",
            startsAt: Date().addingTimeInterval(-600),
            expiresAt: Date().addingTimeInterval(1_800),
            detailsURL: URL(string: "https://example.com/weather-alert")
        )
    }

    return appState
}
