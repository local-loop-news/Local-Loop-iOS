import SwiftUI

struct ArticleView: View {
    @Environment(\.openURL) private var openURL
    @AppStorage(LLSettingsKeys.openLinksBehavior) private var openLinksBehaviorRaw = LLLinkOpenBehavior.inAppBrowser.rawValue

    let article: FeedArticle

    @State private var isShowingInAppBrowser = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if let imageURL = article.imageURL {
                    LLRemoteArticleImage(imageURL: imageURL, cornerRadius: 0, onStateChange: nil)
                        .frame(maxWidth: .infinity)
                        .frame(height: 240)
                        .clipped()
                }

                VStack(alignment: .leading, spacing: 16) {
                    HStack(spacing: 6) {
                        RoundedRectangle(cornerRadius: 3, style: .continuous)
                            .fill(article.sourceColor)
                            .frame(width: 16, height: 16)

                        Text(article.source.uppercased())
                            .localLoopTextStyle(.metaLabel, color: LLColor.tertiaryLabel)

                        Text("•")
                            .localLoopTextStyle(.metaValue, color: LLColor.tertiaryLabel)

                        Text(article.relativeTimeText)
                            .localLoopTextStyle(.metaValue, color: LLColor.tertiaryLabel)
                    }

                    Text(article.title)
                        .localLoopTextStyle(.featuredHeadline, color: LLColor.headlineText)
                        .lineSpacing(6)
                        .fixedSize(horizontal: false, vertical: true)

                    Text(article.summary)
                        .localLoopTextStyle(.body, color: LLColor.bodyText)
                        .lineSpacing(6)
                        .fixedSize(horizontal: false, vertical: true)

                    Button {
                        openOriginalStory()
                    } label: {
                        Label("Read Full Story", systemImage: "arrow.up.right.square")
                            .localLoopTextStyle(.callout, color: .white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(LLColor.primaryAccent)
                            )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Read full story from \(article.source)")
                }
                .padding(20)
            }
        }
        .background(LLColor.background.ignoresSafeArea())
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
            LLInAppBrowserView(url: article.url)
                .ignoresSafeArea()
        }
    }

    private var linkBehavior: LLLinkOpenBehavior {
        LLLinkOpenBehavior(rawValue: openLinksBehaviorRaw) ?? .inAppBrowser
    }

    private func openOriginalStory() {
        switch linkBehavior {
        case .inAppBrowser:
            isShowingInAppBrowser = true
        case .externalBrowser:
            openURL(article.url)
        }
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
