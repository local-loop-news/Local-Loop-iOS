import SwiftUI

struct FeedView: View {
    @Environment(AppState.self) private var appState
    @AppStorage(SettingsKeys.showImages) private var showsImages = true
    @AppStorage(SourcePreferencesStore.changeVersionKey) private var sourcePreferenceVersion = 0
    @State private var viewModel = FeedViewModel()
    @State private var failedImageArticleIDs: Set<String> = []
    @State private var isShowingLiveCoverage = false
    @State private var isShowingSupportSheet = false
    @GestureState private var isInteractingWithCategoryStrip = false
    @Namespace private var categoryThumb

    private var currentMarketID: String {
        appState.market.currentMarket.id
    }

    private var supportStore: SupportStore {
        appState.support
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if viewModel.isLoading && !viewModel.hasContent {
                    ProgressView("Loading feed…")
                        .localLoopTextStyle(.body, color: LLColor.textSecondary)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.top, 64)
                } else if let errorMessage = viewModel.errorMessage, !viewModel.hasContent {
                    errorState(message: errorMessage)
                } else {
                    articleContent
                }
            }
        }
        .scrollDisabled(isInteractingWithCategoryStrip)
        .background(LLColor.surfaceBase.ignoresSafeArea())
        .safeAreaInset(edge: .top, spacing: 0) {
            header
        }
        .task {
            await viewModel.loadIfNeeded(marketID: currentMarketID)
            await appState.weatherAlerts.refresh(marketID: currentMarketID, trigger: .feedInitialLoad)
            pruneImageFailures()
        }
        .refreshable {
            await viewModel.refresh(marketID: currentMarketID)
            await appState.weatherAlerts.refresh(marketID: currentMarketID, trigger: .pullToRefresh)
            pruneImageFailures()
        }
        .navigationDestination(for: FeedArticle.self) { article in
            ArticleView(article: article)
        }
        .navigationDestination(isPresented: $isShowingLiveCoverage) {
            LiveView()
        }
        .sheet(isPresented: $isShowingSupportSheet) {
            SupportSheetView(supportStore: supportStore)
        }
        .onChange(of: sourcePreferenceVersion) {
            Task {
                await viewModel.refreshForSourcePreferencesChange(marketID: currentMarketID)
                pruneImageFailures()
            }
        }
        .onChange(of: currentMarketID) {
            Task {
                await viewModel.refresh(marketID: currentMarketID)
                await appState.weatherAlerts.refresh(marketID: currentMarketID, trigger: .feedInitialLoad)
                pruneImageFailures()
            }
        }
        .hotReloadable()
    }
    
    private var header: some View {
        ScreenHeader(title: "Local Loop", secondaryTitle: appState.market.currentMarket.displayName) {
            if appState.weatherAlerts.hasActiveSevereAlert {
                Button {
                    isShowingLiveCoverage = true
                    viewModel.trackWeatherAlertButtonTap(marketID: currentMarketID)
                } label: {
                    Label("Live Weather", systemImage: "exclamationmark.triangle.fill")
                        .localLoopTextStyle(.caption, color: LLColor.surfaceBase)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(
                            Capsule(style: .continuous)
                                .fill(LLColor.accentError)
                        )
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Open Live severe weather coverage")
            } else {
                Button {
                    isShowingSupportSheet = true
                } label: {
                    Label("Donate", systemImage: "heart.fill")
                        .localLoopTextStyle(.caption, color: LLColor.surfaceBase)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(
                            Capsule(style: .continuous)
                                .fill(LLColor.accentPrimary)
                        )
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Open donation options")
            }
        } bottom: {
            ScrollViewReader { proxy in
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 0) {
                        ForEach(FeedCategory.allCases) { category in
                            categoryButton(category)
                                .id(category)
                        }
                    }
                    .padding(2)
                    .background(Capsule(style: .continuous).fill(LLColor.fillSubtle))
                    .animation(.snappy(duration: 0.25), value: viewModel.selectedCategory)
                }
                .onChange(of: viewModel.selectedCategory) { _, category in
                    withAnimation(.snappy) {
                        proxy.scrollTo(category, anchor: .center)
                    }
                }
            }
            .simultaneousGesture(
                DragGesture(minimumDistance: 0)
                    .updating($isInteractingWithCategoryStrip) { _, state, _ in
                        state = true
                    }
            )
        }
    }

    private var articleContent: some View {
        VStack(alignment: .leading, spacing: 0) {
            if !viewModel.sourceFailures.isEmpty {
                Text("Some sources are currently unavailable.")
                    .localLoopTextStyle(.footnote, color: LLColor.textTertiary)
                    .padding(.top, 12)
            }

            if let featuredArticle = viewModel.featuredArticle {
                NavigationLink(value: featuredArticle) {
                    FeaturedArticleCard(
                        sourceName: featuredArticle.source,
                        sourceColor: featuredArticle.sourceColor,
                        imageURL: shouldRenderImage(for: featuredArticle) ? featuredArticle.imageURL : nil,
                        timeAgo: featuredArticle.relativeTimeText,
                        headline: featuredArticle.title,
                        summary: featuredArticle.summary,
                        onImageFailure: {
                            failedImageArticleIDs.insert(featuredArticle.id)
                        }
                    )
                }
                .buttonStyle(.plain)
                .padding(.vertical, 16)
            }

            if !viewModel.remainingArticles.isEmpty {
                ForEach(viewModel.remainingArticles) { article in
                    Rectangle()
                        .fill(LLColor.borderSubtle)
                        .frame(height: 1)

                    if shouldRenderImage(for: article) == false {
                        NavigationLink(value: article) {
                            ArticleCardNoImage(
                                sourceName: article.source,
                                sourceColor: article.sourceColor,
                                timeAgo: article.relativeTimeText,
                                headline: article.title,
                                summary: article.summary
                            )
                        }
                        .buttonStyle(.plain)
                    } else {
                        NavigationLink(value: article) {
                            ArticleCard(
                                sourceName: article.source,
                                sourceColor: article.sourceColor,
                                imageURL: article.imageURL!,
                                timeAgo: article.relativeTimeText,
                                headline: article.title,
                                summary: article.summary,
                                onImageFailure: {
                                    failedImageArticleIDs.insert(article.id)
                                }
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            } else if !viewModel.hasContent {
                Text("No stories available right now.")
                    .localLoopTextStyle(.body, color: LLColor.textTertiary)
                    .frame(maxWidth: .infinity, alignment: .center)
                .padding(.top, 64)
            }

            if viewModel.hasContent {
                endOfFeedNote
            }
        }
        .padding(.horizontal, 16)
    }

    private var endOfFeedNote: some View {
        VStack(spacing: 8) {
            Rectangle()
                .fill(LLColor.borderSubtle)
                .frame(height: 1)

            Text("That's all for now.")
                .localLoopTextStyle(.footnote, color: LLColor.textTertiary)
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.vertical, 16)
        }
        .padding(.top, 8)
    }

    private func categoryButton(_ category: FeedCategory) -> some View {
        let isSelected = viewModel.selectedCategory == category

        return Button {
            Task {
                await viewModel.selectCategory(category, marketID: currentMarketID)
            }
        } label: {
            Text(category.title)
                .localLoopTextStyle(
                    .caption2,
                    color: isSelected ? LLColor.textPrimary : LLColor.textTertiary
                )
                .padding(.horizontal, 14)
                .padding(.vertical, 7)
                .background {
                    if isSelected {
                        Capsule(style: .continuous)
                            .fill(LLColor.surfaceBase)
                            .shadow(color: .black.opacity(0.15), radius: 4, y: 1)
                            .matchedGeometryEffect(id: "thumb", in: categoryThumb)
                    }
                }
                .contentShape(Capsule(style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Show \(category.title) stories")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private func shouldRenderImage(for article: FeedArticle) -> Bool {
        showsImages && article.imageURL != nil && failedImageArticleIDs.contains(article.id) == false
    }

    private func pruneImageFailures() {
        let currentIDs = Set(viewModel.articles.map(\.id))
        failedImageArticleIDs = failedImageArticleIDs.intersection(currentIDs)
    }

    private func errorState(message: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: "wifi.exclamationmark")
                .font(.system(size: 24))
                .foregroundStyle(LLColor.textTertiary)

            Text("Couldn’t load feed")
                .localLoopTextStyle(.headline, color: LLColor.textPrimary)

            Text(message)
                .localLoopTextStyle(.footnote, color: LLColor.textTertiary)
                .multilineTextAlignment(.center)

            Button("Try Again") {
                Task {
                    await viewModel.refresh(marketID: currentMarketID)
                    await appState.weatherAlerts.refresh(marketID: currentMarketID, trigger: .pullToRefresh)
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
        FeedView()
    }
    .withPreviewAppState()
}
