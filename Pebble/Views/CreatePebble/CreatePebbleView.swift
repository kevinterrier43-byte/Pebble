import SwiftUI
import SwiftData

struct CreatePebbleView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @State private var text = ""
    @State private var context: PebbleContext = .anytime
    @State private var startingBelief: BeliefLevel = .aLittle
    @State private var step = 0

    @State private var reminderEnabled = false

    @State private var reminderTime =
        Calendar.current.date(
            bySettingHour: 9,
            minute: 0,
            second: 0,
            of: Date()
        ) ?? Date()

    @State private var isCreating = false
    @State private var showingReminderProblem = false
    @State private var reminderProblemText = ""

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

                    case 2:
                        beliefLevelStep

                    default:
                        reminderStep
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
            .alert(
                "Reminder not enabled",
                isPresented: $showingReminderProblem
            ) {
                Button("Done") {
                    dismiss()
                }
            } message: {
                Text(reminderProblemText)
            }
        }
    }

    // MARK: - Step 1

    private var beliefStep: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("What do you want to believe?")
                .font(.largeTitle)
                .fontWeight(.bold)

            Text(
                "Something you want to remember, practice, or grow into."
            )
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

            Text(
                "Choose the kind of moment where you'd like this thought nearby."
            )
            .foregroundStyle(.secondary)

            VStack(spacing: 12) {
                ForEach(
                    PebbleContext.allCases,
                    id: \.self
                ) { option in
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
                ForEach(
                    BeliefLevel.allCases,
                    id: \.self
                ) { level in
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

    // MARK: - Step 4

    private var reminderStep: some View {
        VStack(alignment: .leading, spacing: 24) {
            VStack(alignment: .leading, spacing: 10) {
                Text("Want Pebble to remind you?")
                    .font(.largeTitle)
                    .fontWeight(.bold)

                Text(
                    "Bring this thought back when you might need it."
                )
                .foregroundStyle(.secondary)
            }

            Toggle(
                "Remind me daily",
                isOn: $reminderEnabled
            )
            .font(.headline)

            if reminderEnabled {
                DatePicker(
                    "Reminder time",
                    selection: $reminderTime,
                    displayedComponents: .hourAndMinute
                )

                Text(
                    "Pebble will ask for notification permission when you create this reminder."
                )
                .font(.footnote)
                .foregroundStyle(.secondary)
            } else {
                Text(
                    "You can use Pebble without notifications."
                )
                .font(.footnote)
                .foregroundStyle(.secondary)
            }
        }
    }

    // MARK: - Progress

    private var progressIndicator: some View {
        HStack(spacing: 8) {
            ForEach(0..<4, id: \.self) { index in
                Capsule()
                    .fill(
                        index <= step
                        ? Color.accentColor
                        : Color.secondary.opacity(0.25)
                    )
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
                .disabled(isCreating)
            }

            Spacer()

            if step < 3 {
                Button("Next") {
                    step += 1
                }
                .buttonStyle(.borderedProminent)
                .disabled(
                    isCreating ||
                    (step == 0 && trimmedText.isEmpty)
                )
            } else {
                Button {
                    Task {
                        await createPebble()
                    }
                } label: {
                    if isCreating {
                        ProgressView()
                    } else {
                        Text("Create Pebble")
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(isCreating)
            }
        }
    }

    private var trimmedText: String {
        text.trimmingCharacters(
            in: .whitespacesAndNewlines
        )
    }

    @MainActor
    private func createPebble() async {
        guard !trimmedText.isEmpty else {
            return
        }

        isCreating = true

        let components = Calendar.current.dateComponents(
            [.hour, .minute],
            from: reminderTime
        )

        let pebble = Pebble(
            text: trimmedText,
            context: context,
            startingBelief: startingBelief,
            reminderEnabled: reminderEnabled,
            reminderHour:
                reminderEnabled ? components.hour : nil,
            reminderMinute:
                reminderEnabled ? components.minute : nil
        )

        modelContext.insert(pebble)

        try? modelContext.save()

        WidgetDataService.refresh(
            modelContext: modelContext
        )

        try? modelContext.save()

        guard reminderEnabled else {
            isCreating = false
            dismiss()
            return
        }

        let granted =
            await NotificationService
                .requestAuthorizationIfNeeded()

        guard granted else {
            pebble.reminderEnabled = false
            try? modelContext.save()

            reminderProblemText =
                "Your Pebble was created, but notifications aren't currently allowed. The Pebble itself is still saved."

            isCreating = false
            showingReminderProblem = true
            return
        }

        do {
            try await NotificationService
                .scheduleReminder(for: pebble)

            isCreating = false
            dismiss()
        } catch {
            pebble.reminderEnabled = false
            try? modelContext.save()

            reminderProblemText =
                "Your Pebble was created, but its reminder couldn't be scheduled."

            isCreating = false
            showingReminderProblem = true
        }
    }
}

#Preview {
    CreatePebbleView()
        .modelContainer(
            for: Pebble.self,
            inMemory: true
        )
}
