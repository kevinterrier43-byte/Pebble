import SwiftUI
import SwiftData

struct ContentView: View {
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
    }
}

struct TodayView: View {
    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Text("What do you need right now?")
                    .font(.title)
                    .fontWeight(.semibold)

                Text("Your Pebbles will appear here.")
                    .foregroundStyle(.secondary)
            }
            .padding()
            .navigationTitle("Today")
        }
    }
}

struct PebblesView: View {
    @Query(sort: \Pebble.createdAt, order: .reverse)
    private var pebbles: [Pebble]

    @State private var showingCreatePebble = false

    var body: some View {
        NavigationStack {
            Group {
                if pebbles.isEmpty {
                    VStack(spacing: 16) {
                        Text("Your Pebbles")
                            .font(.title)
                            .fontWeight(.semibold)

                        Text("The beliefs you're growing will live here.")
                            .foregroundStyle(.secondary)

                        Button {
                            showingCreatePebble = true
                        } label: {
                            Label("Create your first Pebble", systemImage: "plus")
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .padding()
                } else {
                    List(pebbles) { pebble in
                        NavigationLink {
                            PebbleDetailView(pebble: pebble)
                        } label: {
                            VStack(alignment: .leading, spacing: 6) {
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
    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Text("Your Foundation")
                    .font(.title)
                    .fontWeight(.semibold)

                Text("Beliefs you've made your own will live here.")
                    .foregroundStyle(.secondary)
            }
            .padding()
            .navigationTitle("I Believe")
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Pebble.self, inMemory: true)
}
