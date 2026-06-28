# Yingzhan macOS Media Client Design

## Overview

Yingzhan is a native macOS media library client for personal AList-based media collections. It turns one or more AList sources into a polished poster-wall media library, enriches items with metadata, opens playback in IINA, and manages light automatic caching for smoother watching.

The product is not an external streaming-source aggregator. It assumes the user owns or controls the AList sources and focuses on browsing, organizing, continuing, and playing that library.

## Goals

- Build a native SwiftUI macOS app with a lightweight, polished media-library UI.
- Support multiple AList sources from the first MVP.
- Present media as a poster-first library rather than a file browser.
- Use filename parsing as the baseline identification layer and optional TMDB metadata enrichment for posters, descriptions, years, ratings, and episode details.
- Open playback through IINA, preferring cached local files when available and falling back to AList direct links.
- Track recent playback and support continue-watching flows.
- Provide automatic caching for the current item and next episode, with user-visible limits and controls.

## Non-Goals

- No public piracy-source aggregation or search across third-party streaming sites.
- No embedded custom video player in the first version.
- No full media-server replacement with remote user accounts or transcoding.
- No full-library automatic download mode in the MVP.
- No complex multi-window workflow in the first version.

## Product Shape

The app opens to a media-library home screen. The main experience is finding something to watch, resuming recent items, and starting playback quickly. AList source management, cache controls, and metadata settings are available, but they do not dominate the home experience.

Primary media categories:

- Home
- Recently watched
- Movies
- TV series
- Anime
- Variety
- Concerts
- Documentaries
- Other

The first version is experience-first: the UI should feel like a finished Mac media client, with a clear home page, strong poster presentation, and a smooth IINA handoff.

## Visual Direction

The UI follows the provided reference screenshot:

- Light macOS-native window style.
- Left system-style sidebar with search, media categories, and account/settings area.
- Top toolbar with the current page title and compact actions such as add source and refresh.
- White content area with generous spacing.
- "Recently watched" appears first as large landscape cards with playback progress bars.
- Category sections use poster cards with title, release date or year, and rating.
- Source management, cache queue, TMDB settings, and maintenance tools stay outside the main home flow.

The UI should feel closer to a lightweight desktop media library than a marketing-heavy streaming app.

## Architecture

The app uses SwiftUI for the macOS interface, Swift concurrency for async service work, and a local persistence layer backed by SwiftData or SQLite. The business logic is split into services so UI views do not call AList, TMDB, IINA, or cache operations directly.

### Modules

#### App Shell

Owns the SwiftUI scene, sidebar navigation, toolbar, home page, category pages, detail pages, source management, cache panel, and settings.

#### Source Manager

Stores and manages multiple AList sources. It handles source names, base URLs, scan roots, enable states, connection tests, and last scan status. Authentication secrets are stored in Keychain, while non-secret source configuration is stored locally.

#### AList Client

Wraps AList API calls behind a typed interface:

- Authenticate or validate token.
- List directories.
- Read file metadata.
- Generate or refresh direct playback links.
- Stream or download files for cache operations.

UI code uses this module only through higher-level services.

#### Library Scanner

Scans enabled AList sources and selected roots. It filters supported video files, detects changes, and produces media candidates. It supports manual refresh, incremental scans, source-level failure isolation, and retry state.

#### Media Matcher

Identifies media from filenames and paths, then optionally enriches matches through TMDB.

Baseline parsing handles:

- Movie title and year.
- TV/anime season and episode patterns.
- Multi-episode files where detectable.
- Common release tags that should be ignored.

TMDB enrichment adds:

- Posters and backdrops.
- Title, original title, overview, release date, rating.
- TV seasons and episode names.
- Cast or genre metadata when useful for detail pages.

Unmatched or ambiguous items remain playable and appear in a "needs organization" state.

#### Media Store

Persists the unified local library:

- AList sources and scan roots.
- Remote files and source paths.
- Media items, seasons, episodes, and file mappings.
- Metadata and artwork cache references.
- Playback history and continue-watching state.
- Favorites.
- Cache state and queue state.

Posters and backdrops are stored in the app cache/support directories rather than embedded in the database.

#### Playback Coordinator

Owns the play action. It resolves the best playable target, preferring cached local files and falling back to refreshed AList direct links. It launches IINA and records playback activity.

First-version IINA integration:

- Detect whether IINA is installed.
- Open local cached files or remote URLs in IINA.
- Let the user configure an IINA path if automatic detection fails.
- Offer copy-link fallback if IINA is unavailable.

Precise playback-position sync from IINA is deferred unless a reliable local integration is added later. The MVP still records recently played items and supports manual or coarse continue state.

#### Cache Manager

Maintains the local cache directory, cache size limit, active download queue, current item caching, and next-episode preload.

The cache manager is intentionally bounded. It improves active watching but does not turn the app into a full download manager.

## Data Flow

