import SwiftUI

struct SourcesView: View {
    @State private var viewModel = SourcesViewModel()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if viewModel.isLoading && viewModel.sections.isEmpty {
                    ProgressView("Loading sources…")
                        .localLoopTextStyle(.body, color: LLColor.bodyText)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.top, 64)
                } else if let errorMessage = viewModel.errorMessage, viewModel.sections.isEmpty {
                    errorState(message: errorMessage)
                } else {
                    sourceSections
                }
            }
        }
        .background(LLColor.background.ignoresSafeArea())
        .safeAreaInset(edge: .top, spacing: 0) {
            header
        }
        .toolbar(.hidden, for: .navigationBar)
        .task {
            await viewModel.loadIfNeeded()
        }
        .refreshable {
            await viewModel.refresh()
        }
    }

    private var header: some View {
        ScreenHeader(title: "Sources") {
            Button {
                Task {
                    await viewModel.refresh()
                }
            } label: {
                Image(systemName: "arrow.clockwise")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(LLColor.subheadlineText)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Refresh sources")
        }
    }

    private var sourceSections: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(viewModel.sections) { section in
                SectionHeader(title: section.title)
                    .padding(.horizontal, 20)

                ForEach(section.sources) { source in
                    SourceRow(
                        sourceName: source.name,
                        sourceID: source.id,
                        sourceKind: source.kindDisplayName,
                        isEnabled: viewModel.bindingForToggle(sourceID: source.id)
                    )
                    .padding(.horizontal, 20)

                    Rectangle()
                        .fill(LLColor.divider)
                        .frame(height: 1)
                        .padding(.horizontal, 20)
                }
            }
        }
        .padding(.bottom, 24)
    }

    private func errorState(message: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: "wifi.exclamationmark")
                .font(.system(size: 24))
                .foregroundStyle(LLColor.subheadlineText)

            Text("Couldn’t load sources")
                .localLoopTextStyle(.headline, color: LLColor.headlineText)

            Text(message)
                .localLoopTextStyle(.footnote, color: LLColor.subheadlineText)
                .multilineTextAlignment(.center)

            Button("Try Again") {
                Task {
                    await viewModel.refresh()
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
}
