import SwiftUI
import YingzhanCore

struct ContentView: View {
    @State private var selectedCategory: MediaCategory? = .home

    var body: some View {
        NavigationSplitView {
            List(selection: $selectedCategory) {
                Section("媒体库") {
                    ForEach(MediaCategory.allCases) { category in
                        Label(category.displayName, systemImage: iconName(for: category))
                            .tag(category)
                    }
                }
            }
            .navigationSplitViewColumnWidth(min: 220, ideal: 240)
        } detail: {
            Text(selectedCategory?.displayName ?? MediaCategory.home.displayName)
                .font(.largeTitle.bold())
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private func iconName(for category: MediaCategory) -> String {
        switch category {
        case .home: "house"
        case .recentlyWatched: "clock"
        case .movie: "film"
        case .tvSeries: "tv"
        case .anime: "sparkles"
        case .variety: "star"
        case .concert: "music.mic"
        case .documentary: "video"
        case .other: "play.rectangle"
        }
    }
}
