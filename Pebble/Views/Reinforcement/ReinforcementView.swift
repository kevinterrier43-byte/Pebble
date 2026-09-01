import SwiftUI
import SwiftData

struct ReinforcementView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    let pebble: Pebble

    @State private var repetitionCount = 0
    @State private var isSquished = false
    @State private var isReflecting = false
    @State private var selectedBelief: BeliefLevel

    init(pebble: Pebble) {
        self.pebble = pebble
        _selectedBelief = State(
            initialValue: pebble.currentBelief
        )
    }

    var body: some View {
        NavigationStack {
            Group {
                if isReflecting {
                    reflectionView
                } else {
                    reinforcementView
                }
            }
            .padding()
            .navigationTitle(
                isReflecting ? "Reflect" : "Reinforce"
            )
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
        }
        .sensoryFeedback(
            .impact(weight: .light, intensity: 0.7),
            trigger: repetitionCount
        )
    }

    // MARK: - Reinforcement

    private var reinforcementView: some View {
        VStack(spacing: 28) {
            Spacer()

            VStack(spacing: 12) {
                Text(pebble.text)
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)

                Text("Say it. Let yourself sit with it.")
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            Spacer()

            Button {
                registerRepetition()
            } label: {
                pebbleGraphic
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Reinforce Pebble")
            .accessibilityHint(
                "Tap after repeating your belief"
            )

            VStack(spacing: 8) {
                if repetitionCount == 0 {
                    Text(
                        "Tap the Pebble after you've repeated it."
                    )
                } else {
                    Text(repetitionText)
                }

                Text("There is no required number.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .multilineTextAlignment(.center)

            Spacer()

            Button {
                withAnimation {
                    isReflecting = true
                }
            } label: {
                Text("I'm done")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
            }
            .buttonStyle(.borderedProminent)
            .disabled(repetitionCount == 0)
        }
    }

    // MARK: - Reflection

    private var reflectionView: some View {
        VStack(alignment: .leading, spacing: 24) {
            Spacer()

            VStack(alignment: .leading, spacing: 10) {
                Text("How does it feel today?")
                    .font(.largeTitle)
                    .fontWeight(.bold)

                Text("There's no right answer.")
                    .foregroundStyle(.secondary)
            }

            VStack(spacing: 12) {
                ForEach(BeliefLevel.allCases, id: \.self) { level in
                    Button {
                        selectedBelief = level
                    } label: {
                        HStack {
                            Text(level.rawValue)

                            Spacer()

                            Image(
                                systemName:
                                    selectedBelief == level
                                    ? "checkmark.circle.fill"
                                    : "circle"
                            )
                        }
                        .font(.headline)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }

            Spacer()

            Button {
                completeSession()
            } label: {
                Text("Save Reflection")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
            }
            .buttonStyle(.borderedProminent)
        }
    }

    // MARK: - Pebble Graphic

    private var pebbleGraphic: some View {
        ZStack {
            RoundedRectangle(
                cornerRadius: 70,
                style: .continuous
            )
            .fill(Color.secondary.opacity(0.15))
            .frame(width: 210, height: 160)

            VStack(spacing: 14) {
                HStack(spacing: 34) {
                    Circle()
                        .frame(width: 8, height: 8)

                    Circle()
                        .frame(width: 8, height: 8)
                }

                Capsule()
                    .frame(width: 30, height: 3)
            }
            .foregroundStyle(
                Color.primary.opacity(0.55)
            )
        }
        .scaleEffect(
            x: isSquished ? 1.08 : 1,
            y: isSquished ? 0.88 : 1
        )
    }

    // MARK: - Helpers

    private var repetitionText: String {
        if repetitionCount == 1 {
            return "Repeated once this session"
        }

        return "Repeated \(repetitionCount) times this session"
    }

    private func registerRepetition() {
        repetitionCount += 1

        withAnimation(
            .spring(
                response: 0.18,
                dampingFraction: 0.55
            )
        ) {
            isSquished = true
        }

        DispatchQueue.main.asyncAfter(
            deadline: .now() + 0.12
        ) {
            withAnimation(
                .spring(
                    response: 0.22,
                    dampingFraction: 0.65
                )
            ) {
                isSquished = false
            }
        }
    }

    private func completeSession() {
        pebble.reinforcementCount += 1
        pebble.currentBelief = selectedBelief

        try? modelContext.save()

        WidgetDataService.refresh(
            modelContext: modelContext
        )

        dismiss()
    }
}

#Preview {
    ReinforcementView(
        pebble: Pebble(
            text: "I am confident.",
            context: .social,
            startingBelief: .aLittle
        )
    )
    .modelContainer(
        for: Pebble.self,
        inMemory: true
    )
}
