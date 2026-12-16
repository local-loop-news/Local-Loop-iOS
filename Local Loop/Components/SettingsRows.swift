import SwiftUI

struct SettingsRowChevron: View {
    var label: String
    var value: String
    var onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                Text(label)
                    .localLoopTextStyle(.callout, color: LLColor.textPrimary)

                Spacer(minLength: 8)

                HStack(spacing: 4) {
                    Text(value)
                        .localLoopTextStyle(.settingsValue, color: LLColor.textTertiary)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(LLColor.textQuaternary)
                }
            }
            .padding(.vertical, 14)
        }
        .buttonStyle(.plain)
        .hotReloadable()
    }
}

struct SettingsRowToggle: View {
    var label: String
    @Binding var isOn: Bool

    var body: some View {
        HStack(spacing: 12) {
            Text(label)
                .localLoopTextStyle(.callout, color: LLColor.textPrimary)

            Spacer(minLength: 8)

            Toggle("", isOn: $isOn)
                .labelsHidden()
                .tint(LLColor.accentSuccess)
        }
        .padding(.vertical, 14)
        .hotReloadable()
    }
}

struct SettingsRowDisplay: View {
    var label: String
    var value: String

    var body: some View {
        HStack(spacing: 12) {
            Text(label)
                .localLoopTextStyle(.callout, color: LLColor.textPrimary)

            Spacer(minLength: 8)

            Text(value)
                .localLoopTextStyle(.settingsValue, color: LLColor.textTertiary)
        }
        .padding(.vertical, 14)
        .hotReloadable()
    }
}

struct SettingsSegmentedRow<Content: View>: View {
    let label: String
    @ViewBuilder var content: Content

    var body: some View {
        HStack(spacing: 12) {
            Text(label)
                .localLoopTextStyle(.callout, color: LLColor.textPrimary)
                .lineLimit(1)
                .layoutPriority(1)

            Spacer(minLength: 8)

            content
                .frame(maxWidth: 220)
        }
        .padding(.vertical, 14)
        .hotReloadable()
    }
}

struct SettingsRowLink: View {
    var label: String
    var onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                Text(label)
                    .localLoopTextStyle(.callout, color: LLColor.textPrimary)

                Spacer(minLength: 8)

                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(LLColor.textQuaternary)
            }
            .padding(.vertical, 14)
        }
        .buttonStyle(.plain)
        .hotReloadable()
    }
}

#Preview("Chevron") {
    SettingsRowChevron(label: "Text Size", value: "Medium", onTap: {})
}

#Preview("Toggle") {
    @Previewable @State var isOn = true
    SettingsRowToggle(label: "Breaking News Alerts", isOn: $isOn)
}

#Preview("Display") {
    SettingsRowDisplay(label: "Version", value: "1.0")
}

#Preview("Segmented") {
    @Previewable @State var selected = TextSizeOption.medium

    SettingsSegmentedRow(label: "Text Size") {
        Picker("Text Size", selection: $selected) {
            ForEach(TextSizeOption.allCases) { option in
                Text(option.title).tag(option)
            }
        }
        .pickerStyle(.segmented)
    }
    .padding(.horizontal, 20)
}

#Preview("Link") {
    SettingsRowLink(label: "Privacy Policy", onTap: {})
}
