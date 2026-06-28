# Yingzhan MVP Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a testable SwiftUI macOS MVP skeleton for Yingzhan with the reference sidebar/poster-wall UI, sample media data, filename parsing, and cache/playback planning logic.

**Architecture:** Use a Swift Package with a reusable `YingzhanCore` library, a `YingzhanApp` SwiftUI executable, and unit tests for core behavior. The first implementation keeps external services abstract and deterministic so AList, TMDB, and IINA integration can be added behind stable interfaces next.

**Tech Stack:** Swift 6.2, Swift Package Manager, SwiftUI, XCTest.

---

## File Structure

- `Package.swift`: Swift package definition for the app executable, core library, and tests.
- `Sources/YingzhanCore/MediaModels.swift`: Shared media, source, cache, and playback data models.
- `Sources/YingzhanCore/FilenameParser.swift`: Filename parsing for movie and episode candidates.
- `Sources/YingzhanCore/CachePlanner.swift`: Cache/preload decisions and eviction ordering.
- `Sources/YingzhanCore/SampleLibrary.swift`: Deterministic sample data used by the app previews/runtime before AList integration.
- `Sources/YingzhanApp/YingzhanApp.swift`: SwiftUI app entry point.
- `Sources/YingzhanApp/ContentView.swift`: Reference-style macOS UI shell.
- `Tests/YingzhanCoreTests/FilenameParserTests.swift`: Parser behavior tests.
- `Tests/YingzhanCoreTests/CachePlannerTests.swift`: Cache behavior tests.

### Task 1: Package Skeleton

**Files:**
- Create: `Package.swift`
- Create: `Sources/YingzhanCore/MediaModels.swift`
- Create: `Sources/YingzhanApp/YingzhanApp.swift`
- Create: `Sources/YingzhanApp/ContentView.swift`

- [ ] **Step 1: Create the package manifest**

Add `Package.swift`:

```swift
// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Yingzhan",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "YingzhanCore", targets: ["YingzhanCore"]),
        .executable(name: "YingzhanApp", targets: ["YingzhanApp"])
    ],
    targets: [
        .target(name: "YingzhanCore"),
        .executableTarget(
            name: "YingzhanApp",
            dependencies: ["YingzhanCore"]
        ),
        .testTarget(
            name: "YingzhanCoreTests",
            dependencies: ["YingzhanCore"]
        )
    ]
)
```

- [ ] **Step 2: Add minimal domain models**

Create `Sources/YingzhanCore/MediaModels.swift` with value types for media categories, media cards, recent items, sources, cache states, playback targets, and parsed media candidates.

- [ ] **Step 3: Add a minimal SwiftUI app entry**

Create `Sources/YingzhanApp/YingzhanApp.swift` with an `@main` app that opens `ContentView`.

- [ ] **Step 4: Add a minimal content view**

Create `Sources/YingzhanApp/ContentView.swift` with a placeholder `NavigationSplitView` using the planned sidebar labels.

- [ ] **Step 5: Build the package**

Run: `swift build`

Expected: build succeeds.

- [ ] **Step 6: Commit**

Run:

```bash
git add Package.swift Sources
git commit -m "feat: scaffold SwiftUI package"
```

### Task 2: Filename Parser

**Files:**
- Create: `Tests/YingzhanCoreTests/FilenameParserTests.swift`
- Create: `Sources/YingzhanCore/FilenameParser.swift`

- [ ] **Step 1: Write failing parser tests**

Create tests covering:

```swift
XCTAssertEqual(FilenameParser.parse("Inception.2010.1080p.BluRay.mkv"), .movie(title: "Inception", year: 2010))
XCTAssertEqual(FilenameParser.parse("你是我的荣耀.S01E02.晶晶邀请于途当任私人教练.mp4"), .episode(seriesTitle: "你是我的荣耀", season: 1, episode: 2, episodeTitle: "晶晶邀请于途当任私人教练"))
XCTAssertEqual(FilenameParser.parse("[VCB-Studio] Frieren - 12 [1080p][x265].mkv"), .episode(seriesTitle: "Frieren", season: 1, episode: 12, episodeTitle: nil))
```

