import SwiftUI

struct SetupInstructionsView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Text("Enable ScamFilter on your iPhone to start filtering scam and spam SMS messages.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    VStack(alignment: .leading, spacing: 20) {
                        SetupStep(
                            number: 1,
                            title: "Open Settings",
                            description: "Go to your iPhone's Settings app."
                        )
                        SetupStep(
                            number: 2,
                            title: "Tap Messages",
                            description: "Scroll down and tap on Messages (the green icon)."
                        )
                        SetupStep(
                            number: 3,
                            title: "Unknown & Spam",
                            description: "Scroll to \"Message Filtering\" and tap \"Unknown & Spam\"."
                        )
                        SetupStep(
                            number: 4,
                            title: "Enable SMS Filtering",
                            description: "Toggle on \"Filter Unknown Senders\" and select ScamFilter as your SMS filter."
                        )
                    }

                    // Open Settings button
                    Button {
                        if let url = URL(string: UIApplication.openSettingsURLString) {
                            UIApplication.shared.open(url)
                        }
                    } label: {
                        Label("Open Settings", systemImage: "gear")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.accentColor)
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }

                    // Note
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: "info.circle")
                            .foregroundStyle(.blue)
                            .font(.title3)
                        Text("ScamFilter only processes SMS and MMS messages from unknown senders (people not in your Contacts). iMessages are not filtered.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding()
                    .background(.blue.opacity(0.05))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .padding()
            }
            .navigationTitle("Setup")
        }
    }
}

struct SetupStep: View {
    let number: Int
    let title: String
    let description: String

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            Text("\(number)")
                .font(.headline)
                .foregroundStyle(.white)
                .frame(width: 32, height: 32)
                .background(Color.accentColor)
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                Text(description)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

#Preview {
    SetupInstructionsView()
}
