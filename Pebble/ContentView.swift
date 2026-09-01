import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        TabView {
            TodayView()
                .tabItem {
                    Label("Today", systemImage: "sun.max")
                }

            PebblesView()
                .tabItem {
                    Label("Pebbles", systemImage: "circle.grid.2x2")
                }

            FoundationView()
                .tabItem {
                    Label("I Believe", systemImage: "sparkles")
                }
        }
        .task {
            WidgetDataService.refresh(
                modelContext: modelContext
            )
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active {
                WidgetDataService.refresh(
                    modelContext: modelContext
                )
            }
        }
    }
}

struct TodayView: View {
    @Query(sort: \Pebble.createdAt, order: .reverse)
    private var pebbles: [Pebble]

    @State private var showingCreatePebble = false
    @State private var showingReinforcement = false

    private var activePebbles: [Pebble] {
        pebbles.filter { $0.status == .active }
    }

    private var foundationCount: Int {
        pebbles.filter { $0.status == .believed }.count
    }

    private var featuredPebble: Pebble? {
        activePebbles.first
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    Text("What do you need right now?")
                        .font(.largeTitle)
                        .fontWeight(.bold)

                    if let pebble = featuredPebble {
                        featuredPebbleCard(pebble)
                    } else {
                        emptyState
                    }

                    HStack(spacing: 12) {
                        statCard(
                            value: "\(activePebbles.count)",
                            label: "Growing"
                        )

                        statCard(
                            value: "\(foundationCount)",
                            label: "I Believe"
                        )
                    }

                    if !activePebbles.isEmpty {
                        VStack(alignment: .leading, spacing: 14) {
                            Text("Your Pebbles")
                                .font(.title2)
                                .fontWeight(.semibold)

                            ForEach(activePebbles.prefix(3)) { pebble in
                                NavigationLink {
                                    PebbleDetailView(pebble: pebble)
                                } label: {
                                    HStack {
                                        VStack(
                                            alignment: .leading,
                                            spacing: 6
                                        ) {
                                            Text(pebble.text)
                                                .font(.headline)
                                                .foregroundStyle(.primary)

                                            Text(
                                                "\(pebble.context.rawValue) • \(pebble.currentBelief.rawValue)"
                                            )
                                            .font(.subheadline)
                                            .foregroundStyle(.secondary)
                                        }

                                        Spacer()

                                        Image(systemName: "chevron.right")
                                            .font(.footnote)
                                            .foregroundStyle(.secondary)
                                    }
                                    .padding()
                                    .background(
                                        Color.secondary.opacity(0.08)
                                    )
                                    .clipShape(
                                        RoundedRectangle(
                                            cornerRadius: 16,
                                            style: .continuous
                                        )
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Today")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingCreatePebble = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("Create Pebble")
                }
            }
            .sheet(isPresented: $showingCreatePebble) {
                CreatePebbleView()
            }
            .fullScreenCover(
                isPresented: $showingReinforcement
            ) {
                if let pebble = featuredPebble {
                    ReinforcementView(pebble: pebble)
                }
            }
        }
    }

    private func featuredPebbleCard(
        _ pebble: Pebble
    ) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("For right now")
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)

            Text(pebble.text)
                .font(.title)
                .fontWeight(.semibold)

            HStack {
                Text(pebble.context.rawValue)
                Text("•")
                Text(pebble.currentBelief.rawValue)
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)

            Button {
                showingReinforcement = true
            } label: {
                Label(
                    "Reinforce",
                    systemImage: "hand.tap"
                )
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding()
            }
            .buttonStyle(.borderedProminent)

            NavigationLink {
                PebbleDetailView(pebble: pebble)
            } label: {
                Text("View Pebble")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
        }
        .padding()
        .background(
            Color.secondary.opacity(0.08)
        )
        .clipShape(
            RoundedRectangle(
                cornerRadius: 24,
                style: .continuous
            )
        )
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "circle")
                .font(.largeTitle)
                .foregroundStyle(.secondary)

            Text("No active Pebbles yet")
                .font(.title2)
                .fontWeight(.semibold)

            Text(
                "Create a thought you want to remember, practice, or grow into."
            )
            .foregroundStyle(.secondary)
            .multilineTextAlignment(.center)

            Button {
                showingCreatePebble = true
            } label: {
                Label(
                    "Create a Pebble",
                    systemImage: "plus"
                )
            }
            .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 28)
    }

    private func statCard(
        value: String,
        label: String
    ) -> some View {
        VStack(spacing: 6) {
            Text(value)
                .font(.title)
                .fontWeight(.bold)

            Text(label)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            Color.secondary.opacity(0.08)
        )
        .clipShape(
            RoundedRectangle(
                cornerRadius: 16,
                style: .continuous
            )
        )
    }
}

struct PebblesView: View {
    @Query(sort: \Pebble.createdAt, order: .reverse)
    private var pebbles: [Pebble]

    @State private var showingCreatePebble = false

    private var activePebbles: [Pebble] {
        pebbles.filter { $0.status == .active }
    }

    var body: some View {
        NavigationStack {
            Group {
                if activePebbles.isEmpty {
                    VStack(spacing: 16) {
                        Text("Your Pebbles")
                            .font(.title)
                            .fontWeight(.semibold)

                        Text("The beliefs you're growing will live here.")
                            .foregroundStyle(.secondary)

                        Button {
                            showingCreatePebble = true
                        } label: {
                            Label(
                                "Create your first Pebble",
                                systemImage: "plus"
                            )
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .padding()
                } else {
                    List(activePebbles) { pebble in
                        NavigationLink {
                            PebbleDetailView(pebble: pebble)
                        } label: {
                            VStack(
                                alignment: .leading,
                                spacing: 6
                            ) {
                                Text(pebble.text)
                                    .font(.headline)

                                HStack {
                                    Text(pebble.context.rawValue)
                                    Text("•")
                                    Text(pebble.currentBelief.rawValue)
                                }
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
            }
            .navigationTitle("Pebbles")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingCreatePebble = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("Create Pebble")
                }
            }
            .sheet(isPresented: $showingCreatePebble) {
                CreatePebbleView()
            }
        }
    }
}

struct FoundationView: View {
    @Query private var pebbles: [Pebble]

    private var believedPebbles: [Pebble] {
        pebbles
            .filter { $0.status == .believed }
            .sorted {
                ($0.believedAt ?? .distantPast) >
                ($1.believedAt ?? .distantPast)
            }
    }

    var body: some View {
        NavigationStack {
            Group {
                if believedPebbles.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "sparkles")
                            .font(.largeTitle)

                        Text("Your Foundation")
                            .font(.title)
                            .fontWeight(.semibold)

                        Text(
                            "Beliefs you've made your own will live here."
                        )
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                    }
                    .padding()
                } else {
                    List(believedPebbles) { pebble in
                        NavigationLink {
                            PebbleDetailView(pebble: pebble)
                        } label: {
                            VStack(
                                alignment: .leading,
                                spacing: 6
                            ) {
                                Text(pebble.text)
                                    .font(.headline)

                                if let believedAt = pebble.believedAt {
                                    Text(
                                        "Believed " +
                                        believedAt.formatted(
                                            date: .abbreviated,
                                            time: .omitted
                                        )
                                    )
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
            }
            .navigationTitle("I Believe")
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(
            for: Pebble.self,
            inMemory: true
        )
}
