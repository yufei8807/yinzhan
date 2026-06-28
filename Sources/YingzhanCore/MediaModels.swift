import Foundation

public enum MediaCategory: String, CaseIterable, Identifiable, Sendable {
    case home
    case recentlyWatched
    case movie
    case tvSeries
    case anime
    case variety
    case concert
    case documentary
    case other

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .home: "首页"
        case .recentlyWatched: "最近观看"
        case .movie: "电影"
        case .tvSeries: "电视剧"
        case .anime: "动漫"
        case .variety: "综艺"
        case .concert: "演唱会"
        case .documentary: "纪录片"
        case .other: "其他"
        }
    }
}

public struct MediaSource: Identifiable, Equatable, Sendable {
    public let id: String
    public var name: String
    public var baseURL: URL
    public var scanRoots: [String]
    public var isEnabled: Bool

    public init(
        id: String,
        name: String,
        baseURL: URL,
        scanRoots: [String],
        isEnabled: Bool = true
    ) {
        self.id = id
        self.name = name
        self.baseURL = baseURL
        self.scanRoots = scanRoots
        self.isEnabled = isEnabled
    }
}

public struct MediaCard: Identifiable, Equatable, Sendable {
    public let id: String
    public var title: String
    public var subtitle: String
    public var category: MediaCategory
    public var releaseDate: String
    public var rating: Double?
    public var dominantColorHex: String
    public var remoteURL: URL

    public init(
        id: String,
        title: String,
        subtitle: String = "",
        category: MediaCategory,
        releaseDate: String,
        rating: Double? = nil,
        dominantColorHex: String,
        remoteURL: URL
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.category = category
        self.releaseDate = releaseDate
        self.rating = rating
        self.dominantColorHex = dominantColorHex
        self.remoteURL = remoteURL
    }
}

public struct RecentWatch: Identifiable, Equatable, Sendable {
    public let id: String
    public var title: String
    public var episodeTitle: String
    public var progress: Double
    public var dominantColorHex: String
    public var media: MediaCard

    public init(
        id: String,
        title: String,
        episodeTitle: String,
        progress: Double,
        dominantColorHex: String,
        media: MediaCard
    ) {
        self.id = id
        self.title = title
        self.episodeTitle = episodeTitle
        self.progress = min(max(progress, 0), 1)
        self.dominantColorHex = dominantColorHex
        self.media = media
    }
}

public enum ParsedMediaCandidate: Equatable, Sendable {
    case movie(title: String, year: Int?)
    case episode(seriesTitle: String, season: Int, episode: Int, episodeTitle: String?)
    case unknown(title: String)
}

public struct Episode: Identifiable, Equatable, Sendable {
    public let id: String
    public var seriesID: String
    public var seasonNumber: Int
    public var episodeNumber: Int
    public var title: String
    public var remoteURL: URL
    public var isWatched: Bool

    public init(
        id: String,
        seriesID: String,
        seasonNumber: Int,
        episodeNumber: Int,
        title: String,
        remoteURL: URL,
        isWatched: Bool = false
    ) {
        self.id = id
        self.seriesID = seriesID
        self.seasonNumber = seasonNumber
        self.episodeNumber = episodeNumber
        self.title = title
        self.remoteURL = remoteURL
        self.isWatched = isWatched
    }
}

public enum PlaybackTarget: Equatable, Sendable {
    case localFile(URL)
    case remoteURL(URL)
}

public struct PlaybackPlan: Equatable, Sendable {
    public var target: PlaybackTarget
    public var shouldRefreshRemoteLink: Bool

    public init(target: PlaybackTarget, shouldRefreshRemoteLink: Bool) {
        self.target = target
        self.shouldRefreshRemoteLink = shouldRefreshRemoteLink
    }
}

public enum CacheState: Equatable, Sendable {
    case none
    case queued
    case downloading(progress: Double)
    case cached(URL)
    case failed(String)
}

public struct CachedItem: Identifiable, Equatable, Sendable {
    public let id: String
    public var cacheState: CacheState
    public var isWatched: Bool
    public var isFavorite: Bool
    public var lastPlayedAt: Date?
    public var createdAt: Date

    public init(
        id: String,
        cacheState: CacheState,
        isWatched: Bool,
        isFavorite: Bool,
        lastPlayedAt: Date?,
        createdAt: Date
    ) {
        self.id = id
        self.cacheState = cacheState
        self.isWatched = isWatched
        self.isFavorite = isFavorite
        self.lastPlayedAt = lastPlayedAt
        self.createdAt = createdAt
    }
}
