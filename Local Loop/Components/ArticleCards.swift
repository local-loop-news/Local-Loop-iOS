import SwiftUI

private enum ArticleCardMetrics {
    static let itemSpacing4: CGFloat = ArticleSpacing.space4
    static let itemSpacing8: CGFloat = ArticleSpacing.space8
    static let itemSpacing16: CGFloat = ArticleSpacing.space16

    static let rowImageSize: CGFloat = 80
    static let rowImageCornerRadius: CGFloat = 4

    static let featuredImageHeight: CGFloat = 180
    static let featuredImageCornerRadius: CGFloat = 8

    static let headlineLineSpacing: CGFloat = ArticleSpacing.headlineLineSpacing
    static let summaryLineSpacing: CGFloat = ArticleSpacing.summaryLineSpacing
    static let summaryVisibleMaxHeadlineLines = 2
}

struct ArticleCard: View {
    var sourceName: String
    var sourceColor: Color
    var imageURL: URL
    var timeAgo: String
    var headline: String
    var summary: String
    var onTap: (() -> Void)?
    var onImageFailure: (() -> Void)?

    @State private var headlineLineCount = 1

    var body: some View {
        Group {
            if let onTap {
                Button(action: onTap) {
                    cardContent
                }
                .buttonStyle(.plain)
            } else {
                cardContent
            }
        }
        .hotReloadable()
    }

    private var cardContent: some View {
        VStack(alignment: .leading, spacing: ArticleCardMetrics.itemSpacing8) {
            ArticleMetaRow(sourceName: sourceName, sourceColor: sourceColor, timeAgo: timeAgo)
            HStack(alignment: .top, spacing: ArticleCardMetrics.itemSpacing8) {
                VStack(alignment: .leading, spacing: ArticleCardMetrics.itemSpacing8) {
                    Text(headline)
                        .localLoopTextStyle(.articleHeadline, color: LLColor.textPrimary)
                        .lineSpacing(ArticleCardMetrics.headlineLineSpacing)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    if headlineLineCount <= ArticleCardMetrics.summaryVisibleMaxHeadlineLines {
                        Text(summary)
                            .localLoopTextStyle(.articleSummary, color: LLColor.textTertiary)
                            .lineSpacing(ArticleCardMetrics.summaryLineSpacing)
                            .lineLimit(2)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .background {
                    GeometryReader { proxy in
                        LineCountReader(
                            text: headline,
                            style: .articleHeadline,
                            lineSpacing: ArticleCardMetrics.headlineLineSpacing,
                            width: proxy.size.width,
                            lineCount: $headlineLineCount
                        )
                    }
                }

                RemoteArticleImage(
                    imageURL: imageURL,
                    cornerRadius: ArticleCardMetrics.rowImageCornerRadius,
                    onStateChange: { state in
                        if state == .failure {
                            onImageFailure?()
                        }
                    }
                )
                .frame(width: ArticleCardMetrics.rowImageSize, height: ArticleCardMetrics.rowImageSize)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: ArticleCardMetrics.rowImageCornerRadius, style: .continuous))
            }
        }

        .padding(.vertical, ArticleCardMetrics.itemSpacing16)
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
        Group {
            if let onTap {
                Button(action: onTap) {
                    cardContent
                }
                .buttonStyle(.plain)
            } else {
                cardContent
            }
        }
        .hotReloadable()
    }

