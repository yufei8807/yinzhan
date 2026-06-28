import SwiftUI
import YingzhanCore

struct ContentView: View {
    @State private var selectedCategory: MediaCategory = .home
    @State private var searchText = ""

    var body: some View {
        HStack(spacing: 0) {
            SidebarView(selectedCategory: $selectedCategory, searchText: $searchText)
            Divider()
            HomeContentView()
        }
        .frame(minWidth: 1180, minHeight: 760)
        .background(Color.white)
    }
}

private struct SidebarView: View {
    @Binding var selectedCategory: MediaCategory
    @Binding var searchText: String

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            WindowChromeHint()
                .padding(.top, 18)
                .padding(.horizontal, 18)

            SearchField(text: $searchText)
                .padding(.top, 42)
                .padding(.horizontal, 18)

            Text("媒体库")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(.secondary)
                .padding(.top, 26)
                .padding(.horizontal, 26)

            VStack(spacing: 4) {
                ForEach(MediaCategory.allCases) { category in
                    SidebarRow(
                        category: category,
                        isSelected: selectedCategory == category
                    ) {
                        selectedCategory = category
                    }
                }
            }
            .padding(.top, 8)
            .padding(.horizontal, 16)

            Spacer()

            Button {
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "person")
                        .font(.system(size: 20, weight: .semibold))
                    Text("账号")
                        .font(.system(size: 18, weight: .semibold))
                    Spacer()
                    Image(systemName: "chevron.right")
                        .foregroundStyle(.secondary)
                }
                .foregroundStyle(.primary)
                .padding(.horizontal, 18)
                .padding(.vertical, 16)
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 16)
            .padding(.bottom, 22)
        }
        .frame(width: 230)
        .background(Color(nsColor: .windowBackgroundColor).opacity(0.82))
    }
}

private struct WindowChromeHint: View {
    var body: some View {
        HStack(spacing: 14) {
            Circle().fill(Color.gray.opacity(0.28)).frame(width: 13, height: 13)
            Circle().fill(Color.gray.opacity(0.28)).frame(width: 13, height: 13)
            Circle().fill(Color.gray.opacity(0.28)).frame(width: 13, height: 13)
            Spacer()
            Image(systemName: "sidebar.left")
                .font(.system(size: 20, weight: .medium))
                .foregroundStyle(.secondary)
        }
    }
}

private struct SearchField: View {
    @Binding var text: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(.primary)
            TextField("输入影片名称搜索", text: $text)
                .textFieldStyle(.plain)
                .font(.system(size: 16, weight: .medium))
        }
        .padding(.horizontal, 12)
        .frame(height: 42)
        .background(Color.gray.opacity(0.13))
        .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
    }
}

private struct SidebarRow: View {
    let category: MediaCategory
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: iconName)
                    .font(.system(size: 19, weight: .semibold))
                    .frame(width: 24)
                Text(category.displayName)
                    .font(.system(size: 18, weight: .bold))
                Spacer()
            }
            .foregroundStyle(.primary)
            .padding(.horizontal, 14)
            .frame(height: 42)
            .background(isSelected ? Color.gray.opacity(0.18) : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var iconName: String {
        switch category {
        case .home: "house"
        case .recentlyWatched: "clock"
        case .movie: "film"
        case .tvSeries: "tv"
        case .anime: "face.smiling"
        case .variety: "star"
        case .concert: "music.mic"
        case .documentary: "video"
        case .other: "play.rectangle"
        }
    }
}

private struct HomeContentView: View {
    var body: some View {
        VStack(spacing: 0) {
            ToolbarHeader()
            ScrollView {
                VStack(alignment: .leading, spacing: 32) {
                    RecentWatchSection(items: SampleLibrary.recentWatches)
                    PosterSection(title: "电影", count: 116, items: SampleLibrary.movies)
                }
                .padding(.horizontal, 44)
                .padding(.top, 48)
                .padding(.bottom, 46)
            }
            .background(Color.white)
        }
    }
}

