import SwiftUI
import SwiftData

struct CreatePebbleView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @State private var text = ""
    @State private var context: PebbleContext = .anytime
    @State private var startingBelief: BeliefLevel = .aLittle

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(
                        "I am confident.",
                        text: $text,
                        axis: .vertical
                    )
                    .lineLimit(3...6)
                } header: {
                    Text("What do you want to believe?")
                } footer: {
                    Text("Something you want to remember, practice, or grow into.")
                }

                Section("When would this help?") {
                    Picker("Context", selection: $context) {
                        ForEach(PebbleContext.allCases, id: \.self) { context in
                            Text(context.rawValue)
                                .tag(context)
                        }
                    }
                }

                Section {
                    Picker("Belief", selection: $startingBelief) {
                        ForEach(BeliefLevel.allCases, id: \.self) { level in
                            Text(level.rawValue)
                                .tag(level)
                        }
                    }
                } header: {
                    Text("How true does this feel right now?")
                } footer: {
                    Text("There's no right answer.")
                }
            }
            .navigationTitle("New Pebble")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        createPebble()
                    }
                    .disabled(trimmedText.isEmpty)
                }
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
