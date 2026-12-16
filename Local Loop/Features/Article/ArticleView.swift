import SwiftUI

struct ArticleView: View {
    @Environment(\.openURL) private var openURL
    @AppStorage(SettingsKeys.openLinksBehavior) private var openLinksBehaviorRaw = LinkOpenBehavior.inAppBrowser.rawValue

    let article: FeedArticle

    @State private var isShowingInAppBrowser = false
    @State private var didTrackArticleOpen = false
    private let analytics: any AnalyticsClient

    init(article: FeedArticle, analytics: (any AnalyticsClient)? = nil) {
        self.article = article
        self.analytics = analytics ?? AnalyticsFactory.makeDefault()
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if let imageURL = article.imageURL {
                    RemoteArticleImage(imageURL: imageURL, cornerRadius: 0, onStateChange: nil)
                        .frame(maxWidth: .infinity)
                        .frame(height: ArticleSpacing.detailHeroImageHeight)
                        .clipped()
                }

                VStack(alignment: .leading, spacing: ArticleSpacing.space16) {
                    HStack(spacing: ArticleSpacing.space4) {
                        RoundedRectangle(cornerRadius: 3, style: .continuous)
                            .fill(article.sourceColor)
                            .frame(width: 16, height: 16)
                        Text(article.source.uppercased())
                        Text("•")
                        Text(article.relativeTimeText)
                    }
                    .localLoopTextStyle(.metaValue, color: LLColor.textQuaternary)

                    Text(article.title)
                        .localLoopTextStyle(.featuredHeadline, color: LLColor.textPrimary)
                        .lineSpacing(ArticleSpacing.headlineLineSpacing)
                        .fixedSize(horizontal: false, vertical: true)

                    Text(article.summary)
                        .localLoopTextStyle(.body, color: LLColor.textSecondary)
                        .lineSpacing(ArticleSpacing.summaryLineSpacing)
                        .fixedSize(horizontal: false, vertical: true)

                    Button {
                        openOriginalStory()
                    } label: {
                        Label("Read Full Story", systemImage: "arrow.up.right.square")
                            .localLoopTextStyle(.callout, color: .white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, ArticleSpacing.space12)
                            .background(
                                RoundedRectangle(cornerRadius: ArticleSpacing.detailButtonCornerRadius, style: .continuous)
                                    .fill(LLColor.accentPrimary)
                            )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Read full story from \(article.source)")
                }
                .padding(ArticleSpacing.space20)
            }
        }
        .background(LLColor.surfaceBase.ignoresSafeArea())
        .navigationTitle("Article")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                ShareLink(item: article.url) {
                    Image(systemName: "square.and.arrow.up")
                }
                .accessibilityLabel("Share article")
            }
        }
        .sheet(isPresented: $isShowingInAppBrowser) {
            InAppBrowserView(url: article.url)
                .ignoresSafeArea()
        }
        .onAppear {
            if didTrackArticleOpen {
                return
            }

            didTrackArticleOpen = true
            analytics.track(
                .articleOpened(
                    sourceID: article.sourceID,
                    category: article.category,
                    hasImage: article.imageURL != nil
                )
            )
        }
        .hotReloadable()
    }

    private var linkBehavior: LinkOpenBehavior {
        LinkOpenBehavior(rawValue: openLinksBehaviorRaw) ?? .inAppBrowser
    }

    private func openOriginalStory() {
        let openMode: String

        switch linkBehavior {
        case .inAppBrowser:
            openMode = "in_app"
            isShowingInAppBrowser = true
        case .externalBrowser:
            openMode = "external"
            openURL(article.url)
        }

        analytics.track(
            .articleReadFullStoryTapped(
                sourceID: article.sourceID,
                category: article.category,
                openMode: openMode
            )
        )
    }
}

#Preview {
    NavigationStack {
        ArticleView(
            article: FeedArticle(
                id: "sample",
                title: "Omaha Weekend Guide: Markets, Music, and More",
                summary: "A quick look at what is happening this weekend around town, from local markets to evening events and family activities.",
                source: "KETV",
                sourceID: "ketv",
                category: "arts-events",
                publishedAt: .now.addingTimeInterval(-2_400),
                url: URL(string: "https://example.com")!,
                imageURL: URL(string: "https://images.unsplash.com/photo-1477959858617-67f85cf4f1df")
            )
        )
    }
}
