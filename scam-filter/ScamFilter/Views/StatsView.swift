import SwiftUI

struct StatsView: View {
    @EnvironmentObject var viewModel: StatsViewModel

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Hero stat
                    VStack(spacing: 8) {
                        Text("\(viewModel.totalFiltered)")
                            .font(.system(size: 64, weight: .bold, design: .rounded))
                            .foregroundStyle(.accent)
                        Text("Messages Filtered")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 32)
                    .background(.ultraThinMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 16))

                    // Breakdown
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 16) {
                        StatCard(
                            title: "Scam",
                            count: viewModel.scamCount,
                            icon: "exclamationmark.shield",
                            color: .red
                        )
                        StatCard(
                            title: "Spam",
                            count: viewModel.spamCount,
                            icon: "xmark.bin",
                            color: .orange
                        )
                        StatCard(
                            title: "Promotion",
                            count: viewModel.promotionCount,
                            icon: "tag",
                            color: .blue
                        )
                        StatCard(
                            title: "Transaction",
                            count: viewModel.transactionCount,
                            icon: "creditcard",
                            color: .green
                        )
                    }

                    // Reset button
                    Button(role: .destructive) {
                        viewModel.resetStats()
                    } label: {
                        Label("Reset Statistics", systemImage: "arrow.counterclockwise")
                            .font(.footnote)
                    }
                    .padding(.top, 8)
                }
                .padding()
            }
            .navigationTitle("ScamFilter")
            .onAppear {
                viewModel.refresh()
            }
        }
    }
}

struct StatCard: View {
    let title: String
    let count: Int
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)

            Text("\(count)")
                .font(.title.bold().monospacedDigit())

            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(color.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

#Preview {
    StatsView()
        .environmentObject(StatsViewModel())
}
