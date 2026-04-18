import SwiftUI

struct FeedView: View {
    @AppStorage(SettingsKeys.showImages) private var showsImages = true
    @AppStorage(SettingsKeys.appearance) private var appearanceRawValue = AppearanceOption.system.rawValue
    @AppStorage(SourcePreferencesStore.changeVersionKey) private var sourcePreferenceVersion = 0
    @State private var viewModel = FeedViewModel()
    @State private var failedImageArticleIDs: Set<String> = []
    @State private var isShowingSettings = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if viewModel.isLoading && !viewModel.hasContent {
                    ProgressView("Loading feed…")
                        .localLoopTextStyle(.body, color: LLColor.bodyText)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.top, 64)
                } else if let errorMessage = viewModel.errorMessage, !viewModel.hasContent {
                    errorState(message: errorMessage)
                } else {
                    articleContent
                }
            }
        }
        .background(LLColor.background.ignoresSafeArea())
        .safeAreaInset(edge: .top, spacing: 0) {
            header
        }
        .task {
            await viewModel.loadIfNeeded()
            pruneImageFailures()
        }
        .refreshable {
            await viewModel.refresh()
            pruneImageFailures()
        }
        .navigationDestination(for: FeedArticle.self) { article in
            ArticleView(article: article)
        }
        .onChange(of: sourcePreferenceVersion) {
            Task {
                await viewModel.refresh()
                pruneImageFailures()
            }
        }
        .sheet(isPresented: $isShowingSettings) {
            NavigationStack {
                SettingsView()
            }
            .preferredColorScheme(selectedColorScheme)
        }
    }

    private var header: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Local Loop")
                    .localLoopTextStyle(.title, color: LLColor.headlineText)
                Text("| Omaha")
                    .localLoopTextStyle(.title, color: LLColor.subheadlineText)
                Spacer(minLength: 12)

                Button {
                    isShowingSettings = true
                } label: {
                    Image(systemName: "gearshape")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(LLColor.subheadlineText)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Open settings")
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(FeedCategory.allCases) { category in
                        categoryButton(category)
                    }
                }
                .padding(.vertical, 2)
            }
        }
        .padding(.top, 8)
        .padding(.horizontal, 20)
        .padding(.bottom, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(LLColor.background)
    }

    private var articleContent: some View {
        VStack(alignment: .leading, spacing: 0) {
            if !viewModel.sourceFailures.isEmpty {
                Text("Some sources are currently unavailable.")
                    .localLoopTextStyle(.footnote, color: LLColor.subheadlineText)
                    .padding(.horizontal, 20)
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
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }

            if !viewModel.remainingArticles.isEmpty {
                ForEach(viewModel.remainingArticles) { article in
                    Rectangle()
                        .fill(LLColor.divider)
                        .frame(height: 1)
                        .padding(.horizontal, 20)

                    if shouldRenderImage(for: article) == false {
                        NavigationLink(value: article) {
                            LLArticleCardNoImage(
                                sourceName: article.source,
                                sourceColor: article.sourceColor,
                                timeAgo: article.relativeTimeText,
                                headline: article.title,
                                summary: article.summary
                            )
                        }
                        .buttonStyle(.plain)
                        .padding(.horizontal, 20)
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
                        .padding(.horizontal, 20)
                    }
                }
            } else if !viewModel.hasContent {
                Text("No stories available right now.")
                    .localLoopTextStyle(.body, color: LLColor.subheadlineText)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.top, 64)
            }
        }
    }

    private func categoryButton(_ category: FeedCategory) -> some View {
        let isSelected = viewModel.selectedCategory == category

        return Button {
            Task {
                await viewModel.selectCategory(category)
            }
        } label: {
            Text(category.title)
                .localLoopTextStyle(
                    .caption2,
                    color: isSelected ? .white : LLColor.subheadlineText
                )
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(isSelected ? LLColor.primaryAccent : Color.clear)
                )
                .overlay {
                    if !isSelected {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(LLColor.opaqueDivider, lineWidth: 1)
                    }
                }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Show \(category.title) stories")
    }

    private func shouldRenderImage(for article: FeedArticle) -> Bool {
        showsImages && article.imageURL != nil && failedImageArticleIDs.contains(article.id) == false
    }

    private func pruneImageFailures() {
        let currentIDs = Set(viewModel.articles.map(\.id))
        failedImageArticleIDs = failedImageArticleIDs.intersection(currentIDs)
    }

    private var selectedColorScheme: ColorScheme? {
        (AppearanceOption(rawValue: appearanceRawValue) ?? .system).colorScheme
    }

    private func errorState(message: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: "wifi.exclamationmark")
                .font(.system(size: 24))
                .foregroundStyle(LLColor.subheadlineText)

            Text("Couldn’t load feed")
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
        FeedView()
    }
}
