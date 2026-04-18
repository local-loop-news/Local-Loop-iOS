import SwiftUI

struct FeedView: View {
    @Environment(\.openURL) private var openURL
    @State private var viewModel = FeedViewModel()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header

                if viewModel.isLoading && !viewModel.hasContent {
                    ProgressView("Loading feed…")
                        .localLoopTextStyle(.body, color: .bodyText)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.top, 64)
                } else if let errorMessage = viewModel.errorMessage, !viewModel.hasContent {
                    errorState(message: errorMessage)
                } else {
                    articleContent
                }
            }
        }
        .background(Color.background.ignoresSafeArea())
        .navigationTitle("Local Loop")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    Task {
                        await viewModel.refresh()
                    }
                } label: {
                    Image(systemName: "arrow.clockwise")
                }
                .accessibilityLabel("Refresh feed")
            }
        }
        .task {
            await viewModel.loadIfNeeded()
        }
        .refreshable {
            await viewModel.refresh()
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Local Loop")
                    .localLoopTextStyle(.title3, color: .headlineText)

                Spacer(minLength: 12)

                Button {
                } label: {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(.headlineText)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Search")
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(FeedCategory.allCases) { category in
                        categoryButton(category)
                    }
                }
                .padding(.vertical, 2)
            }

            Rectangle()
                .fill(Color.divider)
                .frame(height: 1)
        }
        .padding(.top, 8)
        .padding(.horizontal, 20)
    }

    private var articleContent: some View {
        VStack(alignment: .leading, spacing: 0) {
            if !viewModel.sourceFailures.isEmpty {
                Text("Some sources are currently unavailable.")
                    .localLoopTextStyle(.footnote, color: .subheadlineText)
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
            }

            if let featuredArticle = viewModel.featuredArticle {
                FeaturedArticleCard(
                    sourceName: featuredArticle.source,
                    timeAgo: featuredArticle.relativeTimeText,
                    headline: featuredArticle.title,
                    summary: featuredArticle.summary,
                    onTap: {
                        openURL(featuredArticle.url)
                    }
                )
                .padding(.horizontal, 20)
                .padding(.top, 16)
            }

            if !viewModel.remainingArticles.isEmpty {
                ForEach(viewModel.remainingArticles) { article in
                    Rectangle()
                        .fill(Color("separator"))
                        .frame(height: 1)
                        .padding(.horizontal, 20)

                    if article.imageURL == nil {
                        LLArticleCardNoImage(
                            sourceName: article.source,
                            timeAgo: article.relativeTimeText,
                            headline: article.title,
                            summary: article.summary,
                            onTap: {
                                openURL(article.url)
                            }
                        )
                        .padding(.horizontal, 20)
                    } else {
                        ArticleCard(
                            sourceName: article.source,
                            timeAgo: article.relativeTimeText,
                            headline: article.title,
                            summary: article.summary,
                            onTap: {
                                openURL(article.url)
                            }
                        )
                        .padding(.horizontal, 20)
                    }
                }
            } else if !viewModel.hasContent {
                Text("No stories available right now.")
                    .localLoopTextStyle(.body, color: .subheadlineText)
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
                    color: isSelected ? .white : .subheadlineText
                )
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(isSelected ? Color("tint") : .clear)
                )
                .overlay {
                    if !isSelected {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(Color.opaqueSeparator, lineWidth: 1)
                    }
                }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Show \(category.title) stories")
    }

    private func errorState(message: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: "wifi.exclamationmark")
                .font(.system(size: 24))
                .foregroundStyle(.subheadlineText)

            Text("Couldn’t load feed")
                .localLoopTextStyle(.headline, color: .headlineText)

            Text(message)
                .localLoopTextStyle(.footnote, color: .subheadlineText)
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
