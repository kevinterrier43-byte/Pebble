import SwiftUI
import SwiftData

struct PebbleDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    let pebble: Pebble

    @State private var showingReinforcement = false
    @State private var showingBelieveConfirmation = false
    @State private var showingGraduationMessage = false
    @State private var showingReactivation = false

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

                    if
                        pebble.status == .believed,
                        let believedAt = pebble.believedAt
                    {
                        detailRow(
                            title: "Believed",
                            value: believedAt.formatted(
                                date: .abbreviated,
                                time: .omitted
                            )
                        )
                    }
                }

                Spacer(minLength: 20)

                if pebble.status == .active {
                    Button {
                        showingReinforcement = true
                    } label: {
                        Text("Reinforce")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                    }
                    .buttonStyle(.borderedProminent)

                    Button {
                        showingBelieveConfirmation = true
                    } label: {
                        Label(
                            "I believe this now",
                            systemImage: "heart"
                        )
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                    }
                    .buttonStyle(.bordered)
                } else {
                    VStack(alignment: .leading, spacing: 16) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("This Pebble is in your Foundation.")
                                .font(.headline)

                            Text("You made this belief your own.")
                                .foregroundStyle(.secondary)
                        }

                        Button {
                            showingReactivation = true
                        } label: {
                            Label(
                                "I need this Pebble again",
                                systemImage: "arrow.uturn.backward"
                            )
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                        }
                        .buttonStyle(.bordered)
                    }
                }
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
        .confirmationDialog(
            "Move this Pebble to your Foundation?",
            isPresented: $showingBelieveConfirmation,
            titleVisibility: .visible
        ) {
            Button("I believe this now") {
                graduatePebble()
            }

            Button("Cancel", role: .cancel) {
            }
        } message: {
            Text(
                "Choose this when the belief feels like something you genuinely know now."
            )
        }
        .alert(
            "It's yours.",
            isPresented: $showingGraduationMessage
        ) {
            Button("Done") {
                dismiss()
            }
        } message: {
            Text(
                "“\(pebble.text)” has joined your Foundation."
            )
        }
        .sheet(
            isPresented: $showingReactivation,
            onDismiss: {
                if pebble.status == .active {
                    dismiss()
                }
            }
        ) {
            ReactivatePebbleView(pebble: pebble)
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

    private func graduatePebble() {
        pebble.status = .believed

        if pebble.believedAt == nil {
            pebble.believedAt = Date()
        }

        NotificationService.cancelReminder(
            for: pebble
        )

        try? modelContext.save()

        showingGraduationMessage = true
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