1. User adds one or more AList sources and scan roots.
2. Source Manager validates the source configuration.
3. Library Scanner lists remote files through AList Client.
4. Media Matcher parses filenames and optionally enriches results through TMDB.
5. Media Store writes the unified library and artwork references.
6. App Shell renders the home page, category pages, search results, and detail pages from Media Store.
7. User clicks play.
8. Playback Coordinator chooses a cached file or refreshed remote link and opens it in IINA.
9. Cache Manager caches the active item and preloads the next episode when applicable.
10. Media Store updates playback and cache state for the UI.

## Core Screens

### Home

The home screen uses the reference layout:

- Recently watched section with two or more large landscape cards.
- Progress bars overlaid at the bottom of recent cards.
- Category sections below, beginning with movies.
- Poster cards show title, release date or year, and rating when available.
- Refresh and add actions live in the toolbar.

### Category Page

Category pages show poster grids with sorting and filtering:

- Recently added.
- Title.
- Year.
- Rating.
- Source.
- Watched or unwatched.
- Cached or not cached.

### Detail Page

Detail pages focus on quick playback:

- Backdrop, poster, title, year, rating, and overview.
- Primary "Play in IINA" action.
- Cache, favorite, and metadata correction actions.
- For series, season and episode lists with watched, cached, and preloading states.
- Collapsible technical section for source path, file mapping, and match details.

### Source Management

Source management supports:

- Add, edit, remove, enable, and disable AList sources.
- Test connection.
- Choose scan roots.
- View last scan time and current scan status.
- Trigger manual scan.

### Cache Panel

The cache panel supports:

- Current cache size and configured limit.
- Active downloads and preloads.
- Failed cache tasks.
- Per-item remove cache.
- Clear watched cache.
- Clear all cache.

### Settings

Settings include:

- TMDB API key.
- Language preferences for metadata.
- Cache location and size limit.
- IINA detection or custom path.
- Video file extensions.
- Scan behavior.

## Caching Strategy

Default behavior:

- Cache directory lives under the app support/cache location and can be changed in settings.
- Default cache size is bounded, for example 20 GB.
- Playing a movie caches only the current movie.
- Playing a series episode caches the current episode and preloads the next episode.
- Preloading only applies to the same series and season where a clear next episode exists.
- Favorites are protected from aggressive cleanup when possible.

Cleanup priority:

1. Failed or partial cache files.
2. Watched items that are not favorited.
3. Oldest unplayed cached items.
4. Least recently watched items.

If disk space or cache limit is reached, the app pauses new cache work, keeps the current playback item if possible, and shows a clear cache warning.

## Error Handling

The app should degrade gracefully and keep the existing local library visible whenever possible.

- AList source offline: mark that source offline, show last successful scan time, and keep existing indexed media.
- Scan failure: fail per source, not globally.
- Token expired or invalid: prompt for source re-authentication.
- Direct link expired: refresh the link immediately before playback.
- TMDB unavailable: keep filename-based metadata and retry later.
- Metadata mismatch: allow manual correction.
- IINA not installed: show install/configure prompt and offer copy-link fallback.
- Cache download failure: keep streaming playback available and mark cache task failed.
- Cache full: pause new tasks and offer cleanup.

## Testing Scope

Unit tests:

- AList request construction and response parsing.
- File and episode name parsing.
- Media matching decisions.
- Cache eviction priority.
- Playback target selection.

Integration tests with mocked services:

- Add source and scan directory.
- Scan multiple sources where one fails.
- TMDB enrichment success and failure.
- Playback from cache and remote fallback.
- Cache current episode and preload next episode.

UI tests or preview-driven checks:

- Empty library.
- Scanning state.
- Source offline state.
- Recently watched cards.
- Poster grid rendering.
- Detail page for movie and series.
- Cache panel with active and failed tasks.

Manual verification:

- Add a real AList source.
- Play a remote file in IINA.
- Play a cached file in IINA.
- Confirm next-episode preload.
- Confirm cache limit cleanup.
- Confirm UI follows the provided light macOS reference style.

## Open Decisions For Implementation Planning

- Choose SwiftData versus direct SQLite after checking deployment target and schema needs.
- Decide whether the MVP records precise IINA playback progress or starts with coarse recently-played tracking.
- Pick the first supported filename parsing rules and fixture set.
- Define exact AList API endpoints and token handling after implementation research.
- Decide whether TMDB is the only metadata provider in MVP or whether provider abstraction is worth adding immediately.

## Success Criteria

- User can configure multiple AList sources.
- App scans selected source roots and builds a poster-based media library.
- Home screen matches the provided light sidebar and poster-grid direction.
- User can search, browse categories, open a detail page, and play through IINA.
- Recently watched items appear on the home screen.
- Series playback triggers next-episode preload.
- Cache usage is visible and bounded.
- Source, metadata, playback, and cache failures are visible without destroying the local library state.
