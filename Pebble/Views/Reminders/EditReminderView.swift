import SwiftUI
import SwiftData

struct EditReminderView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    let pebble: Pebble

    @State private var reminderEnabled: Bool
    @State private var reminderTime: Date
    @State private var isSaving = false

    @State private var showingError = false
    @State private var errorMessage = ""

    init(pebble: Pebble) {
        self.pebble = pebble

        _reminderEnabled = State(
            initialValue: pebble.reminderEnabled
        )

        let initialTime =
            Calendar.current.date(
                bySettingHour: pebble.reminderHour ?? 9,
                minute: pebble.reminderMinute ?? 0,
                second: 0,
                of: Date()
            ) ?? Date()

        _reminderTime = State(
            initialValue: initialTime
        )
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Toggle(
                        "Remind me daily",
                        isOn: $reminderEnabled
                    )

                    if reminderEnabled {
                        DatePicker(
                            "Reminder time",
                            selection: $reminderTime,
                            displayedComponents: .hourAndMinute
                        )
                    }
                } header: {
                    Text("Reminder")
                } footer: {
                    if reminderEnabled {
                        Text(
                            "Pebble will bring this thought back every day at this time."
                        )
                    } else {
                        Text(
                            "This Pebble won't send daily notifications."
                        )
                    }
                }
            }
            .navigationTitle("Reminder")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(
                    placement: .cancellationAction
                ) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .disabled(isSaving)
                }

                ToolbarItem(
                    placement: .confirmationAction
                ) {
                    Button {
                        Task {
                            await saveReminder()
                        }
                    } label: {
                        if isSaving {
                            ProgressView()
                        } else {
                            Text("Save")
                        }
                    }
                    .disabled(isSaving)
                }
            }
            .alert(
                "Reminder couldn't be saved",
                isPresented: $showingError
            ) {
                Button("OK") {
                }
            } message: {
                Text(errorMessage)
            }
        }
    }

    @MainActor
    private func saveReminder() async {
        isSaving = true

        // Remove the old scheduled notification first.
        NotificationService.cancelReminder(
            for: pebble
        )

        // User turned reminders off.
        guard reminderEnabled else {
            pebble.reminderEnabled = false

            try? modelContext.save()

            isSaving = false
            dismiss()
            return
        }

        // Ask only if permission is still needed.
        let granted =
            await NotificationService
                .requestAuthorizationIfNeeded()

        guard granted else {
            pebble.reminderEnabled = false

            try? modelContext.save()

            errorMessage =
                "Notifications aren't currently allowed for Pebble."

            isSaving = false
            showingError = true
            return
        }

        let components =
            Calendar.current.dateComponents(
                [.hour, .minute],
                from: reminderTime
            )

        pebble.reminderEnabled = true
        pebble.reminderHour = components.hour
        pebble.reminderMinute = components.minute

        do {
            try modelContext.save()

            try await NotificationService
                .scheduleReminder(for: pebble)

            isSaving = false
            dismiss()
        } catch {
            pebble.reminderEnabled = false
            try? modelContext.save()

            errorMessage =
                "Pebble saved your changes, but the notification couldn't be scheduled."

            isSaving = false
            showingError = true
        }
    }
}

#Preview {
    EditReminderView(
        pebble: Pebble(
            text: "I am confident.",
            context: .social,
            startingBelief: .aLittle,
            reminderEnabled: true,
            reminderHour: 18,
            reminderMinute: 30
        )
    )
    .modelContainer(
        for: Pebble.self,
        inMemory: true
    )
}
