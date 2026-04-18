import SwiftUI

struct ArticleCard: View {
    var sourceName: String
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
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                ArticleMetaRow(sourceName: sourceName, timeAgo: timeAgo)
                
                Text(headline)
                    .localLoopTextStyle(.articleHeadline, color: .headlineText)
                    .lineSpacing(4)
                    .lineLimit(2)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Text(summary)
                    .localLoopTextStyle(.articleSummary, color: .subheadlineText)
                    .lineSpacing(6)
                    .lineLimit(2)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .fill(.systemFill)
                .frame(width: 80, height: 80)
        }
        .padding(.vertical, 16)
    }
}

struct FeaturedArticleCard: View {
    var sourceName: String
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
        VStack(alignment: .leading, spacing: 10) {
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .fill(.systemFill)
                .frame(maxWidth: .infinity)
                .frame(height: 180)

            ArticleMetaRow(sourceName: sourceName, timeAgo: timeAgo)

            Text(headline)
                .localLoopTextStyle(.featuredHeadline, color: .headlineText)
                .lineSpacing(7)
                .lineLimit(3)
                .frame(maxWidth: .infinity, alignment: .leading)

            Text(summary)
                .localLoopTextStyle(.articleSummary, color: .subheadlineText)
                .lineSpacing(6)
                .lineLimit(3)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

struct LLArticleCardNoImage: View {
    var sourceName: String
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
            ArticleMetaRow(sourceName: sourceName, timeAgo: timeAgo)

            Text(headline)
                .localLoopTextStyle(.articleHeadline, color: .headlineText)
                .lineSpacing(4)
                .lineLimit(2)
                .frame(maxWidth: .infinity, alignment: .leading)

            Text(summary)
                .localLoopTextStyle(.articleSummary, color: .subheadlineText)
                .lineSpacing(6)
                .lineLimit(2)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 16)
    }
}

private struct ArticleMetaRow: View {
    var sourceName: String
    var timeAgo: String

    var body: some View {
        HStack(spacing: 6) {
            RoundedRectangle(cornerRadius: 3, style: .continuous)
                .fill(.primary)
                .frame(width: 16, height: 16)

            Text(sourceName.uppercased())
                .localLoopTextStyle(.metaLabel, color: .tertiaryLabel)

            Text("•")
                .localLoopTextStyle(.metaValue, color: .tertiaryLabel)

            Text(timeAgo)
                .localLoopTextStyle(.metaValue, color: .tertiaryLabel)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview("Article") {
    ArticleCard(
        sourceName: "Source Name",
        timeAgo: "23 min ago",
        headline: "Article Headline Goes Here Across Two Lines Maximum",
        summary: "A brief summary of the article content, typically one to two lines of descriptive text."
    )
}

#Preview("Featured") {
    FeaturedArticleCard(
        sourceName: "Source Name",
        timeAgo: "12 min ago",
        headline: "Featured Headline With Larger Type for Lead Story",
        summary: "A longer summary for the featured story, providing more context for the reader about the lead article of the day."
    )
}

#Preview("No Image") {
    LLArticleCardNoImage(
        sourceName: "Source Name",
        timeAgo: "23 min ago",
        headline: "Article Headline Goes Here Across Two Lines Maximum",
        summary: "A brief summary of the article content, typically one to two lines of descriptive text for the reader."
    )
}
