import SwiftUI

struct ArticleCard: View {
    var sourceName: String
    var sourceColor: Color
    var imageURL: URL
    var timeAgo: String
    var headline: String
    var summary: String
    var onTap: (() -> Void)?
    var onImageFailure: (() -> Void)?

    var body: some View {
        if let onTap {
            Button(action: onTap) {
                cardContent
            }
            .buttonStyle(.plain)
        } else {
            cardContent
        }
    }

    private var cardContent: some View {
        HStack(alignment: .top, spacing: 8) {
            VStack {
                ArticleMetaRow(sourceName: sourceName, sourceColor: sourceColor, timeAgo: timeAgo)
                Text(headline)
                    .localLoopTextStyle(.articleHeadline, color: LLColor.textPrimary)
                    .lineSpacing(2)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            RemoteArticleImage(
                imageURL: imageURL,
                cornerRadius: 4,
                onStateChange: { state in
                    if state == .failure {
                        onImageFailure?()
                    }
                }
            )
            .frame(width: 80, height: 80)
            .clipped()
            .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
        }
        .padding(.vertical, 16)
    }
}

struct FeaturedArticleCard: View {
    var sourceName: String
    var sourceColor: Color
    var imageURL: URL?
    var timeAgo: String
    var headline: String
    var summary: String
    var onTap: (() -> Void)?
    var onImageFailure: (() -> Void)?

    var body: some View {
        if let onTap {
            Button(action: onTap) {
                cardContent
            }
            .buttonStyle(.plain)
        } else {
            cardContent
        }
    }

    private var cardContent: some View {
        VStack(alignment: .leading, spacing: 8) {
            Group {
                if let imageURL {
                    RemoteArticleImage(
                        imageURL: imageURL,
                        cornerRadius: 6,
                        onStateChange: { state in
                            if state == .failure {
                                onImageFailure?()
                            }
                        }
                    )
                } else {
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .fill(LLColor.fillSubtle)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 180)
            .clipped()
            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))

            ArticleMetaRow(sourceName: sourceName, sourceColor: sourceColor, timeAgo: timeAgo)

            Text(headline)
                .localLoopTextStyle(.featuredHeadline, color: LLColor.textPrimary)
                .lineSpacing(2)
                .lineLimit(3)
                .frame(maxWidth: .infinity, alignment: .leading)

            Text(summary)
                .localLoopTextStyle(.articleSummary, color: LLColor.textTertiary)
                .lineSpacing(4)
                .lineLimit(3)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

struct ArticleCardNoImage: View {
    var sourceName: String
    var sourceColor: Color
    var timeAgo: String
    var headline: String
    var summary: String
    var onTap: (() -> Void)?

    var body: some View {
        if let onTap {
            Button(action: onTap) {
                cardContent
            }
            .buttonStyle(.plain)
        } else {
            cardContent
        }
    }

    private var cardContent: some View {
        VStack(alignment: .leading, spacing: 6) {
            ArticleMetaRow(sourceName: sourceName, sourceColor: sourceColor, timeAgo: timeAgo)

            Text(headline)
                .localLoopTextStyle(.articleHeadline, color: LLColor.textPrimary)
                .lineSpacing(2)
                .lineLimit(3)
                .frame(maxWidth: .infinity, alignment: .leading)

            Text(summary)
                .localLoopTextStyle(.articleSummary, color: LLColor.textTertiary)
                .lineSpacing(4)
                .lineLimit(2)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 16)
    }
}

private struct ArticleMetaRow: View {
    var sourceName: String
    var sourceColor: Color
    var timeAgo: String

    var body: some View {
        HStack(spacing: 6) {
            RoundedRectangle(cornerRadius: 3, style: .continuous)
                .fill(sourceColor)
                .frame(width: 16, height: 16)

            Text(sourceName.uppercased())
                .localLoopTextStyle(.metaLabel, color: LLColor.textQuaternary)

            Text("•")
                .localLoopTextStyle(.metaValue, color: LLColor.textQuaternary)

            Text(timeAgo)
                .localLoopTextStyle(.metaValue, color: LLColor.textQuaternary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview("Article") {
    ArticleCard(
        sourceName: "Source Name",
        sourceColor: LLSourceColor.color(for: "ketv"),
        imageURL: URL(string: "https://example.com/image.jpg")!,
        timeAgo: "23 min ago",
        headline: "Article Headline Goes Here Across Two Lines Maximum",
        summary: "A brief summary of the article content, typically one to two lines of descriptive text."
    )
}

#Preview("Article - Long Headline") {
    ArticleCard(
        sourceName: "Source Name",
        sourceColor: LLSourceColor.color(for: "ketv"),
        imageURL: URL(string: "https://example.com/image.jpg")!,
        timeAgo: "23 min ago",
        headline: "Article Headline Goes Here, Article Headline Goes Here Across Two Lines Maximum, Article Headline Goes Here Across Two Lines Maximum",
        summary: "A brief summary of the article content, typically one to two lines of descriptive text."
    )
}

#Preview("Featured") {
    FeaturedArticleCard(
        sourceName: "Source Name",
        sourceColor: LLSourceColor.color(for: "wowt"),
        imageURL: URL(string: "https://example.com/image.jpg"),
        timeAgo: "12 min ago",
        headline: "Featured Headline With Larger Type for Lead Story",
        summary: "A longer summary for the featured story, providing more context for the reader about the lead article of the day."
    )
}

#Preview("No Image") {
    ArticleCardNoImage(
        sourceName: "Source Name",
        sourceColor: LLSourceColor.color(for: "kmtv"),
        timeAgo: "23 min ago",
        headline: "Article Headline Goes Here Across Two Lines Maximum",
        summary: "A brief summary of the article content, typically one to two lines of descriptive text for the reader."
    )
}
