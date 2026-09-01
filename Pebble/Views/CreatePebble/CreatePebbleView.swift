import SwiftUI
import SwiftData

struct CreatePebbleView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @State private var text = ""
    @State private var context: PebbleContext = .anytime
    @State private var startingBelief: BeliefLevel = .aLittle
    @State private var step = 0

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {

                progressIndicator

                Group {
                    switch step {
                    case 0:
                        beliefStep

                    case 1:
                        contextStep

                    default:
                        beliefLevelStep
                    }
                }

                Spacer()

                navigationButtons
            }
            .padding()
            .navigationTitle("New Pebble")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }

    // MARK: - Step 1

    private var beliefStep: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("What do you want to believe?")
                .font(.largeTitle)
                .fontWeight(.bold)

            Text("Something you want to remember, practice, or grow into.")
                .foregroundStyle(.secondary)

            TextField(
                "I am confident.",
                text: $text,
                axis: .vertical
            )
            .textFieldStyle(.roundedBorder)
            .lineLimit(3...6)
            .font(.title3)
        }
    }

    // MARK: - Step 2

    private var contextStep: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("When would this help?")
                .font(.largeTitle)
                .fontWeight(.bold)

            Text("Choose the kind of moment where you'd like this thought nearby.")
                .foregroundStyle(.secondary)

            VStack(spacing: 12) {
                ForEach(PebbleContext.allCases, id: \.self) { option in
                    Button {
                        context = option
                    } label: {
                        HStack {
                            Text(option.rawValue)

                            Spacer()

                            Image(
                                systemName:
                                    context == option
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
        }
    }

    // MARK: - Step 3

    private var beliefLevelStep: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("How true does this feel right now?")
                .font(.largeTitle)
                .fontWeight(.bold)

            Text("There's no right answer.")
                .foregroundStyle(.secondary)

            VStack(spacing: 12) {
                ForEach(BeliefLevel.allCases, id: \.self) { level in
                    Button {
                        startingBelief = level
                    } label: {
                        HStack {
                            Text(level.rawValue)

                            Spacer()

                            Image(
                                systemName:
                                    startingBelief == level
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
        }
    }

    // MARK: - Progress

    private var progressIndicator: some View {
        HStack(spacing: 8) {
            ForEach(0..<3, id: \.self) { index in
                Capsule()
                    .fill(index <= step ? Color.accentColor : Color.secondary.opacity(0.25))
                    .frame(height: 5)
            }
        }
    }

    // MARK: - Navigation

    private var navigationButtons: some View {
        HStack {
            if step > 0 {
                Button("Back") {
                    step -= 1
                }
                .buttonStyle(.bordered)
            }

            Spacer()

            if step < 2 {
                Button("Next") {
                    step += 1
                }
                .buttonStyle(.borderedProminent)
                .disabled(step == 0 && trimmedText.isEmpty)
            } else {
                Button("Create Pebble") {
                    createPebble()
                }
                .buttonStyle(.borderedProminent)
            }
        }
    }

    private var trimmedText: String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func createPebble() {
        let pebble = Pebble(
            text: trimmedText,
            context: context,
            startingBelief: startingBelief
        )

        modelContext.insert(pebble)
        dismiss()
    }
}

#Preview {
    CreatePebbleView()
        .modelContainer(for: Pebble.self, inMemory: true)
}
