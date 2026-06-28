import Foundation

public enum FilenameParser {
    public static func parse(_ filename: String) -> ParsedMediaCandidate {
        let stem = stripExtension(from: filename)
        let withoutBracketTags = removeBracketTags(from: stem)
            .trimmingCharacters(in: .whitespacesAndNewlines)

        if let episode = parseSeasonEpisode(from: withoutBracketTags) {
            return episode
        }

        if let animeEpisode = parseTrailingEpisodeNumber(from: withoutBracketTags) {
            return animeEpisode
        }

        if let movie = parseMovie(from: withoutBracketTags) {
            return movie
        }

        return .unknown(title: cleanTitle(withoutBracketTags))
    }

    private static func stripExtension(from filename: String) -> String {
        let url = URL(fileURLWithPath: filename)
        let stem = url.deletingPathExtension().lastPathComponent
        return stem.isEmpty ? filename : stem
    }

    private static func removeBracketTags(from value: String) -> String {
        value.replacingOccurrences(
            of: #"\[[^\]]*\]"#,
            with: " ",
            options: .regularExpression
        )
    }

    private static func parseSeasonEpisode(from value: String) -> ParsedMediaCandidate? {
        let pattern = #"(?i)^(.*?)\bS(\d{1,2})E(\d{1,3})\b[\s._-]*(.*)$"#
        guard let match = firstMatch(pattern: pattern, in: value) else {
            return nil
        }

        let seriesTitle = cleanTitle(match[1])
        let season = Int(match[2]) ?? 1
        let episode = Int(match[3]) ?? 1
        let episodeTitle = cleanTitle(match[4])

        return .episode(
            seriesTitle: seriesTitle,
            season: season,
            episode: episode,
            episodeTitle: episodeTitle.isEmpty ? nil : episodeTitle
        )
    }

    private static func parseTrailingEpisodeNumber(from value: String) -> ParsedMediaCandidate? {
        let pattern = #"^(.*?)\s+-\s+(\d{1,4})$"#
        guard let match = firstMatch(pattern: pattern, in: value) else {
            return nil
        }

        let seriesTitle = cleanTitle(match[1])
        guard !seriesTitle.isEmpty, let episode = Int(match[2]) else {
            return nil
        }

        return .episode(
            seriesTitle: seriesTitle,
            season: 1,
            episode: episode,
            episodeTitle: nil
        )
    }

    private static func parseMovie(from value: String) -> ParsedMediaCandidate? {
        let pattern = #"^(.*?)[\s._-]+((?:19|20)\d{2})(?:[\s._-].*)?$"#
        guard let match = firstMatch(pattern: pattern, in: value) else {
            return nil
        }

        let title = cleanTitle(match[1])
        guard !title.isEmpty else {
            return nil
        }

        return .movie(title: title, year: Int(match[2]))
    }

    private static func cleanTitle(_ value: String) -> String {
        value
            .replacingOccurrences(of: ".", with: " ")
            .replacingOccurrences(of: "_", with: " ")
            .replacingOccurrences(of: "-", with: " ")
            .components(separatedBy: .whitespacesAndNewlines)
            .filter { !$0.isEmpty }
            .joined(separator: " ")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static func firstMatch(pattern: String, in value: String) -> [String]? {
        guard let regex = try? NSRegularExpression(pattern: pattern) else {
            return nil
        }

        let nsValue = value as NSString
        let range = NSRange(location: 0, length: nsValue.length)
        guard let result = regex.firstMatch(in: value, range: range) else {
            return nil
        }

        return (0..<result.numberOfRanges).map { index in
            let range = result.range(at: index)
            guard range.location != NSNotFound else {
                return ""
            }
            return nsValue.substring(with: range)
        }
    }
}
