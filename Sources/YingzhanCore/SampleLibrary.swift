import Foundation

public enum SampleLibrary {
    public static let movies: [MediaCard] = [
        MediaCard(
            id: "zhuie",
            title: "追恶",
            category: .movie,
            releaseDate: "2026-04-10",
            rating: 4.0,
            dominantColorHex: "#45566D",
            remoteURL: URL(string: "https://alist.example/movies/zhuie.mkv")!
        ),
        MediaCard(
            id: "zootopia2",
            title: "疯狂动物城 2",
            category: .movie,
            releaseDate: "2025-11-26",
            rating: 8.3,
            dominantColorHex: "#C4813D",
            remoteURL: URL(string: "https://alist.example/movies/zootopia2.mkv")!
        ),
        MediaCard(
            id: "now-you-see-me-3",
            title: "惊天魔盗团 3",
            category: .movie,
            releaseDate: "2025-11-12",
            rating: 5.7,
            dominantColorHex: "#7289A8",
            remoteURL: URL(string: "https://alist.example/movies/now-you-see-me-3.mkv")!
        ),
        MediaCard(
            id: "writer-odyssey-2",
            title: "刺杀小说家 2",
            category: .movie,
            releaseDate: "2025-10-01",
            rating: 5.8,
            dominantColorHex: "#9B463F",
            remoteURL: URL(string: "https://alist.example/movies/writer-odyssey-2.mkv")!
        ),
        MediaCard(
            id: "bi-zhengming",
            title: "毕正明的证明",
            category: .movie,
            releaseDate: "2025-10-01",
            rating: 7.2,
            dominantColorHex: "#59664B",
            remoteURL: URL(string: "https://alist.example/movies/bi-zhengming.mkv")!
        )
    ]

    public static let recentWatches: [RecentWatch] = [
        RecentWatch(
            id: "glory-episode-2",
            title: "你是我的荣耀 第 2 集",
            episodeTitle: "晶晶邀请于途当任私人教练",
            progress: 0.61,
            dominantColorHex: "#27354C",
            media: MediaCard(
                id: "glory",
                title: "你是我的荣耀",
                category: .tvSeries,
                releaseDate: "2021",
                rating: 7.1,
                dominantColorHex: "#27354C",
                remoteURL: URL(string: "https://alist.example/series/glory/s01e02.mkv")!
            )
        ),
        RecentWatch(
            id: "last-night-episode-5",
            title: "昨夜将至 第 5 集",
            episodeTitle: "你嫂子还是你嫂子",
            progress: 0.82,
            dominantColorHex: "#12313C",
            media: MediaCard(
                id: "last-night",
                title: "昨夜将至",
                category: .tvSeries,
                releaseDate: "2026",
                rating: 7.8,
                dominantColorHex: "#12313C",
                remoteURL: URL(string: "https://alist.example/series/last-night/s01e05.mkv")!
            )
        )
    ]
}
