import SwiftUI

struct LLSettingsRowChevron: View {
    var label: String
    var value: String
    var onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                Text(label)
                    .textStyle(.callout, color: LLColor.label)

                Spacer(minLength: 8)

                HStack(spacing: 4) {
                    Text(value)
                        .textStyle(.settingsValue, color: LLColor.secondaryLabel)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(LLColor.tertiaryLabel)
                }
            }
            .padding(.vertical, 14)
        }
        .buttonStyle(.plain)
    }
}

struct LocalLoopSettingsRowToggle: View {
    var label: String
    @Binding var isOn: Bool

    var body: some View {
        HStack(spacing: 12) {
            Text(label)
                .textStyle(.callout, color: LLColor.label)

            Spacer(minLength: 8)

            Toggle("", isOn: $isOn)
                .labelsHidden()
                .tint(LLColor.systemGreen)
        }
        .padding(.vertical, 14)
    }
}

struct LocalLoopSettingsRowDisplay: View {
    var label: String
    var value: String

    var body: some View {
        HStack(spacing: 12) {
            Text(label)
                .textStyle(.callout, color: LLColor.label)

            Spacer(minLength: 8)

            Text(value)
                .textStyle(.settingsValue, color: LLColor.secondaryLabel)
        }
        .padding(.vertical, 14)
    }
}

struct LocalLoopSettingsRowLink: View {
    var label: String
    var onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                Text(label)
                    .textStyle(.callout, color: LLColor.label)

                Spacer(minLength: 8)

                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(LLColor.tertiaryLabel)
            }
            .padding(.vertical, 14)
        }
        .buttonStyle(.plain)
    }
}

#Preview("Chevron") {
    LLSettingsRowChevron(label: "Text Size", value: "Medium", onTap: {})
}

#Preview("Toggle") {
    @Previewable @State var isOn = true
    LocalLoopSettingsRowToggle(label: "Breaking News Alerts", isOn: $isOn)
}

#Preview("Display") {
    LocalLoopSettingsRowDisplay(label: "Version", value: "1.0")
}

#Preview("Link") {
    LocalLoopSettingsRowLink(label: "Privacy Policy", onTap: {})
}