- [ ] **Step 2: Run tests to verify RED**

Run: `swift test --filter FilenameParserTests`

Expected: fail because `FilenameParser` does not exist.

- [ ] **Step 3: Implement minimal parser**

Create a parser that strips extensions, bracket tags, common release tags, recognizes `S01E02`, recognizes anime-style trailing episode numbers, and recognizes a four-digit movie year.

- [ ] **Step 4: Run tests to verify GREEN**

Run: `swift test --filter FilenameParserTests`

Expected: tests pass.

- [ ] **Step 5: Commit**

Run:

```bash
git add Sources/YingzhanCore/FilenameParser.swift Tests/YingzhanCoreTests/FilenameParserTests.swift
git commit -m "feat: parse media filenames"
```

### Task 3: Cache Planner

**Files:**
- Create: `Tests/YingzhanCoreTests/CachePlannerTests.swift`
- Create: `Sources/YingzhanCore/CachePlanner.swift`

- [ ] **Step 1: Write failing cache tests**

Create tests covering:

```swift
XCTAssertEqual(CachePlanner.planPlayback(for: movie, cachedFileURL: cachedURL).target, .localFile(cachedURL))
XCTAssertEqual(CachePlanner.planPlayback(for: movie, cachedFileURL: nil).target, .remoteURL(movie.remoteURL))
XCTAssertEqual(CachePlanner.nextEpisodeToPreload(after: episode2, in: episodes)?.episodeNumber, 3)
XCTAssertEqual(CachePlanner.evictionOrder(for: cachedItems).map(\.id), ["failed", "watched", "old"])
```

- [ ] **Step 2: Run tests to verify RED**

Run: `swift test --filter CachePlannerTests`

Expected: fail because `CachePlanner` does not exist.

- [ ] **Step 3: Implement minimal planner**

Create pure functions for playback target selection, next-episode preload selection, and eviction ordering.

- [ ] **Step 4: Run tests to verify GREEN**

Run: `swift test --filter CachePlannerTests`

Expected: tests pass.

- [ ] **Step 5: Commit**

Run:

```bash
git add Sources/YingzhanCore/CachePlanner.swift Tests/YingzhanCoreTests/CachePlannerTests.swift
git commit -m "feat: plan playback cache behavior"
```

### Task 4: Reference UI Prototype

**Files:**
- Create: `Sources/YingzhanCore/SampleLibrary.swift`
- Modify: `Sources/YingzhanApp/ContentView.swift`

- [ ] **Step 1: Add sample library data**

Create deterministic recent-watching and movie poster-card data matching the provided reference categories and Chinese labels.

- [ ] **Step 2: Implement the reference UI**

Replace the placeholder content view with a light macOS layout:

- Left sidebar with search and categories: 首页, 最近观看, 电影, 电视剧, 动漫, 综艺, 演唱会, 纪录片, 其他.
- Top toolbar row with page title and add/refresh buttons.
- Recently watched section with two large landscape cards and blue progress bars.
- Movie section with poster cards, title, date, and rating.
- Cache/source/status badges kept subtle and outside the primary visual path.

- [ ] **Step 3: Build the app**

Run: `swift build`

Expected: build succeeds.

- [ ] **Step 4: Run all tests**

Run: `swift test`

Expected: all tests pass.

- [ ] **Step 5: Commit**

Run:

```bash
git add Sources/YingzhanCore/SampleLibrary.swift Sources/YingzhanApp/ContentView.swift
git commit -m "feat: add reference media library UI"
```

### Task 5: Final Verification

**Files:**
- Modify: none expected.

- [ ] **Step 1: Run full verification**

Run:

```bash
swift build
swift test
git status --short
```

Expected: build succeeds, tests pass, and the worktree is clean.

- [ ] **Step 2: Summarize next integration steps**

Document in the final response that the next implementation increment should wire real AList API calls, TMDB enrichment, and IINA launch integration behind the core interfaces.