private struct ToolbarHeader: View {
    var body: some View {
        HStack {
            Text("首页")
                .font(.system(size: 21, weight: .bold))
                .foregroundStyle(.secondary)
            Spacer()
            Button {
            } label: {
                Image(systemName: "plus.circle")
                    .font(.system(size: 24, weight: .semibold))
            }
            .buttonStyle(.plain)
            Divider()
                .frame(height: 22)
                .padding(.horizontal, 12)
            Button {
            } label: {
                Image(systemName: "arrow.clockwise")
                    .font(.system(size: 24, weight: .semibold))
            }
            .buttonStyle(.plain)
        }
        .foregroundStyle(.secondary)
        .padding(.horizontal, 22)
        .frame(height: 58)
        .background(Color.gray.opacity(0.14))
    }
}

private struct RecentWatchSection: View {
    let items: [RecentWatch]

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            SectionTitle(title: "最近观看", count: 37)
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 42) {
                ForEach(items) { item in
                    RecentWatchCard(item: item)
                }
            }
        }
    }
}

private struct RecentWatchCard: View {
    let item: RecentWatch

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            ZStack(alignment: .bottomLeading) {
                RoundedRectangle(cornerRadius: 7, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: item.dominantColorHex), Color(hex: item.dominantColorHex).opacity(0.58)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: .black.opacity(0.22), radius: 5, y: 2)
                GeometryReader { geometry in
                    Rectangle()
                        .fill(Color.blue)
                        .frame(width: geometry.size.width * item.progress, height: 5)
                        .frame(maxHeight: .infinity, alignment: .bottom)
                }
            }
            .frame(height: 230)

            Text("\(item.title) \(item.episodeTitle)")
                .font(.system(size: 19, weight: .heavy))
                .foregroundStyle(Color.primary.opacity(0.72))
                .lineLimit(1)
        }
    }
}

private struct PosterSection: View {
    let title: String
    let count: Int
    let items: [MediaCard]

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            SectionTitle(title: title, count: count)
            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: 32), count: 5),
                spacing: 28
            ) {
                ForEach(items) { item in
                    PosterCard(item: item)
                }
            }
        }
    }
}

private struct PosterCard: View {
    let item: MediaCard

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            ZStack(alignment: .bottomTrailing) {
                RoundedRectangle(cornerRadius: 7, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: item.dominantColorHex).opacity(0.9), Color(hex: item.dominantColorHex).opacity(0.55)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .shadow(color: .black.opacity(0.16), radius: 4, y: 2)

                if let rating = item.rating {
                    Text(String(format: "%.1f", rating))
                        .font(.system(size: 18, weight: .heavy))
                        .foregroundStyle(.white)
                        .shadow(radius: 2)
                        .padding(10)
                }
            }
            .aspectRatio(0.68, contentMode: .fit)

            Text(item.title)
                .font(.system(size: 18, weight: .heavy))
                .foregroundStyle(Color.primary.opacity(0.7))
                .lineLimit(1)
            Text(item.releaseDate)
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(.secondary)
        }
    }
}

private struct SectionTitle: View {
    let title: String
    let count: Int

    var body: some View {
        HStack(spacing: 8) {
            Text(title)
            Text("\(count)")
            Image(systemName: "chevron.right")
                .font(.system(size: 20, weight: .heavy))
        }
        .font(.system(size: 24, weight: .heavy))
        .foregroundStyle(.primary)
    }
}

private extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        let scanner = Scanner(string: hex)
        var value: UInt64 = 0
        scanner.scanHexInt64(&value)

        let red = Double((value >> 16) & 0xFF) / 255.0
        let green = Double((value >> 8) & 0xFF) / 255.0
        let blue = Double(value & 0xFF) / 255.0

        self.init(red: red, green: green, blue: blue)
    }
}
