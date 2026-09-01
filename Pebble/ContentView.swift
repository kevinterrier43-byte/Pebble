import SwiftUI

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
    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Text("Your Pebbles")
                    .font(.title)
                    .fontWeight(.semibold)

                Text("The beliefs you're growing will live here.")
                    .foregroundStyle(.secondary)
            }
            .padding()
            .navigationTitle("Pebbles")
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
}
