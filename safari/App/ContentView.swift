import IAMJARLDesignTokens
import SwiftUI

private typealias Palette = DesignTokens.Palette
private typealias Spacing = DesignTokens.Spacing

struct ContentView: View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var status = SafariExtension.Status.unknown

    var body: some View {
        content
            .tint(Palette.primary)
            // Also runs when the user comes back from Safari's settings.
            .task(id: scenePhase) {
                guard scenePhase == .active else { return }
                status = await SafariExtension.status()
            }
    }

    #if os(macOS)
    private var content: some View {
        MacContent(status: status)
    }
    #else
    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.xxl) {
                Header()
                StatusCard(status: status)
                if status != .on {
                    Steps(title: "Turn it on", steps: Self.turnOnSteps)
                }
                Steps(title: "Measure a page", steps: Self.measureSteps)
                PrivacyNote()
                Links()
            }
            .frame(maxWidth: 560, alignment: .leading)
            .padding(Spacing.xxl)
            .frame(maxWidth: .infinity)
        }
        .background(Palette.Background.app)
        .foregroundStyle(Palette.Text.primary)
    }

    private static let turnOnSteps: [LocalizedStringKey] = [
        "Open a web page in Safari.",
        "Tap the button at the left of the address, then **Manage Extensions**.",
        "Turn on **PageLens**.",
    ]
    private static let measureSteps: [LocalizedStringKey] = [
        "Open a web page in Safari.",
        "Tap the button at the left of the address, then **PageLens**.",
        "If Safari asks, allow PageLens on the page.",
    ]
    #endif
}

/// What the window says on every device.
enum AppInfo {
    static var privacy: LocalizedStringKey {
        "Only the site’s name, such as example.com. PageLens sends it to The Green Web Foundation to check for green hosting. The page is measured on your device."
    }
    static let website = "https://pagelens.iamjarl.com"
    static let privacyPolicy = "https://pagelens.iamjarl.com/privacy.html"
    static let feedback = "mailto:support@iamjarl.com?subject=PageLens%20for%20Safari"
}

extension SafariExtension.Status {
    var title: LocalizedStringKey {
        switch self {
        case .on: "PageLens is on in Safari"
        case .off: "PageLens is off in Safari"
        case .unknown: "PageLens works inside Safari"
        }
    }

    var symbol: String {
        switch self {
        case .on: "checkmark.circle.fill"
        case .off: "circle.dashed"
        case .unknown: "safari"
        }
    }
}

#if !os(macOS)
private struct Header: View {
    var body: some View {
        HStack(spacing: Spacing.lg) {
            Image("Mark")
                .resizable()
                .frame(width: 64, height: 64)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text("PageLens")
                    .ijFont(.xl, weight: .bold)
                    .accessibilityAddTraits(.isHeader)
                Text("See the carbon footprint of any web page.")
                    .ijFont(.base)
                    .foregroundStyle(Palette.Text.secondary)
            }
        }
    }
}

private struct StatusCard: View {
    let status: SafariExtension.Status

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            Label(status.title, systemImage: status.symbol)
                .ijFont(.base, weight: .semibold)
                .foregroundStyle(status == .on ? Palette.State.success : Palette.Text.primary)
            if SafariExtension.canOpenSettings {
                Button("Open Safari’s settings", action: SafariExtension.openSettings)
                    .buttonStyle(PrimaryButtonStyle())
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Spacing.lg)
        .background(Palette.Background.card, in: .rect(cornerRadius: DesignTokens.Radius.lg))
    }
}

private struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .ijFont(.base, weight: .semibold)
            .foregroundStyle(Palette.onPrimary)
            .padding(.horizontal, Spacing.lg)
            .frame(minHeight: 44)
            .background(
                configuration.isPressed ? Palette.primaryPressed : Palette.primary,
                in: .rect(cornerRadius: DesignTokens.Radius.md)
            )
    }
}

private struct Steps: View {
    let title: LocalizedStringKey
    /// Fixed lists, so the position is a stable identity.
    let steps: [LocalizedStringKey]

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            Text(title)
                .ijFont(.lg, weight: .semibold)
                .accessibilityAddTraits(.isHeader)
            ForEach(steps.indices, id: \.self) { index in
                HStack(alignment: .firstTextBaseline, spacing: Spacing.sm) {
                    Text("\(index + 1).")
                        .monospacedDigit()
                        .foregroundStyle(Palette.Text.secondary)
                    Text(steps[index])
                }
                .ijFont(.base)
                .accessibilityElement(children: .combine)
            }
        }
    }
}

private struct PrivacyNote: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("What leaves your device")
                .ijFont(.lg, weight: .semibold)
                .accessibilityAddTraits(.isHeader)
            Text(AppInfo.privacy)
                .ijFont(.base)
                .foregroundStyle(Palette.Text.secondary)
        }
    }
}

private struct Links: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            LinkRow(title: "Website and guide", address: AppInfo.website)
            LinkRow(title: "Privacy policy", address: AppInfo.privacyPolicy)
            LinkRow(title: "Send feedback", address: AppInfo.feedback)
        }
    }
}

private struct LinkRow: View {
    let title: LocalizedStringKey
    let address: String

    var body: some View {
        if let url = URL(string: address) {
            Link(title, destination: url)
                .ijFont(.base)
                .foregroundStyle(Palette.primary)
                .frame(minHeight: 44)
                .contentShape(.rect)
        }
    }
}
#endif

#Preview {
    ContentView()
}
