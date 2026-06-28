import Foundation
import YingzhanCore

enum CachePlannerTests {
    static func run() {
        usesCachedFileBeforeRemoteURL()
        fallsBackToRemoteURLWhenCacheIsMissing()
        preloadsNextEpisodeInSameSeriesAndSeason()
        ordersEvictionByFailureWatchedAndAge()
    }

    private static func usesCachedFileBeforeRemoteURL() {
        let movie = mediaCard(id: "movie")
        let cachedURL = URL(fileURLWithPath: "/tmp/movie.mkv")

        let plan = CachePlanner.planPlayback(for: movie, cachedFileURL: cachedURL)

        TestSupport.expectEqual(plan.target, .localFile(cachedURL), "cached file playback target")
        TestSupport.expectEqual(plan.shouldRefreshRemoteLink, false, "cached file does not refresh link")
    }

    private static func fallsBackToRemoteURLWhenCacheIsMissing() {
        let movie = mediaCard(id: "movie")

        let plan = CachePlanner.planPlayback(for: movie, cachedFileURL: nil)

        TestSupport.expectEqual(plan.target, .remoteURL(movie.remoteURL), "remote playback target")
        TestSupport.expectEqual(plan.shouldRefreshRemoteLink, true, "remote playback refreshes link")
    }

    private static func preloadsNextEpisodeInSameSeriesAndSeason() {
        let episodes = [
            episode(number: 1),
            episode(number: 2),
            episode(number: 3),
            Episode(
                id: "other-season",
                seriesID: "series",
                seasonNumber: 2,
                episodeNumber: 1,
                title: "Other Season",
                remoteURL: URL(string: "https://alist.example/video-s2e1.mkv")!
            )
        ]

        let next = CachePlanner.nextEpisodeToPreload(after: episodes[1], in: episodes)

        TestSupport.expectEqual(next?.episodeNumber, 3, "next episode to preload")
    }

    private static func ordersEvictionByFailureWatchedAndAge() {
        let base = Date(timeIntervalSince1970: 1_800_000_000)
        let cachedItems = [
            cachedItem(id: "favorite", state: .cached(URL(fileURLWithPath: "/tmp/favorite.mkv")), watched: true, favorite: true, createdAt: base.addingTimeInterval(-5_000)),
            cachedItem(id: "old", state: .cached(URL(fileURLWithPath: "/tmp/old.mkv")), watched: false, favorite: false, createdAt: base.addingTimeInterval(-4_000)),
            cachedItem(id: "watched", state: .cached(URL(fileURLWithPath: "/tmp/watched.mkv")), watched: true, favorite: false, createdAt: base.addingTimeInterval(-1_000)),
            cachedItem(id: "failed", state: .failed("network"), watched: false, favorite: false, createdAt: base)
        ]

        let orderedIDs = CachePlanner.evictionOrder(for: cachedItems).map(\.id)

        TestSupport.expectEqual(orderedIDs, ["failed", "watched", "old", "favorite"], "cache eviction order")
    }

    private static func mediaCard(id: String) -> MediaCard {
        MediaCard(
            id: id,
            title: "Movie",
            category: .movie,
            releaseDate: "2026-04-10",
            dominantColorHex: "#445566",
            remoteURL: URL(string: "https://alist.example/movie.mkv")!
        )
    }

    private static func episode(number: Int) -> Episode {
        Episode(
            id: "s1e\(number)",
            seriesID: "series",
            seasonNumber: 1,
            episodeNumber: number,
            title: "Episode \(number)",
            remoteURL: URL(string: "https://alist.example/video-s1e\(number).mkv")!
        )
    }

    private static func cachedItem(
        id: String,
        state: CacheState,
        watched: Bool,
        favorite: Bool,
        createdAt: Date
    ) -> CachedItem {
        CachedItem(
            id: id,
            cacheState: state,
            isWatched: watched,
            isFavorite: favorite,
            lastPlayedAt: nil,
            createdAt: createdAt
        )
    }
}
