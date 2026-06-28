import Foundation

public enum CachePlanner {
    public static func planPlayback(for media: MediaCard, cachedFileURL: URL?) -> PlaybackPlan {
        if let cachedFileURL {
            return PlaybackPlan(
                target: .localFile(cachedFileURL),
                shouldRefreshRemoteLink: false
            )
        }

        return PlaybackPlan(
            target: .remoteURL(media.remoteURL),
            shouldRefreshRemoteLink: true
        )
    }

    public static func nextEpisodeToPreload(after episode: Episode, in episodes: [Episode]) -> Episode? {
        episodes
            .filter {
                $0.seriesID == episode.seriesID &&
                    $0.seasonNumber == episode.seasonNumber &&
                    $0.episodeNumber > episode.episodeNumber
            }
            .sorted { $0.episodeNumber < $1.episodeNumber }
            .first
    }

    public static func evictionOrder(for cachedItems: [CachedItem]) -> [CachedItem] {
        cachedItems.sorted { left, right in
            let leftRank = evictionRank(for: left)
            let rightRank = evictionRank(for: right)

            if leftRank != rightRank {
                return leftRank < rightRank
            }

            return ageReferenceDate(for: left) < ageReferenceDate(for: right)
        }
    }

    private static func evictionRank(for item: CachedItem) -> Int {
        if case .failed = item.cacheState {
            return 0
        }
        if item.isWatched && !item.isFavorite {
            return 1
        }
        if !item.isFavorite {
            return 2
        }
        return 3
    }

    private static func ageReferenceDate(for item: CachedItem) -> Date {
        item.lastPlayedAt ?? item.createdAt
    }
}
