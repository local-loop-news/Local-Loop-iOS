import SwiftUI
import CoreText

enum LLTypography {
    enum Style {
        case extraLargeTitle2
        case largeTitle
        case title
        case title2
        case title3
        case headline
        case body
        case callout
        case subheadline
        case footnote
        case caption
        case caption2
        case navLabel
        case sourceName
        case metaLabel
        case metaValue
        case articleHeadline
        case featuredHeadline
        case articleSummary
        case settingsValue
        case tabLabel
    }

    static func font(_ style: Style) -> Font {
        registerFontsIfNeeded()

        switch style {
        case .extraLargeTitle2:
            return custom(LLFontName.ptSerifRegular, size: 36, relativeTo: .largeTitle)
        case .largeTitle:
            return custom(LLFontName.ptSerifRegular, size: 34, relativeTo: .largeTitle)
        case .title:
            return custom(LLFontName.ptSerifBold, size: 28, relativeTo: .title)
        case .title2:
            return custom(LLFontName.ptSerifBold, size: 22, relativeTo: .title2)
        case .title3:
            return custom(
                LLFontName.ptSerifRegular,
                size: 20,
                relativeTo: .title3,
                weight: .semibold
            )
        case .headline:
            return custom(LLFontName.latoBold, size: 17, relativeTo: .headline)
        case .body:
            return custom(LLFontName.latoRegular, size: 17, relativeTo: .body)
        case .callout:
            return custom(LLFontName.latoRegular, size: 16, relativeTo: .callout)
        case .subheadline:
            return custom(LLFontName.interRegular, size: 15, relativeTo: .subheadline)
        case .footnote:
            return custom(LLFontName.interRegular, size: 13, relativeTo: .footnote)
        case .caption:
            return custom(LLFontName.interRegular, size: 12, relativeTo: .caption)
        case .caption2:
            return custom(
                LLFontName.interRegular,
                size: 11,
                relativeTo: .caption2,
                weight: .semibold
            )
        case .navLabel:
            return custom(
                LLFontName.interRegular,
                size: 14,
                relativeTo: .subheadline,
                weight: .medium
            )
        case .sourceName:
            return custom(LLFontName.latoBold, size: 16, relativeTo: .callout)
        case .metaLabel:
            return custom(
                LLFontName.interRegular,
                size: 10,
                relativeTo: .caption2,
                weight: .semibold
            )
        case .metaValue:
            return custom(LLFontName.interRegular, size: 10, relativeTo: .caption2)
        case .articleHeadline:
            return custom(LLFontName.ptSerifBold, size: 18, relativeTo: .title3)
        case .featuredHeadline:
            return custom(LLFontName.ptSerifBold, size: 22, relativeTo: .title2)
        case .articleSummary:
            return custom(LLFontName.latoRegular, size: 14, relativeTo: .subheadline)
        case .settingsValue:
            return custom(LLFontName.interRegular, size: 14, relativeTo: .subheadline)
        case .tabLabel:
            return custom(
                LLFontName.interRegular,
                size: 11,
                relativeTo: .caption2,
                weight: .medium
            )
        }
    }

    private static var hasRegisteredFonts = false

    private static func registerFontsIfNeeded() {
        guard hasRegisteredFonts == false else {
            return
        }

        hasRegisteredFonts = true

        let bundledFontFiles = [
            "Inter-VariableFont_opsz,wght.ttf",
            "Lato-Bold.ttf",
            "Lato-Italic.ttf",
            "Lato-Regular.ttf",
            "PTSerif-Bold.ttf",
            "PTSerif-BoldItalic.ttf",
            "PTSerif-Italic.ttf",
            "PTSerif-Regular.ttf"
        ]

        for file in bundledFontFiles {
            guard let url = Bundle.main.url(forResource: file, withExtension: nil) else {
                continue
            }

            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
    }

    private static func custom(
        _ postScriptName: String,
        size: CGFloat,
        relativeTo textStyle: Font.TextStyle,
        weight: Font.Weight? = nil
    ) -> Font {
        var font = Font.custom(postScriptName, size: size, relativeTo: textStyle)
        if let weight {
            font = font.weight(weight)
        }
        return font
    }

    static func tracking(_ style: Style) -> CGFloat {
        switch style {
        case .caption2:
            return 1.2
        case .metaLabel:
            return 0.5
        default:
            return 0
        }
    }
}

private enum LLFontName {
    static let interRegular = "Inter-Regular"
    static let latoRegular = "Lato-Regular"
    static let latoBold = "Lato-Bold"
    static let ptSerifRegular = "PTSerif-Regular"
    static let ptSerifBold = "PTSerif-Bold"
}

private struct LLTextStyleModifier: ViewModifier {
    let style: LLTypography.Style
    let color: Color

    func body(content: Content) -> some View {
        content
            .font(LLTypography.font(style))
            .tracking(LLTypography.tracking(style))
            .foregroundStyle(color)
    }
}

extension View {
    func localLoopTextStyle(
        _ style: LLTypography.Style,
        color: Color = LLColor.accentPrimary
    ) -> some View {
        modifier(LLTextStyleModifier(style: style, color: color))
    }
}