    private var cardContent: some View {
        VStack(alignment: .leading, spacing: ArticleCardMetrics.itemSpacing8) {
            Group {
                if let imageURL {
                    RemoteArticleImage(
                        imageURL: imageURL,
                        cornerRadius: ArticleCardMetrics.featuredImageCornerRadius,
                        onStateChange: { state in
                            if state == .failure {
                                onImageFailure?()
                            }
                        }
                    )
                } else {
                    RoundedRectangle(cornerRadius: ArticleCardMetrics.featuredImageCornerRadius, style: .continuous)
                        .fill(LLColor.fillSubtle)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: ArticleCardMetrics.featuredImageHeight)
            .clipped()
            .clipShape(RoundedRectangle(cornerRadius: ArticleCardMetrics.featuredImageCornerRadius, style: .continuous))

            ArticleMetaRow(sourceName: sourceName, sourceColor: sourceColor, timeAgo: timeAgo)

            Text(headline)
                .localLoopTextStyle(.featuredHeadline, color: LLColor.textPrimary)
                .lineSpacing(ArticleCardMetrics.headlineLineSpacing)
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
        Group {
            if let onTap {
                Button(action: onTap) {
                    cardContent
                }
                .buttonStyle(.plain)
            } else {
                cardContent
            }
        }
        .hotReloadable()
    }

    private var cardContent: some View {
        VStack(alignment: .leading, spacing: ArticleCardMetrics.itemSpacing8) {
            ArticleMetaRow(sourceName: sourceName, sourceColor: sourceColor, timeAgo: timeAgo)

            Text(headline)
                .localLoopTextStyle(.articleHeadline, color: LLColor.textPrimary)
                .lineSpacing(ArticleCardMetrics.headlineLineSpacing)
                .lineLimit(3)
                .frame(maxWidth: .infinity, alignment: .leading)

            Text(summary)
                .localLoopTextStyle(.articleSummary, color: LLColor.textTertiary)
                .lineSpacing(ArticleCardMetrics.summaryLineSpacing)
                .lineLimit(2)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, ArticleCardMetrics.itemSpacing16)
    }
}

private struct ArticleMetaRow: View {
    var sourceName: String
    var sourceColor: Color
    var timeAgo: String

    var body: some View {
        HStack(spacing: ArticleCardMetrics.itemSpacing4) {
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
        .hotReloadable()
    }
}

private struct LineCountReader: View {
    let text: String
    let style: LLTypography.Style
    let lineSpacing: CGFloat
    let width: CGFloat
    @Binding var lineCount: Int

    @State private var wrappedHeight: CGFloat = 0
    @State private var singleLineHeight: CGFloat = 0

    var body: some View {
        Color.clear
            .overlay(alignment: .topLeading) {
                if width > 0 {
                    Text(text)
                        .localLoopTextStyle(style, color: .clear)
                        .lineSpacing(lineSpacing)
                        .frame(width: width, alignment: .leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .background(
                            HeightReader(kind: .wrapped)
                        )
                        .hidden()
                }
            }
            .overlay(alignment: .topLeading) {
                Text(text)
                    .localLoopTextStyle(style, color: .clear)
                    .lineSpacing(lineSpacing)
                    .lineLimit(1)
                    .fixedSize(horizontal: true, vertical: true)
                    .background(
                        HeightReader(kind: .singleLine)
                    )
                    .hidden()
            }
            .onPreferenceChange(LineHeightPreferenceKey.self) { values in
                if let wrapped = values[.wrapped] {
                    wrappedHeight = wrapped
                }

                if let single = values[.singleLine] {
                    singleLineHeight = single
                }

                updateLineCountIfNeeded()
            }
            .hotReloadable()
    }

    private func updateLineCountIfNeeded() {
        guard singleLineHeight > 0, wrappedHeight > 0 else {
            return
        }

        let estimatedLines = (wrappedHeight + lineSpacing) / (singleLineHeight + lineSpacing)
        let computedLineCount = max(1, Int(estimatedLines.rounded(.toNearestOrAwayFromZero)))

        if computedLineCount != lineCount {
            lineCount = computedLineCount
        }
    }
}

private enum LineHeightKind: Hashable {
    case wrapped
    case singleLine
}

private struct LineHeightPreferenceKey: PreferenceKey {
    static var defaultValue: [LineHeightKind: CGFloat] = [:]

    static func reduce(value: inout [LineHeightKind: CGFloat], nextValue: () -> [LineHeightKind: CGFloat]) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}

private struct HeightReader: View {
    let kind: LineHeightKind

    var body: some View {
        GeometryReader { proxy in
            Color.clear
                .preference(key: LineHeightPreferenceKey.self, value: [kind: proxy.size.height])
        }
        .hotReloadable()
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
