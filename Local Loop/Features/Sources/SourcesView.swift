import SwiftUI

struct SourcesView: View {
    @Environment(AppState.self) private var appState
    @State private var viewModel = SourcesViewModel()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if viewModel.isLoading && viewModel.sections.isEmpty {
                    ProgressView("Loading sources…")
                        .localLoopTextStyle(.body, color: LLColor.textSecondary)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.top, 64)
                } else if let errorMessage = viewModel.errorMessage, viewModel.sections.isEmpty {
                    errorState(message: errorMessage)
                } else {
                    sourceSections
                }
            }
        }
        .background(LLColor.surfaceBase.ignoresSafeArea())
        .safeAreaInset(edge: .top, spacing: 0) {
            header
        }
        .toolbar(.hidden, for: .navigationBar)
        .task {
            await viewModel.loadIfNeeded(marketID: appState.market.currentMarket.id)
        }
        .refreshable {
            await viewModel.refresh(marketID: appState.market.currentMarket.id)
        }
        .hotReloadable()
    }

    private var header: some View {
        ScreenHeader(title: "Sources") {
            Button {
                Task {
                    await viewModel.refresh(marketID: appState.market.currentMarket.id)
                }
            } label: {
                Image(systemName: "arrow.clockwise")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(LLColor.textTertiary)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Refresh sources")
        }
    }

    private var sourceSections: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(viewModel.sections) { section in
                SectionHeader(title: section.title)

                ForEach(section.sources) { source in
                    SourceRow(
                        sourceName: source.name,
                        sourceID: source.id,
                        sourceKind: source.kindDisplayName,
                        isEnabled: viewModel.bindingForToggle(sourceID: source.id)
                    )

                    Rectangle()
                        .fill(LLColor.borderSubtle)
                        .frame(height: 1)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 24)
    }

    private func errorState(message: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: "wifi.exclamationmark")
                .font(.system(size: 24))
                .foregroundStyle(LLColor.textTertiary)

            Text("Couldn’t load sources")
                .localLoopTextStyle(.headline, color: LLColor.textPrimary)

            Text(message)
                .localLoopTextStyle(.footnote, color: LLColor.textTertiary)
                .multilineTextAlignment(.center)

            Button("Try Again") {
                Task {
                    await viewModel.refresh(marketID: appState.market.currentMarket.id)
                }
            }
            .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity, alignment: .center)
        .padding(24)
        .padding(.top, 32)
    }
}

#Preview {
    NavigationStack {
        SourcesView()
    }
    .withPreviewAppState()
}
