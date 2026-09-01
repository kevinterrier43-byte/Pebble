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
    @State private var showingEditReminder = false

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

                    if pebble.status == .active {
                        detailRow(
                            title: "Reminder",
                            value: reminderText
                        )
                    }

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
                        showingEditReminder = true
                    } label: {
                        Label(
                            pebble.reminderEnabled
                                ? "Edit Reminder"
                                : "Add Reminder",
                            systemImage: "bell"
                        )
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                    }
                    .buttonStyle(.bordered)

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
            isPresented: $showingEditReminder
        ) {
            EditReminderView(pebble: pebble)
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

    private var reminderText: String {
        guard
            pebble.reminderEnabled,
            let hour = pebble.reminderHour,
            let minute = pebble.reminderMinute
        else {
            return "Off"
        }

        let date = Calendar.current.date(
            bySettingHour: hour,
            minute: minute,
            second: 0,
            of: Date()
        )

        return date?.formatted(
            date: .omitted,
            time: .shortened
        ) ?? "On"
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

        WidgetDataService.refresh(
            modelContext: modelContext
        )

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
