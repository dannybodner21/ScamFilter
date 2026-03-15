import SwiftUI

struct PrivacyView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Hero
                    VStack(spacing: 12) {
                        Image(systemName: "lock.shield.fill")
                            .font(.system(size: 56))
                            .foregroundStyle(.green)

                        Text("Your Privacy is Absolute")
                            .font(.title2.bold())

                        Text("ScamFilter is designed from the ground up to protect your privacy.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 24)

                    // Privacy guarantees
                    VStack(alignment: .leading, spacing: 16) {
                        PrivacyItem(
                            icon: "iphone",
                            title: "100% On-Device Processing",
                            description: "All message analysis happens entirely on your iPhone. The filtering extension runs in a sandboxed environment with no network access."
                        )
                        PrivacyItem(
                            icon: "network.slash",
                            title: "Zero Network Calls",
                            description: "ScamFilter makes absolutely no network requests. Your message content is never transmitted anywhere, for any reason."
                        )
                        PrivacyItem(
                            icon: "externaldrive.badge.xmark",
                            title: "No Data Storage",
                            description: "Message content is never stored, logged, or cached. Only aggregate statistics (total counts) are saved — never message text or sender information."
                        )
                        PrivacyItem(
                            icon: "person.slash",
                            title: "No Tracking or Analytics",
                            description: "No analytics SDKs, no crash reporters, no usage tracking. We don't know who you are, and we don't want to."
                        )
                        PrivacyItem(
                            icon: "cpu",
                            title: "On-Device ML Model",
                            description: "Our scam detection model runs entirely on your device's Neural Engine. It was trained before shipping and never phones home."
                        )
                    }

                    Divider()

                    // Technical details
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Technical Details")
                            .font(.headline)

                        Text("""
                        ScamFilter uses Apple's IdentityLookup framework (ILMessageFilterExtension) \
                        to analyze incoming SMS and MMS messages from unknown senders. The extension \
                        runs in a sandboxed process with no network entitlements.

                        Classification is performed using a combination of pattern-matching heuristic \
                        rules and a Core ML text classification model (NLModel). Both operate entirely \
                        on-device.

                        The only data shared between the filter extension and this app is aggregate \
                        statistics (message counts by category), stored in a shared App Group container \
                        using UserDefaults. No message content is ever persisted.
                        """)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    }
                }
                .padding()
            }
            .navigationTitle("Privacy")
        }
    }
}

struct PrivacyItem: View {
    let icon: String
    let title: String
    let description: String

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(.green)
                .frame(width: 28)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline.bold())
                Text(description)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

#Preview {
    PrivacyView()
}
