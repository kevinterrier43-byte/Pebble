import SwiftUI
import SwiftData

struct ReactivatePebbleView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    let pebble: Pebble

    @State private var selectedBelief: BeliefLevel

    init(pebble: Pebble) {
        self.pebble = pebble

        _selectedBelief = State(
            initialValue: pebble.currentBelief
        )
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Bring this Pebble back?")
                        .font(.largeTitle)
                        .fontWeight(.bold)

                    Text(pebble.text)
                        .font(.title3)

                    Text(
                        "Beliefs can change. How true does this feel right now?"
                    )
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
                    Task {
                        await reactivatePebble()
                    }
                } label: {
                    Text("Bring Pebble Back")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                }
                .buttonStyle(.borderedProminent)
            }
            .padding()
            .navigationTitle("Return to Pebbles")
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

    @MainActor
    private func reactivatePebble() async {
        pebble.currentBelief = selectedBelief
        pebble.status = .active

        try? modelContext.save()
        
        WidgetDataService.refresh(
            modelContext: modelContext
        )

        if pebble.reminderEnabled {
            let granted =
                await NotificationService
                    .requestAuthorizationIfNeeded()

            if granted {
                try? await NotificationService
                    .scheduleReminder(for: pebble)
            } else {
                pebble.reminderEnabled = false
                try? modelContext.save()
            }
        }

        dismiss()
    }
}

#Preview {
    ReactivatePebbleView(
        pebble: Pebble(
            text: "I am confident.",
            context: .social,
            startingBelief: .aLittle,
            currentBelief: .mostlyTrue,
            status: .believed,
            believedAt: Date()
        )
    )
    .modelContainer(
        for: Pebble.self,
        inMemory: true
    )
}
