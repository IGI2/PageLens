#if os(macOS)
import IAMJARLDesignTokens
import SwiftUI

private typealias Palette = DesignTokens.Palette

/// The window on a Mac: a grouped form with the system's own text and controls, like System Settings.
struct MacContent: View {
    let status: SafariExtension.Status

    var body: some View {
        Form {
            Section {
                HStack(spacing: DesignTokens.Spacing.md) {
                    Image("Mark")
                        .resizable()
                        .frame(width: 48, height: 48)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading) {
                        Text("PageLens")
                            .font(.title2.bold())
                            .accessibilityAddTraits(.isHeader)
                        Text("See the carbon footprint of any web page.")
                            .foregroundStyle(Palette.Text.secondary)
                    }
                }
                HStack {
                    Label(status.title, systemImage: status.symbol)
                        .foregroundStyle(status == .on ? Palette.State.success : .primary)
                    Spacer()
                    Button("Open Safari’s Settings…", action: SafariExtension.openSettings)
                }
            }

            if status != .on {
                Section("Turn it on") {
                    step(1, "Open Safari’s settings with the button above.")
                    step(2, "Turn on **PageLens** in the list of extensions.")
                }
            }

            Section("Measure a page") {
                step(1, "Open a web page in Safari.")
                step(2, "Click the PageLens button in the toolbar.")
                step(3, "If Safari asks, allow PageLens on the page.")
            }

            Section("What leaves your device") {
                Text(AppInfo.privacy)
                    .foregroundStyle(Palette.Text.secondary)
            }

            Section {
                link("Website and guide", AppInfo.website, symbol: "globe")
                link("Privacy policy", AppInfo.privacyPolicy, symbol: "hand.raised")
                link("Send feedback", AppInfo.feedback, symbol: "envelope")
            }
        }
        .formStyle(.grouped)
    }

    private func step(_ number: Int, _ text: LocalizedStringKey) -> some View {
        Label {
            Text(text)
        } icon: {
            Image(systemName: "\(number).circle")
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private func link(_ title: LocalizedStringKey, _ address: String, symbol: String) -> some View {
        if let url = URL(string: address) {
            Link(destination: url) {
                Label(title, systemImage: symbol)
                    .foregroundStyle(Palette.primary)
            }
        }
    }
}
#endif
