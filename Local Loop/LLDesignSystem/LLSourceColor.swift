import SwiftUI

enum LLSourceColor {
    private static let paletteHexValues = [
        "#3D7A78",
        "#5C8B6E",
        "#6B5EA8",
        "#5567A8",
        "#7085B8",
        "#A85E78",
        "#B56E5A",
        "#A07040",
        "#8A8540",
        "#8A5A72",
        "#6E7276",
        "#7A7268",
        "#607280",
        "#857A6A",
        "#72607A"
    ]

    private static let orderedSourceIDs = [
        "ketv",
        "wowt",
        "kmtv",
        "fox42",
        "omaha-world-herald",
        "nebraska-examiner",
        "flatwater-free-press",
        "omaha-daily-record",
        "the-reader",
        "noise-omaha",
        "omaha-star",
        "ap-omaha",
        "nebraska-news-service"
    ]

    static func color(for sourceID: String) -> Color {
        if let index = orderedSourceIDs.firstIndex(of: sourceID) {
            return Color(llHex: paletteHexValues[index % paletteHexValues.count])
        }

        let fallbackIndex = abs(sourceID.hashValue) % paletteHexValues.count
        return Color(llHex: paletteHexValues[fallbackIndex])
    }
}

private extension Color {
    init(llHex hex: String) {
        let cleaned = hex
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "#", with: "")

        guard cleaned.count == 6,
              let value = Int(cleaned, radix: 16)
        else {
            self = .gray
            return
        }

        let red = Double((value >> 16) & 0xFF) / 255
        let green = Double((value >> 8) & 0xFF) / 255
        let blue = Double(value & 0xFF) / 255

        self = Color(red: red, green: green, blue: blue)
    }
}
