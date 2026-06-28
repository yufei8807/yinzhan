import YingzhanCore

enum FilenameParserTests {
    static func run() {
        parsesMovieTitleAndYear()
        parsesSeriesEpisodeWithChineseEpisodeTitle()
        parsesAnimeTrailingEpisodeNumber()
    }

    private static func parsesMovieTitleAndYear() {
        TestSupport.expectEqual(
            FilenameParser.parse("Inception.2010.1080p.BluRay.mkv"),
            .movie(title: "Inception", year: 2010),
            "movie title and year"
        )
    }

    private static func parsesSeriesEpisodeWithChineseEpisodeTitle() {
        TestSupport.expectEqual(
            FilenameParser.parse("你是我的荣耀.S01E02.晶晶邀请于途当任私人教练.mp4"),
            .episode(
                seriesTitle: "你是我的荣耀",
                season: 1,
                episode: 2,
                episodeTitle: "晶晶邀请于途当任私人教练"
            ),
            "series episode with Chinese episode title"
        )
    }

    private static func parsesAnimeTrailingEpisodeNumber() {
        TestSupport.expectEqual(
            FilenameParser.parse("[VCB-Studio] Frieren - 12 [1080p][x265].mkv"),
            .episode(
                seriesTitle: "Frieren",
                season: 1,
                episode: 12,
                episodeTitle: nil
            ),
            "anime trailing episode number"
        )
    }
}
