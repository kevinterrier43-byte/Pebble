import SwiftUI
import SwiftData

struct PebbleDetailView: View {
    let pebble: Pebble

    @State private var showingReinforcement = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {

                VStack(alignment: .leading, spacing: 12) {
                    Text(pebble.text)
                        .font(.largeTitle)
                        .fontWeight(.bold)

                    Text(pebble.context.rawValue)
                        .font(.headline)
                        .foregroundStyle(.secondary)
                }

                Divider()

                VStack(alignment: .leading, spacing: 18) {
                    detailRow(
                        title: "How it feels now",
                        value: pebble.currentBelief.rawValue
                    )

                    detailRow(
                        title: "Started",
                        value: pebble.createdAt.formatted(
                            date: .abbreviated,
                            time: .omitted
                        )
                    )

                    detailRow(
                        title: "Reinforced",
                        value: reinforcementText
                    )
                }

                Spacer(minLength: 20)

                Button {
                    showingReinforcement = true
                } label: {
                    Text("Reinforce")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                }
                .buttonStyle(.borderedProminent)
            }
            .padding()
        }
        .navigationTitle("Pebble")
        .navigationBarTitleDisplayMode(.inline)
        .fullScreenCover(
            isPresented: $showingReinforcement
        ) {
            ReinforcementView(pebble: pebble)
        }
    }

    private var reinforcementText: String {
        if pebble.reinforcementCount == 1 {
            return "1 time"
        }

        return "\(pebble.reinforcementCount) times"
    }

    private func detailRow(
        title: String,
        value: String
    ) -> some View {
        HStack {
            Text(title)
                .foregroundStyle(.secondary)

            Spacer()

            Text(value)
                .fontWeight(.medium)
        }
    }
}

#Preview {
    NavigationStack {
        PebbleDetailView(
            pebble: Pebble(
                text: "I am confident.",
                context: .social,
                startingBelief: .aLittle
            )
        )
    }
    .modelContainer(
        for: Pebble.self,
        inMemory: true
    )
}
